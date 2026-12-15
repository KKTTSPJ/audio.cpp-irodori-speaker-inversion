Voice library (voice_dir in server_config.json)
================================================

Put reference voices here and select them by file name (without extension):

  name.wav                  reference audio (a few seconds to about 30 s of one speaker)
  name.speaker.safetensors  Irodori-TTS Speaker Inversion embedding (this fork)

API request:  {"model": "irodori-tts", "input": "...", "voice": "name"}
Test:         test_tts.bat "text" name

If both name.speaker.safetensors and name.wav exist, the embedding is used.
Irodori-TTS v5 (v0.9.8 packages and later) takes the same files. An embedding
made for v4 loads with v5, but it was trained for v4's model, so the voice may
not match; make one for v5 for a faithful voice.
The WebUI lists both under "Configured voices" (v0.8.2-r4 and later; r3 lists
only the .wav files). In v0.9.0 to v0.9.2 packages, WebUI model management
("ui_management": true in server_config.json) hides them from the WebUI; the
names here still work through the API and test_tts.bat. v0.9.2-r2 and later
packages list them with model management on as well, once a model is selected.
Note: if no file matches the name (for example a typo), the server does not
report an error and generates without a reference. test_tts.bat checks the name.

------------------------------------------------------------------------
参照音声を置くフォルダです。拡張子を除いたファイル名で指定します。
  name.wav                  参照音声（1 人の話者、数秒〜30 秒程度）
  name.speaker.safetensors  Irodori-TTS の Speaker Inversion 埋め込み（このフォーク）
同じ名前の両方がある場合は埋め込みが使われます。WebUI の声の一覧（Configured voices）
には両方が表示されます（v0.8.2-r4 以降。r3 では .wav だけ）。v0.9.0〜v0.9.2 の
パッケージでは、WebUI のモデル管理を有効にすると（server_config.json の
"ui_management": true）一覧には表示されなくなりますが、ここの名前は API と test_tts.bat
でそのまま使えます。v0.9.2-r2 以降のパッケージでは、モデル管理が有効でもモデルを選べば
表示されます。
注意: 名前に合うファイルが無い場合（打ち間違いなど）、サーバーはエラーにせず参照なしで
生成します。test_tts.bat は名前を事前に確認します。
