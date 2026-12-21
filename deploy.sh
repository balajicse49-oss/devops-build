#!/bin/bash
set -euo pipefail

BRANCH="${1:-$(git branch --show-current)}"
DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME:?Set DOCKERHUB_USERNAME first}"

case "$BRANCH" in
  dev)
    REPOSITORY="${DOCKERHUB_USERNAME}/devops-build-dev"
    APP_CONTAINER_NAME="devops-build-dev-app"
    APP_PORT="8081"
    ;;
  master)
    REPOSITORY="${DOCKERHUB_USERNAME}/devops-build-prod"
    APP_CONTAINER_NAME="devops-build-prod-app"
    APP_PORT="80"
    ;;
  *)
    echo "Unsupported branch: $BRANCH. Use dev or master."
    exit 1
    ;;
esac

export APP_IMAGE="${REPOSITORY}:latest"
export APP_CONTAINER_NAME
export APP_PORT

echo "Deploying $APP_IMAGE"
echo "Container: $APP_CONTAINER_NAME"
echo "Host port: $APP_PORT"

docker compose pull web

docker rm -f "$APP_CONTAINER_NAME" 2>/dev/null || true

docker compose up -d --no-build --force-recreate web

echo "Waiting for application health check..."

for i in {1..20}; do
  STATUS=$(docker inspect --format='{{.State.Health.Status}}' "$APP_CONTAINER_NAME" 2>/dev/null || true)

  if [ "$STATUS" = "healthy" ]; then
    echo "Deployment successful!"
    exit 0
  fi

  sleep 3
done

echo "Health check failed. Check docker logs $APP_CONTAINER_NAME"
exit 1
