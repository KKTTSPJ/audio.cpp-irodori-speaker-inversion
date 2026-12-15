# convert_model.ps1 - makes the Irodori-TTS GGUFs that are not published (v5 Small, v5 Small MF,
# v4 Large): downloads the original checkpoint and the DACVAE codec from Hugging Face
# (scripts\models.ps1 pins the revisions) into sources\, then converts them with audiocpp_gguf.exe
# into models\. Without -Model / -Type it shows the lists and asks.
#   -Model <number or name>   v5-small, v5-small-mf or v4-large (or its number in the list)
#   -Type <numbers or types>  e.g. -Type 1  or  -Type q8_0,q4_k
#   -Yes                      no questions; without -Type this makes Q8_0 only; keeps sources\
#   -AcceptLicense            accept the Gemma Terms of Use of v4 Large without typing 'agree'
#   -DeleteSource             delete the model's source files after a successful conversion
#   -List                     show the models and types and exit
# This does what tools/gguf/irodori_tts_v5/irodori_tts_v5_convert.py and the v3/v4 converter of
# the repository do, without Python. start_server.bat adds every converted model to server_config.json.
param([string]$Model = "", [string[]]$Type = @(), [switch]$Yes, [switch]$AcceptLicense, [switch]$DeleteSource,
      [switch]$List)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot "models.ps1")
