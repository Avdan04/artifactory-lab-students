#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:?Usage: ./publish.sh <version>}"
PASSWORD="${ART_PASSWORD:?Set ART_PASSWORD environment variable}"

REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"
ART_NAME="myapp-$VERSION.tar.gz"

if [[ ! -f myapp/VERSION ]] || [[ "$(tr -d '\r\n' < myapp/VERSION)" != "$VERSION" ]]; then
  echo "Error: source version does not match $VERSION" >&2
  exit 1
fi

tar -czf "$ART_NAME" -C myapp .

CODE=$(curl -s -u "admin:$PASSWORD" \
  -o /dev/null -w "%{http_code}" \
  -T "$ART_NAME" \
  "$ART_URL/$REPO/myapp/$VERSION/$ART_NAME")

if [[ "$CODE" == "201" ]]; then
  echo "Published: $REPO/myapp/$VERSION/$ART_NAME"
else
  echo "Publish failed: HTTP $CODE" >&2
  exit 1
fi