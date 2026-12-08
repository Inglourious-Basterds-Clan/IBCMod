use arma_rs::{arma, Context, Extension};

use enigo::{Enigo, Key, KeyboardControllable};

mod server_status;

const EXT: &str = "ibc_mods";

fn screenshot() {
    Enigo::new().key_click(Key::F12);
}

/// Query a server over Steam A2S on a background thread and answer via `ExtensionCallback`.
/// `id` is passed back untouched so SQF knows which server the answer belongs to:
/// `["ibc_mods", "server_status", "[id,""Online"",state,mission,players,max,map,name]"]`
/// or `["ibc_mods", "server_status", "[id,""Offline"",error]"]`.
fn server_status(ctx: Context, id: String, host: String, query_port: u16) {
    std::thread::spawn(move || {
        let mut data = vec![id];
        match server_status::query(&host, query_port) {
            Ok(info) => data.extend(info.to_list()),
            Err(e) => data.extend(["Offline".to_string(), e]),
        };
        let _ = ctx.callback_data(EXT, "server_status", data);
    });
}

#[arma]
fn init() -> Extension {
    Extension::build()
        .command("screenshot", screenshot)
        .command("server_status", server_status)
        .finish()
}
