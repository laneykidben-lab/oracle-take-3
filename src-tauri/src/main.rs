#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]
use std::{path::PathBuf, process::{Child, Command, Stdio}, sync::Mutex};
use tauri::{Manager, RunEvent};

struct Engine(Mutex<Option<Child>>);

// engine/<os>-<arch>/ is searched before engine/, in the bundled resources and then next to the executable
fn engine_dirs(app: &tauri::AppHandle) -> Vec<PathBuf> {
    let tag = format!(
        "{}-{}",
        std::env::consts::OS,
        match std::env::consts::ARCH { "x86_64" => "x64", "aarch64" => "arm64", a => a }
    );
    let mut roots = vec![];
    if let Ok(r) = app.path().resource_dir() { roots.push(r.join("engine")); }
    if let Some(d) = std::env::current_exe().ok().and_then(|e| e.parent().map(|p| p.to_path_buf())) { roots.push(d.join("engine")); }
    roots.into_iter().flat_map(|r| [r.join(&tag), r]).collect()
}

fn start_engine(app: &tauri::AppHandle) -> Option<Child> {
    let dirs = engine_dirs(app);
    let name = if cfg!(windows) { "llama-server.exe" } else { "llama-server" };
    let bin = dirs.iter().map(|d| d.join(name)).find(|p| p.is_file())?;
    let model = dirs.iter().filter_map(|d| std::fs::read_dir(d).ok()).flat_map(|r| r.flatten()).map(|e| e.path())
        .find(|p| p.extension().map_or(false, |x| x.eq_ignore_ascii_case("gguf")))?;
    // optional engine/oracle.config.json: {"args": ["-c","4096","-t","6"]} replaces the default extra arguments
    let cfg: serde_json::Value = dirs.iter().map(|d| d.join("oracle.config.json")).find(|p| p.is_file())
        .and_then(|p| std::fs::read_to_string(p).ok()).and_then(|s| serde_json::from_str(&s).ok())
        .unwrap_or(serde_json::json!({}));
    let extra: Vec<String> = match cfg["args"].as_array() {
        Some(a) => a.iter().filter_map(|v| v.as_str().map(String::from)).collect(),
        None => vec!["-c".into(), "4096".into()],
    };
    let dir = bin.parent()?.to_path_buf();
    let mut c = Command::new(&bin);
    c.current_dir(&dir).arg("-m").arg(model).args(["--host", "127.0.0.1", "--port", "18089"]).args(extra)
        .env("LD_LIBRARY_PATH", &dir).env("DYLD_LIBRARY_PATH", &dir)
        .stdin(Stdio::null()).stdout(Stdio::null()).stderr(Stdio::null());
    #[cfg(windows)]
    { use std::os::windows::process::CommandExt; c.creation_flags(0x08000000); }
    c.spawn().ok()
}

#[tauri::command]
fn quit(app: tauri::AppHandle) { app.exit(0); }

fn main() {
    tauri::Builder::default()
        .manage(Engine(Mutex::new(None)))
        .setup(|app| {
            let child = start_engine(app.handle());
            *app.state::<Engine>().0.lock().unwrap() = child;
            Ok(())
        })
        .invoke_handler(tauri::generate_handler![quit])
        .build(tauri::generate_context!())
        .expect("failed to build ORACLE")
        .run(|app, ev| {
            if let RunEvent::Exit = ev {
                if let Some(mut c) = app.state::<Engine>().0.lock().unwrap().take() { let _ = c.kill(); }
            }
        });
}
