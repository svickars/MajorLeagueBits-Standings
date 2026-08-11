#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <division>" >&2
  echo "Examples: al_east, nl_west, al_wildcard, nl_wildcard" >&2
  exit 1
fi

DIVISION="$(echo "$1" | tr '[:upper:]' '[:lower:]' | tr '-' '_')"
VALID=(
  al_east al_central al_west
  nl_east nl_central nl_west
  al_wildcard nl_wildcard
)

for option in "${VALID[@]}"; do
  if [[ "${DIVISION}" == "${option}" ]]; then
    echo "${option}"
    exit 0
  fi
done

echo "Unknown division: $1" >&2
echo "Valid options: ${VALID[*]}" >&2
exit 1
