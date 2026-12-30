#!/bin/bash

# Configuration
REMOTE_USER="sergey"
REMOTE_HOST="192.168.1.103"
REMOTE_BASE="/home/${REMOTE_USER}/backups/root"

echo "=== Backup Restore Manager ==="
echo "Fetching available backups from ${REMOTE_HOST}..."

# Get list of backups from remote server, sorted newest first
BACKUPS=$(ssh ${REMOTE_USER}@${REMOTE_HOST} "ls -1d ${REMOTE_BASE}/backup-* 2>/dev/null | sort -r")

if [ -z "$BACKUPS" ]; then
    echo "Error: No backups found on remote server!"
    exit 1
fi

# Display menu
echo ""
echo "Available backups:"
i=1
for b in $BACKUPS; do
    echo "$i) $b"
    i=$((i+1))
done

echo ""
read -p "Enter the number of the backup to restore (or 'q' to quit): " choice

if [ "$choice" = "q" ]; then
    echo "Aborted."
    exit 0
fi

# Get the selected path based on user input
SELECTED=$(echo "$BACKUPS" | sed -n "${choice}p")

if [ -z "$SELECTED" ]; then
    echo "Error: Invalid choice!"
    exit 1
fi

echo ""
echo "WARNING: This will overwrite files in /root/ with data from:"
echo "$SELECTED"
read -p "Are you sure? (y/n): " confirm

if [ "$confirm" != "y" ]; then
    echo "Restore cancelled."
    exit 0
fi

echo ""
echo "Starting restore..."
# Restore using rsync (reverse direction: remote -> local)
# We use the same flags to keep consistency
rsync -avc --delete --exclude='.*/' ${REMOTE_USER}@${REMOTE_HOST}:${SELECTED}/ /root/

RSYNC_EXIT=$?

if [ $RSYNC_EXIT -eq 0 ]; then
    echo "Restore completed successfully!"
else
    echo "Restore FAILED with exit code $RSYNC_EXIT"
fi

exit $RSYNC_EXIT
