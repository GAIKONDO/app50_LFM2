#!/usr/bin/env bash
set -euo pipefail

PORT="${PORT:-8080}"
MSG="${1:-YAMLを一文で説明して。}"

curl -s http://127.0.0.1:$PORT/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d "{
    \"model\":\"lfm2\",
    \"messages\":[
      {\"role\":\"system\",\"content\":\"You are a concise assistant.\"},
      {\"role\":\"user\",\"content\":\"$MSG\"}
    ],
    \"temperature\":0.2
  }" | python3 -m json.tool
