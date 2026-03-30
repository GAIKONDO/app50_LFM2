# トラブルシューティングガイド

## ファイル名の問題

### 問題: "failed to open GGUF file" エラー

**原因**: スクリプトが探しているファイル名と実際のファイル名が異なる

**解決方法**:

1. **実際のファイル名を確認**
   ```bash
   ls -lh ./ai/models/
   ```

2. **正しいファイル名で実行**
   ```bash
   # 例: 実際のファイル名が LFM2-8B-A1B-Q4_K_M.gguf の場合
   ./ai/bin/run_lfm2_server.sh ./ai/models/LFM2-8B-A1B-Q4_K_M.gguf
   ```

3. **ファイル名のパターン**
   - ✅ 正しい: `LFM2-8B-A1B-Q4_K_M.gguf`
   - ❌ 間違い: `LFM2-8B-A1B-GGUF-Q4_K_M.gguf` （-GGUF-が含まれている）

詳細は `FILENAME_NOTE.md` を参照してください。

## モデルロードエラー

### 問題: "error loading model: vector" エラー

**考えられる原因**:
1. ファイルが不完全にダウンロードされている
2. ファイルが破損している
3. llama.cppのバージョンが古い

**解決方法**:

1. **ファイルの整合性を確認**
   ```bash
   # ファイルサイズを確認（4.7GB程度であることを確認）
   ls -lh ./ai/models/LFM2-8B-A1B-Q4_K_M.gguf
   
   # ファイルタイプを確認
   file ./ai/models/LFM2-8B-A1B-Q4_K_M.gguf
   ```

2. **再ダウンロード**
   ```bash
   # 古いファイルを削除
   rm ./ai/models/LFM2-8B-A1B-Q4_K_M.gguf
   
   # 再ダウンロード
   ./ai/bin/download_lfm2_model.sh
   # 選択: 2 (LFM2-8B-A1B-Q4_K_M)
   ```

3. **llama.cppのバージョン確認**
   ```bash
   llama-cli --version
   # バージョン7600以上であることを確認
   ```

## サーバー起動の問題

### 問題: ポートが使用中

```bash
# ポート8080が使用中か確認
lsof -i :8080

# 別のポートで起動
PORT=8081 ./ai/bin/run_lfm2_server.sh ./ai/models/LFM2-8B-A1B-Q4_K_M.gguf
```

### 問題: GPUが検出されない

```bash
# Metal/GPUの初期化メッセージを確認
# 以下のようなメッセージが表示されることを確認:
# ggml_metal_device_init: GPU name: Apple M3 Pro
```

## よくある質問

### Q: ファイル名に -GGUF- が含まれていないのは正常ですか？

A: はい、正常です。リポジトリ名に `-GGUF` が含まれていても、実際のファイル名には含まれない場合があります。

### Q: モデルがロードできない

A: 以下を確認してください:
1. ファイルが完全にダウンロードされているか（サイズを確認）
2. llama.cppのバージョンが7600以上か
3. ファイル名が正しいか

### Q: MoEモデルが動作しない

A: llama.cppバージョン7600は`lfm2moe`をサポートしています。詳細は `MOE_SUPPORT_CHECK.md` を参照してください。

