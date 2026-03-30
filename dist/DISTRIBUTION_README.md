# LFM2 Server 配布ガイド

このガイドでは、LFM2 Serverを他のMacユーザーに配布する方法を説明します。

## 配布形式

LFM2 Serverは以下の形式で配布できます：

1. **macOSアプリケーションバンドル（.app）** - 推奨
2. **DMGファイル** - インストーラー形式
3. **ZIPファイル** - シンプルな配布形式

## 配布パッケージの作成手順

### ステップ1: アプリケーションバンドルの作成

```bash
cd /Users/gaikondo/Desktop/test-app/app50_LFM2
./dist/create_app_bundle.sh
```

これにより、`dist/LFM2Server.app` が作成されます。

### ステップ2: llama.cppバイナリのバンドル（オプション）

システムのllama-serverをバンドルに含める場合：

```bash
./dist/bundle_llama_binary.sh
```

**注意**: バイナリをバンドルしない場合、ユーザーはHomebrewでllama.cppをインストールする必要があります。

### ステップ3: DMGファイルの作成（オプション）

インストーラー形式で配布する場合：

```bash
./dist/create_dmg.sh
```

これにより、`dist/LFM2Server_v1.0.dmg` が作成されます。

## 配布パッケージの内容

### アプリケーションバンドル（.app）の構造

```
LFM2Server.app/
├── Contents/
│   ├── Info.plist          # アプリ情報
│   ├── MacOS/
│   │   └── LFM2Server      # メイン実行スクリプト
│   └── Resources/
│       ├── bin/            # スクリプトとバイナリ（オプション）
│       ├── models/         # モデルファイル（オプション）
│       ├── logs/           # ログファイル
│       └── README.txt      # セットアップガイド
```

## ユーザー向けセットアップ手順

### 1. アプリのインストール

**DMGファイルの場合:**
1. DMGファイルをダブルクリックしてマウント
2. LFM2Server.appをApplicationsフォルダにドラッグ
3. アプリを起動（初回はセキュリティ警告が出る場合があります）

**ZIPファイルの場合:**
1. ZIPファイルを解凍
2. LFM2Server.appをApplicationsフォルダにコピー
3. アプリを起動

### 2. モデルファイルの配置

モデルファイル（.gguf）を以下のいずれかの場所に配置してください：

- `~/Desktop/LFM2Server/models/`
- `~/Documents/LFM2Server/models/`
- アプリケーションバンドル内の `Resources/models/`

**モデルのダウンロード方法:**

1. Hugging Faceからダウンロード:
   - https://huggingface.co/LiquidAI/LFM2-8B-A1B-GGUF
   - https://huggingface.co/LiquidAI/LFM2-2.6B-Exp-GGUF

2. 推奨モデル: `LFM2-8B-A1B-Q4_K_M.gguf` (約5GB)

### 3. llama.cppのインストール（バイナリをバンドルしていない場合）

Homebrewでインストール:

```bash
brew install llama.cpp
```

### 4. アプリの起動

LFM2Server.appをダブルクリックして起動します。

サーバーは `http://localhost:8080` で起動します。

## APP42との連携

### ステップ1: LFM2 Serverの起動

LFM2Server.appを起動して、サーバーが `http://localhost:8080` で動作していることを確認します。

### ステップ2: APP42の設定

APP42アプリケーションの環境変数または設定で以下を指定：

```bash
NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8080
```

または、`.env.local` ファイルに追加：

```bash
NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8080
```

### ステップ3: モデルの選択

APP42のモデルセレクターで `llamacpp` プロバイダーを選択します。

## トラブルシューティング

### ポートが使用中

環境変数でポートを変更：

```bash
export PORT=8081
# その後、アプリを起動
```

または、アプリの起動前にターミナルで：

```bash
PORT=8081 open -a LFM2Server
```

### モデルが見つからない

1. モデルファイルのパスを確認
2. ファイル名が正しいか確認（.gguf拡張子）
3. ファイルの読み取り権限を確認

### llama-serverが見つからない

1. Homebrewでインストール: `brew install llama.cpp`
2. パスを確認: `which llama-server`
3. アプリケーションバンドル内のバイナリを使用（バンドルした場合）

### ログの確認

ログファイルは以下の場所に保存されます：

- `~/Library/Logs/LFM2Server/server.log`
- アプリケーションバンドル内の `Resources/logs/server.log`

## 配布時の注意事項

### モデルファイルのサイズ

- LFM2-8B-A1B-Q4_K_M.gguf: 約5GB
- LFM2-2.6B-Exp-Q4_K_M.gguf: 約1.6GB

モデルファイルを含めると配布サイズが大きくなります。必要に応じて、モデルファイルは別途ダウンロードしてもらうことを推奨します。

### セキュリティ警告

初回起動時、macOSのセキュリティ機能により警告が表示される場合があります。これは、アプリが未署名であるためです。

**対処方法:**
1. システム環境設定 > セキュリティとプライバシーで許可
2. または、アプリを右クリック > 開く

### コード署名（オプション）

配布前にコード署名を行うと、セキュリティ警告を回避できます：

```bash
codesign --deep --force --verify --verbose --sign "Developer ID Application: Your Name" LFM2Server.app
```

## 配布チェックリスト

- [ ] アプリケーションバンドルが正常に作成されている
- [ ] モデルファイルの配置方法をドキュメント化
- [ ] README.txtが含まれている
- [ ] テスト起動が成功する
- [ ] APP42との連携が正常に動作する
- [ ] ログファイルが正しく生成される
- [ ] エラーメッセージが適切に表示される

## 次のステップ

配布準備が完了したら：

1. DMGファイルまたはZIPファイルを作成
2. ユーザー向けのセットアップガイドを提供
3. APP42との連携手順を共有
4. トラブルシューティング情報を提供

