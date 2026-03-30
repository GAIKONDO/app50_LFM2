#!/usr/bin/env bash
# LFM2 Server 完全スタンドアロン配布パッケージ作成スクリプト
# このスクリプトは、すべての依存関係を含む完全に独立したパッケージを作成します

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
APP_NAME="LFM2Server"
APP_BUNDLE="$DIST_DIR/${APP_NAME}.app"
APP_CONTENTS="$APP_BUNDLE/Contents"
APP_MACOS="$APP_CONTENTS/MacOS"
APP_RESOURCES="$APP_CONTENTS/Resources"
APP_BIN="$APP_RESOURCES/bin"
APP_MODELS="$APP_RESOURCES/models"
APP_LIBS="$APP_RESOURCES/libs"
LOGS_DIR="$APP_RESOURCES/logs"

echo "=== LFM2 Server 完全スタンドアロン配布パッケージ作成 ==="
echo ""
echo "このスクリプトは、すべての依存関係を含む完全に独立したパッケージを作成します。"
echo "新たな環境でも、ダブルクリックするだけで起動できます。"
echo ""

# ディレクトリ作成
echo "[1/8] ディレクトリ構造を作成中..."
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_MACOS"
mkdir -p "$APP_RESOURCES"
mkdir -p "$APP_BIN"
mkdir -p "$APP_MODELS"
mkdir -p "$APP_LIBS"
mkdir -p "$LOGS_DIR"

# Info.plistの作成
echo "[2/8] Info.plistを作成中..."
cat > "$APP_CONTENTS/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>LFM2Server</string>
    <key>CFBundleIdentifier</key>
    <string>com.lfm2.server</string>
    <key>CFBundleName</key>
    <string>LFM2 Server</string>
    <key>CFBundleVersion</key>
    <string>1.0.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleSignature</key>
    <string>????</string>
    <key>LSMinimumSystemVersion</key>
    <string>11.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

# llama.cppバイナリの検索とコピー
echo "[3/8] llama.cppバイナリを検索中..."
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
cp "$LLAMA_SERVER" "$APP_BIN/llama-server"
chmod +x "$APP_BIN/llama-server"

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
    cp "$LLAMA_CLI" "$APP_BIN/llama-cli"
    chmod +x "$APP_BIN/llama-cli"
    echo "✓ llama-cliもコピーしました"
fi

# 依存ライブラリのコピー
echo "[4/8] 依存ライブラリを確認中..."
# @rpathで参照されているライブラリを探す
REQUIRED_LIBS=$(otool -L "$APP_BIN/llama-server" | grep "@rpath" | awk '{print $1}' | sed 's/@rpath\///' || true)

if [ -n "$REQUIRED_LIBS" ]; then
    echo "依存ライブラリをコピー中..."
    echo "$REQUIRED_LIBS" | while read -r lib_name; do
        # Homebrewのlibディレクトリから探す
        lib_path=""
        if [ -f "/opt/homebrew/lib/$lib_name" ]; then
            lib_path="/opt/homebrew/lib/$lib_name"
        elif [ -f "/usr/local/lib/$lib_name" ]; then
            lib_path="/usr/local/lib/$lib_name"
        else
            # バージョン番号なしで探す
            lib_base=$(echo "$lib_name" | sed 's/\.[0-9].*//')
            if [ -f "/opt/homebrew/lib/${lib_base}.dylib" ]; then
                lib_path="/opt/homebrew/lib/${lib_base}.dylib"
            elif [ -f "/opt/homebrew/lib/${lib_base}.0.dylib" ]; then
                lib_path="/opt/homebrew/lib/${lib_base}.0.dylib"
            fi
        fi
        
        if [ -n "$lib_path" ] && [ -f "$lib_path" ]; then
            echo "  コピー中: $(basename "$lib_path")"
            cp "$lib_path" "$APP_LIBS/$(basename "$lib_path")"
            chmod 755 "$APP_LIBS/$(basename "$lib_path")"
            
            # バイナリのパスを変更
            install_name_tool -change "@rpath/$lib_name" "@rpath/$(basename "$lib_path")" "$APP_BIN/llama-server" 2>/dev/null || true
            
            # コピーしたライブラリ自体の依存関係も確認
            lib_deps=$(otool -L "$lib_path" | grep -E "^/opt/homebrew|^/usr/local" | awk '{print $1}' | grep -v ":" || true)
            if [ -n "$lib_deps" ]; then
                echo "$lib_deps" | while read -r dep; do
                    if [ -f "$dep" ]; then
                        dep_name=$(basename "$dep")
                        if [ ! -f "$APP_LIBS/$dep_name" ]; then
                            echo "    依存ライブラリもコピー: $dep_name"
                            cp "$dep" "$APP_LIBS/$dep_name"
                            chmod 755 "$APP_LIBS/$dep_name"
                        fi
                    fi
                done
            fi
        else
            echo "  ⚠️  ライブラリが見つかりません: $lib_name"
        fi
    done
    echo "✓ 依存ライブラリをコピーしました"
else
    echo "✓ システム標準ライブラリのみ使用（追加の依存関係なし）"
