#!/usr/bin/env bash
set -euo pipefail

read -rsp "Artifactory password: " PASSWORD
echo

REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"
KEEP=2

versions=$(curl -fsS -u "admin:$PASSWORD" \
  "$ART_URL/api/storage/$REPO/myapp/" \
  | grep -o '\"uri\" : \"/[^\"]*\"' \
  | sed 's#\"uri\" : \"/##; s#\"##' \
  | sort -V)

total=$(echo "$versions" | wc -l)
echo "Found versions: $total"

if (( total <= KEEP )); then
  echo "Nothing to delete"
  exit 0
fi

to_delete=$(echo "$versions" | head -n "$((total - KEEP))")

for v in $to_delete; do
  if [[ "${1:-}" == "--apply" ]]; then
    curl -fsS -u "admin:$PASSWORD" -X DELETE \
      -o /dev/null "$ART_URL/$REPO/myapp/$v/"
    echo "Deleted: $v"
  else
    echo "Will delete: $v"
  fi
done