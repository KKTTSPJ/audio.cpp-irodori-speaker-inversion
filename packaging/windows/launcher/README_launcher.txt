audio.cpp - Irodori-TTS Speaker Inversion fork - launcher for Windows
=====================================================================

Scripts that start audiocpp_server.exe with Irodori-TTS and its WebUI without
writing a config by hand. Unofficial; see README.txt of the binary package and
https://github.com/KKTTSPJ/audio.cpp-irodori-speaker-inversion

Quick start
-----------
1. Extract the binary package (cpu-avx2, or cuda12.8 + cudart) into a folder,
   then extract this launcher zip into the SAME folder. Use a path with ASCII
   characters only, for example C:\audiocpp.
2. Run download_model.bat
     Shows the models it can download (see "Models" below). Press Enter for the
     default, Irodori-TTS v4.1 Small (GGUF Q8_0, about 1.3 GB), or type numbers
     such as 1,6. Files come from Hugging Face (mostly
     huggingface.co/audio-cpp/audio.cpp-gguf) into models\ and their SHA256 is
     checked. Run it again to resume an interrupted download or to add models.
3. Run start_server.bat
     Creates server_config.json on the first run, starts the server in that window
     and opens the WebUI (http://127.0.0.1:8090/) once the server is ready.
     Close the window or press Ctrl+C to stop the server.
4. Optional: with the server running, run test_tts.bat to write test.wav.

Windows may show a SmartScreen warning for downloaded files. If the scripts do
not run, open the zip file's Properties and tick "Unblock" before extracting.

Files
-----
  start_server.bat      start the server (options: -NoBrowser, -Port <n> for the first run)
  download_model.bat    download models (options: -List, -Model 1,6, -Yes, -AcceptLicense)
  convert_model.bat     make the Irodori-TTS models that have no download: v5 Small,
                        v5 Small MF and v4 Large (see below; options: -List,
                        -Model v5-small / v5-small-mf / v4-large, -Type 1  or
                        -Type q8_0,q4_k, -Yes, -AcceptLicense, -DeleteSource)
  convert_v4_large.bat  the same as convert_model.bat -Model v4-large
  test_tts.bat         test request: test_tts.bat ["text"] [voice] [-Model <id>]
                        [-Style "style caption" (v5 only)]
  voices\               reference voices (.wav) and Speaker Inversion embeddings
                        (.speaker.safetensors); see voices\README.txt
  scripts\              the PowerShell scripts called by the .bat files
                        (scripts\models.ps1 lists the models)
  sources\              made by convert_model.bat: the original files it converts

Models
------
download_model.bat offers these. "id" is the name to use as "model" in API
requests and the name shown in the WebUI.

  Text to speech (Irodori-TTS; WebUI: Text to speech tab)
     1  Irodori-TTS v4.1 Small Q8_0 (default)   id irodori-tts
     2  Irodori-TTS v4.1 Small MeanFlow Q8_0    id irodori-tts-mf
     3  Irodori-TTS v4.1 Anime Q8_0             id irodori-tts-anime
     4  Irodori-TTS 500M v3 Q8_0                id irodori-tts-v3-500m
     5  Irodori-TTS 600M v3 VoiceDesign Q8_0    id irodori-tts-v3-vdesign (WebUI: Voice design tab)
  Speech recognition (WebUI: ASR / Transcription tab)
     6  Qwen3-ASR 0.6B Q8_0                     id qwen3-asr
     7  Qwen3-ASR 1.7B Q8_0                     id qwen3-asr-1.7b
     8  CrisperWhisper 2.0 Large Q8_0           id crisperwhisper
  Voice conversion (WebUI: Voice conversion tab)
     9  MeanVC2 F32                             id meanvc2
    10  Seed-VC Q8_0                            id seed-vc
    11  MioCodec 25Hz 44.1kHz v2 Q8_0           id miocodec

Irodori-TTS v4.1 Small MeanFlow is distilled from v4.1 Small to generate in
4 sampling steps (its default) instead of 40, so it is faster. The same voices
work with it. "num_inference_steps" in a request applies to it too: leave it
out, or a value meant for the other models (such as 40 or 48) sets its steps.

The WebUI names models after upstream's catalog. Irodori-TTS v4.1 MeanFlow and
Anime are kept in folders of their own (models\Irodori-TTS-v4.1-Small-MF-GGUF,
models\Irodori-TTS-v4.1-Anime-GGUF) so that they do not show under the name of
v4.1 Small; the WebUI shows them as "Irodori-TTS (irodori-tts-mf)" and
"Irodori-TTS (irodori-tts-anime)".

Irodori-TTS v5 Small and v5 Small MF (convert_model.bat)
  Irodori-TTS v5 (MIT, with the same ethical restrictions) has no GGUF to
  download yet. convert_model.bat downloads the original checkpoint
  (huggingface.co/Aratako/Irodori-TTS-v5-Small or -v5-Small-MF, 4.8 GB each)
  and the DACVAE codec (0.4 GB, shared with v4 Large) into sources\ and converts
  them with audiocpp_gguf.exe, in about a minute per type:
     v5 Small                                  v5 Small MF
     Q8_0 (default) 1.92 GB  id irodori-tts-v5     1.93 GB  id irodori-tts-v5-mf
     Q6_K           1.69 GB  id irodori-tts-v5-q6_k   1.70 GB  id irodori-tts-v5-mf-q6_k
     Q5_K           1.57 GB  id irodori-tts-v5-q5_k   1.58 GB  id irodori-tts-v5-mf-q5_k
     Q4_K           1.45 GB  id irodori-tts-v5-q4_k   1.46 GB  id irodori-tts-v5-mf-q4_k
  (folders models\Irodori-TTS-v5-Small-GGUF, ...-GGUF-q6_k and so on; the
  k-quant files stay large because the codec and some weights remain 8-bit).
  It needs a v0.9.8 or later binary package. v5 differs from v4:
  - Text can carry tags: free-form [...] tags for delivery and sounds
    ([calm, measured narration], [laughs]) and scoped tags such as
    <whisper>...</whisper>. Without any tag the reading tends to be flat.
  - The voice comes from one source: a reference WAV, a Speaker Inversion
    embedding, or a voice caption ("instructions" in the API). A style caption
    (request option "style_instruct"; test_tts.bat -Style) combines with any of
    them. Emojis are no longer control tokens.
  - v5 Small MF generates in 4 steps instead of 40 and does not take a voice
    caption (the request is rejected).
  - Up to 60 s per request; longer text is split by "text_chunk_size".
  Speaker Inversion embeddings made for v4 load with v5 (same size) but were
  trained for v4's model; make new ones for v5 for a faithful voice.

Irodori-TTS v4 Large (convert_model.bat -Model v4-large, or convert_v4_large.bat)
  The largest Irodori-TTS (3.3B parameters, against 0.6B of v4.1 Small) has no
  GGUF to download: its text and caption encoder is derived from Google's
  T5Gemma 2, so the Gemma Terms of Use apply to it and to files made from it.
  convert_model.bat downloads the original checkpoint
  (huggingface.co/Aratako/Irodori-TTS-v4-Large) and the DACVAE codec
  (Aratako/Semantic-DACVAE-Japanese-32dim), about 13.6 GB, into sources\,
  shows the terms (type "agree", or pass -AcceptLicense), and converts them
  with audiocpp_gguf.exe into one or more of these types:
     1  Q8_0 (default)  4.24 GB  id irodori-tts-v4-large       models\Irodori-TTS-v4-Large-GGUF
     2  Q6_K            3.63 GB  id irodori-tts-v4-large-q6_k  models\Irodori-TTS-v4-Large-GGUF-q6_k
     3  Q5_K            3.30 GB  id irodori-tts-v4-large-q5_k  models\Irodori-TTS-v4-Large-GGUF-q5_k
     4  Q4_K            2.98 GB  id irodori-tts-v4-large-q4_k  models\Irodori-TTS-v4-Large-GGUF-q4_k
  It needs a binary package that includes audiocpp_gguf.exe (packages up to
  v0.9.3 do not, and cannot run v4 Large either), about 20 GB of free disk
  space and about 4 GB of free memory; each type takes a few minutes (Q4_K:
  1.5 min on a PC with an NVMe SSD, mostly reading the 13 GB checkpoint). At the end
  it asks whether to delete sources\ (keep it to make another type later).
  start_server.bat then adds the model like a downloaded one. Its first
  request loads it, which can take up to a minute; later requests are quick
  (a 4 s line in about 1.5 s on an RTX 5060 Ti). With the memory
  settings below, v4 Large uses about 5 GB of GPU memory with Q8_0 and about
  4 GB with Q4_K. All four types sounded fine in our listening tests; Q4_K and
  Q5_K may deliver a voice-design caption a little differently. If you share a
  converted file, the Gemma Terms of Use apply to that as well.

Each model keeps the license of its original release; download_model.bat shows
it before downloading. Note especially:
  - Irodori-TTS: MIT with ethical restrictions (no voice cloning without consent,
    no deepfakes); v5 Small and v5 Small MF too. The same applies to voice
    conversion. v4 Large: the Gemma
    Terms of Use and Prohibited Use Policy, and the same ethical restrictions.
  - CrisperWhisper 2.0: the model AND its transcripts are for NON-COMMERCIAL use
    only. download_model.bat asks you to type "agree" (or pass -AcceptLicense).
  - Seed-VC: GPL-3.0. Qwen3-ASR and MeanVC2: Apache-2.0. MioCodec: MIT.

Speech recognition takes WAV files at any sample rate. CrisperWhisper relies on
soxr.dll (in the binary packages from v0.9.2 on) to resample to 16 kHz; with an
older package it accepts 16 kHz audio only.

Voice conversion returns audio at the model's own sample rate: MioCodec
44.1 kHz, Seed-VC 22.05 kHz, MeanVC2 16 kHz.

Apart from those two, the files are stored where upstream's model manager
stores the same packages, so the WebUI's model management (below) sees them as
installed.

server_config.json
------------------
Created on the first run and otherwise kept as you edit it. The one change the
launcher makes later: models downloaded after the file was created are added to
"models" when start_server.bat runs (it prints what it added and keeps the
previous file as server_config.json.bak-<date-time>). With more than one model it
also adds
  "lazy_load": true, "max_loaded_models": 1,
so that a model is loaded on its first request and only one stays in memory;
switching models in the WebUI unloads the previous one. The first request to a
model therefore takes longer. Delete the file to create it again from scratch.

The server listens on 127.0.0.1 only (this PC). It has no authentication: do not
change "host" to "0.0.0.0" unless the network is trusted.

Memory settings. The config enables the options that bound the peak memory of
Irodori-TTS, under "default_session_options" (v0.9.2-r2 packages and later;
"session_option_defaults" in v0.9.0 to v0.9.2, which later packages still
read; older packages put them under "session_options" of the model):

  "irodori_tts.codec_decode_chunk_steps": "100"   decode audio in 4 s windows
  "irodori_tts.codec_encode_chunk_steps": "100"   encode reference audio in 4 s windows
  "irodori_tts.codec_weight_type": "f16"          codec weights in F16

With them, GPU memory stays at about 2 GB for short and long requests alike
(Irodori-TTS v4, RTX 5060 Ti; without them a 26 s output needed 6.2 GB). For
Irodori-TTS v5 the same options are written with the prefix "irodori_tts_v5."
(v0.9.8 packages and later; added to an older server_config.json when a v5
model is added): about 2.5 GB instead of 9.9 GB for a 42 s output. The
difference in the output is very small. If you have enough memory and want the
same behaviour as upstream audio.cpp, delete these three lines and restart the
server. They apply to every Irodori-TTS model of their family and to no other model. Details
(English and Japanese): docs/irodori_codec_chunked_decode.md in the repository.

Reference audio longer than the model's limit (120 s for v4, 30 s for v3) is
trimmed as Python Irodori-TTS does; audio.cpp does this by default now.
Configs created by older packages may also contain
"irodori_tts.max_ref_seconds": "checkpoint". It is still accepted and does
the same, so it can stay or be deleted.

Using the API
-------------
  curl -o out.wav -H "Content-Type: application/json" ^
    -d "{\"model\":\"irodori-tts\",\"input\":\"...\",\"voice\":\"name\"}" ^
    http://127.0.0.1:8090/v1/audio/speech

  curl -F model=qwen3-asr -F file=@speech.wav http://127.0.0.1:8090/v1/audio/transcriptions

Request fields and Speaker Inversion usage: docs/irodori_speaker_inversion.md
in the repository.

Model management in the WebUI (optional, v0.9.0 packages and later)
-------------------------------------------------------------------
The packages are built with upstream's model manager. start_server.bat writes
  "ui_management": true,
into server_config.json (v0.9.2-r2 packages and later; v0.9.0 to v0.9.2 wrote false),
so the WebUI's Models tab can download, switch and delete models (stored in
models\ next to the exe) besides the models of server_config.json. Models
loaded from the WebUI also get the memory settings above. Once a model is
selected, the WebUI lists the voices in voices\ (reference WAVs and Speaker
Inversion embeddings) under "Configured voices"; the WAVs can be previewed.
Notes:
  - Irodori-TTS v4.1 MeanFlow, Anime and F16 install into the same
    models\Irodori-TTS-v4-Small-GGUF folder. That is fine: server_config.json
    points to each file itself. (download_model.bat keeps MeanFlow and Anime in
    folders of their own instead, so the model manager does not see them as
    installed.)
  - To turn model management off, change it to false and restart the server.
    The WebUI then lists only the models of server_config.json.
  - With v0.9.0 to v0.9.2 packages, model management hides the voices in
    voices\ from the WebUI (the API and test_tts.bat still accept the names),
    so those packages leave it off.
