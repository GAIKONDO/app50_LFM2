#!/usr/bin/env bash
# LFM2 Server ポータブル配布パッケージ作成スクリプト
# .appバンドルではなく、通常のフォルダ構造で配布

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
PACKAGE_NAME="LFM2Server_Portable"
PACKAGE_DIR="$DIST_DIR/$PACKAGE_NAME"

echo "=== LFM2 Server ポータブル配布パッケージ作成 ==="
echo ""
echo "通常のフォルダ構造で、中身が見える形式のパッケージを作成します。"
echo ""

# 既存のパッケージを削除
if [ -d "$PACKAGE_DIR" ]; then
    echo "既存のパッケージを削除中..."
    rm -rf "$PACKAGE_DIR"
fi

# ディレクトリ構造の作成
echo "[1/7] ディレクトリ構造を作成中..."
mkdir -p "$PACKAGE_DIR"
mkdir -p "$PACKAGE_DIR/bin"
mkdir -p "$PACKAGE_DIR/libs"
mkdir -p "$PACKAGE_DIR/models"
mkdir -p "$PACKAGE_DIR/logs"

# llama.cppバイナリの検索とコピー
echo "[2/7] llama.cppバイナリを検索中..."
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
    echo "❌ llama-serverが見つかりません"
    echo ""
    echo "Homebrewでインストールしてください:"
    echo "  brew install llama.cpp"
    echo ""
    exit 1
fi

# バイナリのコピー
echo "バイナリをコピー中..."
cp "$LLAMA_SERVER" "$PACKAGE_DIR/bin/llama-server"
chmod +x "$PACKAGE_DIR/bin/llama-server"

# llama-cliもコピー（オプション）
LLAMA_CLI=""
if command -v llama-cli &> /dev/null; then
    LLAMA_CLI=$(which llama-cli)
elif [ -f "/opt/homebrew/bin/llama-cli" ]; then
    LLAMA_CLI="/opt/homebrew/bin/llama-cli"
elif [ -f "/usr/local/bin/llama-cli" ]; then
    LLAMA_CLI="/usr/local/bin/llama-cli"
fi

if [ -n "$LLAMA_CLI" ] && [ -f "$LLAMA_CLI" ]; then
    cp "$LLAMA_CLI" "$PACKAGE_DIR/bin/llama-cli"
    chmod +x "$PACKAGE_DIR/bin/llama-cli"
    echo "✓ llama-cliもコピーしました"
fi

# 依存ライブラリのコピー
echo "[3/7] 依存ライブラリを確認中..."
REQUIRED_LIBS=$(otool -L "$PACKAGE_DIR/bin/llama-server" | grep "@rpath" | awk '{print $1}' | sed 's/@rpath\///' || true)

if [ -n "$REQUIRED_LIBS" ]; then
    echo "依存ライブラリをコピー中..."
    echo "$REQUIRED_LIBS" | while read -r lib_name; do
        lib_path=""
        if [ -f "/opt/homebrew/lib/$lib_name" ]; then
            lib_path="/opt/homebrew/lib/$lib_name"
        elif [ -f "/usr/local/lib/$lib_name" ]; then
            lib_path="/usr/local/lib/$lib_name"
        else
            lib_base=$(echo "$lib_name" | sed 's/\.[0-9].*//')
            if [ -f "/opt/homebrew/lib/${lib_base}.dylib" ]; then
                lib_path="/opt/homebrew/lib/${lib_base}.dylib"
            elif [ -f "/opt/homebrew/lib/${lib_base}.0.dylib" ]; then
                lib_path="/opt/homebrew/lib/${lib_base}.0.dylib"
            fi
        fi
        
        if [ -n "$lib_path" ] && [ -f "$lib_path" ]; then
            echo "  コピー中: $(basename "$lib_path")"
            cp "$lib_path" "$PACKAGE_DIR/libs/$(basename "$lib_path")"
            chmod 755 "$PACKAGE_DIR/libs/$(basename "$lib_path")"
            
            # バイナリのパスを変更
            install_name_tool -change "@rpath/$lib_name" "@loader_path/../libs/$(basename "$lib_path")" "$PACKAGE_DIR/bin/llama-server" 2>/dev/null || true
        fi
    done
    echo "✓ 依存ライブラリをコピーしました"
fi

