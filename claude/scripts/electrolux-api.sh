#!/usr/bin/env bash
# Read-only calls to the Electrolux Group Developer API (the oven, HAS-528) with the credentials of
# <workspace>/.env (ELECTROLUX_API_KEY, ELECTROLUX_ACCESS_TOKEN - the access token taken by the owner on
# developer.electrolux.one -> Dashboard -> GET ACCESS TOKEN, valid for a limited time); the credentials
# are never printed. Only GET below /api/v1/ is sent - no command can go through this script.
# See claude/SETUP.md, section 4a.
# Usage: electrolux-api.sh <path below /api/v1/>
#   electrolux-api.sh appliances
#   electrolux-api.sh 'appliances/<applianceId>/info'
#   electrolux-api.sh 'appliances/<applianceId>/state'
#   electrolux-api.sh configurations/livestream
set -euo pipefail
cd "$(dirname "$0")/../../.."
if [ "$#" -ne 1 ]; then
  echo "usage: electrolux-api.sh <path below /api/v1/> (GET only, no other arguments)" >&2
  exit 2
fi
case "$1" in
  *command*|*token*) echo "refused: commands and token calls are not sent by this script" >&2; exit 2 ;;
esac
#a .env written on Windows ends its lines with CR, which would stay in every value
set -a; . <(tr -d '\r' < ./.env); set +a
curl -sS --fail-with-body -X GET -H 'Accept: application/json' \
  -H "x-api-key: $ELECTROLUX_API_KEY" -H "Authorization: Bearer $ELECTROLUX_ACCESS_TOKEN" \
  "https://api.developer.electrolux.one/api/v1/$1"
