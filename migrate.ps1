param([Parameter(Mandatory=$true)][string]$Old)
$h=$PSScriptRoot; $eng="$h\src-tauri\engine"
$t=if($env:PROCESSOR_ARCHITECTURE -eq 'ARM64'){'windows-arm64'}else{'windows-x64'}
New-Item -ItemType Directory -Force "$eng\$t","$h\src" | Out-Null
$all=Get-ChildItem -LiteralPath $Old -Recurse -File -ErrorAction SilentlyContinue
foreach($n in 'ASK.mp3','ANSWER.mp3','voice.wav'){
  $f=$all|Where-Object{$_.Name -ieq $n}|Select-Object -First 1
  if($f){Copy-Item $f.FullName "$h\src" -Force;"ok       $n"}else{"MISSING  $n"}}
$m=$all|Where-Object{$_.Extension -ieq '.gguf'}|Select-Object -First 1
if($m){Copy-Item $m.FullName $eng -Force;"ok       $($m.Name)"}else{"MISSING  model (*.gguf)"}
$b=$all|Where-Object{$_.Name -ieq 'llama-server.exe'}|Select-Object -First 1
if($b){Get-ChildItem -LiteralPath $b.DirectoryName -File|Where-Object{$_.Extension -ine '.gguf'}|Copy-Item -Destination "$eng\$t" -Force;"ok       llama-server + its libraries -> engine\$t"}else{"MISSING  llama-server.exe"}
