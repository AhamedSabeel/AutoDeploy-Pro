#!/bin/bash

# AutoDeploy Pro - System and Container Health Check
# Checks CPU, memory, disk usage, and Docker container status.
# Records readable results in the execution log.

LOG_DIR="logs"
LOG_FILE="${LOG_DIR}/system_health_check.log"
CONTAINER="autodeploy-app"

mkdir -p "$LOG_DIR"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "System and container health check started"

# Check CPU usage
CPU_USAGE=$(top -bn1 | awk '/Cpu\(s\)/ {print 100 - $8}' 2>/dev/null)

if [ -n "$CPU_USAGE" ]; then
    log "CPU Usage: ${CPU_USAGE}%"
else
    log "FAILED: Unable to determine CPU usage"
    exit 1
fi

# Check memory usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.2f", ($3/$2)*100}')

if [ -n "$MEMORY_USAGE" ]; then
    log "Memory Usage: ${MEMORY_USAGE}%"
else
    log "FAILED: Unable to determine memory usage"
    exit 1
fi

# Check disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {print $5}')

if [ -n "$DISK_USAGE" ]; then
    log "Disk Usage: ${DISK_USAGE}"
else
    log "FAILED: Unable to determine disk usage"
    exit 1
fi

# Check Docker container status
if ! docker info > /dev/null 2>&1; then
    log "FAILED: Docker is not available"
    exit 1
fi

CONTAINER_STATUS=$(docker inspect -f '{{.State.Status}}' "$CONTAINER" 2>/dev/null || true)

if [ "$CONTAINER_STATUS" = "running" ]; then
    log "Container ${CONTAINER}: RUNNING"
else
    log "Container ${CONTAINER}: ${CONTAINER_STATUS:-NOT FOUND}"
    exit 1
fi

log "System and container health check: SUCCESS"
exit 0
