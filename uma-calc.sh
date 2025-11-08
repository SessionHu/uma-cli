#!/bin/sh

if [ $# -ne 3 ]; then
  echo "Usage: $0 algo coin hashrate"
  exit 1
fi

curl -s 'https://api.unminable.com/v3/calculate/reward' \
  -H 'Content-Type: application/json; charset=UTF-8' \
  -d "{\"mh\":$3,\"algo\":\"$1\",\"coin\":\"$2\"}" \
  | jq .
