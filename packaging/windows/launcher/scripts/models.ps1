# models.ps1 - the models the launcher can download (download_model.ps1) or convert
# (convert_model.ps1) and add to server_config.json (start_server.ps1). Dot-sourced by all three.
#
# Files land where upstream's model manager puts the same packages (models\<target directory>\<file>,
# as in model_specs\*.json), so the WebUI's model management sees them as installed too.
# "Id" follows upstream's WebUI catalog (webui/configs/models_catalog.json) where it has one.
#
# The WebUI names a configured model after the catalog entry its family, task and path match, so
# a second variant in the same folder (v4.1 Small F16 / Anime next to Q8_0, MeanVC2 Q4_K next to
# F32) would show under the same name. The list therefore leaves out F16 and Q4_K, and puts Anime
# and MeanFlow into folders of their own, where they match no entry.

function New-LauncherModel([string]$Key, [string]$Title, [string]$Group, [double]$SizeGB, [string]$Id,
                           [string]$Family, [string]$Task, [string]$Repo, [string]$Revision,
                           [string]$RemotePath, [string]$LocalPath, [string]$License, [string[]]$Notice,
                           [bool]$NeedsConsent = $false, [bool]$IsDefault = $false) {
  return [pscustomobject]@{
    Key = $Key; Title = $Title; Group = $Group; SizeGB = $SizeGB; Id = $Id; Family = $Family; Task = $Task
    Repo = $Repo; Revision = $Revision; RemotePath = $RemotePath; LocalPath = $LocalPath
    License = $License; Notice = $Notice; NeedsConsent = $NeedsConsent; IsDefault = $IsDefault
  }
}

$ggufRepo = "audio-cpp/audio.cpp-gguf"
$irodoriNotice = @(
  "Irodori-TTS is released by Aratako under the MIT License, with ethical restrictions:",
  "  - Do not clone or impersonate anyone's voice without their explicit consent.",
  "  - Do not create deepfakes or speech intended to mislead or spread misinformation.",
  "  - You are responsible for how you use the generated speech.",
  "  Details: https://huggingface.co/Aratako/Irodori-TTS-v4.1-Small")
$vcEthics = @(
  "  Do not convert speech into anyone's voice without their explicit consent, and do not",
  "  use the output to mislead. You are responsible for how you use it.")

