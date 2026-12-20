#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:?Usage: ./pipeline.sh <version>}"

echo "=== Stage 1: Publish $VERSION ==="
(cd ../pro02-publish && bash publish.sh "$VERSION")

echo "=== Stage 2: Deploy ==="
(cd ../pro03-deploy && bash deploy.sh)

echo "=== Stage 3: Verify ==="
ACTUAL=$(tr -d '\r\n' < ../pro03-deploy/deploy/VERSION)

if [[ "$ACTUAL" == "$VERSION" ]]; then
  echo "OK: production version $ACTUAL"
else
  echo "FAIL: expected $VERSION, deployed $ACTUAL" >&2
  exit 1
fi