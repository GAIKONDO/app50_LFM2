# 完全スタンドアロンパッケージ作成ガイド

## 概要

このガイドでは、**新たな環境でも、ダブルクリックするだけで起動できる**完全スタンドアロンなLFM2 Serverパッケージを作成する方法を説明します。

## 特徴

✅ **完全に独立**: すべての依存関係が含まれています  
✅ **簡単起動**: ダブルクリックするだけで起動  
✅ **追加インストール不要**: Homebrewやその他のツールは不要  
✅ **モデルファイル含む**: モデルファイルもバンドルに含まれます  

## パッケージ作成方法

### 方法1: ワンコマンドで作成（推奨）

```bash
cd /Users/gaikondo/Desktop/test-app/app50_LFM2
./dist/create_complete_package.sh
```

このコマンドを実行すると、以下が自動的に作成されます：
- 完全スタンドアロンアプリバンドル（.app）
- ZIP配布ファイル
- DMG配布ファイル

### 方法2: 個別に作成

#### ステップ1: 完全スタンドアロンバンドルの作成

```bash
cd /Users/gaikondo/Desktop/test-app/app50_LFM2
./dist/create_standalone_bundle.sh
```

これにより、以下が作成されます：
- `dist/LFM2Server.app` - すべての依存関係を含むアプリバンドル

#### ステップ2: ZIPファイルの作成（オプション）

```bash
./dist/create_standalone_zip.sh
```

これにより、以下が作成されます：
- `dist/LFM2Server_Standalone_v1.0.zip` - 配布用ZIPファイル

#### ステップ3: DMGファイルの作成（オプション）

```bash
./dist/create_standalone_dmg.sh
```

これにより、以下が作成されます：
- `dist/LFM2Server_Standalone_v1.0.dmg` - インストーラー形式のDMGファイル

## パッケージの内容

作成されるパッケージには以下が含まれます：

1. **llama.cppバイナリ**
   - `llama-server` - HTTPサーバー
   - `llama-cli` - コマンドラインインターフェース（オプション）

2. **依存ライブラリ**
   - 必要なすべての動的ライブラリ

3. **モデルファイル**
   - `ai/models/` フォルダ内のモデルファイル（.gguf）

4. **起動スクリプト**
   - 自動的にモデルを検出して起動

## 配布方法

### ZIPファイルで配布する場合

1. `LFM2Server_Standalone_v1.0.zip` を配布
2. ユーザーはZIPを解凍
3. `LFM2Server.app` をダブルクリックして起動

### DMGファイルで配布する場合

1. `LFM2Server_Standalone_v1.0.dmg` を配布
2. ユーザーはDMGをダブルクリックしてマウント
3. `LFM2Server.app` をApplicationsフォルダにドラッグ&ドロップ
4. Applicationsフォルダから起動

## ユーザー向け使用方法

### 起動方法

1. `LFM2Server.app` をダブルクリック
2. サーバーが自動的に起動します
3. ブラウザで `http://localhost:8080` にアクセスして確認できます

### 停止方法

- メニューバーのアイコンから終了
- または、ターミナルで `Ctrl+C`

### APP42との連携

1. `LFM2Server.app` を起動
2. APP42の `.env.local` に以下を追加:
   ```bash
   NEXT_PUBLIC_LLAMA_CPP_API_URL=http://localhost:8080
   ```
3. APP42でモデルセレクターから `llamacpp` を選択

## トラブルシューティング

### ポートが使用中の場合

環境変数でポートを変更:

```bash
PORT=8081 open -a LFM2Server
```

### ログの確認

アプリを右クリック > 「パッケージの内容を表示」  
`Contents/Resources/logs/server.log` を確認

### モデルが見つからない場合

モデルファイルを以下のいずれかの場所に配置:
- アプリケーションバンドル内の `Resources/models/`
- `~/Desktop/LFM2Server/models/`
- `~/Documents/LFM2Server/models/`

## パッケージサイズ

パッケージサイズは含まれるモデルファイルによって異なります：

- **LFM2-8B-A1B-Q4_K_M.gguf を含む場合**: 約5-6GB
- **LFM2-2.6B-Exp-Q4_K_M.gguf を含む場合**: 約2GB
- **LFM2.5-1.2B-JP-Q4_K_M.gguf を含む場合**: 約1GB

## 注意事項

1. **初回起動時のセキュリティ警告**
   - macOSのセキュリティ機能により警告が表示される場合があります
   - システム環境設定 > セキュリティとプライバシーで許可
   - または、アプリを右クリック > 開く

2. **コード署名**
   - 配布前にコード署名を行うと、セキュリティ警告を回避できます
   - 開発者IDが必要です

3. **モデルファイルのサイズ**
   - モデルファイルが大きいため、ZIP/DMGファイルのサイズも大きくなります
   - 転送に時間がかかる場合があります

## 次のステップ

パッケージ作成後：

1. テスト起動を確認
2. 別のMacで動作確認（可能であれば）
3. ユーザー向けドキュメントを提供
4. 配布
