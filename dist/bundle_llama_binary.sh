#!/usr/bin/env bash
# llama.cppバイナリをバンドルにコピーするスクリプト

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
APP_NAME="LFM2Server"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
APP_BIN="$APP_BUNDLE/Contents/Resources/bin"

echo "=== llama.cppバイナリのバンドル ==="
echo ""

# アプリケーションバンドルの確認
if [ ! -d "$APP_BUNDLE" ]; then
    echo "❌ アプリケーションバンドルが見つかりません: $APP_BUNDLE"
    echo "   まず create_app_bundle.sh を実行してください"
    exit 1
fi

mkdir -p "$APP_BIN"

# llama-serverの検索
LLAMA_SERVER=""
if command -v llama-server &> /dev/null; then
    LLAMA_SERVER=$(which llama-server)
    echo "✓ システムのllama-serverを発見: $LLAMA_SERVER"
elif [ -f "/opt/homebrew/bin/llama-server" ]; then
    LLAMA_SERVER="/opt/homebrew/bin/llama-server"
    echo "✓ Homebrewのllama-serverを発見: $LLAMA_SERVER"
elif [ -f "/usr/local/bin/llama-server" ]; then
    LLAMA_SERVER="/usr/local/bin/llama-server"
    echo "✓ /usr/local/bin/llama-serverを発見: $LLAMA_SERVER"
else
    echo "⚠️  llama-serverが見つかりません"
    echo ""
    echo "Homebrewでインストールしてください:"
    echo "  brew install llama.cpp"
    echo ""
    echo "または、ソースからビルドしたllama-serverのパスを指定してください:"
    read -p "llama-serverのパス: " LLAMA_SERVER
    if [ ! -f "$LLAMA_SERVER" ]; then
        echo "❌ ファイルが見つかりません: $LLAMA_SERVER"
        exit 1
    fi
fi

# llama-cliも検索
LLAMA_CLI=""
if command -v llama-cli &> /dev/null; then
    LLAMA_CLI=$(which llama-cli)
elif [ -f "/opt/homebrew/bin/llama-cli" ]; then
    LLAMA_CLI="/opt/homebrew/bin/llama-cli"
elif [ -f "/usr/local/bin/llama-cli" ]; then
    LLAMA_CLI="/usr/local/bin/llama-cli"
fi

# バイナリのコピー
echo ""
echo "バイナリをコピー中..."
cp "$LLAMA_SERVER" "$APP_BIN/llama-server"
chmod +x "$APP_BIN/llama-server"

if [ -n "$LLAMA_CLI" ] && [ -f "$LLAMA_CLI" ]; then
    cp "$LLAMA_CLI" "$APP_BIN/llama-cli"
    chmod +x "$APP_BIN/llama-cli"
    echo "✓ llama-cliもコピーしました"
fi

# 依存ライブラリの確認
echo ""
echo "依存ライブラリを確認中..."
otool -L "$APP_BIN/llama-server" | grep -v "$APP_BIN" | grep -v "/usr/lib" | grep -v "/System" || true

echo ""
echo "✓ バイナリのコピー完了！"
echo ""
echo "注意: 依存ライブラリがシステム外にある場合、"
echo "      それらもバンドルに含める必要がある場合があります。"

