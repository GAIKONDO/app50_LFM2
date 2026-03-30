#!/usr/bin/env bash
# LFM2 Server アプリケーションバンドル作成スクリプト

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
APP_NAME="LFM2Server"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
APP_CONTENTS="$APP_BUNDLE/Contents"
APP_MACOS="$APP_CONTENTS/MacOS"
APP_RESOURCES="$APP_CONTENTS/Resources"
APP_BIN="$APP_RESOURCES/bin"
APP_MODELS="$APP_RESOURCES/models"

echo "=== LFM2 Server アプリケーションバンドル作成 ==="
echo ""

# ディレクトリ作成
echo "[1/6] ディレクトリ構造を作成中..."
mkdir -p "$APP_MACOS"
mkdir -p "$APP_RESOURCES"
mkdir -p "$APP_BIN"
mkdir -p "$APP_MODELS"

# Info.plistの作成
echo "[2/6] Info.plistを作成中..."
cat > "$APP_CONTENTS/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>LFM2Server</string>
    <key>CFBundleIdentifier</key>
    <string>com.lfm2.server</string>
    <key>CFBundleName</key>
    <string>LFM2 Server</string>
    <key>CFBundleVersion</key>
    <string>1.0.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleSignature</key>
    <string>????</string>
    <key>LSMinimumSystemVersion</key>
    <string>11.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

# メイン実行スクリプトの作成
echo "[3/6] メイン実行スクリプトを作成中..."
cat > "$APP_MACOS/LFM2Server" << 'MAIN_EOF'
#!/usr/bin/env bash
# LFM2 Server メイン実行スクリプト

set -euo pipefail

# アプリケーションバンドル内のリソースパスを取得
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
RESOURCES_DIR="$APP_DIR/Contents/Resources"
BIN_DIR="$RESOURCES_DIR/bin"
MODELS_DIR="$RESOURCES_DIR/models"
LOGS_DIR="$RESOURCES_DIR/logs"

mkdir -p "$LOGS_DIR"

# ログファイル
LOG_FILE="$LOGS_DIR/server.log"

