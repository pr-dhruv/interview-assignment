#!/bin/bash
# ============================================
# Script Name: find-log.sh
# Description: Compresses all .log files into a single archive and moves it to backup folder
# ============================================

# Set variables
SOURCE_DIR="${1}"
BACKUP_DIR="${2:-$HOME}"
DATE=$(date +"%Y%m%d-%H%M%S")
ARCHIVE_NAME="logs-${DATE}.tar.gz"

# Create backup directory if not exists
mkdir -p "${BACKUP_DIR}"

# Find and compress all .log files recursively
find "${SOURCE_DIR}" -type f -name "*.log" | tar -czf "${BACKUP_DIR}/${ARCHIVE_NAME}" -T -

# Optional: Print confirmation message
echo "Backup completed: ${BACKUP_DIR}/${ARCHIVE_NAME}"
