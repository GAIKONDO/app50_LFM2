#!/usr/bin/env bash
# LFM2 Server 完全スタンドアロンDMGファイル作成スクリプト

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
APP_NAME="LFM2Server"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
DMG_NAME="${APP_NAME}_Standalone_v1.0"
DMG_FILE="$DIST_DIR/${DMG_NAME}.dmg"
DMG_TEMP_DIR="$DIST_DIR/${DMG_NAME}_temp"

echo "=== LFM2 Server 完全スタンドアロンDMGファイル作成 ==="
echo ""

# アプリケーションバンドルの確認
if [ ! -d "$APP_BUNDLE" ]; then
    echo "❌ アプリケーションバンドルが見つかりません: $APP_BUNDLE"
    echo ""
    echo "まず完全スタンドアロンバンドルを作成してください:"
    echo "  ./create_standalone_bundle.sh"
    exit 1
fi

# 既存のDMGファイルを削除
if [ -f "$DMG_FILE" ]; then
    echo "既存のDMGファイルを削除中..."
    rm -f "$DMG_FILE"
fi

# 一時ディレクトリの作成
rm -rf "$DMG_TEMP_DIR"
mkdir -p "$DMG_TEMP_DIR"

echo "[1/4] アプリケーションバンドルをコピー中..."
cp -R "$APP_BUNDLE" "$DMG_TEMP_DIR/"

# Applicationsフォルダへのシンボリックリンクを作成
echo "[2/4] Applicationsフォルダへのリンクを作成中..."
ln -s /Applications "$DMG_TEMP_DIR/Applications"

# READMEのコピー
if [ -f "$APP_BUNDLE/Contents/Resources/README.txt" ]; then
    echo "[3/4] READMEをコピー中..."
    cp "$APP_BUNDLE/Contents/Resources/README.txt" "$DMG_TEMP_DIR/README.txt"
fi

# クイックスタートガイドの作成
cat > "$DMG_TEMP_DIR/クイックスタート.txt" << 'EOF'
LFM2 Server - クイックスタートガイド

=== インストール方法 ===

1. LFM2Server.app を Applications フォルダにドラッグ&ドロップ
2. Applications フォルダから LFM2Server.app を起動
3. サーバーが自動的に起動します

=== 起動方法 ===

Applications フォルダから LFM2Server.app をダブルクリックしてください。
サーバーは http://localhost:8080 で起動します。

=== APP42との連携 ===

APP42アプリケーションで使用するには:

1. LFM2Server.app を起動
2. APP42の .env.local に以下を追加:
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8080
3. APP42でモデルセレクターから "llamacpp" を選択

詳細は README.txt を参照してください。
EOF

# DMGファイルの作成
echo "[4/4] DMGファイルを作成中（サイズが大きいため時間がかかります）..."
hdiutil create -volname "$APP_NAME" \
    -srcfolder "$DMG_TEMP_DIR" \
    -ov -format UDZO \
    "$DMG_FILE" > /dev/null

# 一時ディレクトリの削除
rm -rf "$DMG_TEMP_DIR"

# DMGファイルのサイズを表示
DMG_SIZE=$(du -h "$DMG_FILE" | cut -f1)

echo ""
echo "✓ DMGファイル作成完了！"
echo ""
echo "作成されたDMG: $DMG_FILE"
echo "サイズ: $DMG_SIZE"
echo ""
echo "配布方法:"
echo "  1. DMGファイルを他のMacに転送"
echo "  2. DMGファイルをダブルクリックしてマウント"
echo "  3. LFM2Server.appをApplicationsフォルダにドラッグ&ドロップ"
echo "  4. Applicationsフォルダから起動"
echo ""
echo "注意: このDMGファイルにはすべての依存関係が含まれています。"
echo "      追加のインストールは不要です。"
