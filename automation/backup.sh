#!/bin/bash

# AutoDeploy Pro - Backup Automation
# Creates a timestamped backup of important deployment configuration.
# Records backup success or failure in the execution log.

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BACKUP_DIR="${PROJECT_DIR}/backups"
LOG_DIR="${PROJECT_DIR}/logs"
LOG_FILE="${LOG_DIR}/backup.log"

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
BACKUP_FILE="${BACKUP_DIR}/autodeploy_config_${TIMESTAMP}.tar.gz"

mkdir -p "$BACKUP_DIR"
mkdir -p "$LOG_DIR"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Backup started"

# Verify important files exist
if [ ! -f "${PROJECT_DIR}/deployment/deploy.sh" ]; then
    log "FAILED: deployment script not found"
    exit 1
fi

if [ ! -f "${PROJECT_DIR}/deployment/version.env" ]; then
    log "FAILED: version configuration not found"
    exit 1
fi

if [ ! -f "${PROJECT_DIR}/monitoring/prometheus/prometheus.yml" ]; then
    log "FAILED: Prometheus configuration not found"
    exit 1
fi

# Create timestamped backup
if tar -czf "$BACKUP_FILE" \
    -C "$PROJECT_DIR" \
    deployment/deploy.sh \
    deployment/version.env \
    monitoring/prometheus/prometheus.yml \
    .env.example \
    requirements.txt; then

    log "Backup successful: $BACKUP_FILE"
    exit 0
else
    log "FAILED: backup creation failed"
    rm -f "$BACKUP_FILE"
    exit 1
fi
