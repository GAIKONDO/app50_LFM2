#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
MODELS_DIR="$WORKSPACE_DIR/ai/models"

MODEL="${1:-$MODELS_DIR/LFM2-1.2B-Q4_K_M.gguf}"
HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-8080}"
CTX="${CTX:-8192}"
NGL="${NGL:-999}"

if [ ! -f "$MODEL" ]; then
    echo "❌ モデルファイルが見つかりません: $MODEL"
    echo "利用可能なモデル:"
    ls -lh "$MODELS_DIR"/*.gguf 2>/dev/null || echo "  なし"
    exit 1
fi

echo "[INFO] model=$MODEL"
echo "[INFO] host=$HOST port=$PORT ctx=$CTX ngl=$NGL"
echo "[INFO] サーバーを起動します... (Ctrl+Cで停止)"

llama-server -m "$MODEL" --host "$HOST" --port "$PORT" -c "$CTX" -ngl "$NGL"
