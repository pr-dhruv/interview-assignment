# Task 1: Log Backup Scripts

This folder contains two Bash scripts for automating the backup of `.log` files using cron jobs and archiving.

## Scripts

### 1. `cron-setup.sh`
- **Purpose:** Sets up a cron job to run the `find-log.sh` script daily at midnight.
- **Usage:**
  ```bash
  ./cron-setup.sh
  ```
- **What it does:**
  - Adds a cron job for the current user that executes `find-log.sh` every day at 00:00 (midnight).
  - Output and errors are logged to `/var/log/backup_logs_cron.log`.

### 2. `find-log.sh`
- **Purpose:** Compresses all `.log` files from a specified source directory into a single archive and moves it to a backup folder.
- **Usage:**
  ```bash
  ./find-log.sh <source_directory> [backup_directory]
  ```
  - `<source_directory>`: Directory to search for `.log` files (required).
  - `[backup_directory]`: Directory to store the archive (optional, defaults to `$HOME`).
- **What it does:**
  - Recursively finds all `.log` files in the source directory.
  - Compresses them into a timestamped archive (`logs-YYYYMMDD-HHMMSS.tar.gz`).
  - Stores the archive in the backup directory.
  - Prints a confirmation message with the archive path.

## Example Workflow
1. Run `cron-setup.sh` to schedule daily backups.
2. Ensure `find-log.sh` is executable and accessible at the path specified in the cron job.
3. The cron job will automatically create compressed log backups every day at midnight.

## Notes
- Make sure both scripts have execute permissions:
  ```bash
  chmod +x cron-setup.sh find-log.sh
  ```
- Check `/var/log/backup_logs_cron.log` for cron job output and errors.
- The backup archive will be stored in your home directory by default unless a different backup directory is specified.
