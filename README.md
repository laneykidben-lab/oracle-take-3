# ORACLE (standalone)

Tauri v2 app: your `index.html` unchanged, shown in the operating system's own webview (no bundled Chromium),
plus the local `llama-server`, which the app starts on launch and stops on exit.

## Move from your old build
1. **Windows:** drag the old ORACLE folder onto `migrate.bat`. **macOS/Linux:** `./migrate.sh /path/to/old/ORACLE`.
   It copies `ASK.mp3`, `ANSWER.mp3`, `voice.wav` into `src/`, the `.gguf` model into `src-tauri/engine/`, and
   `llama-server` with its libraries into `src-tauri/engine/<os>-<arch>/`. It prints `MISSING` for anything it cannot find.
2. If the old build started llama-server with special options (GPU layers, threads, context size), put them in
   `src-tauri/engine/oracle.config.json` as `{"args": ["-c","4096","-ngl","99"]}`. Default is `-c 4096`.

## Build (on each OS you want to ship; Tauri does not cross-compile)
Install once: Rust (https://rustup.rs). Windows also needs Visual Studio Build Tools (C++) and the WebView2 runtime
(already on Windows 11). Linux needs `libwebkit2gtk-4.1-dev build-essential libssl-dev libxdo-dev librsvg2-dev`.
macOS needs `xcode-select --install`. Then run `build.bat` or `./build.sh`.

Output: installers in `src-tauri/target/release/bundle/` (shortcut/app name: **ORACLE**), and on Windows/Linux a
portable folder `portable/ORACLE/` (run `ORACLE` from there).

## Other operating systems
Add that platform's `llama-server` to `src-tauri/engine/<os>-<arch>/` (tags: windows-x64, windows-arm64, macos-arm64,
macos-x64, linux-x64, linux-arm64). The model is shared. Supported: Windows 10/11, macOS 10.15+, Linux with WebKitGTK 4.1.

## Notes
- Esc quits. The window is borderless fullscreen. Behavior of the page itself is unchanged.
- Windows installers (NSIS/MSI) cannot hold a model over about 2 GB: use the portable folder instead.
- macOS may quarantine an unsigned llama-server: `xattr -dr com.apple.quarantine ORACLE.app`.
