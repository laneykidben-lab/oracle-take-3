#!/bin/sh
# usage: ./migrate.sh /path/to/old/ORACLE
OLD="${1:?usage: ./migrate.sh /path/to/old/ORACLE}"
H="$(cd "$(dirname "$0")" && pwd)"
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) T=linux-x64;; Linux-aarch64|Linux-arm64) T=linux-arm64;;
  Darwin-arm64) T=macos-arm64;; Darwin-x86_64) T=macos-x64;; *) echo "unsupported platform"; exit 1;;
esac
mkdir -p "$H/src-tauri/engine/$T" "$H/src"
for n in ASK.mp3 ANSWER.mp3 voice.wav; do
  f=$(find "$OLD" -type f -iname "$n" | head -n1)
  if [ -n "$f" ]; then cp "$f" "$H/src/" && echo "ok       $n"; else echo "MISSING  $n"; fi
done
m=$(find "$OLD" -type f -iname '*.gguf' | head -n1)
if [ -n "$m" ]; then cp "$m" "$H/src-tauri/engine/" && echo "ok       $(basename "$m")"; else echo "MISSING  model (*.gguf)"; fi
b=$(find "$OLD" -type f -name llama-server | head -n1)
if [ -n "$b" ]; then
  for f in "$(dirname "$b")"/*; do case "$f" in *.gguf) ;; *) [ -f "$f" ] && cp "$f" "$H/src-tauri/engine/$T/";; esac; done
  chmod +x "$H/src-tauri/engine/$T/llama-server"; echo "ok       llama-server + its libraries -> engine/$T"
else echo "MISSING  llama-server (a Windows build has llama-server.exe: run migrate.bat on Windows instead)"; fi
