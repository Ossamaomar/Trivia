#!/bin/bash
# =============================================================
# MongoDB Backup Script
# Run locally or in CI/CD to backup a MongoDB database
#
# Usage:
#   ./scripts/backup-db.sh <mongodb-uri> [backup-name]
#
# Examples:
#   ./scripts/backup-db.sh "mongodb+srv://user:pass@cluster.mongodb.net/trivia"
#   ./scripts/backup-db.sh "mongodb+srv://user:pass@cluster.mongodb.net/trivia" "pre-release-v2"
# =============================================================

set -euo pipefail

MONGODB_URI="${1:?Error: MongoDB URI is required as the first argument}"
BACKUP_NAME="${2:-trivia_backup_$(date +%Y%m%d_%H%M%S)}"

echo "======================================"
echo "  MongoDB Backup"
echo "======================================"
echo "Backup name: ${BACKUP_NAME}"
echo "Timestamp:   $(date)"
echo ""

# Check if mongodump is installed
if ! command -v mongodump &> /dev/null; then
    echo "❌ Error: mongodump is not installed."
    echo "Install MongoDB Database Tools:"
    echo "  - macOS:   brew install mongodb-database-tools"
    echo "  - Ubuntu:  sudo apt-get install mongodb-database-tools"
    echo "  - Windows: Download from https://www.mongodb.com/try/download/database-tools"
    exit 1
fi

# Create backups directory
BACKUP_DIR="./backups"
mkdir -p "$BACKUP_DIR"

# Run the backup
echo "🗄️  Starting backup..."
mongodump --uri="$MONGODB_URI" --archive="${BACKUP_DIR}/${BACKUP_NAME}.gz" --gzip

echo ""
echo "✅ Backup completed successfully!"
echo "📦 File: ${BACKUP_DIR}/${BACKUP_NAME}.gz"
echo "📏 Size: $(du -h "${BACKUP_DIR}/${BACKUP_NAME}.gz" | cut -f1)"
echo ""
echo "To restore this backup, run:"
echo "  mongorestore --uri=\"<target-mongodb-uri>\" --archive=\"${BACKUP_DIR}/${BACKUP_NAME}.gz\" --gzip --drop"