# モデルファイルのコピー
echo "[4/7] モデルファイルを確認中..."
MODEL_COPIED=false
if [ -f "$PROJECT_DIR/ai/models/LFM2-8B-A1B-Q4_K_M.gguf" ]; then
    echo "モデルファイルをコピー中: LFM2-8B-A1B-Q4_K_M.gguf (約4.7GB - 時間がかかります)..."
    cp "$PROJECT_DIR/ai/models/LFM2-8B-A1B-Q4_K_M.gguf" "$PACKAGE_DIR/models/"
    MODEL_COPIED=true
    echo "✓ モデルファイルをコピーしました"
elif [ -f "$PROJECT_DIR/ai/models/LFM2-2.6B-Exp-Q4_K_M.gguf" ]; then
    echo "モデルファイルをコピー中: LFM2-2.6B-Exp-Q4_K_M.gguf (約1.6GB)..."
    cp "$PROJECT_DIR/ai/models/LFM2-2.6B-Exp-Q4_K_M.gguf" "$PACKAGE_DIR/models/"
    MODEL_COPIED=true
    echo "✓ モデルファイルをコピーしました"
elif [ -f "$PROJECT_DIR/ai/models/LFM2.5-1.2B-JP-Q4_K_M.gguf" ]; then
    echo "モデルファイルをコピー中: LFM2.5-1.2B-JP-Q4_K_M.gguf (約730MB)..."
    cp "$PROJECT_DIR/ai/models/LFM2.5-1.2B-JP-Q4_K_M.gguf" "$PACKAGE_DIR/models/"
    MODEL_COPIED=true
    echo "✓ モデルファイルをコピーしました"
else
    FIRST_MODEL=$(find "$PROJECT_DIR/ai/models" -name "*.gguf" 2>/dev/null | head -n 1)
    if [ -n "$FIRST_MODEL" ]; then
        MODEL_NAME=$(basename "$FIRST_MODEL")
        MODEL_SIZE=$(du -h "$FIRST_MODEL" | cut -f1)
        echo "モデルファイルをコピー中: $MODEL_NAME ($MODEL_SIZE)..."
        cp "$FIRST_MODEL" "$PACKAGE_DIR/models/"
        MODEL_COPIED=true
        echo "✓ モデルファイルをコピーしました"
    else
        echo "⚠️  モデルファイルが見つかりませんでした"
        echo "   ユーザーが手動でモデルファイルを配置する必要があります"
    fi
fi

# 起動スクリプトの作成
echo "[5/7] 起動スクリプトを作成中..."
cat > "$PACKAGE_DIR/start_server.sh" << 'EOF'
#!/usr/bin/env bash
# LFM2 Server 起動スクリプト

set -euo pipefail

# スクリプトのディレクトリを取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$SCRIPT_DIR/bin"
MODELS_DIR="$SCRIPT_DIR/models"
LOGS_DIR="$SCRIPT_DIR/logs"

mkdir -p "$LOGS_DIR"

# ログファイル
LOG_FILE="$LOGS_DIR/server.log"

