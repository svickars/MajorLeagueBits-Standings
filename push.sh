#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [[ -f .env ]]; then
  set -a
  # shellcheck disable=SC1091
  source .env
  set +a
fi

if [[ -z "${TIDBYT_API_TOKEN:-}" ]]; then
  echo "Set TIDBYT_API_TOKEN before running push.sh" >&2
  exit 1
fi

if [[ -z "${TIDBYT_DEVICE_ID:-}" ]]; then
  echo "Set TIDBYT_DEVICE_ID before running push.sh" >&2
  exit 1
fi

: "${TIDBYT_INSTALLATION_ID:=MajorLeagueStandings}"
: "${DIVISION:=al_east}"
: "${ROTATION_SPEED:=5}"
: "${TIMEZONE:=America/Vancouver}"

render_args=(
  "division=${DIVISION}"
  "rotation_speed=${ROTATION_SPEED}"
  "timezone=${TIMEZONE}"
)

pixlet render major_league_standings.star "${render_args[@]}" -o major_league_standings.webp
pixlet push \
  --api-token="${TIDBYT_API_TOKEN}" \
  --installation-id="${TIDBYT_INSTALLATION_ID}" \
  --background \
  "${TIDBYT_DEVICE_ID}" \
  major_league_standings.webp

echo "Pushed Major League Standings to ${TIDBYT_DEVICE_ID}"
