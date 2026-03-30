#!/usr/bin/env bash
# LFM2 Server ポータブルZIP配布ファイル作成スクリプト

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
PACKAGE_NAME="LFM2Server_Portable"
PACKAGE_DIR="$DIST_DIR/$PACKAGE_NAME"
ZIP_FILE="$DIST_DIR/${PACKAGE_NAME}.zip"

echo "=== LFM2 Server ポータブルZIP配布ファイル作成 ==="
echo ""

# パッケージの確認
if [ ! -d "$PACKAGE_DIR" ]; then
    echo "❌ ポータブルパッケージが見つかりません: $PACKAGE_DIR"
    echo ""
    echo "まずポータブルパッケージを作成してください:"
    echo "  ./create_portable_package.sh"
    exit 1
fi

# 既存のZIPファイルを削除
if [ -f "$ZIP_FILE" ]; then
    echo "既存のZIPファイルを削除中..."
    rm -f "$ZIP_FILE"
fi

# ZIPファイルの作成
echo "ZIPファイルを作成中（サイズが大きいため時間がかかります）..."
cd "$DIST_DIR"
zip -r "$ZIP_FILE" "$PACKAGE_NAME" -x "*.DS_Store" "*.git*" > /dev/null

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
echo "  3. 解凍したフォルダに移動"
echo "  4. ./start_server.sh を実行"
echo ""
echo "注意: このZIPファイルにはすべての依存関係が含まれています。"
echo "      追加のインストールは不要です。"
echo "      フォルダ構造が見えるため、中身を確認できます。"
