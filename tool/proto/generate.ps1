# Generates the Dart classes of proto/mihon_backup.proto into
# lib/data/mihon/proto/. The generated files are committed, so building the
# app does not need protoc.
#
# Needs protoc (https://github.com/protocolbuffers/protobuf/releases) on
# PATH or in tool/.cache/protoc/bin, and the Dart plugin:
#     dart pub global activate protoc_plugin
$ErrorActionPreference = 'Stop'
$root = Resolve-Path "$PSScriptRoot\..\.."
$protoc = Join-Path $root 'tool\.cache\protoc\bin\protoc.exe'
if (-not (Test-Path $protoc)) { $protoc = (Get-Command protoc).Source }
$plugin = Join-Path $env:LOCALAPPDATA 'Pub\Cache\bin\protoc-gen-dart.bat'
$out = Join-Path $root 'lib\data\mihon\proto'
New-Item -ItemType Directory -Force $out | Out-Null
& $protoc "--plugin=protoc-gen-dart=$plugin" "--dart_out=$out" `
  "--proto_path=$(Join-Path $root 'proto')" 'mihon_backup.proto'
if ($LASTEXITCODE -ne 0) { throw "protoc failed ($LASTEXITCODE)" }
Get-ChildItem $out | ForEach-Object { $_.Name }
