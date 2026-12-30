#!/bin/bash

# ============================================================
# Incremental backup script using rsync + hardlinks
# Backs up /root to remote server 192.168.1.103
# Keeps only the last 5 backups (rotation)
# ============================================================

# --- Configuration ---
SOURCE="/root/"
REMOTE_USER="sergey"
REMOTE_HOST="192.168.1.103"
REMOTE_BASE="/home/${REMOTE_USER}/backups/root"
REMOTE_CURRENT="${REMOTE_BASE}/current"
REMOTE_LATEST="${REMOTE_BASE}/latest"  # symlink to the most recent backup
LOG_TAG="incremental-backup"
MAX_BACKUPS=5

# --- Generate timestamp for this backup ---
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M")
BACKUP_NAME="backup-${TIMESTAMP}"
REMOTE_BACKUP_DIR="${REMOTE_BASE}/${BACKUP_NAME}"

# --- Ensure remote directories exist ---
ssh ${REMOTE_USER}@${REMOTE_HOST} "mkdir -p ${REMOTE_BASE}"

# --- Perform rsync backup ---
# -a: archive mode (permissions, owners, timestamps)
# -v: verbose
# -c: checksum (verify by hash, not just mtime/size)
# --delete: mirror mode
# --exclude='.*/': exclude hidden directories
# --link-dest: if file is unchanged, create hardlink to previous backup
#   This is the KEY to incremental backups with full-restore capability
rsync -avc --delete --exclude='.*/' \
    --link-dest=${REMOTE_LATEST} \
    ${SOURCE} \
    ${REMOTE_USER}@${REMOTE_HOST}:${REMOTE_CURRENT}

RSYNC_EXIT=$?

if [ $RSYNC_EXIT -ne 0 ]; then
    logger -t "$LOG_TAG" "rsync FAILED with exit code $RSYNC_EXIT"
    exit $RSYNC_EXIT
fi

# --- Rotate: rename current -> timestamped backup ---
ssh ${REMOTE_USER}@${REMOTE_HOST} "mv ${REMOTE_CURRENT} ${REMOTE_BACKUP_DIR}"

# --- Update 'latest' symlink to point to the new backup ---
ssh ${REMOTE_USER}@${REMOTE_HOST} "ln -sfn ${REMOTE_BACKUP_DIR} ${REMOTE_LATEST}"

# --- Rotation: keep only MAX_BACKUPS most recent backups ---
# List backups sorted by name (which is also sorted by date),
# skip the first MAX_BACKUPS, delete the rest
ssh ${REMOTE_USER}@${REMOTE_HOST} "cd ${REMOTE_BASE} && \
    ls -1d backup-* 2>/dev/null | sort | head -n -${MAX_BACKUPS} | xargs -r rm -rf"

logger -t "$LOG_TAG" "Backup ${BACKUP_NAME} completed successfully"
echo "Backup ${BACKUP_NAME} completed successfully"

exit 0
