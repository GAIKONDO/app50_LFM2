#!/usr/bin/env bash
# LFM2 Server ZIP配布ファイル作成スクリプト（モデルファイル含む）

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
APP_NAME="LFM2Server"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
ZIP_NAME="${APP_NAME}_v1.0_with_model"
ZIP_FILE="$DIST_DIR/${ZIP_NAME}.zip"

echo "=== LFM2 Server ZIP配布ファイル作成（モデルファイル含む） ==="
echo ""

# モデルファイルの確認
MODEL_FILE=""
if [ -f "$PROJECT_DIR/ai/models/LFM2-8B-A1B-Q4_K_M.gguf" ]; then
    MODEL_FILE="$PROJECT_DIR/ai/models/LFM2-8B-A1B-Q4_K_M.gguf"
    MODEL_NAME="LFM2-8B-A1B-Q4_K_M.gguf"
    echo "✓ モデルファイルを発見: $MODEL_NAME (約4.7GB)"
elif [ -f "$PROJECT_DIR/ai/models/LFM2-2.6B-Exp-Q4_K_M.gguf" ]; then
    MODEL_FILE="$PROJECT_DIR/ai/models/LFM2-2.6B-Exp-Q4_K_M.gguf"
    MODEL_NAME="LFM2-2.6B-Exp-Q4_K_M.gguf"
    echo "✓ モデルファイルを発見: $MODEL_NAME (約1.6GB)"
else
    # 利用可能なモデルを探す
    MODEL_FILE=$(find "$PROJECT_DIR/ai/models" -name "*.gguf" | head -n 1)
    if [ -n "$MODEL_FILE" ]; then
        MODEL_NAME=$(basename "$MODEL_FILE")
        echo "✓ モデルファイルを発見: $MODEL_NAME"
    else
        echo "❌ モデルファイルが見つかりません"
        echo "   $PROJECT_DIR/ai/models/ を確認してください"
        exit 1
    fi
fi

MODEL_SIZE=$(du -h "$MODEL_FILE" | cut -f1)
echo "   サイズ: $MODEL_SIZE"
echo ""

# アプリケーションバンドルの作成（モデルファイルを含む）
echo "[1/4] アプリケーションバンドルを作成中（モデルファイルを含む）..."
COPY_MODEL=yes "$SCRIPT_DIR/create_app_bundle.sh"

# アプリケーションバンドルの確認
if [ ! -d "$APP_BUNDLE" ]; then
    echo "❌ アプリケーションバンドルが見つかりません: $APP_BUNDLE"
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

echo "[2/4] アプリケーションバンドルをコピー中..."
cp -R "$APP_BUNDLE" "$TEMP_DIR/"

# READMEのコピー
if [ -f "$APP_BUNDLE/Contents/Resources/README.txt" ]; then
    echo "[3/4] READMEをコピー中..."
    cp "$APP_BUNDLE/Contents/Resources/README.txt" "$TEMP_DIR/README.txt"
fi

# APP42連携ガイドのコピー
if [ -f "$SCRIPT_DIR/APP42_INTEGRATION.md" ]; then
    echo "[3/4] APP42連携ガイドをコピー中..."
    cp "$SCRIPT_DIR/APP42_INTEGRATION.md" "$TEMP_DIR/APP42連携ガイド.md"
fi

# ZIPファイルの作成
echo "[4/4] ZIPファイルを作成中（モデルファイルを含むため時間がかかります）..."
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
echo "  1. ZIPファイルを他のMacに転送（サイズが大きいため時間がかかります）"
echo "  2. ZIPファイルを解凍"
echo "  3. LFM2Server.appをApplicationsフォルダにコピー"
echo "  4. アプリを起動（モデルファイルは既に含まれています）"
echo ""
echo "注意: モデルファイルが含まれているため、ZIPファイルのサイズが大きくなります。"

