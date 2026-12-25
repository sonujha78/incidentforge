#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PREV=green
grep -q green nginx/color/active.conf && PREV=blue
./switch.sh "$PREV"
