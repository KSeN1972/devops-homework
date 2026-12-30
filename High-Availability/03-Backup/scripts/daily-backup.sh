#!/bin/bash

# Variables for convenience (source, destination, log tag)
SOURCE="/root/"
DESTINATION="/tmp/backup/"
LOG_TAG="daily-rsync-backup"

# Ensure the backup destination directory exists
mkdir -p "$DESTINATION"

# Execute rsync backup
# -a: archive mode (preserves permissions, owners, timestamps)
# -c: checksum verification (homework requirement)
# --delete: mirror mode (deletes files in dest that are missing in src)
# --exclude='.*/': exclude hidden directories
# -q: quiet mode (prevents cron from sending huge success emails)
rsync -acq --delete --exclude='.*/' "$SOURCE" "$DESTINATION"

# IMMEDIATELY capture the exit code of the rsync command
# 0 = success, any other number = error
EXIT_CODE=$?

# Write a record to the system log (syslog) using the logger utility
if [ $EXIT_CODE -eq 0 ]; then
    logger -t "$LOG_TAG" "Backup completed successfully"
else
    logger -t "$LOG_TAG" "Backup FAILED with exit code: $EXIT_CODE"
fi

# Exit the script with the same code as rsync
exit $EXIT_CODE
