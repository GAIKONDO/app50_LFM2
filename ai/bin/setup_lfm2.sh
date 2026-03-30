#!/usr/bin/env bash
# LFM2セットアップスクリプト

set -euo pipefail

echo "=== LFM2セットアップスクリプト ==="
echo ""

# 1. Homebrewの権限確認
echo "[1/5] Homebrewの権限確認..."
if [ ! -w /opt/homebrew/Cellar ] 2>/dev/null; then
    echo "⚠️  Homebrewの権限が必要な可能性があります。"
    echo "   必要に応じて以下を実行してください:"
    echo "   sudo chown -R $(whoami) /opt/homebrew/Cellar"
    echo ""
fi

# 2. llama.cppのインストール確認
echo "[2/5] llama.cppのインストール確認..."
if command -v llama-cli &> /dev/null; then
    echo "✓ llama.cppは既にインストールされています"
    llama-cli --version || true
elif brew list llama.cpp &> /dev/null; then
    echo "✓ llama.cppはHomebrewでインストール済みです（パスが通っていない可能性があります）"
    echo "   パスを確認してください: brew --prefix llama.cpp"
else
    echo "⚠️  llama.cppがインストールされていません"
    echo "   以下のコマンドを手動で実行してください:"
    echo "   sudo chown -R $(whoami) /opt/homebrew/Cellar"
    echo "   brew install llama.cpp"
    echo ""
    echo "   または、llama.cppをソースからビルドしてください"
fi

# 3. モデルディレクトリの確認
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
MODELS_DIR="$WORKSPACE_DIR/ai/models"

echo "[3/5] モデルディレクトリ: $MODELS_DIR"
mkdir -p "$MODELS_DIR"

# 4. モデルダウンロードの案内
echo "[4/5] LFM2モデルのダウンロード案内"
echo ""
echo "以下のモデルから選択してください:"
echo "  1. LFM2-1.2B-Q4_K_M.gguf (推奨: 速くて賢いバランス)"
echo "  2. LFM2-8B-A1B-Q4_K_M.gguf (高性能MoEモデル)"
echo "  3. LFM2-2.6B-Exp-Q4_K_M.gguf (最新実験版)"
echo "  4. LFM2.5-1.2B-Instruct-Q4_K_M.gguf (高性能Instructモデル、約700MB-1GB)"
echo "  5. LFM2.5-1.2B-JP-Q4_K_M.gguf (日本語特化モデル、約730MB) ⭐日本語推奨"
echo ""
echo "Hugging Faceからダウンロードしてください:"
echo "  https://huggingface.co/liquid-ai"
echo ""
echo "ダウンロード後、以下のコマンドで移動:"
echo "  mv ~/Downloads/*.gguf $MODELS_DIR/"
echo ""

# 5. スクリプトの作成
echo "[5/5] 運用スクリプトの作成..."

# サーバー起動スクリプト
cat > "$SCRIPT_DIR/run_lfm2_server.sh" << 'EOF'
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
EOF

chmod +x "$SCRIPT_DIR/run_lfm2_server.sh"

# テスト用クライアントスクリプト
cat > "$SCRIPT_DIR/test_lfm2_chat.sh" << 'EOF'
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
EOF

chmod +x "$SCRIPT_DIR/test_lfm2_chat.sh"

echo "✓ セットアップ完了！"
echo ""
echo "次のステップ:"
echo "  1. モデルをダウンロードして $MODELS_DIR/ に配置"
echo "  2. サーバー起動: $SCRIPT_DIR/run_lfm2_server.sh [モデルパス]"
echo "  3. テスト: $SCRIPT_DIR/test_lfm2_chat.sh \"メッセージ\""