fi

# rpathの設定（既に設定されているか確認）
CURRENT_RPATH=$(otool -l "$APP_BIN/llama-server" | grep -A 2 "LC_RPATH" | grep "path" | grep -c "@executable_path/../Resources/libs" || echo "0")
if [ "$CURRENT_RPATH" -eq "0" ]; then
    install_name_tool -add_rpath "@executable_path/../Resources/libs" "$APP_BIN/llama-server" 2>/dev/null || true
fi

# モデルファイルのコピー
echo "[5/8] モデルファイルを確認中..."
MODEL_COPIED=false
if [ -f "$PROJECT_DIR/ai/models/LFM2-8B-A1B-Q4_K_M.gguf" ]; then
    echo "モデルファイルをコピー中: LFM2-8B-A1B-Q4_K_M.gguf (約4.7GB - 時間がかかります)..."
    cp "$PROJECT_DIR/ai/models/LFM2-8B-A1B-Q4_K_M.gguf" "$APP_MODELS/"
    MODEL_COPIED=true
    echo "✓ モデルファイルをコピーしました"
elif [ -f "$PROJECT_DIR/ai/models/LFM2-2.6B-Exp-Q4_K_M.gguf" ]; then
    echo "モデルファイルをコピー中: LFM2-2.6B-Exp-Q4_K_M.gguf (約1.6GB)..."
    cp "$PROJECT_DIR/ai/models/LFM2-2.6B-Exp-Q4_K_M.gguf" "$APP_MODELS/"
    MODEL_COPIED=true
    echo "✓ モデルファイルをコピーしました"
elif [ -f "$PROJECT_DIR/ai/models/LFM2.5-1.2B-JP-Q4_K_M.gguf" ]; then
    echo "モデルファイルをコピー中: LFM2.5-1.2B-JP-Q4_K_M.gguf (約730MB)..."
    cp "$PROJECT_DIR/ai/models/LFM2.5-1.2B-JP-Q4_K_M.gguf" "$APP_MODELS/"
    MODEL_COPIED=true
    echo "✓ モデルファイルをコピーしました"
else
    # 利用可能なモデルを探す
    FIRST_MODEL=$(find "$PROJECT_DIR/ai/models" -name "*.gguf" 2>/dev/null | head -n 1)
    if [ -n "$FIRST_MODEL" ]; then
        MODEL_NAME=$(basename "$FIRST_MODEL")
        MODEL_SIZE=$(du -h "$FIRST_MODEL" | cut -f1)
        echo "モデルファイルをコピー中: $MODEL_NAME ($MODEL_SIZE)..."
        cp "$FIRST_MODEL" "$APP_MODELS/"
        MODEL_COPIED=true
        echo "✓ モデルファイルをコピーしました"
    else
        echo "⚠️  モデルファイルが見つかりませんでした"
        echo "   ユーザーが手動でモデルファイルを配置する必要があります"
    fi
fi

# メイン実行スクリプトの作成（バンドル内のバイナリを優先的に使用）
echo "[6/8] メイン実行スクリプトを作成中..."
cat > "$APP_MACOS/LFM2Server" << 'MAIN_EOF'
#!/usr/bin/env bash
# LFM2 Server メイン実行スクリプト（完全スタンドアロン版）

set -euo pipefail

# アプリケーションバンドル内のリソースパスを取得
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
RESOURCES_DIR="$APP_DIR/Contents/Resources"
BIN_DIR="$RESOURCES_DIR/bin"
MODELS_DIR="$RESOURCES_DIR/models"
LOGS_DIR="$RESOURCES_DIR/logs"

mkdir -p "$LOGS_DIR"

# ログファイル
LOG_FILE="$LOGS_DIR/server.log"

