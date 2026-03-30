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