. (Join-Path $PSScriptRoot "huggingface.ps1")
$converter = Join-Path $root "audiocpp_gguf.exe"
$codecFile = Join-Path $root ("sources\Semantic-DACVAE-Japanese-32dim\" + $DacvaeSource.File)

function Fail([string]$message) {
  Write-Host ""
  Write-Host "ERROR: $message" -ForegroundColor Red
  exit 1
}

function Show-ModelList {
  Write-Host ""
  for ($i = 0; $i -lt $ConvertSources.Count; $i++) {
    $s = $ConvertSources[$i]
    $done = @($ConvertedModels | Where-Object { $_.Source -eq $s.Key -and (Test-Path -LiteralPath (Get-LauncherModelFile $_ $root) -PathType Leaf) })
    $state = if ($done.Count -gt 0) { "converted: " + (($done | ForEach-Object { $_.Type.ToUpperInvariant() }) -join ", ") } else { "" }
    Write-Host ("  {0,2}  {1,-24} {2,-12} checkpoint {3,5:N2} GB  [{4}]  {5}" -f ($i + 1), $s.Name, $s.Key, $s.CheckpointGB, $s.License, $state)
  }
}

function Show-TypeList($types) {
  Write-Host ""
  for ($i = 0; $i -lt $types.Count; $i++) {
    $m = $types[$i]
    $state = if (Test-Path -LiteralPath (Get-LauncherModelFile $m $root) -PathType Leaf) { "converted" } else { "" }
    $mark = if ($m.IsDefault) { "*" } else { " " }
    Write-Host ("  {0,2}{1} {2,-36} {3,5:N2} GB  id {4,-26} {5}" -f ($i + 1), $mark, $m.Title, $m.SizeGB, $m.Id, $state)
  }
  Write-Host ""
  Write-Host "  * default. Q8_0 is closest to the original; the smaller types need less memory."
}

function Resolve-Model([string]$item) {
  $t = $item.Trim().ToLowerInvariant()
  $n = 0
  if ([int]::TryParse($t, [ref]$n)) {
    if ($n -lt 1 -or $n -gt $ConvertSources.Count) { Fail "No model number $t (1 to $($ConvertSources.Count))." }
    return $ConvertSources[$n - 1]
  }
  $s = Get-ConvertSource $t
  if ($null -eq $s) { Fail "Unknown model '$item'. Run convert_model.bat -List to see them." }
  return $s
}

function Resolve-Selection($types, [string[]]$items) {
  $picked = @()
  foreach ($item in ($items -join ",").Split(",")) {
    $t = $item.Trim().ToLowerInvariant()
    if ($t -eq "") { continue }
    $n = 0
    if ([int]::TryParse($t, [ref]$n)) {
      if ($n -lt 1 -or $n -gt $types.Count) { Fail "No type number $t (1 to $($types.Count))." }
      $m = $types[$n - 1]
    } else {
      $m = @($types | Where-Object { $_.Type -eq $t -or $_.Key -eq $t })[0]
      if ($null -eq $m) { Fail "Unknown type '$t'. Run convert_model.bat -List to see them." }
    }
    if (@($picked | Where-Object { $_.Key -eq $m.Key }).Count -eq 0) { $picked += $m }
  }
  return $picked
}

# The safetensors header: 8 bytes of little-endian length, then that much JSON with each tensor's
# dtype and shape, and "__metadata__" (Irodori keeps its config JSON there).
function Read-SafetensorsHeader([string]$path) {
  $stream = [IO.File]::OpenRead($path)
  try {
    $reader = New-Object IO.BinaryReader $stream
    $length = $reader.ReadUInt64()
    if ($length -gt 100MB) { throw "unexpected safetensors header length $length" }
    $json = [Text.Encoding]::UTF8.GetString($reader.ReadBytes([int]$length))
  } finally { $stream.Dispose() }
  return $json | ConvertFrom-Json
}

# 2-D weights whose input width is not a multiple of 256: a k-quant would leave them in F32 (the
# 1152-wide T5Gemma 2 projections of v4 Large, the 3680-wide DiT MLP outputs of v5), so they are
# stored as Q8_0. Embeddings keep the converter's F16 rule. Same rule as k_quant_fallbacks() in the
# repository's converters.
function Get-KQuantFallbacks($header) {
  $names = @()
  foreach ($p in $header.PSObject.Properties) {
    if ($p.Name -eq "__metadata__") { continue }
    $shape = @($p.Value.shape)
    if ($p.Name.EndsWith(".weight") -and $shape.Count -eq 2 -and $p.Name.ToLowerInvariant() -notlike "*embed*" -and
        ([int64]$shape[1] % 256) -ne 0 -and ([int64]$shape[1] % 32) -eq 0) {
      $names += $p.Name
    }
  }
  return $names
}

Write-Host "Irodori-TTS model conversion for the audio.cpp Irodori-TTS Speaker Inversion launcher"
if ($List) {
  $listed = if ($Model -ne "") { @(Resolve-Model $Model) } else { Show-ModelList; $ConvertSources }
  foreach ($s in $listed) {
    Write-Host ""
    Write-Host "--- $($s.Name) (-Model $($s.Key))"
    Show-TypeList @($ConvertedModels | Where-Object { $_.Source -eq $s.Key })
  }
  exit 0
}

if (-not (Test-Path -LiteralPath $converter)) {
  Fail ("audiocpp_gguf.exe was not found in $root.`n" +
        "Packages before it was included (v0.9.3 and older) cannot make these models; use a newer binary package.")
}
# Windows PowerShell turns redirected stderr of a program into errors, which "Stop" would raise.
$ErrorActionPreference = "Continue"
$null = & $converter --help 2>&1
$ErrorActionPreference = "Stop"
if ($LASTEXITCODE -eq -1073741515) {
  Fail ("audiocpp_gguf.exe could not start because a DLL is missing.`n" +
        "For the CUDA build, extract the cudart zip into this folder as well.")
}

if ($Model -ne "") {
  $source = Resolve-Model $Model
} elseif ($Yes) {
  Fail "With -Yes, name the model: -Model v5-small, v5-small-mf or v4-large."
} else {
  Show-ModelList
  Write-Host ""
  $answer = Read-Host "Number of the model to make (Enter = 1; q = quit)"
  if ($answer -match '^\s*q') { Write-Host "Cancelled."; exit 1 }
  if ($answer.Trim() -eq "") { $answer = "1" }
  $source = Resolve-Model $answer
}
$types = @($ConvertedModels | Where-Object { $_.Source -eq $source.Key })
$sourceDir = Join-Path $root ("sources\" + $source.Folder)

if ($Type.Count -gt 0) {
  $selected = @(Resolve-Selection $types $Type)
} elseif ($Yes) {
  $selected = @($types | Where-Object { $_.IsDefault })
} else {
  Write-Host ""
  Write-Host "--- $($source.Name)"
  Show-TypeList $types
  Write-Host ""
  $answer = Read-Host "Numbers of the types to make, separated by commas (Enter = the default, 1; q = quit)"
  if ($answer -match '^\s*q') { Write-Host "Cancelled."; exit 1 }
  if ($answer.Trim() -eq "") { $answer = "1" }
  $selected = @(Resolve-Selection $types @($answer))
}
$todo = @($selected | Where-Object { -not (Test-Path -LiteralPath (Get-LauncherModelFile $_ $root) -PathType Leaf) })
foreach ($m in $selected) {
  if ($todo -notcontains $m) { Write-Host "Already converted: $(Get-LauncherModelFile $m $root)" }
}
if ($todo.Count -eq 0) { Write-Host "Nothing to convert. Delete a file to make it again."; exit 0 }

Write-Host ""
Write-Host "--- $($source.Name)  [$($source.License)]"
foreach ($line in $source.Notice) { Write-Host $line }
if ($source.NeedsConsent -and -not $AcceptLicense) {
  if ($Yes) { Fail "With -Yes, add -AcceptLicense to accept the Gemma Terms of Use." }
  $agree = Read-Host "Type 'agree' to accept these terms and make the model (anything else cancels)"
  if ($agree.Trim() -ne "agree") { Write-Host "Cancelled."; exit 1 }
}

Write-Host ""
Write-Host "Checking the files on Hugging Face ..."
$modelFiles = Get-HfFileList $source.Repo $source.Revision -Recursive
if ($null -eq $modelFiles) { Fail "Could not get the file list of $($source.Repo)." }
if ($source.Files.Count -gt 0) {
  foreach ($f in $source.Files) {
    if (@($modelFiles | Where-Object { $_.path -eq $f }).Count -eq 0) { Fail "$f was not found in $($source.Repo)." }
  }
  $modelFiles = @($modelFiles | Where-Object { $source.Files -contains $_.path })
}
$codecEntry = @(Get-HfFileList $DacvaeSource.Repo $DacvaeSource.Revision | Where-Object { $_.path -eq $DacvaeSource.File })[0]
if ($null -eq $codecEntry) { Fail "$($DacvaeSource.File) was not found in $($DacvaeSource.Repo)." }
if (@($modelFiles | Where-Object { $_.path -eq "model.safetensors" }).Count -eq 0) {
  Fail "model.safetensors was not found in $($source.Repo)."
}
$downloads = @($modelFiles | ForEach-Object { [pscustomobject]@{ Source = $source; Entry = $_; Dest = Join-Path $sourceDir ($_.path -replace '/', '\') } }) +
             [pscustomobject]@{ Source = $DacvaeSource; Entry = $codecEntry; Dest = $codecFile }
$downloadBytes = [int64](($downloads | Where-Object { -not (Test-Path -LiteralPath $_.Dest) } | ForEach-Object { [int64]$_.Entry.size } | Measure-Object -Sum).Sum)
$outputBytes = [int64](($todo | Measure-Object SizeGB -Sum).Sum * 1e9)
$free = (New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($root))).AvailableFreeSpace
Write-Host ("  Download: {0:N2} GB into {1}\sources (kept for later conversions unless deleted)" -f ($downloadBytes / 1e9), $root)
Write-Host ("  Output:   {0:N2} GB into {1}\models ({2})" -f ($outputBytes / 1e9), $root, (($todo | ForEach-Object { $_.Type.ToUpperInvariant() }) -join ", "))
Write-Host ("  Free space on the drive: {0:N2} GB" -f ($free / 1e9))
Write-Host ("  The conversion reads the {0:N1} GB checkpoint and takes a few minutes per type." -f $source.CheckpointGB)
if ($free -lt $downloadBytes + $outputBytes + 1e9) { Fail "Not enough free space on the drive." }
if (-not $Yes) {
  $answer = Read-Host "Continue? [y/N]"
  if ($answer -notmatch '^(y|yes)$') { Write-Host "Cancelled."; exit 1 }
}

foreach ($d in $downloads) {
  if ($null -ne $d.Entry.lfs -and -not (Test-Path -LiteralPath $d.Dest)) {
    Write-Host ""
    Write-Host ("=== {0} ({1:N2} GB)" -f $d.Entry.path, ([int64]$d.Entry.size / 1e9))
  }
  if (-not (Save-HfFile $d.Source.Repo $d.Source.Revision $d.Entry $d.Dest "convert_model.bat")) {
    Fail "Not downloaded: $($d.Source.Repo)/$($d.Entry.path)"
  }
}
Write-Host ""
Write-Host "All source files are in place."

$checkpoint = Join-Path $sourceDir "model.safetensors"
$header = Read-SafetensorsHeader $checkpoint
$metadata = $header.__metadata__
if ($null -eq $metadata -or $null -eq $metadata.config_json -or $null -eq $metadata.text_encoder_config_json) {
  Fail "$checkpoint has no Irodori config in its metadata."
}
$isV5 = $null -ne ($metadata.config_json | ConvertFrom-Json).prefix_dim
if ($isV5 -ne $source.V5) {
  Fail ("$checkpoint is " + $(if ($isV5) { "a v5" } else { "not a v5" }) + " checkpoint, but $($source.Name) expects " +
        $(if ($source.V5) { "v5." } else { "v3/v4." }))
}
if ($source.V5 -and -not (Test-Path -LiteralPath (Join-Path $sourceDir "tokenizer\tokenizer.json"))) {
  Fail "Missing checkpoint tokenizer: $(Join-Path $sourceDir 'tokenizer\tokenizer.json')"
}
$fallbacks = @(Get-KQuantFallbacks $header)
$work = Join-Path ([IO.Path]::GetTempPath()) ("irodori_gguf_" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $work | Out-Null
$failed = @()
try {
  # The config JSON goes into the GGUF as the sidecars the runtime reads.
  $utf8 = New-Object Text.UTF8Encoding $false
  $sidecars = @{ "model_config.json" = $metadata.config_json; "text_encoder_config.json" = $metadata.text_encoder_config_json }
  foreach ($name in $sidecars.Keys) { [IO.File]::WriteAllText((Join-Path $work $name), $sidecars[$name] + "`n", $utf8) }
  foreach ($m in $todo) {
    $dest = Get-LauncherModelFile $m $root
    $partial = $dest -replace '\.gguf$', '.converting.gguf'
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
    $arguments = @("--family", $source.Family, "--input", "model_weights=$checkpoint", "--input", "codec_weights=$codecFile",
                   "--root", $sourceDir, "--type", $m.Type, "--output", $partial, "--overwrite")
    foreach ($name in $sidecars.Keys) { $arguments += @("--sidecar", "$(Join-Path $work $name)=$name") }
    if ($m.Type -like "q*_k") { foreach ($name in $fallbacks) { $arguments += @("--keep-type", "model_weights/$name=q8_0") } }
    Write-Host ""
    Write-Host "=== $($m.Title)"
    $clock = [Diagnostics.Stopwatch]::StartNew()
    & $converter @arguments
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $partial)) {
      Write-Host "  audiocpp_gguf.exe failed (exit code $LASTEXITCODE)." -ForegroundColor Red
      Remove-Item -LiteralPath $partial -ErrorAction SilentlyContinue
      $failed += $m
      continue
    }
    Move-Item -LiteralPath $partial -Destination $dest -Force
    Write-Host ("  Done in {0:N1} min: {1} ({2:N2} GB)" -f $clock.Elapsed.TotalMinutes, $dest, ((Get-Item -LiteralPath $dest).Length / 1e9)) -ForegroundColor Green
  }
} finally {
  Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host ""
if ($failed.Count -gt 0) {
  Fail ("Not converted: " + (($failed | ForEach-Object { $_.Title }) -join ", "))
}

# The codec is shared by every model here, so it goes only with the last model's sources.
$sources = Join-Path $root "sources"
$codecDir = Split-Path -Parent $codecFile
$others = @($ConvertSources | Where-Object { $_.Key -ne $source.Key -and (Test-Path -LiteralPath (Join-Path $sources $_.Folder)) })
$toDelete = @($sourceDir) + $(if ($others.Count -eq 0) { @($codecDir) } else { @() })
$sourceBytes = [int64]((Get-ChildItem -LiteralPath $toDelete -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum)
$remove = $DeleteSource
if (-not $remove -and -not $Yes) {
  $answer = Read-Host ("Delete the downloaded source files of {0} ({1:N2} GB)? They are only needed to make another type. [y/N]" -f $source.Name, ($sourceBytes / 1e9))
  $remove = $answer -match '^(y|yes)$'
}
if ($remove) {
  Remove-Item -LiteralPath $toDelete -Recurse -Force -ErrorAction SilentlyContinue
  if ((Test-Path -LiteralPath $sources) -and @(Get-ChildItem -LiteralPath $sources -Force).Count -eq 0) { Remove-Item -LiteralPath $sources }
  if ($others.Count -gt 0) { Write-Host "Deleted the source files (the DACVAE codec is kept for the other models in $sources)." }
  else { Write-Host "Deleted the source files." }
} else {
  Write-Host "Kept the source files in $sources (delete the folder when no longer needed)."
}
Write-Host "Next: run start_server.bat (it adds the converted models to server_config.json)."
