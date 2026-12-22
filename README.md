# Grocy for Docker

Unofficial amd64 image using Debian Trixie, Apache and PHP 8.5. Builds use the [Grocy release archive](https://releases.grocy.info/latest) and check its version daily at 18:17 UTC (04:17 Brisbane). A newer stable version, the first successful check each Brisbane calendar week, or changes to Docker inputs trigger a rebuild with fresh Debian packages. Manual runs have a force option. Unchanged checks leave latest alone.

After publishing, a separate job commits the version, week and build ID to .github/published.json on main. This provides a history of successful builds and keeps the repository active. If that push fails, check Actions and branch permissions. The next scheduled check retries any outstanding version or weekly refresh. Check [Actions](../../actions) for test results and any skipped migration test. Tags include latest, vX.Y.Z and vX.Y.Z-runID-attempt.

## Try it locally

```sh
docker run -d --name grocy-test -p 127.0.0.1:9193:80 \
  -v grocy-test:/config -e PUID=99 -e PGID=100 -e TZ=Australia/Brisbane \
  ghcr.io/silverrick88/grocy:latest
```

Change the default admin password before allowing network access. The image serves HTTP on port 80. Terminate HTTPS at your reverse proxy. Use a dedicated writable /config mount. Startup changes ownership under /config/data and removes compiled PHP view cache files.

## Migrating from LinuxServer

Stop the old instance and back up its entire /config and image. Test with a separate copy on another port. Confirm data/grocy.db, data/config.php, attachments and custom CSS are present. Verify login, inventory, uploads and API access. The app can upgrade SQLite on first request. Never share a writable database between containers. LinuxServer nginx and PHP overrides are not applied. Keep the original port mapping and proxy when switching. To roll back, stop the new instance and restore the untouched backup with the old image.

For local builds run `docker build -t candidate .` then `bash test.sh` on a disposable Docker runner with port 9192 free. The test uses a temporary Docker volume and a process-specific container name.
