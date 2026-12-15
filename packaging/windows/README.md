# Windows launcher (release asset)

`launcher/` is packed as-is into the release asset
`audiocpp-irodori-speaker-inversion-<version>-launcher-windows.zip`. Users extract it into the
same folder as a binary package (`cpu-avx2`, or `cuda12.8` + `cudart`) and then run:

| File | Purpose |
|---|---|
| `download_model.bat` | Show the models of `scripts\models.ps1` (Irodori-TTS v4.1 Small Q8_0 as the default, v4.1 Small MeanFlow, v4.1 Anime, 500M v3, 600M v3 VoiceDesign, Qwen3-ASR 0.6B / 1.7B, CrisperWhisper 2.0, MeanVC2, Seed-VC, MioCodec) and download the chosen ones from Hugging Face into `models\`, at the paths upstream's model manager uses for the same packages (except v4.1 MeanFlow and Anime, kept in folders of their own so that the WebUI does not show them under the name of v4.1 Small). Resumable, SHA256 checked against the Hugging Face API, each model's license shown first (CrisperWhisper's non-commercial license must be accepted by typing `agree` or with `-AcceptLicense`). `-Model 1,6` / `-List` / `-Yes` (alone: the default model only) |
| `start_server.bat` | Create `server_config.json` on the first run (127.0.0.1:8090, WebUI on, CUDA or CPU detected from `audiocpp_server.exe --version`, all chunked encode/decode memory options on, for Irodori-TTS v5 too (`irodori_tts_v5.*`) from v0.9.8 builds on; a config written before gets them in its defaults when a v5 model is appended), start the server and open the WebUI. For a v0.9.0 or later package (`model manager:` line in `--version`) it writes the memory options as `default_session_options` for v0.9.2-r2 and later builds and as `session_option_defaults` for the v0.9.0 and v0.9.2 releases (so that WebUI-loaded models get them too), `"ui_management": true` (upstream's model management; for those releases it wrote false, because their WebUI did not list the voices in `voices\`). v0.9.2-r2 still reports version 0.9.2 (it is built on upstream's `v0.9.2-drama3-base-small`), so a 0.9.2 build counts as later unless `--version` prints exactly `0.9.2` or `0.9.2-irodori-speaker-inversion`, and points each model entry at its `.gguf` file. The config lists every downloaded model; later runs append models downloaded since (keeping `server_config.json.bak-<time>`), and with more than one model it sets `lazy_load: true` and `max_loaded_models: 1` unless the config sets them |
| `convert_model.bat` | Make the Irodori-TTS GGUFs that are not published: v5 Small, v5 Small MF (MIT) and v4 Large (the Gemma Terms of Use apply to its T5Gemma 2 text encoder). `-Model v5-small` / `v5-small-mf` / `v4-large` (or a number; without it, a menu), `-Type`, `-Yes`, `-AcceptLicense` (v4 Large only, or type `agree`), `-DeleteSource`, `-List`. Downloads the checkpoint at the revision pinned in `scripts\models.ps1` (`$ConvertSources`: v4 Large every file of the repository, v5 `model.safetensors`, `tokenizer/tokenizer.json`, `tokenizer/tokenizer_config.json` and `README.md`) and the DACVAE codec's `weights.pth` (shared) into `sources\` (resumable; LFS files checked by SHA256, the others by their git blob SHA-1), checks the checkpoint (v5 needs `prefix_dim` in its config and the tokenizer), and runs `audiocpp_gguf.exe` (`--family irodori_tts` or `irodori_tts_v5`) the way `tools/gguf/irodori_tts*/` of the repository do, without Python: the sidecars come from the safetensors header's metadata, and for the k-quants the 2-D weights whose input width is not a multiple of 256 are kept as Q8_0. Types Q8_0 (default) / Q6_K / Q5_K / Q4_K, each in a folder of its own under `models\` (v5 Small Q8_0 in `Irodori-TTS-v5-Small-GGUF`, id `irodori-tts-v5`, as upstream's WebUI catalog); the result is written as `*.converting.gguf` and renamed when it is complete. Asks at the end whether to delete the model's sources (the codec goes only with the last model's). `start_server.bat` adds the converted models like downloaded ones (`$ConvertedModels`). Needs a binary package that ships `audiocpp_gguf.exe` (v5: v0.9.8 or later). Tensors of the converted files match those of the repository's Python converters (checked for v5 Small / MF Q8_0 and v4 Large Q8_0 / Q4_K) |
| `convert_v4_large.bat` | `convert_model.bat -Model v4-large` (kept for the users of v0.9.3-r2) |
| `test_tts.bat` | Send one request to the running server and write `test.wav` (to `irodori-tts`, or the first Irodori-TTS model of the config, v3/v4 before v5; `-Model <id>`, `-Style <caption>` sends `style_instruct` for v5) |
| `voices\` | `voice_dir`: reference WAVs and Speaker Inversion embeddings (`.speaker.safetensors`) |
| `README_launcher.txt` | User instructions (English and Japanese) |

The `.bat` files are thin wrappers around `scripts\*.ps1` (Windows PowerShell 5.1). Keep the
`.bat` and `.ps1` files ASCII-only: Windows PowerShell 5.1 reads BOM-less scripts in the ANSI code
page, so non-ASCII text would break on non-Japanese systems (Japanese sample text in
`test_tts.ps1` is written as `\uXXXX` escapes). Line endings are CRLF (`launcher/.gitattributes`).
`scripts\huggingface.ps1` holds the download and checksum code shared by `download_model.ps1`
and `convert_model.ps1`. When testing from PowerShell 7, clear `PSModulePath` before starting
`powershell.exe`, or Windows PowerShell inherits 7's module path and cannot find `Get-FileHash`
(double-clicking the `.bat` files is not affected).

Packing:

```powershell
Compress-Archive -Path packaging\windows\launcher\* -DestinationPath audiocpp-irodori-speaker-inversion-<version>-launcher-windows.zip
```

Do not include `.gitattributes` in the zip (it is harmless, but not needed by users).

Checked on Windows 10 with the v0.8.2-r3 CUDA and CPU packages, and again with a v0.9.0 CUDA build
(with the native model manager): extract, download, start, WebUI,
`test_tts` (no reference, embedding, Japanese argument), and the error paths (missing cudart,
missing model, server already running, unknown voice name). The model list and the automatic
additions to `server_config.json` were checked with a v0.9.2 CUDA build: every listed model
downloaded, added to the config and answered a request.
