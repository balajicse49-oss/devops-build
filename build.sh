#!/bin/bash
set -euo pipefail

BRANCH="${BRANCH_OVERRIDE:-$(git branch --show-current)}"
COMMIT=$(git rev-parse --short HEAD)

DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME:?Set DOCKERHUB_USERNAME first}"
DOCKERHUB_TOKEN="${DOCKERHUB_TOKEN:?Set DOCKERHUB_TOKEN first}"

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

echo "$DOCKERHUB_TOKEN" | docker login \
  --username "$DOCKERHUB_USERNAME" \
  --password-stdin

docker build -t "${REPOSITORY}:latest" .
docker tag "${REPOSITORY}:latest" "${REPOSITORY}:${COMMIT}"

docker push "${REPOSITORY}:latest"
docker push "${REPOSITORY}:${COMMIT}"

echo "Successfully pushed ${REPOSITORY}:latest and ${REPOSITORY}:${COMMIT}"
