#!/usr/bin/env bash

# Exit immediately if a command fails, and treat unset variables as an error
set -euo pipefail

# Configuration: Define where archives, logs, and state files will live
ARCHIVE_DIR="$HOME/log_archives"
ARCHIVE_RECORD="$ARCHIVE_DIR/archive_history.log"
STATE_FILE="$ARCHIVE_DIR/.last_state_hash"

# --- Input Validation ---
if [ $# -ne 1 ]; then
    echo "❌ Error: Missing argument."
    echo "Usage: log-archive <log-directory>"
    exit 1
fi

TARGET_DIR="$1"

# Check if the provided argument is an actual directory
if [ ! -d "$TARGET_DIR" ]; then
    echo "❌ Error: Directory '$TARGET_DIR' does not exist."
    exit 1
fi

# Ensure the destination directory exists (this command is natively idempotent)
mkdir -p "$ARCHIVE_DIR"

# --- Idempotency Check (State Tracking) ---
# Calculate a combined md5 hash of all files and their contents currently in the directory
CURRENT_HASH=$(find "$TARGET_DIR" -type f -exec md5sum {} + 2>/dev/null | sort -k 2 | md5sum | awk '{print $1}')

# Compare current hash with the last recorded state
if [ -f "$STATE_FILE" ]; then
    LAST_HASH=$(cat "$STATE_FILE")
    if [ "$CURRENT_HASH" == "$LAST_HASH" ]; then
        echo "⚡ Idempotency Check Passed: No changes detected in '$TARGET_DIR' since the last archive."
        echo "Skipping archive creation to save disk space and compute."
        exit 0
    fi
fi

# --- Execution ---
# Generate the timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
ARCHIVE_NAME="logs_archive_${TIMESTAMP}.tar.gz"
ARCHIVE_DEST="${ARCHIVE_DIR}/${ARCHIVE_NAME}"

echo "📦 Changes detected. Archiving logs from $TARGET_DIR..."

# Create the tar.gz archive
tar -czf "$ARCHIVE_DEST" -C "$TARGET_DIR" .

# Update the state file with the new hash so future runs know the new baseline
echo "$CURRENT_HASH" > "$STATE_FILE"

# --- Logging ---
RECORD_TIME=$(date +"%Y-%m-%d %H:%M:%S")
echo "[$RECORD_TIME] SUCCESS: Archived $TARGET_DIR to $ARCHIVE_DEST" >> "$ARCHIVE_RECORD"

echo "✅ Archive successfully created at: $ARCHIVE_DEST"
echo "📄 Action recorded in: $ARCHIVE_RECORD"