#!/bin/bash

# AutoDeploy Pro - Application Health Check
# Checks application availability and /health endpoint.
# Records the result in the automation log.

APP_URL="http://localhost:5000"
HEALTH_URL="${APP_URL}/health"
LOG_DIR="logs"
LOG_FILE="${LOG_DIR}/health_check.log"

mkdir -p "$LOG_DIR"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Application health check started"

# Check application availability
if ! curl --fail --silent --show-error "$APP_URL" > /dev/null 2>&1; then
    log "FAILED: Application is unavailable"
    exit 1
fi

log "Application availability check: PASSED"

# Check the /health endpoint and verify healthy status
HEALTH_RESPONSE=$(curl --fail --silent --show-error "$HEALTH_URL" 2>/dev/null)

if echo "$HEALTH_RESPONSE" | grep -q '"status":"healthy"'; then
    log "Health endpoint check: PASSED"
    log "Application health check: SUCCESS"
    exit 0
else
    log "Health endpoint check: FAILED"
    log "Application health check: FAILURE"
    exit 1
fi
