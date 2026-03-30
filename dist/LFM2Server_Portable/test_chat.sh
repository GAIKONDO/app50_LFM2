#!/usr/bin/env bash
# LFM2 Server テスト用スクリプト

PORT="${PORT:-8080}"
MSG="${1:-こんにちは、日本語で自己紹介してください}"

curl -s http://127.0.0.1:$PORT/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d "{
    \"model\":\"lfm2\",
    \"messages\":[
      {\"role\":\"system\",\"content\":\"You are a helpful assistant.\"},
      {\"role\":\"user\",\"content\":\"$MSG\"}
    ],
    \"temperature\":0.7
  }" | python3 -m json.tool