$LauncherModels = @(
  (New-LauncherModel "irodori-v4.1-small-q8" "Irodori-TTS v4.1 Small, GGUF Q8_0" "Text to speech (Irodori-TTS)" 1.28 `
    "irodori-tts" "irodori_tts" "tts" $ggufRepo "main" `
    "Irodori-TTS-v4-Small-GGUF/irodori-tts-v4-small-q8_0.gguf" "Irodori-TTS-v4-Small-GGUF\irodori-tts-v4-small-q8_0.gguf" `
    "MIT, ethical restrictions" $irodoriNotice $false $true),
  (New-LauncherModel "irodori-v4.1-small-mf-q8" "Irodori-TTS v4.1 Small MeanFlow, GGUF Q8_0" "Text to speech (Irodori-TTS)" 1.27 `
    "irodori-tts-mf" "irodori_tts" "tts" $ggufRepo "main" `
    "Irodori-TTS-v4-Small-GGUF/irodori-tts-v4.1-small-mf-q8_0.gguf" "Irodori-TTS-v4.1-Small-MF-GGUF\irodori-tts-v4.1-small-mf-q8_0.gguf" `
    "MIT, ethical restrictions" ($irodoriNotice[0..3] + "  Details: https://huggingface.co/Aratako/Irodori-TTS-v4.1-Small-MF")),
  (New-LauncherModel "irodori-v4.1-anime-q8" "Irodori-TTS v4.1 Anime, GGUF Q8_0" "Text to speech (Irodori-TTS)" 1.04 `
    "irodori-tts-anime" "irodori_tts" "tts" $ggufRepo "main" `
    "Irodori-TTS-v4-Small-GGUF/irodori-tts-v4.1-anime-q8_0.gguf" "Irodori-TTS-v4.1-Anime-GGUF\irodori-tts-v4.1-anime-q8_0.gguf" `
    "MIT, ethical restrictions" $irodoriNotice),
  (New-LauncherModel "irodori-500m-v3-q8" "Irodori-TTS 500M v3, GGUF Q8_0" "Text to speech (Irodori-TTS)" 1.02 `
    "irodori-tts-v3-500m" "irodori_tts" "tts" $ggufRepo "main" `
    "Irodori-TTS-500M-v3-GGUF/irodori-tts-500m-v3-q8_0.gguf" "Irodori-TTS-500M-v3-GGUF\irodori-tts-500m-v3-q8_0.gguf" `
    "MIT, ethical restrictions" $irodoriNotice),
  (New-LauncherModel "irodori-600m-v3-voicedesign-q8" "Irodori-TTS 600M v3 VoiceDesign, GGUF Q8_0" "Text to speech (Irodori-TTS)" 1.18 `
    "irodori-tts-v3-vdesign" "irodori_tts" "vdes" $ggufRepo "main" `
    "Irodori-TTS-600M-v3-VoiceDesign-GGUF/irodori-tts-600m-v3-voicedesign-q8_0.gguf" "Irodori-TTS-600M-v3-VoiceDesign-GGUF\irodori-tts-600m-v3-voicedesign-q8_0.gguf" `
    "MIT, ethical restrictions" $irodoriNotice),
  (New-LauncherModel "qwen3-asr-0.6b-q8" "Qwen3-ASR 0.6B, GGUF Q8_0" "Speech recognition" 1.07 `
    "qwen3-asr" "qwen3_asr" "asr" $ggufRepo "main" `
    "Qwen3-ASR-0.6B-GGUF/qwen3-asr-0.6b-q8_0.gguf" "Qwen3-ASR-0.6B-GGUF\qwen3-asr-0.6b-q8_0.gguf" `
    "Apache-2.0" @("Qwen3-ASR is released by the Qwen team under the Apache License 2.0.",
                   "  Details: https://huggingface.co/Qwen/Qwen3-ASR-0.6B")),
  (New-LauncherModel "qwen3-asr-1.7b-q8" "Qwen3-ASR 1.7B, GGUF Q8_0" "Speech recognition" 2.30 `
    "qwen3-asr-1.7b" "qwen3_asr" "asr" $ggufRepo "main" `
    "Qwen3-ASR-1.7B-GGUF/qwen3-asr-1.7b-q8_0.gguf" "Qwen3-ASR-1.7B-GGUF\qwen3-asr-1.7b-q8_0.gguf" `
    "Apache-2.0" @("Qwen3-ASR is released by the Qwen team under the Apache License 2.0.",
                   "  Details: https://huggingface.co/Qwen/Qwen3-ASR-1.7B")),
  (New-LauncherModel "crisperwhisper-2-q8" "CrisperWhisper 2.0 Large, GGUF Q8_0" "Speech recognition" 1.60 `
    "crisperwhisper" "crisperwhisper" "asr" $ggufRepo "main" `
    "CrisperWhisper2.0-GGUF/crisperwhisper-2-large-q8_0.gguf" "CrisperWhisper2.0-GGUF\crisperwhisper-2-large-q8_0.gguf" `
    "NON-COMMERCIAL" @("CrisperWhisper 2.0: the model weights AND the transcripts they produce are licensed by",
                       "nyra health GmbH for NON-COMMERCIAL use only (nyra health Non-Commercial Research License).",
                       "  Commercial use of the model or its output needs a separate license from nyra health.",
                       "  Details: https://huggingface.co/audio-cpp/audio.cpp-gguf/blob/main/CrisperWhisper2.0-GGUF/LICENSE.md") $true),
  (New-LauncherModel "meanvc2-f32" "MeanVC2 120ms/40ms, GGUF F32" "Voice conversion" 1.52 `
    "meanvc2" "meanvc2" "vc" $ggufRepo "main" `
    "MeanVC2-GGUF/meanvc2-120ms-40ms-fp32.gguf" "MeanVC2-GGUF\meanvc2-120ms-40ms-fp32.gguf" `
    "Apache-2.0" (@("MeanVC2 is released by ASLP-lab under the Apache License 2.0.",
                    "  Details: https://huggingface.co/ASLP-lab/MeanVC2") + $vcEthics)),
  (New-LauncherModel "seed-vc-q8" "Seed-VC, GGUF Q8_0" "Voice conversion" 2.91 `
    "seed-vc" "seed_vc" "vc" $ggufRepo "main" `
    "SeedVC-MLX-GGUF/seed-vc-mlx-q8_0.gguf" "SeedVC-MLX-GGUF\seed-vc-mlx-q8_0.gguf" `
    "GPL-3.0" (@("Seed-VC is released by Plachta under the GNU General Public License v3.0 (copyleft).",
                 "  Details: https://huggingface.co/Plachta/Seed-VC") + $vcEthics)),
  (New-LauncherModel "miocodec-q8" "MioCodec 25Hz 44.1kHz v2, GGUF Q8_0" "Voice conversion" 0.28 `
    "miocodec" "miocodec" "vc" $ggufRepo "main" `
    "MioCodec-25Hz-44.1kHz-v2-GGUF/miocodec-25hz-44khz-v2-q8_0.gguf" "MioCodec-25Hz-44.1kHz-v2-GGUF\miocodec-25hz-44khz-v2-q8_0.gguf" `
    "MIT" (@("MioCodec is released by Aratako under the MIT License. The file also holds the",
             "  WavLM Base+ weights (Microsoft) that it uses for speech features.",
             "  Details: https://huggingface.co/Aratako/MioCodec-25Hz-44.1kHz-v2") + $vcEthics))
)

# Checkpoints without a published GGUF. convert_model.ps1 downloads the original checkpoint and the
# DACVAE codec at these revisions into sources\ and converts them with audiocpp_gguf.exe, the way the
# repository's tools/gguf/irodori_tts*/ scripts do. "Files" lists what to download (all files of the
# repository when empty); "V5" says whether the checkpoint must be a v5 one (config with prefix_dim).
#   v4 Large: its text encoder comes from Gemma, so the Gemma Terms of Use apply.
#   v5 Small / v5 Small MF: MIT with Irodori-TTS's ethical restrictions; no GGUF is published yet.
$DacvaeSource = [pscustomobject]@{ Repo = "Aratako/Semantic-DACVAE-Japanese-32dim"; Revision = "47376ee24834d7a05a48ebabfe3cde29b3c5e214"
                                   File = "weights.pth" }
$largeNotice = @(
  "Irodori-TTS v4 Large is released by Aratako. Its text and caption encoder is derived from",
  "  Google's T5Gemma 2, so the model and the GGUF made from it are subject to the Gemma Terms",
  "  of Use and the Gemma Prohibited Use Policy (both are saved with the downloaded files and",
  "  embedded in the GGUF). The ethical restrictions of Irodori-TTS apply as well:",
  $irodoriNotice[1], $irodoriNotice[2], $irodoriNotice[3],
  "  Details: https://huggingface.co/Aratako/Irodori-TTS-v4-Large",
  "  Gemma Terms of Use: https://ai.google.dev/gemma/terms")
$v5Files = @("model.safetensors", "tokenizer/tokenizer.json", "tokenizer/tokenizer_config.json", "README.md")

function New-ConvertSource([string]$Key, [string]$Name, [string]$Repo, [string]$Revision, [string]$Family,
                           [string]$Folder, [string[]]$Files, [bool]$V5, [double]$CheckpointGB,
                           [string]$License, [string[]]$Notice, [bool]$NeedsConsent) {
  return [pscustomobject]@{
    Key = $Key; Name = $Name; Repo = $Repo; Revision = $Revision; Family = $Family; Folder = $Folder; Files = $Files
    V5 = $V5; CheckpointGB = $CheckpointGB; License = $License; Notice = $Notice; NeedsConsent = $NeedsConsent
  }
}

$ConvertSources = @(
  (New-ConvertSource "v5-small" "Irodori-TTS v5 Small" "Aratako/Irodori-TTS-v5-Small" "5711efc30245cec9d40568fecca4a3f209fb982c" `
    "irodori_tts_v5" "Irodori-TTS-v5-Small" $v5Files $true 4.75 "MIT, ethical restrictions" `
    ($irodoriNotice[0..3] + "  Details: https://huggingface.co/Aratako/Irodori-TTS-v5-Small") $false),
  (New-ConvertSource "v5-small-mf" "Irodori-TTS v5 Small MF" "Aratako/Irodori-TTS-v5-Small-MF" "4008088882c6433730f3c484fe9ab7f591a23e02" `
    "irodori_tts_v5" "Irodori-TTS-v5-Small-MF" $v5Files $true 4.78 "MIT, ethical restrictions" `
    ($irodoriNotice[0..3] + "  Details: https://huggingface.co/Aratako/Irodori-TTS-v5-Small-MF") $false),
  (New-ConvertSource "v4-large" "Irodori-TTS v4 Large" "Aratako/Irodori-TTS-v4-Large" "2e0c55428ce97268a507f1feeb2478f8d9148e8b" `
    "irodori_tts" "Irodori-TTS-v4-Large" @() $false 13.0 "Gemma Terms of Use" $largeNotice $true)
)