A server_config.json made by an older launcher stays as it is; the launcher
prints what to change. The WebUI has a Japanese interface (Interface language).

License
-------
These scripts are part of the fork and licensed under the Apache License 2.0
(LICENSE in the binary package). Models are downloaded separately and keep
their own licenses (shown by download_model.bat, summarised above).

Troubleshooting
---------------
  "a DLL is missing"         extract the cudart zip into the same folder (CUDA build)
  "No model found"           run download_model.bat
  "audiocpp_gguf.exe was not found"  convert_model.bat needs a newer binary package
  "already running"          a server is already using the port; the browser is opened for it
  "already has a model with id"  an entry in server_config.json uses that id for another
                             file; rename one of them, or add the model yourself
  CUDA fails to start        update the NVIDIA driver (R570 or newer)
  Port 8090 in use           change "port" in server_config.json

------------------------------------------------------------------------------
日本語
------------------------------------------------------------------------------
audiocpp_server.exe を、設定ファイルを手で書かずに Irodori-TTS と WebUI 付きで
起動するためのスクリプトです（非公式ビルド用）。

使い方
  1. 本体の zip（cpu-avx2、または cuda12.8 と cudart）をフォルダに展開し、この
     ランチャーの zip も「同じフォルダ」に展開する。パスは英数字だけにする
     （例: C:\audiocpp）。
  2. download_model.bat を実行する。取得できるモデルの一覧（下の「モデル」）が出るので、
     Enter で既定の Irodori-TTS v4.1 Small（GGUF Q8_0、約 1.3 GB）、または 1,6 の
     ように番号を入力する。Hugging Face（主に huggingface.co/audio-cpp/audio.cpp-gguf）
     から models\ に取得し、SHA256 を確認する。途中で止まった場合や、モデルを追加
     したいときは、もう一度実行する。
  3. start_server.bat を実行する。初回に server_config.json を作り、その窓で
     サーバーを起動し、準備ができるとブラウザで WebUI（http://127.0.0.1:8090/）を
     開く。窓を閉じるか Ctrl+C で停止する。
  4. 任意: サーバーの起動中に test_tts.bat を実行すると test.wav を作る。

  ダウンロードしたファイルに SmartScreen の警告が出ることがあります。スクリプトが
  動かない場合は、zip のプロパティで「許可する」にチェックしてから展開してください。

