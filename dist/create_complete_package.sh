#!/usr/bin/env bash
# LFM2 Server 完全パッケージ作成スクリプト（ワンコマンド版）
# このスクリプトを実行すると、完全スタンドアロンな配布パッケージが作成されます

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "╔════════════════════════════════════════════════════════════╗"
echo "║  LFM2 Server 完全パッケージ作成スクリプト                ║"
echo "║  新たな環境でも、ダブルクリックするだけで起動できます    ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# ステップ1: 完全スタンドアロンバンドルの作成
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "ステップ1/3: 完全スタンドアロンバンドルを作成中..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
"$SCRIPT_DIR/create_standalone_bundle.sh"

if [ $? -ne 0 ]; then
    echo ""
    echo "❌ バンドル作成に失敗しました"
    exit 1
fi

echo ""
echo ""

# ステップ2: ZIPファイルの作成
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "ステップ2/3: ZIPファイルを作成中..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
"$SCRIPT_DIR/create_standalone_zip.sh"

if [ $? -ne 0 ]; then
    echo ""
    echo "⚠️  ZIPファイル作成に失敗しました（続行します）"
fi

echo ""
echo ""

# ステップ3: DMGファイルの作成（オプション）
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "ステップ3/3: DMGファイルを作成中（オプション）..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
"$SCRIPT_DIR/create_standalone_dmg.sh"

if [ $? -ne 0 ]; then
    echo ""
    echo "⚠️  DMGファイル作成に失敗しました（ZIPファイルは利用可能です）"
fi

echo ""
echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║  ✓ パッケージ作成完了！                                    ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "作成されたファイル:"
echo "  📦 アプリバンドル: $SCRIPT_DIR/../dist/LFM2Server.app"
echo "  📦 ZIPファイル:   $SCRIPT_DIR/../dist/LFM2Server_Standalone_v1.0.zip"
echo "  📦 DMGファイル:   $SCRIPT_DIR/../dist/LFM2Server_Standalone_v1.0.dmg"
echo ""
echo "配布方法:"
echo "  1. ZIPファイルまたはDMGファイルを他のMacに転送"
echo "  2. ZIPの場合は解凍、DMGの場合はマウント"
echo "  3. LFM2Server.appをダブルクリックして起動"
echo ""
echo "注意: これらのパッケージにはすべての依存関係が含まれています。"
echo "      追加のインストールは不要です。"
echo ""