# モデルファイルの確認（バンドル内を優先）
MODEL_FILE=""
if [ -f "$MODELS_DIR/LFM2-8B-A1B-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-8B-A1B-Q4_K_M.gguf"
elif [ -f "$MODELS_DIR/LFM2-2.6B-Exp-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-2.6B-Exp-Q4_K_M.gguf"
elif [ -f "$MODELS_DIR/LFM2.5-1.2B-JP-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2.5-1.2B-JP-Q4_K_M.gguf"
elif [ -f "$MODELS_DIR/LFM2-1.2B-Q4_K_M.gguf" ]; then
    MODEL_FILE="$MODELS_DIR/LFM2-1.2B-Q4_K_M.gguf"
else
    # 利用可能なモデルを探す（バンドル内を優先）
    MODEL_FILE=$(find "$MODELS_DIR" -name "*.gguf" 2>/dev/null | head -n 1)
    
    # バンドル内になければ、外部の標準的な場所を探す
    if [ -z "$MODEL_FILE" ]; then
        if [ -f "$HOME/Desktop/LFM2Server/models/"*.gguf ]; then
            MODEL_FILE=$(ls "$HOME/Desktop/LFM2Server/models/"*.gguf | head -n 1)
        elif [ -f "$HOME/Documents/LFM2Server/models/"*.gguf ]; then
            MODEL_FILE=$(ls "$HOME/Documents/LFM2Server/models/"*.gguf | head -n 1)
        fi
    fi
fi

if [ -z "$MODEL_FILE" ] || [ ! -f "$MODEL_FILE" ]; then
    osascript << 'AS_EOF'
        display dialog "モデルファイルが見つかりません。

モデルファイルを以下のいずれかの場所に配置してください:
- アプリケーションバンドル内の Resources/models/
- ~/Desktop/LFM2Server/models/
- ~/Documents/LFM2Server/models/

または、Hugging Faceからモデルをダウンロードしてください:
https://huggingface.co/LiquidAI/LFM2-8B-A1B-GGUF
https://huggingface.co/LiquidAI/LFM2-2.6B-Exp-GGUF" buttons {"OK"} default button "OK" with icon caution
AS_EOF
    exit 1
fi

# llama-serverのパス（バンドル内を優先）
LLAMA_SERVER="$BIN_DIR/llama-server"
if [ ! -f "$LLAMA_SERVER" ] || [ ! -x "$LLAMA_SERVER" ]; then
    osascript << 'AS_EOF'
        display dialog "エラー: バンドル内のllama-serverが見つかりません。

これは配布パッケージの不具合です。開発者に連絡してください。" buttons {"OK"} default button "OK" with icon stop
AS_EOF
    exit 1
fi

# 環境変数の設定
export HOST="${HOST:-127.0.0.1}"
export PORT="${PORT:-8080}"
export CTX="${CTX:-8192}"
export NGL="${NGL:-999}"

# サーバー起動
echo "=== LFM2 Server 起動 ===" | tee -a "$LOG_FILE"
echo "モデル: $MODEL_FILE" | tee -a "$LOG_FILE"
echo "ホスト: $HOST" | tee -a "$LOG_FILE"
echo "ポート: $PORT" | tee -a "$LOG_FILE"
echo "開始時刻: $(date)" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 通知を表示
osascript << EOF
    display notification "LFM2 Serverを起動しています..." with title "LFM2 Server" subtitle "ポート: $PORT"
EOF

# サーバーを起動（ログに出力）
"$LLAMA_SERVER" \
    -m "$MODEL_FILE" \
    --host "$HOST" \
    --port "$PORT" \
    -c "$CTX" \
    -ngl "$NGL" \
    2>&1 | tee -a "$LOG_FILE"
MAIN_EOF

chmod +x "$APP_MACOS/LFM2Server"

# スクリプトファイルのコピー
echo "[7/8] 補助スクリプトをコピー中..."
cp "$PROJECT_DIR/ai/bin/test_lfm2_chat.sh" "$APP_BIN/" 2>/dev/null || true
chmod +x "$APP_BIN"/*.sh 2>/dev/null || true

# READMEの作成
echo "[8/8] READMEを作成中..."
cat > "$APP_RESOURCES/README.txt" << 'EOF'
LFM2 Server - 完全スタンドアロン版

=== 使い方 ===

このパッケージは完全にスタンドアロンです。追加のインストールは不要です。

1. LFM2Server.app をダブルクリックして起動してください
2. サーバーは http://localhost:8080 で起動します

=== モデルファイル ===

モデルファイルは既にバンドルに含まれています。
もし別のモデルを使用したい場合は、以下のいずれかの場所に配置してください:

- アプリケーションバンドル内の Resources/models/
- ~/Desktop/LFM2Server/models/
- ~/Documents/LFM2Server/models/

=== APP42との連携 ===

APP42アプリケーションで使用するには:

1. LFM2Server.app を起動
2. APP42の環境変数または設定で以下を指定:
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8080
3. APP42でモデルセレクターから "llamacpp" プロバイダーを選択

=== トラブルシューティング ===

- ポートが使用中の場合:
  環境変数 PORT=8081 を設定してからアプリを起動

- ログの確認:
  アプリケーションバンドル内の Resources/logs/server.log を確認

- モデルが見つからない場合:
  モデルファイルのパスを確認してください
EOF

echo ""
echo "✓ 完全スタンドアロン配布パッケージ作成完了！"
echo ""
echo "作成されたアプリ: $APP_BUNDLE"
echo ""

# パッケージサイズの表示
BUNDLE_SIZE=$(du -sh "$APP_BUNDLE" | cut -f1)
echo "パッケージサイズ: $BUNDLE_SIZE"
echo ""

if [ "$MODEL_COPIED" = true ]; then
    echo "✓ モデルファイルが含まれています"
else
    echo "⚠️  モデルファイルが含まれていません"
    echo "   ユーザーが手動でモデルファイルを配置する必要があります"
fi

echo ""
echo "次のステップ:"
echo "  1. アプリをテスト起動: open $APP_BUNDLE"
echo "  2. ZIPファイルを作成（オプション）: ./create_standalone_zip.sh"
echo "  3. DMGファイルを作成（オプション）: ./create_standalone_dmg.sh"
echo ""
echo "配布方法:"
echo "  このアプリをZIPファイルに圧縮して配布できます。"
echo "  ユーザーはZIPを解凍して、LFM2Server.appをダブルクリックするだけで起動できます。"