function Get-ConvertSource([string]$key) {
  return @($ConvertSources | Where-Object { $_.Key -eq $key })[0]
}

# "Type" is the --type of the conversion. Each type has a folder of its own (one GGUF per folder).
function New-ConvertedModel([string]$Source, [string]$Type, [string]$Title, [double]$SizeGB, [string]$Id,
                            [string]$LocalPath, [bool]$IsDefault = $false) {
  $s = Get-ConvertSource $Source
  $key = if ($Source -eq "v4-large") { "irodori-v4-large-$($Type -replace '_', '')" } else { "irodori-$Source-$($Type -replace '_', '')" }
  $m = New-LauncherModel $key $Title "Text to speech (Irodori-TTS)" $SizeGB `
    $Id $s.Family "tts" $s.Repo $s.Revision "" $LocalPath $s.License $s.Notice $s.NeedsConsent $IsDefault
  $m | Add-Member -NotePropertyName Type -NotePropertyValue $Type
  $m | Add-Member -NotePropertyName Source -NotePropertyValue $Source
  return $m
}

$ConvertedModels = @(
  (New-ConvertedModel "v5-small" "q8_0" "Irodori-TTS v5 Small, GGUF Q8_0" 1.92 "irodori-tts-v5" `
    "Irodori-TTS-v5-Small-GGUF\irodori-tts-v5-small-q8_0.gguf" $true),
  (New-ConvertedModel "v5-small" "q6_k" "Irodori-TTS v5 Small, GGUF Q6_K" 1.69 "irodori-tts-v5-q6_k" `
    "Irodori-TTS-v5-Small-GGUF-q6_k\irodori-tts-v5-small-q6_k.gguf"),
  (New-ConvertedModel "v5-small" "q5_k" "Irodori-TTS v5 Small, GGUF Q5_K" 1.57 "irodori-tts-v5-q5_k" `
    "Irodori-TTS-v5-Small-GGUF-q5_k\irodori-tts-v5-small-q5_k.gguf"),
  (New-ConvertedModel "v5-small" "q4_k" "Irodori-TTS v5 Small, GGUF Q4_K" 1.45 "irodori-tts-v5-q4_k" `
    "Irodori-TTS-v5-Small-GGUF-q4_k\irodori-tts-v5-small-q4_k.gguf"),
  (New-ConvertedModel "v5-small-mf" "q8_0" "Irodori-TTS v5 Small MF, GGUF Q8_0" 1.93 "irodori-tts-v5-mf" `
    "Irodori-TTS-v5-Small-MF-GGUF\irodori-tts-v5-small-mf-q8_0.gguf" $true),
  (New-ConvertedModel "v5-small-mf" "q6_k" "Irodori-TTS v5 Small MF, GGUF Q6_K" 1.70 "irodori-tts-v5-mf-q6_k" `
    "Irodori-TTS-v5-Small-MF-GGUF-q6_k\irodori-tts-v5-small-mf-q6_k.gguf"),
  (New-ConvertedModel "v5-small-mf" "q5_k" "Irodori-TTS v5 Small MF, GGUF Q5_K" 1.58 "irodori-tts-v5-mf-q5_k" `
    "Irodori-TTS-v5-Small-MF-GGUF-q5_k\irodori-tts-v5-small-mf-q5_k.gguf"),
  (New-ConvertedModel "v5-small-mf" "q4_k" "Irodori-TTS v5 Small MF, GGUF Q4_K" 1.46 "irodori-tts-v5-mf-q4_k" `
    "Irodori-TTS-v5-Small-MF-GGUF-q4_k\irodori-tts-v5-small-mf-q4_k.gguf"),
  (New-ConvertedModel "v4-large" "q8_0" "Irodori-TTS v4 Large, GGUF Q8_0" 4.24 "irodori-tts-v4-large" `
    "Irodori-TTS-v4-Large-GGUF\irodori-tts-v4-large-q8_0.gguf" $true),
  (New-ConvertedModel "v4-large" "q6_k" "Irodori-TTS v4 Large, GGUF Q6_K" 3.63 "irodori-tts-v4-large-q6_k" `
    "Irodori-TTS-v4-Large-GGUF-q6_k\irodori-tts-v4-large-q6_k.gguf"),
  (New-ConvertedModel "v4-large" "q5_k" "Irodori-TTS v4 Large, GGUF Q5_K" 3.30 "irodori-tts-v4-large-q5_k" `
    "Irodori-TTS-v4-Large-GGUF-q5_k\irodori-tts-v4-large-q5_k.gguf"),
  (New-ConvertedModel "v4-large" "q4_k" "Irodori-TTS v4 Large, GGUF Q4_K" 2.98 "irodori-tts-v4-large-q4_k" `
    "Irodori-TTS-v4-Large-GGUF-q4_k\irodori-tts-v4-large-q4_k.gguf")
)

function Get-LauncherModelFile($model, [string]$root) {
  return Join-Path $root ("models\" + $model.LocalPath)
}

# Downloaded and converted models (start_server.ps1 adds both to server_config.json).
function Get-DownloadedLauncherModels([string]$root) {
  return @(($LauncherModels + $ConvertedModels) | Where-Object { Test-Path -LiteralPath (Get-LauncherModelFile $_ $root) -PathType Leaf })
}