モデル
  download_model.bat で取得できるモデルと id（API の "model" に指定する名前、WebUI の
  表示名）は上の英語の節の「Models」のとおりです。
    1〜5   音声合成（Irodori-TTS v4.1 Small Q8_0（既定）・Small MeanFlow・Anime、
           500M v3、600M v3 VoiceDesign（WebUI の「声のデザイン」タブ））
    6〜8   音声認識（Qwen3-ASR 0.6B / 1.7B、CrisperWhisper 2.0）
    9〜11  声質変換（MeanVC2、Seed-VC、MioCodec）
  Irodori-TTS v5 Small・v5 Small MF・v4 Large は取得ではなく convert_model.bat で作ります
  （下記。convert_v4_large.bat は convert_model.bat -Model v4-large と同じ）。
  Irodori-TTS v4.1 Small MeanFlow は v4.1 Small を蒸留したモデルで、40 ステップではなく
  4 ステップ（既定）で生成するので速くなります。声はそのまま使えます。リクエストの
  "num_inference_steps" はこのモデルにも効くので、送らないでください。他のモデル向けの値
  （40 や 48 など）を送ると、そのステップ数で生成します。
  WebUI はモデルの表示名を上流のカタログから決めます。v4.1 の MeanFlow と Anime は v4.1 Small
  と同じ名前で表示されないよう専用のフォルダ（models\Irodori-TTS-v4.1-Small-MF-GGUF、
  models\Irodori-TTS-v4.1-Anime-GGUF）に置くので、WebUI では「Irodori-TTS (irodori-tts-mf)」
  「Irodori-TTS (irodori-tts-anime)」と表示されます。
  Irodori-TTS v5 Small・v5 Small MF（convert_model.bat）
    Irodori-TTS v5（MIT、倫理上の制限は同じ）には、まだ GGUF の配布がありません。
    convert_model.bat が元のチェックポイント（huggingface.co/Aratako/Irodori-TTS-v5-Small
    または -v5-Small-MF、それぞれ 4.8 GB）と DACVAE コーデック（0.4 GB、v4 Large と共用）を
    sources\ に取得し、audiocpp_gguf.exe で変換します（1 種類 1 分ほど）。種類と id は上の英語の
    節のとおりです（Q8_0 が既定で 1.92 GB、id irodori-tts-v5 / irodori-tts-v5-mf。Q6_K・Q5_K・
    Q4_K も選べますが、コーデックと一部の重みが 8 ビットのままなので 1.45 GB までしか
    小さくなりません）。v0.9.8 以降の本体のパッケージが必要です。v4 との違い:
    - 本文にタグを書けます。[...] は話し方や音（[calm, measured narration]、[笑い] など）、
      <whisper>...</whisper> のような範囲のタグもあります。タグが無いと平板な読みに
      なりやすいです
    - 声の指定は 1 つだけ: 参照 WAV、Speaker Inversion の埋め込み、声の説明（API の
      "instructions"）のどれか。話し方の説明（リクエストオプション "style_instruct"、
      test_tts.bat -Style）はどれとも組み合わせられます。絵文字は制御に使われなくなりました
    - v5 Small MF は 40 ではなく 4 ステップで生成し、声の説明は受け付けません（エラー）
    - 1 回の生成は最長 60 秒。長い文は "text_chunk_size" で分割します
    v4 用に作った Speaker Inversion の埋め込みは v5 でも読み込めます（大きさが同じ）が、
    v4 のモデル用に学習したものです。v5 で声を正確に再現するには v5 用に作り直してください。
  Irodori-TTS v4 Large（convert_model.bat -Model v4-large、または convert_v4_large.bat）
    最も大きい Irodori-TTS（33 億パラメーター。v4.1 Small は 6 億）です。テキストと
    caption のエンコーダーが Google の T5Gemma 2 から派生しているため、モデルとそこから
    作ったファイルに Gemma の利用規約が適用され、GGUF の配布はありません。
    convert_model.bat が元のチェックポイント（huggingface.co/Aratako/Irodori-TTS-v4-Large）
    と DACVAE コーデック（Aratako/Semantic-DACVAE-Japanese-32dim）、約 13.6 GB を sources\ に
    取得し、規約を表示したうえで（agree と入力、または -AcceptLicense）、audiocpp_gguf.exe で
    変換します。種類は上の英語の節の 4 つ（1 = Q8_0 が既定。Q6_K・Q5_K・Q4_K は小さく、
    使用メモリも少ない）から選べます。
    audiocpp_gguf.exe を含む本体のパッケージが必要です（v0.9.3 までのパッケージには無く、
    v4 Large を動かすこともできません）。ディスクの空きは約 20 GB、メモリの空きは
    約 4 GB 必要で、1 種類あたり数分かかります（Q4_K は NVMe の PC で 1.5 分。大半は 13 GB の
    チェックポイントの読み込み）。最後に sources\ を削除するか尋ねます
    （別の種類を後で作るなら残してください）。変換したモデルは、取得したモデルと同じように
    start_server.bat が追加します。最初のリクエストで読み込むので 1 分ほどかかることがありますが、
    その後は速くなります（RTX 5060 Ti で 4 秒の文を約 1.5 秒）。下のメモリの設定のもとで、GPU のメモリは Q8_0 で約 5 GB、
    Q4_K で約 4 GB です。試聴ではどの種類も問題なく、Q4_K と Q5_K は声のデザインの caption の
    演じ方が少し変わることがあります。変換したファイルを人に渡す場合も Gemma の利用規約が
    適用されます。
  各モデルは元の公開時のライセンスに従います（取得前に表示します）。特に:
    - Irodori-TTS: MIT（倫理上の制限あり。本人の同意なく声を複製しない、ディープ
      フェイクを作らない）。v5 Small・v5 Small MF も同じ。声質変換にも同じことが当てはまります。v4 Large は Gemma の
      利用規約と禁止される使用のポリシー、および同じ倫理上の制限
    - CrisperWhisper 2.0: モデルと、その出力（文字起こし）は「非商用」に限られます。
      取得時に agree と入力する必要があります（または -AcceptLicense）
    - Seed-VC は GPL-3.0、Qwen3-ASR と MeanVC2 は Apache-2.0、MioCodec は MIT
  音声認識には任意の標本化周波数の WAV を使えます。CrisperWhisper は 16 kHz への変換に
  soxr.dll（v0.9.2 以降の本体のパッケージに同梱）を使うので、それより前のパッケージでは
  16 kHz の音声だけを受け付けます。
  声質変換の出力の標本化周波数はモデルごとに決まっています（MioCodec 44.1 kHz、
  Seed-VC 22.05 kHz、MeanVC2 16 kHz）。
  この 2 つ以外の保存場所は上流のモデル管理と同じなので、WebUI のモデル管理からも取得済みに
  見えます。

