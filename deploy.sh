#!/bin/bash
set -euo pipefail

BRANCH="${1:-$(git branch --show-current)}"
DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME:?Set DOCKERHUB_USERNAME first}"

case "$BRANCH" in
  dev)
    REPOSITORY="${DOCKERHUB_USERNAME}/devops-build-dev"
    ;;
  master)
    REPOSITORY="${DOCKERHUB_USERNAME}/devops-build-prod"
    ;;
  *)
    echo "Unsupported branch: $BRANCH. Use dev or master."
    exit 1
    ;;
esac

export APP_IMAGE="${REPOSITORY}:latest"

echo "Deploying $APP_IMAGE"

docker compose pull web

# Remove the existing development or production container if present.
docker rm -f devops-build-app 2>/dev/null || true

docker compose up -d --no-build --force-recreate web

echo "Waiting for application health check..."

for i in {1..20}; do
  STATUS=$(docker inspect --format='{{.State.Health.Status}}' devops-build-app 2>/dev/null || true)

  if [ "$STATUS" = "healthy" ]; then
    echo "Deployment successful!"
    exit 0
  fi

  sleep 3
done

echo "Health check failed. Check docker logs devops-build-app"
exit 1