# モデルファイルの確認
MODEL_FILE=""
if [ -f "$MODELS_DIR/LFM2-8B-A1B-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-8B-A1B-Q4_K_M.gguf"
elif [ -f "$MODELS_DIR/LFM2-2.6B-Exp-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-2.6B-Exp-Q4_K_M.gguf"
elif [ -f "$MODELS_DIR/LFM2-1.2B-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-1.2B-Q4_K_M.gguf"
else
    # 利用可能なモデルを探す
    MODEL_FILE=$(find "$MODELS_DIR" -name "*.gguf" | head -n 1)
fi

if [ -z "$MODEL_FILE" ] || [ ! -f "$MODEL_FILE" ]; then
    osascript << 'AS_EOF'
        display dialog "モデルファイルが見つかりません。

モデルファイルを以下のいずれかの場所に配置してください:
- ~/Desktop/LFM2Server/models/
- ~/Documents/LFM2Server/models/
- アプリケーションバンドル内の Resources/models/

または、Hugging Faceからモデルをダウンロードしてください:
https://huggingface.co/LiquidAI/LFM2-8B-A1B-GGUF" buttons {"OK"} default button "OK" with icon caution
AS_EOF
    exit 1
fi

# llama-serverのパス
LLAMA_SERVER="$BIN_DIR/llama-server"
if [ ! -f "$LLAMA_SERVER" ]; then
    # システムのllama-serverを使用
    if command -v llama-server &> /dev/null; then
        LLAMA_SERVER="llama-server"
    else
        osascript << 'AS_EOF'
            display dialog "llama-serverが見つかりません。

Homebrewでインストールしてください:
brew install llama.cpp" buttons {"OK"} default button "OK" with icon caution
AS_EOF
        exit 1
    fi
fi

# 環境変数の設定
export HOST="${HOST:-127.0.0.1}"
export PORT="${PORT:-8080}"
export CTX="${CTX:-8192}"
export NGL="${NGL:-999}"

# サーバー起動
echo "=== LFM2 Server 起動 ===" | tee -a "$LOG_FILE"
echo "モデル: $MODEL_FILE" | tee -a "$LOG_FILE"
echo "ホスト: $HOST" | tee -a "$LOG_FILE"
echo "ポート: $PORT" | tee -a "$LOG_FILE"
echo "開始時刻: $(date)" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 通知を表示
osascript << EOF
    display notification "LFM2 Serverを起動しています..." with title "LFM2 Server" subtitle "ポート: $PORT"
EOF

# サーバーを起動（ログに出力）
"$LLAMA_SERVER" \
    -m "$MODEL_FILE" \
    --host "$HOST" \
    --port "$PORT" \
    -c "$CTX" \
    -ngl "$NGL" \
    2>&1 | tee -a "$LOG_FILE"
MAIN_EOF

chmod +x "$APP_MACOS/LFM2Server"

# スクリプトファイルのコピー
echo "[4/6] スクリプトファイルをコピー中..."
cp "$PROJECT_DIR/ai/bin/run_lfm2_server.sh" "$APP_BIN/" 2>/dev/null || true
cp "$PROJECT_DIR/ai/bin/test_lfm2_chat.sh" "$APP_BIN/" 2>/dev/null || true
chmod +x "$APP_BIN"/*.sh 2>/dev/null || true

# READMEの作成
echo "[5/6] READMEを作成中..."
cat > "$APP_RESOURCES/README.txt" << 'EOF'
LFM2 Server - 配布版

=== セットアップ ===

1. モデルファイルの配置
   モデルファイル（.gguf）を以下のいずれかの場所に配置してください:
   - ~/Desktop/LFM2Server/models/
   - ~/Documents/LFM2Server/models/
   - アプリケーションバンドル内の Resources/models/

2. llama.cppのインストール
   アプリを初回起動する前に、Homebrewでllama.cppをインストールしてください:
   brew install llama.cpp

   または、アプリケーションバンドル内の bin/llama-server を使用します。

3. アプリの起動
   LFM2Server.app をダブルクリックして起動してください。
   サーバーは http://localhost:8080 で起動します。

=== APP42との連携 ===

APP42アプリケーションで使用するには:

1. LFM2Server.app を起動
2. APP42の環境変数または設定で以下を指定:
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8080

3. APP42でモデルセレクターから "llamacpp" プロバイダーを選択

=== トラブルシューティング ===

- ポートが使用中の場合:
  環境変数 PORT=8081 を設定してからアプリを起動

- ログの確認:
  ~/Library/Logs/LFM2Server/server.log を確認

- モデルが見つからない場合:
  モデルファイルのパスを確認してください
EOF

# モデルファイルのコピー（オプション）
echo "[6/6] モデルファイルを確認中..."
if [ -f "$PROJECT_DIR/ai/models/LFM2-8B-A1B-Q4_K_M.gguf" ]; then
    if [ "${COPY_MODEL:-}" = "yes" ]; then
        echo "モデルファイルをコピー中... [サイズ: 約5GB]"
        cp "$PROJECT_DIR/ai/models/LFM2-8B-A1B-Q4_K_M.gguf" "$APP_MODELS/" 2>/dev/null || true
        echo "✓ モデルファイルをコピーしました"
    else
        echo "ℹ️  モデルファイルのコピーをスキップしました（サイズが大きいため）"
        echo "   必要に応じて手動でコピーするか、ユーザーにダウンロードしてもらってください"
    fi
fi

echo ""
echo "✓ アプリケーションバンドル作成完了！"
echo ""
echo "作成されたアプリ: $APP_BUNDLE"
echo ""
echo "次のステップ:"
echo "  1. モデルファイルを配置（まだの場合）"
echo "  2. アプリをテスト起動"
echo "  3. DMGファイルを作成（オプション）: ./create_dmg.sh"

