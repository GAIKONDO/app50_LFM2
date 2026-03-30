#!/usr/bin/env bash
# LFM2 Server DMG作成スクリプト

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
APP_NAME="LFM2Server"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
DMG_NAME="${APP_NAME}_v1.0"
DMG_FILE="$DIST_DIR/${DMG_NAME}.dmg"
DMG_TEMP="$DIST_DIR/${DMG_NAME}_temp"

echo "=== LFM2 Server DMG作成 ==="
echo ""

# アプリケーションバンドルの確認
if [ ! -d "$APP_BUNDLE" ]; then
    echo "❌ アプリケーションバンドルが見つかりません: $APP_BUNDLE"
    echo "   まず create_app_bundle.sh を実行してください"
    exit 1
fi

# 一時ディレクトリの作成
echo "[1/4] 一時ディレクトリを作成中..."
rm -rf "$DMG_TEMP"
mkdir -p "$DMG_TEMP"

# アプリのコピー
echo "[2/4] アプリケーションバンドルをコピー中..."
cp -R "$APP_BUNDLE" "$DMG_TEMP/"

# シンボリックリンクの作成（Applicationsフォルダへのショートカット）
echo "[3/4] Applicationsフォルダへのリンクを作成中..."
ln -s /Applications "$DMG_TEMP/Applications"

# READMEのコピー
if [ -f "$APP_BUNDLE/Contents/Resources/README.txt" ]; then
    cp "$APP_BUNDLE/Contents/Resources/README.txt" "$DMG_TEMP/README.txt"
fi

# DMGの作成
echo "[4/4] DMGファイルを作成中..."
rm -f "$DMG_FILE"

# hdiutilでDMGを作成
hdiutil create -volname "$APP_NAME" \
    -srcfolder "$DMG_TEMP" \
    -ov \
    -format UDZO \
    "$DMG_FILE" || {
    echo "❌ DMG作成に失敗しました"
    exit 1
}

# 一時ディレクトリの削除
rm -rf "$DMG_TEMP"

echo ""
echo "✓ DMGファイル作成完了！"
echo ""
echo "作成されたDMG: $DMG_FILE"
echo ""
echo "配布方法:"
echo "  1. DMGファイルを他のMacに転送"
echo "  2. DMGをマウントしてアプリをApplicationsフォルダにドラッグ"
echo "  3. モデルファイルを配置（必要に応じて）"
echo "  4. アプリを起動"