server_config.json
  初回に作り、以後は編集した内容を保ちます。ただし、作った後に取得したモデルは、
  start_server.bat が起動時に "models" へ追加します（追加したものを表示し、元のファイルは
  server_config.json.bak-<日時> に残します）。モデルが 2 つ以上になると
    "lazy_load": true, "max_loaded_models": 1,
  も加えます。モデルは最初のリクエストで読み込まれ、メモリに置くのは 1 つだけです
  （WebUI でモデルを切り替えると前のモデルは解放されます）。そのため、各モデルの最初の
  生成は時間がかかります。削除すると次回に作り直します。
  待ち受けは 127.0.0.1（この PC のみ）です。認証がないので、信頼できないネットワーク
  では "host" を "0.0.0.0" にしないでください。

メモリの設定
  Irodori-TTS の使用メモリのピークを抑える 3 つのオプションを有効にしています（上の
  英語の節の 3 行。v0.9.2-r2 以降のパッケージでは "default_session_options"、v0.9.0〜v0.9.2
  では "session_option_defaults"（後のパッケージもこの名前を読みます）、それより前は
  モデルの "session_options" の中）。短文でも長文でも GPU のメモリは約 2 GB にとどまります
  （Irodori-TTS v4、RTX 5060 Ti。無効だと 26 秒の出力で 6.2 GB）。出力の違いはごくわずか
  です。すべての Irodori-TTS のモデルに効き、他のモデルには影響しません。
  Irodori-TTS v5 には、同じオプションを "irodori_tts_v5." で始まる名前で入れます（v0.9.8 以降の
  パッケージ。以前の server_config.json には v5 のモデルを追加したときに加えます）。42 秒の
  出力で GPU のメモリは 9.9 GB から約 2.5 GB になります。
  メモリに余裕があり、上流の audio.cpp と同じ動作にしたい場合は、この 3 行を
  削除してサーバーを再起動してください。詳細（英語・日本語）は
  リポジトリの docs/irodori_codec_chunked_decode.md にあります。

