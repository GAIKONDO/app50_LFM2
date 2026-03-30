#!/usr/bin/env bash
# LFM2 Server ZIP配布ファイル作成スクリプト

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
APP_NAME="LFM2Server"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
ZIP_NAME="${APP_NAME}_v1.0"
ZIP_FILE="$DIST_DIR/${ZIP_NAME}.zip"

echo "=== LFM2 Server ZIP配布ファイル作成 ==="
echo ""

# アプリケーションバンドルの確認
if [ ! -d "$APP_BUNDLE" ]; then
    echo "❌ アプリケーションバンドルが見つかりません: $APP_BUNDLE"
    echo "   まず create_app_bundle.sh を実行してください"
    exit 1
fi

# 既存のZIPファイルを削除
if [ -f "$ZIP_FILE" ]; then
    echo "既存のZIPファイルを削除中..."
    rm -f "$ZIP_FILE"
fi

# 一時ディレクトリの作成
TEMP_DIR="$DIST_DIR/${ZIP_NAME}_temp"
rm -rf "$TEMP_DIR"
mkdir -p "$TEMP_DIR"

echo "[1/3] アプリケーションバンドルをコピー中..."
cp -R "$APP_BUNDLE" "$TEMP_DIR/"

# READMEのコピー
if [ -f "$APP_BUNDLE/Contents/Resources/README.txt" ]; then
    echo "[2/3] READMEをコピー中..."
    cp "$APP_BUNDLE/Contents/Resources/README.txt" "$TEMP_DIR/README.txt"
fi

# APP42連携ガイドのコピー
if [ -f "$SCRIPT_DIR/APP42_INTEGRATION.md" ]; then
    echo "[2/3] APP42連携ガイドをコピー中..."
    cp "$SCRIPT_DIR/APP42_INTEGRATION.md" "$TEMP_DIR/APP42連携ガイド.md"
fi

# ZIPファイルの作成
echo "[3/3] ZIPファイルを作成中..."
cd "$TEMP_DIR"
zip -r "$ZIP_FILE" . -x "*.DS_Store" "*.git*" > /dev/null
cd "$PROJECT_DIR"

# 一時ディレクトリの削除
rm -rf "$TEMP_DIR"

# ZIPファイルのサイズを表示
ZIP_SIZE=$(du -h "$ZIP_FILE" | cut -f1)

echo ""
echo "✓ ZIPファイル作成完了！"
echo ""
echo "作成されたZIP: $ZIP_FILE"
echo "サイズ: $ZIP_SIZE"
echo ""
echo "配布方法:"
echo "  1. ZIPファイルを他のMacに転送"
echo "  2. ZIPファイルを解凍"
echo "  3. LFM2Server.appをApplicationsフォルダにコピー"
echo "  4. モデルファイルを配置（必要に応じて）"
echo "  5. アプリを起動"

