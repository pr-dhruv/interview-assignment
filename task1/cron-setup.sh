#!/usr/bin/env bash
# ============================================
# Script Name: cron-setup.sh
# Description: Sets up a cron job to run the backup_logs.sh script daily at midnight
# ============================================

# Add cron job to run backup_logs.sh daily at midnight
# Please update the path to find-log.sh if necessary
(crontab -l 2>/dev/null; echo "0 0 * * * $(pwd)/task1/find-log.sh >> /var/log/backup_logs_cron.log 2>&1") | crontab -