参照音声・Speaker Inversion の埋め込みは voices\ に置き、ファイル名で指定します
（voices\README.txt）。WebUI でモデルを選ぶと、声の一覧（Configured voices）にも
表示されます。

WebUI のモデル管理（任意、v0.9.0 以降のパッケージ）:
  バイナリは上流のモデルマネージャ付きでビルドしています。start_server.bat は
  server_config.json に "ui_management": true, と書きます（v0.9.2-r2 以降のパッケージ。
  v0.9.0〜v0.9.2 は false）。WebUI の「モデル」タブから、server_config.json のモデルに
  加えて、モデルのダウンロード・切り替え・削除ができます（保存先は exe と同じフォルダの
  models\）。WebUI から読み込んだモデルにもメモリの設定が効きます。モデルを選ぶと、
  声の一覧（Configured voices）に voices\ の参照音声と Speaker Inversion の埋め込みが
  出ます（参照音声は試聴もできます）。
  - Irodori-TTS v4.1 の MeanFlow・Anime・F16 は同じ models\Irodori-TTS-v4-Small-GGUF に
    入りますが、server_config.json はそれぞれのファイルを直接指しているので問題ありません
    （download_model.bat は MeanFlow と Anime を専用のフォルダに置くので、モデル管理からは
    未取得に見えます）
  - モデル管理を止めるには false に変えてサーバーを再起動してください。モデルの一覧には
    server_config.json のモデルだけが出ます。
  - v0.9.0〜v0.9.2 のパッケージでは、モデル管理を有効にすると WebUI に voices\ の声が
    出なくなるため（API と test_tts.bat では名前で使えます）、既定で無効にしています。
  以前のランチャーで作った server_config.json はそのまま使い、変更が必要な点は起動時に
  表示します。WebUI の日本語表示は Interface language から選べます。
