#!/bin/bash

set -e

VERSION="${1:-1.0.0}"
IMAGE="autodeploy-app:${VERSION}"
CONTAINER="autodeploy-app"
PORT="5000"

LOG_DIR="logs"
VERSION_FILE="deployment/version.env"

mkdir -p "$LOG_DIR"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_DIR/deployment.log"
}

log "Deployment started"
log "Target version: $VERSION"

# Check that the Docker image exists
if ! docker image inspect "$IMAGE" > /dev/null 2>&1; then
    log "ERROR: Docker image $IMAGE does not exist"
    exit 1
fi

# Read currently deployed version
CURRENT_VERSION=""
if [ -f "$VERSION_FILE" ]; then
    CURRENT_VERSION=$(grep '^CURRENT_VERSION=' "$VERSION_FILE" | cut -d'=' -f2)
fi

log "Previous version: ${CURRENT_VERSION:-none}"

# Stop and remove existing container
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER}$"; then
    log "Stopping existing container"
    docker stop "$CONTAINER" > /dev/null 2>&1 || true
    docker rm "$CONTAINER" > /dev/null 2>&1 || true
fi

# Start new container
log "Starting version $VERSION"

docker run -d \
    --name "$CONTAINER" \
    -p "$PORT:5000" \
    "$IMAGE" > /dev/null

sleep 5

# Check whether the container is still running
if ! docker ps --format '{{.Names}}' | grep -q "^${CONTAINER}$"; then
    log "Container startup FAILED"
    docker logs "$CONTAINER" >> "$LOG_DIR/deployment.log" 2>&1 || true
    docker rm "$CONTAINER" > /dev/null 2>&1 || true

    # Restore previous version
    if [ -n "$CURRENT_VERSION" ] && \
       docker image inspect "autodeploy-app:${CURRENT_VERSION}" > /dev/null 2>&1; then

        log "Rolling back to version $CURRENT_VERSION"

        docker run -d \
            --name "$CONTAINER" \
            -p "$PORT:5000" \
            "autodeploy-app:${CURRENT_VERSION}" > /dev/null

        sleep 5

        if curl --fail --silent http://localhost:${PORT}/health > /dev/null; then
            log "Rollback successful"
        else
            log "ERROR: Rollback health check failed"
            exit 1
        fi
    else
        log "ERROR: Previous stable version unavailable"
        exit 1
    fi

    exit 1
fi

# Health check
log "Running health check"

if curl --fail --silent http://localhost:${PORT}/health > /dev/null; then
    log "Health check successful"
else
    log "Health check FAILED"

    # Remove failed deployment
    docker stop "$CONTAINER" > /dev/null 2>&1 || true
    docker rm "$CONTAINER" > /dev/null 2>&1 || true

    # Restore previous version
    if [ -n "$CURRENT_VERSION" ] && \
       docker image inspect "autodeploy-app:${CURRENT_VERSION}" > /dev/null 2>&1; then

        log "Rolling back to version $CURRENT_VERSION"

        docker run -d \
            --name "$CONTAINER" \
            -p "$PORT:5000" \
            "autodeploy-app:${CURRENT_VERSION}" > /dev/null

        sleep 5

        if curl --fail --silent http://localhost:${PORT}/health > /dev/null; then
            log "Rollback successful"
        else
            log "ERROR: Rollback health check failed"
            exit 1
        fi
    else
        log "ERROR: Previous stable version unavailable"
        exit 1
    fi

    exit 1
fi

# Update deployment version information
cat > "$VERSION_FILE" <<EOF
CURRENT_VERSION=$VERSION
PREVIOUS_VERSION=${CURRENT_VERSION}
LATEST_VERSION=$VERSION
EOF

log "Deployment successful"
log "Current version: $VERSION"
