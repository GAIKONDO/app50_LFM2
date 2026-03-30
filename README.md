# LFM2（Liquid AI）セットアップガイド

## 最新モデル情報

**2025年1月時点の最新情報:**

- **LFM2.5-1.2B-Instruct**: 高性能Instructモデル（1.2Bパラメータ、指示に従った応答に最適化）
- **LFM2.5-1.2B-JP**: 日本語特化モデル（1.2Bパラメータ、日本語テキスト生成に最適化）⭐日本語推奨
- **LFM2-2.6B-Exp**: 2025年12月26日発表（最新・実験版）
- **LFM2-8B-A1B**: 2025年10月リリース（高性能MoEモデル、8.3Bパラメータ、1.5B活性化）
- **LFM2-1.2B**: 安定版（推奨：速くて賢いバランス）

## クイックスタート

### 1. セットアップスクリプトの実行

```bash
cd /Users/gaikondo/Desktop/test-app/app50_LFM2
./ai/bin/setup_lfm2.sh
```

**注意**: Homebrewの権限エラーが出た場合は、以下を実行してください:
```bash
sudo chown -R $(whoami) /opt/homebrew/Cellar
```

### 2. モデルのダウンロード

**✅ 確認済みリポジトリ**: [LiquidAI/LFM2-2.6B-Exp-GGUF](https://huggingface.co/LiquidAI/LFM2-2.6B-Exp-GGUF)

このリポジトリには複数の量子化バージョンのGGUFファイルが含まれています:
- **Q4_K_M**: 1.64 GB（推奨・バランス型）
- Q4_0: 1.56 GB（最小サイズ）
- Q5_K_M: 1.92 GB（高品質）
- Q6_K: 2.22 GB（より高品質）
- Q8_0: 2.88 GB（高精度）
- F16: 5.41 GB（最高品質）

#### ダウンロード方法

**方法1: ダウンロードスクリプトを使用（推奨）**

```bash
./ai/bin/download_lfm2_model.sh
# 選択: 3 (LFM2-2.6B-Exp-Q4_K_M)
```

**方法2: huggingface-cliでダウンロード**

```bash
huggingface-cli download LiquidAI/LFM2-2.6B-Exp-GGUF \
  --local-dir ./ai/models \
  --include "*Q4_K_M*.gguf"
```

**方法3: ブラウザで手動ダウンロード**

1. https://huggingface.co/LiquidAI/LFM2-2.6B-Exp-GGUF を開く
2. "Files and versions" タブを開く
3. `*Q4_K_M*.gguf` ファイルをダウンロード
4. ダウンロード後:
```bash
mv ~/Downloads/*.gguf ./ai/models/
```

詳細は `QUICK_START.md` を参照してください。

#### ダウンロードスクリプト（試用可能）

```bash
./ai/bin/download_lfm2_model.sh
```

**確認済みリポジトリ**:
- **LFM2.5-1.2B-JP-GGUF**: [LiquidAI/LFM2.5-1.2B-JP-GGUF](https://huggingface.co/LiquidAI/LFM2.5-1.2B-JP-GGUF) - 日本語特化モデル ⭐日本語推奨
- **LFM2.5-1.2B-Instruct-GGUF**: [LiquidAI/LFM2.5-1.2B-Instruct-GGUF](https://huggingface.co/LiquidAI/LFM2.5-1.2B-Instruct-GGUF) - 高性能Instructモデル（1.2Bパラメータ）
- **LFM2-2.6B-Exp-GGUF**: [LiquidAI/LFM2-2.6B-Exp-GGUF](https://huggingface.co/LiquidAI/LFM2-2.6B-Exp-GGUF) - 最新実験版（推奨）
- **LFM2-8B-A1B-GGUF**: [LiquidAI/LFM2-8B-A1B-GGUF](https://huggingface.co/LiquidAI/LFM2-8B-A1B-GGUF) - 高性能MoEモデル

**注意**: 
- ✅ **確認済み**: llama.cppバージョン7600は`lfm2moe`をサポートしています（6709で追加）
- LFM2-8B-A1BはMoEモデルですが、現在のバージョンで問題なく使用可能です
- 詳細は `MOE_SUPPORT_CHECK.md` を参照
- 初回はLFM2-2.6B-Exp-GGUFでの動作確認を推奨（サイズが小さいため）

詳細は `QUICK_START.md` を参照してください。

### 3. CLIで動作確認

**重要**: ダウンロード後、実際のファイル名を確認してください。

```bash
# ダウンロードされたファイルを確認
ls -lh ./ai/models/

# 実際のファイル名で実行（例: LFM2-8B-A1B-Q4_K_M.gguf）
llama-cli \
  -m ./ai/models/LFM2-8B-A1B-Q4_K_M.gguf \
  -ngl 999 \
  -c 8192 \
  -p "日本語で、LFM2の特徴を一文で。"
```

対話モード:
```bash
llama-cli \
  -m ./ai/models/LFM2-8B-A1B-Q4_K_M.gguf \
  -ngl 999 \
  -c 8192 \
  -i
```

**注意**: ファイル名は `-GGUF-` が含まれない場合があります（例: `LFM2-8B-A1B-Q4_K_M.gguf`）

### 4. HTTPサーバーの起動

```bash
./ai/bin/run_lfm2_server.sh
```

または、特定のモデルを指定（実際のファイル名を確認してから）:
```bash
# まずファイル名を確認
ls -lh ./ai/models/

# 実際のファイル名で実行（例: LFM2-8B-A1B-Q4_K_M.gguf）
./ai/bin/run_lfm2_server.sh ./ai/models/LFM2-8B-A1B-Q4_K_M.gguf
```

### 5. サーバーのテスト

別ターミナルで:
```bash
./ai/bin/test_lfm2_chat.sh "YAMLを一文で説明して。"
```

または、curlで直接:
```bash
curl http://127.0.0.1:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "lfm2",
    "messages": [
      {"role":"system","content":"You are a concise assistant."},
      {"role":"user","content":"JSONで、LFM2の強みを3つ返して"}
    ],
    "temperature": 0.2
  }'
```

## ディレクトリ構造

```
app50_LFM2/
├── ai/
│   ├── models/      # GGUFモデルファイル
│   ├── bin/         # スクリプト
│   │   ├── setup_lfm2.sh
│   │   ├── download_lfm2_model.sh  # モデルダウンロード
│   │   ├── run_lfm2_server.sh      # サーバー起動
│   │   └── test_lfm2_chat.sh        # テスト用クライアント
│   └── logs/        # ログ（任意）
├── dist/            # 配布用ファイル
│   ├── create_app_bundle.sh    # アプリバンドル作成
│   ├── create_dmg.sh           # DMG作成
│   ├── bundle_llama_binary.sh  # バイナリバンドル
│   ├── quick_start.sh          # クイックスタート
│   ├── DISTRIBUTION_README.md  # 配布ガイド
│   └── APP42_INTEGRATION.md    # APP42連携ガイド
├── README.md
└── SETUP_STEPS.md
```

## 他のMacへの配布

このアプリを他のMacユーザーに配布するには、macOSアプリケーションバンドル（.app）を作成します。

### 配布パッケージの作成

```bash
cd /Users/gaikondo/Desktop/test-app/app50_LFM2
./dist/quick_start.sh
```

または、個別に実行:

```bash
# 1. アプリケーションバンドルの作成
./dist/create_app_bundle.sh

# 2. llama.cppバイナリのバンドル（オプション）
./dist/bundle_llama_binary.sh

# 3. DMGファイルの作成（オプション）
./dist/create_dmg.sh
```

詳細は `dist/DISTRIBUTION_README.md` を参照してください。

### APP42との連携

APP42アプリケーションでLFM2 Serverを使用する方法は、`dist/APP42_INTEGRATION.md` を参照してください。

**クイックセットアップ**:

1. LFM2 Serverを起動（`LFM2Server.app` または `./ai/bin/run_lfm2_server.sh`）
2. APP42の `.env.local` に以下を追加:
   ```bash
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8080
   ```
3. APP42で `llamacpp` プロバイダーを選択

## トラブルシューティング

### Homebrewの権限エラー
```bash
sudo chown -R $(whoami) /opt/homebrew/Cellar
```

### ポートが使用中
```bash
lsof -i :8080
PORT=8081 ./ai/bin/run_lfm2_server.sh
```

### モデルが見つからない
```bash
ls -lh ./ai/models/
```

### GPUが効いていない（遅い）
- `-ngl 999` が指定されているか確認
- Apple Silicon（M1/M2/M3）であることを確認

## 参考リンク

- [Liquid AI - Hugging Face](https://huggingface.co/liquid-ai)
- [llama.cpp公式](https://github.com/ggerganov/llama.cpp)

