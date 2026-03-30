#!/usr/bin/env bash
# 配布パッケージ作成のクイックスタート

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "=== LFM2 Server 配布パッケージ作成クイックスタート ==="
echo ""

# ステップ1: アプリケーションバンドルの作成
echo "[ステップ1/3] アプリケーションバンドルを作成中..."
"$SCRIPT_DIR/create_app_bundle.sh"

# ステップ2: llama.cppバイナリのバンドル（オプション）
echo ""
echo "[ステップ2/3] llama.cppバイナリをバンドルしますか？ (y/n)"
read -p "> " bundle_binary
if [[ $bundle_binary =~ ^[Yy]$ ]]; then
    "$SCRIPT_DIR/bundle_llama_binary.sh"
else
    echo "スキップしました（ユーザーがHomebrewでインストールする必要があります）"
fi

# ステップ3: 配布ファイルの作成（オプション）
echo ""
echo "[ステップ3/4] 配布ファイルを作成しますか？"
echo "  1) ZIPファイルを作成（推奨）"
echo "  2) DMGファイルを作成"
echo "  3) 両方作成"
echo "  4) スキップ"
read -p "選択 (1-4): " dist_choice

case $dist_choice in
    1)
        "$SCRIPT_DIR/create_zip.sh"
        ;;
    2)
        "$SCRIPT_DIR/create_dmg.sh"
        ;;
    3)
        "$SCRIPT_DIR/create_zip.sh"
        "$SCRIPT_DIR/create_dmg.sh"
        ;;
    4)
        echo "スキップしました"
        ;;
    *)
        echo "無効な選択です"
        ;;
esac

echo ""
echo "✓ 配布パッケージ作成完了！"
echo ""
echo "作成されたファイル:"
ls -lh "$PROJECT_DIR/dist/" 2>/dev/null || echo "  dist/ ディレクトリを確認してください"
echo ""
echo "次のステップ:"
echo "  1. アプリをテスト起動"
echo "  2. APP42との連携を確認"
echo "  3. ユーザーに配布"

