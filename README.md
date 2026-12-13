# rclone WebDAV for Zotero

This service exposes a folder in Google Drive as a password-protected WebDAV server. Configure Zotero to use the service for **file sync**; Zotero then reads and writes its attachment files through WebDAV, while rclone stores them in Drive.

This is not a separate job that synchronizes a Zotero library or database. Zotero's library data sync remains configured separately in Zotero.

## How it works

```text
Zotero file sync  <->  WebDAV endpoint  <->  rclone  <->  Google Drive folder
```

The container starts `rclone serve webdav` for `gdrive:${RCLONE_DRIVE_PATH:-ZoteroWebDAV}`. Writes use rclone's VFS cache and are uploaded after a short delay.

## Configuration

Build and run the container with these environment variables:

| Variable | Required | Description |
| --- | --- | --- |
| `RCLONE_CONFIG_B64` | Yes | Base64-encoded rclone config containing a remote named `gdrive`. |
| `WEBDAV_USER` | Yes | Username Zotero will use to connect. |
| `WEBDAV_PASSWORD` | Yes | Password Zotero will use to connect. |
| `PORT` | No | Listening port; defaults to `10000`. Set this to the port expected by your hosting platform. |
| `RCLONE_DRIVE_PATH` | No | Folder path inside the `gdrive` remote; defaults to `ZoteroWebDAV`. |

Keep the rclone config and WebDAV credentials private. Set them as hosting-platform secrets rather than committing them to this repository. The config must contain a `[gdrive]` remote, and that remote must already have working Google Drive authorization.

For `RCLONE_CONFIG_B64`, encode the **entire** rclone config file, then paste only the encoded output into the environment variable. On Linux, use `base64 -w 0 /path/to/rclone.conf`. On macOS, use `base64 < /path/to/rclone.conf | tr -d '\n'`. Do not encode only a token or add a `RCLONE_CONFIG_B64=` prefix to the value. The decoded file must include a `[gdrive]` section with the complete remote settings.

## Connect Zotero

Deploy the container and use its HTTPS URL in Zotero's **Settings → Sync → File Syncing** section:

- Choose **WebDAV** as the file-sync protocol.
- Use the deployed service URL as the WebDAV URL (for example, `https://your-service.example.com/`).
- Enter `WEBDAV_USER` and `WEBDAV_PASSWORD`.
- Use Zotero's **Verify Server** action before enabling file sync.

The server must be reachable by Zotero over HTTPS. If deploying behind a platform proxy, make sure the service listens on the platform-provided port. Do not expose the service without a strong password.

## Local container run

After building the image, pass the environment variables when starting it. For example, provide `RCLONE_CONFIG_B64`, `WEBDAV_USER`, and `WEBDAV_PASSWORD` through your local environment or a private environment file, then publish port `10000`.

## Notes

- The default backing folder is `ZoteroWebDAV` at the root of the Drive remote. Create it in Drive or set `RCLONE_DRIVE_PATH` to the folder you want to use.
- Use this endpoint only for Zotero's WebDAV file storage. Avoid editing its contents independently while Zotero is syncing.
- The container uses a temporary local cache under `/tmp`; it is intended to be a service, not a durable local copy of the files.
