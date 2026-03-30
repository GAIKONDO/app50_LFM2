#!/usr/bin/env bash
# LFM2モデルダウンロードスクリプト

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
MODELS_DIR="$WORKSPACE_DIR/ai/models"

echo "=== LFM2モデルダウンロードスクリプト ==="
echo ""

# モデル選択
echo "ダウンロードするモデルを選択してください:"
echo "  1) LFM2-1.2B-Q4_K_M (推奨: 速くて賢いバランス、約700MB)"
echo "  2) LFM2-8B-A1B-Q4_K_M (高性能MoEモデル、約4.7GB)"
echo "  3) LFM2-2.6B-Exp-Q4_K_M (最新実験版)"
echo "  4) LFM2.5-1.2B-Instruct-Q4_K_M (高性能Instructモデル、約700MB-1GB)"
echo "  5) LFM2.5-1.2B-JP-Q4_K_M (日本語特化モデル、約730MB) ⭐日本語推奨"
echo "  6) カスタム（Hugging Faceリポジトリ名を入力）"
echo ""
read -p "選択 (1-6): " choice

case $choice in
    1)
        REPO="LiquidAI/LFM2-1.2B"
        FILE_PATTERN="*Q4_K_M*.gguf"
        echo "ℹ️  注意: LFM2-1.2BのリポジトリにはGGUFファイルがない可能性があります。"
        echo "   GGUFファイルは別のリポジトリやブランチにある場合があります。"
        echo "   手動ダウンロードを推奨します: https://huggingface.co/$REPO"
        ;;
    2)
        REPO="LiquidAI/LFM2-8B-A1B-GGUF"
        FILE_PATTERN="*Q4_K_M*.gguf"
        echo "⚠️  注意: LFM2-8B-A1BはMoEモデルです。"
        echo "   llama.cppで使用するには、最新版のllama.cpp（b6709以降、`lfm2moe`サポート）が必要です。"
        echo "   現在のllama.cppバージョン（7600）でMoEサポートがあるか確認してください。"
        echo ""
        echo "   利用可能な量子化: Q4_0 (4.73GB), Q4_K_M (5.04GB), Q5_K_M (5.92GB), Q6_K (6.85GB), Q8_0 (8.87GB), F16 (16.7GB)"
        ;;
    3)
        REPO="LiquidAI/LFM2-2.6B-Exp-GGUF"
        FILE_PATTERN="*Q4_K_M*.gguf"
        echo "ℹ️  LFM2-2.6B-Exp-GGUFリポジトリを使用します"
        echo "   利用可能な量子化: Q4_0 (1.56GB), Q4_K_M (1.64GB), Q5_K_M (1.92GB), Q6_K (2.22GB), Q8_0 (2.88GB), F16 (5.41GB)"
        ;;
    4)
        REPO="LiquidAI/LFM2.5-1.2B-Instruct-GGUF"
        FILE_PATTERN="*Q4_K_M*.gguf"
        echo "ℹ️  LFM2.5-1.2B-Instruct-GGUFリポジトリを使用します"
        echo "   高性能Instructモデル（1.2Bパラメータ）"
        echo "   利用可能な量子化: Q4_0, Q4_K_M (推奨), Q5_K_M, Q6_K, Q8_0, F16"
        echo "   リポジトリ: https://huggingface.co/$REPO"
        ;;
    5)
        REPO="LiquidAI/LFM2.5-1.2B-JP-GGUF"
        FILE_PATTERN="*Q4_K_M*.gguf"
        echo "ℹ️  LFM2.5-1.2B-JP-GGUFリポジトリを使用します"
        echo "   日本語特化モデル（1.2Bパラメータ）⭐日本語推奨"
        echo "   日本語テキスト生成と補完タスクに最適化"
        echo "   利用可能な量子化: Q4_0 (696MB), Q4_K_M (731MB, 推奨), Q5_K_M (843MB), Q6_K (963MB), Q8_0 (1.25GB), F16 (2.34GB)"
        echo "   リポジトリ: https://huggingface.co/$REPO"
        ;;
    6)
        read -p "Hugging Faceリポジトリ名 (例: LiquidAI/LFM2-1.2B): " REPO
        FILE_PATTERN="*.gguf"
        ;;
    *)
        echo "無効な選択です"
        exit 1
        ;;
esac

echo ""
echo "リポジトリ: $REPO"
echo "保存先: $MODELS_DIR"
echo ""

# huggingface-cliの確認
if ! command -v huggingface-cli &> /dev/null; then
    echo "huggingface-cliがインストールされていません。"
    echo "インストールしますか？ (y/n)"
    read -p "> " install_choice
    if [[ $install_choice =~ ^[Yy]$ ]]; then
        brew install huggingface-cli
    else
        echo ""
        echo "手動ダウンロード方法:"
        echo "  1. ブラウザで https://huggingface.co/$REPO を開く"
        echo "  2. 'Files and versions' タブを開く"
        echo "  3. $FILE_PATTERN に一致するGGUFファイルをダウンロード"
        echo "  4. ダウンロード後: mv ~/Downloads/*.gguf $MODELS_DIR/"
        exit 0
    fi
fi

# ダウンロード
echo "モデルをダウンロード中..."
mkdir -p "$MODELS_DIR"

# huggingface-cliでダウンロード
echo "リポジトリ '$REPO' からダウンロードを試行中..."
huggingface-cli download "$REPO" \
    --local-dir "$MODELS_DIR" \
    --local-dir-use-symlinks False \
    --include "$FILE_PATTERN" \
    2>&1 | tee /tmp/hf_download.log || {
    DOWNLOAD_ERROR=$(cat /tmp/hf_download.log 2>/dev/null || echo "")
    echo ""
    echo "⚠️  ダウンロードに失敗しました。"
    
    if echo "$DOWNLOAD_ERROR" | grep -q "Repository Not Found\|404\|Not Found"; then
        echo ""
        echo "❌ リポジトリが見つかりませんでした: $REPO"
        echo ""
        echo "以下の可能性があります:"
        echo "  1. リポジトリ名が間違っている"
        echo "  2. リポジトリが存在しない、または非公開"
        echo "  3. 認証が必要（プライベートリポジトリの場合）"
        echo ""
        echo "確認方法:"
        echo "  1. https://huggingface.co/LiquidAI で利用可能なモデルを確認"
        echo "  2. 検索: https://huggingface.co/models?search=LFM2.5-12B-Instruct"
        echo "  3. 正しいリポジトリ名が分かったら、カスタムオプション(5)で再試行"
    else
        echo ""
        echo "エラー詳細:"
        echo "$DOWNLOAD_ERROR" | tail -5
    fi
    
    echo ""
    echo "手動ダウンロード方法:"
    echo "  1. ブラウザで https://huggingface.co/$REPO を開く（または正しいリポジトリを検索）"
    echo "  2. 'Files and versions' タブを開く"
    echo "  3. $FILE_PATTERN に一致するGGUFファイルをダウンロード"
    echo "  4. ダウンロード後: mv ~/Downloads/*.gguf $MODELS_DIR/"
    exit 1
}

echo ""
echo "✓ ダウンロード完了！"
echo ""
echo "ダウンロードされたファイル:"
ls -lh "$MODELS_DIR"/*.gguf 2>/dev/null || echo "  ファイルが見つかりません"

