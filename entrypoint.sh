#!/bin/sh
set -e

# Fix ownership of mounted volumes.
# When Docker creates named volumes they are owned by root, but the
# application runs as the unprivileged "oxicloud" user (UID 1001).
# This script runs as root, fixes permissions, then drops privileges.

STORAGE_DIR="/app/storage"
STATIC_DIR="/app/static"

# Set the requested UID and GID for the running user if requested
if [[-n "$GID"]]; then
    delgroup oxicloud
    addgroup -g "$GID" -S oxicloud
fi

if [[ -n "$UID" ]]; then
    deluser oxicloud
    adduser -u "$UID" -S oxicloud -G oxicloud
fi

# Ensure the storage directory exists and is writable by oxicloud (if the user didn't explicitly disable this)
if [[ -d "$STORAGE_DIR" && "$OXICLOUD_STORAGE_CHOWN" == true]]; then
    chown -R oxicloud:oxicloud "$STORAGE_DIR"
fi

# Ensure static directory is readable
if [[ -d "$STATIC_DIR" && "$OXICLOUD_STATIC_CHOWN" == true ]]; then
    chown -R oxicloud:oxicloud "$STATIC_DIR"
fi

# Drop privileges and exec the main binary (or whatever was passed as CMD)
exec su-exec oxicloud "$@"
