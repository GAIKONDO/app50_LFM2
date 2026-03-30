#!/usr/bin/env bash
# LFM2 Server 起動スクリプト

set -euo pipefail

# スクリプトのディレクトリを取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$SCRIPT_DIR/bin"
MODELS_DIR="$SCRIPT_DIR/models"
LOGS_DIR="$SCRIPT_DIR/logs"

mkdir -p "$LOGS_DIR"

# ログファイル
LOG_FILE="$LOGS_DIR/server.log"

# モデルファイルの確認
MODEL_FILE=""
if [ -f "$MODELS_DIR/LFM2-8B-A1B-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-8B-A1B-Q4_K_M.gguf"
elif [ -f "$MODELS_DIR/LFM2-2.6B-Exp-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-2.6B-Exp-Q4_K_M.gguf"
elif [ -f "$MODELS_DIR/LFM2.5-1.2B-JP-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2.5-1.2B-JP-Q4_K_M.gguf"
else
    MODEL_FILE=$(find "$MODELS_DIR" -name "*.gguf" 2>/dev/null | head -n 1)
fi

if [ -z "$MODEL_FILE" ] || [ ! -f "$MODEL_FILE" ]; then
    echo "❌ モデルファイルが見つかりません"
    echo ""
    echo "モデルファイル（.gguf）を以下の場所に配置してください:"
    echo "  $MODELS_DIR"
    echo ""
    exit 1
fi

# llama-serverのパス
LLAMA_SERVER="$BIN_DIR/llama-server"
if [ ! -f "$LLAMA_SERVER" ] || [ ! -x "$LLAMA_SERVER" ]; then
    echo "❌ llama-serverが見つかりません: $LLAMA_SERVER"
    exit 1
fi

# 環境変数の設定
export HOST="${HOST:-127.0.0.1}"
export PORT="${PORT:-8080}"
export CTX="${CTX:-8192}"
export NGL="${NGL:-999}"

# サーバー起動
echo "=== LFM2 Server 起動 ==="
echo "モデル: $MODEL_FILE"
echo "ホスト: $HOST"
echo "ポート: $PORT"
echo "開始時刻: $(date)"
echo ""
echo "サーバーを起動しています... (Ctrl+Cで停止)"
echo ""

# ログに記録
echo "=== LFM2 Server 起動 ===" | tee -a "$LOG_FILE"
echo "モデル: $MODEL_FILE" | tee -a "$LOG_FILE"
echo "ホスト: $HOST" | tee -a "$LOG_FILE"
echo "ポート: $PORT" | tee -a "$LOG_FILE"
echo "開始時刻: $(date)" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# サーバーを起動
"$LLAMA_SERVER" \
    -m "$MODEL_FILE" \
    --host "$HOST" \
    --port "$PORT" \
    -c "$CTX" \
    -ngl "$NGL" \
    2>&1 | tee -a "$LOG_FILE"