# モデルファイルの確認
MODEL_FILE=""
if [ -f "$MODELS_DIR/LFM2-8B-A1B-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-8B-A1B-Q4_K_M.gguf"
elif [ -f "$MODELS_DIR/LFM2-2.6B-Exp-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-2.6B-Exp-Q4_K_M.gguf"
elif [ -f "$MODELS_DIR/LFM2.5-1.2B-JP-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2.5-1.2B-JP-Q4_K_M.gguf"
else
    MODEL_FILE=$(find "$MODELS_DIR" -name "*.gguf" 2>/dev/null | head -n 1)
fi

if [ -z "$MODEL_FILE" ] || [ ! -f "$MODEL_FILE" ]; then
    echo "❌ モデルファイルが見つかりません"
    echo ""
    echo "モデルファイル（.gguf）を以下の場所に配置してください:"
    echo "  $MODELS_DIR"
    echo ""
    exit 1
fi

# llama-serverのパス
LLAMA_SERVER="$BIN_DIR/llama-server"
if [ ! -f "$LLAMA_SERVER" ] || [ ! -x "$LLAMA_SERVER" ]; then
    echo "❌ llama-serverが見つかりません: $LLAMA_SERVER"
    exit 1
fi

# 環境変数の設定
export HOST="${HOST:-127.0.0.1}"
export PORT="${PORT:-8080}"
export CTX="${CTX:-8192}"
export NGL="${NGL:-999}"

# サーバー起動
echo "=== LFM2 Server 起動 ==="
echo "モデル: $MODEL_FILE"
echo "ホスト: $HOST"
echo "ポート: $PORT"
echo "開始時刻: $(date)"
echo ""
echo "サーバーを起動しています... (Ctrl+Cで停止)"
echo ""

# ログに記録
echo "=== LFM2 Server 起動 ===" | tee -a "$LOG_FILE"
echo "モデル: $MODEL_FILE" | tee -a "$LOG_FILE"
echo "ホスト: $HOST" | tee -a "$LOG_FILE"
echo "ポート: $PORT" | tee -a "$LOG_FILE"
echo "開始時刻: $(date)" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# サーバーを起動
"$LLAMA_SERVER" \
    -m "$MODEL_FILE" \
    --host "$HOST" \
    --port "$PORT" \
    -c "$CTX" \
    -ngl "$NGL" \
    2>&1 | tee -a "$LOG_FILE"
EOF

chmod +x "$PACKAGE_DIR/start_server.sh"

# テスト用スクリプトの作成
echo "[6/7] テスト用スクリプトを作成中..."
cat > "$PACKAGE_DIR/test_chat.sh" << 'EOF'
#!/usr/bin/env bash
# LFM2 Server テスト用スクリプト

PORT="${PORT:-8080}"
MSG="${1:-こんにちは、日本語で自己紹介してください}"

curl -s http://127.0.0.1:$PORT/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d "{
    \"model\":\"lfm2\",
    \"messages\":[
      {\"role\":\"system\",\"content\":\"You are a helpful assistant.\"},
      {\"role\":\"user\",\"content\":\"$MSG\"}
    ],
    \"temperature\":0.7
  }" | python3 -m json.tool
EOF

chmod +x "$PACKAGE_DIR/test_chat.sh"

# READMEの作成
echo "[7/7] READMEを作成中..."
cat > "$PACKAGE_DIR/README.txt" << 'EOF'
LFM2 Server - ポータブル版

=== フォルダ構成 ===

このフォルダには以下の内容が含まれています：

- bin/          : 実行ファイル（llama-server, llama-cli）
- libs/         : 依存ライブラリ
- models/       : AIモデルファイル（.gguf）
- logs/         : ログファイル
- start_server.sh : サーバー起動スクリプト
- test_chat.sh  : テスト用スクリプト

=== 起動方法 ===

1. ターミナルを開く
2. このフォルダに移動:
   cd /path/to/LFM2Server_Portable
3. 起動スクリプトを実行:
   ./start_server.sh

サーバーは http://localhost:8080 で起動します。

=== 停止方法 ===

ターミナルで Ctrl+C を押してください。

=== テスト方法 ===

別のターミナルで:
./test_chat.sh "質問内容"

=== APP42との連携 ===

1. start_server.sh でサーバーを起動
2. APP42の .env.local に以下を追加:
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8080
3. APP42でモデルセレクターから "llamacpp" を選択

=== トラブルシューティング ===

- ポートが使用中の場合:
  PORT=8081 ./start_server.sh

- ログの確認:
  logs/server.log を確認

詳細は「ユーザー向けインストールガイド.md」を参照してください。
EOF

# ユーザー向けガイドのコピー
if [ -f "$SCRIPT_DIR/ユーザー向けインストールガイド.md" ]; then
    cp "$SCRIPT_DIR/ユーザー向けインストールガイド.md" "$PACKAGE_DIR/"
fi

if [ -f "$SCRIPT_DIR/インストール手順（簡易版）.md" ]; then
    cp "$SCRIPT_DIR/インストール手順（簡易版）.md" "$PACKAGE_DIR/"
fi

if [ -f "$SCRIPT_DIR/APP42_INTEGRATION.md" ]; then
    cp "$SCRIPT_DIR/APP42_INTEGRATION.md" "$PACKAGE_DIR/"
fi

echo ""
echo "✓ ポータブル配布パッケージ作成完了！"
echo ""
echo "作成されたパッケージ: $PACKAGE_DIR"
echo ""

# パッケージサイズの表示
PACKAGE_SIZE=$(du -sh "$PACKAGE_DIR" | cut -f1)
echo "パッケージサイズ: $PACKAGE_SIZE"
echo ""

if [ "$MODEL_COPIED" = true ]; then
    echo "✓ モデルファイルが含まれています"
else
    echo "⚠️  モデルファイルが含まれていません"
    echo "   ユーザーが手動でモデルファイルを配置する必要があります"
fi

echo ""
echo "使用方法:"
echo "  1. このフォルダを任意の場所にコピー"
echo "  2. ターミナルでフォルダに移動"
echo "  3. ./start_server.sh を実行"
echo ""
echo "ZIPファイルを作成する場合:"
echo "  cd $DIST_DIR"
echo "  zip -r ${PACKAGE_NAME}.zip $PACKAGE_NAME"
echo ""
