#!/usr/bin/env bash
set -euo pipefail

url="${1:-http://localhost:8080}"

if ! status=$(curl --silent --output /dev/null --max-time 5 --write-out '%{http_code}' "$url"); then
  echo "FAIL: could not connect to $url" >&2
  exit 1
fi

if [ "$status" != "200" ]; then
  echo "FAIL: $url returned HTTP $status, expected 200" >&2
  exit 1
fi

echo "OK: $url returned HTTP 200"
