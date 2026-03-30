# APP42との連携ガイド

このガイドでは、LFM2 ServerをAPP42アプリケーションで使用する方法を説明します。

## 前提条件

- LFM2 Serverが起動していること
- APP42アプリケーションがインストールされていること
- モデルファイル（.gguf）が配置されていること

## 連携手順

### ステップ1: LFM2 Serverの起動

#### 方法A: アプリケーションバンドルから起動

1. `LFM2Server.app` をダブルクリック
2. サーバーが `http://localhost:8080` で起動することを確認

#### 方法B: コマンドラインから起動

```bash
cd /path/to/app50_LFM2
./ai/bin/run_lfm2_server.sh ./ai/models/LFM2-8B-A1B-Q4_K_M.gguf
```

### ステップ2: サーバーの動作確認

別のターミナルで以下を実行して、サーバーが正常に動作していることを確認：

```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "lfm2",
    "messages": [{"role": "user", "content": "テスト"}],
    "temperature": 0.7
  }'
```

正常に動作していれば、JSON形式の応答が返ってきます。

### ステップ3: APP42の設定

#### 3.1 環境変数の設定

APP42アプリケーションのルートディレクトリに `.env.local` ファイルを作成（または既存のファイルに追加）：

```bash
# LFM2 ServerのAPI URL
NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8080
```

**注意**: ポートが異なる場合は、適宜変更してください（例: `http://localhost:8081`）。

#### 3.2 アプリケーションの再起動

環境変数を変更した場合は、APP42アプリケーションを再起動してください：

```bash
# Next.jsアプリの場合
npm run dev
# または
yarn dev
```

### ステップ4: モデルの選択

APP42アプリケーション内で：

1. モデルセレクターを開く
2. `llamacpp` プロバイダーを選択
3. モデル名として `LFM2-8B-A1B` または任意の名前を入力

## 動作確認

### 基本的なチャット

APP42のチャット機能でメッセージを送信し、正常に応答が返ってくることを確認してください。

### ストリーミング

ストリーミングモードが有効な場合、トークンが順次表示されることを確認してください。

## トラブルシューティング

### 問題1: サーバーに接続できない

**エラーメッセージ**: `LlamaCpp Serverに接続できませんでした`

**解決方法**:

1. LFM2 Serverが起動しているか確認:
   ```bash
   lsof -i :8080
   ```

2. API URLが正しいか確認:
   ```bash
   # .env.localファイルを確認
   cat .env.local | grep LLAMA_CPP_API_URL
   ```

3. ポートが異なる場合は環境変数を更新:
   ```bash
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8081
   ```

### 問題2: モデルが見つからない

**エラーメッセージ**: `モデルが見つかりません`

**解決方法**:

1. モデルファイルが正しい場所に配置されているか確認
2. モデル設定が正しいか確認
3. モデルIDが一致しているか確認

### 問題3: ストリーミングが動作しない

**解決方法**:

1. `LlamaCppServerProvider` の `supportsStreaming` が `true` であることを確認
2. ストリーミングオプションが正しく設定されているか確認
3. サーバー側のストリーミングサポートを確認

### 問題4: ポートが使用中

**エラーメッセージ**: `Address already in use`

**解決方法**:

1. 既存のプロセスを確認:
   ```bash
   lsof -i :8080
   ```

2. 既存のプロセスを終了:
   ```bash
   kill -9 <PID>
   ```

3. または、別のポートを使用:
   ```bash
   PORT=8081 ./ai/bin/run_lfm2_server.sh
   ```
   そして、APP42の環境変数も更新:
   ```bash
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8081
   ```

## 高度な設定

### カスタムポートの使用

デフォルトのポート8080が使用できない場合：

1. LFM2 Serverを別のポートで起動:
   ```bash
   PORT=8081 ./ai/bin/run_lfm2_server.sh
   ```

2. APP42の環境変数を更新:
   ```bash
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8081
   ```

### リモートサーバーの使用

LFM2 Serverが別のマシンで動作している場合：

1. サーバーのIPアドレスを確認
2. ファイアウォール設定を確認（ポート8080が開いていること）
3. APP42の環境変数を更新:
   ```bash
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://192.168.1.100:8080
   ```

**注意**: セキュリティ上の理由から、本番環境ではHTTPSを使用することを推奨します。

### 複数モデルの切り替え

複数のモデルファイルがある場合：

1. 使用するモデルを指定してサーバーを起動:
   ```bash
   ./ai/bin/run_lfm2_server.sh ./ai/models/LFM2-2.6B-Exp-Q4_K_M.gguf
   ```

2. APP42でモデル名を変更（必要に応じて）

## パフォーマンス最適化

### GPUアクセラレーション

Apple Silicon（M1/M2/M3）を使用している場合、GPUアクセラレーションが自動的に有効になります。

確認方法:
- サーバーのログで `Metal` が表示されていることを確認

### コンテキストサイズの調整

デフォルトのコンテキストサイズ（8192）を変更する場合：

```bash
CTX=4096 ./ai/bin/run_lfm2_server.sh
```

## 参考情報

- [LFM2統合実装ガイド](../INTEGRATION_GUIDE.md)
- [LFM2統合実装可能性検討](../INTEGRATION_FEASIBILITY.md)
- [llama.cpp公式ドキュメント](https://github.com/ggerganov/llama.cpp)

