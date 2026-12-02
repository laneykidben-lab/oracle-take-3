@echo off
cd /d "%~dp0"
where cargo >nul 2>&1 || (echo Install Rust first: https://rustup.rs & pause & exit /b 1)
cargo tauri --version >nul 2>&1 || cargo install tauri-cli --version "^2" --locked
cargo tauri build || (pause & exit /b 1)
rmdir /s /q portable\ORACLE 2>nul
mkdir portable\ORACLE
copy /y src-tauri\target\release\ORACLE.exe portable\ORACLE\ >nul
xcopy /e /i /y src-tauri\engine portable\ORACLE\engine >nul
echo Installers: src-tauri\target\release\bundle    Portable: portable\ORACLE
pause
