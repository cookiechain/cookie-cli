use std::sync::LazyLock;

pub const JSON_RPC_URL: &str = "https://rpc.cookiescan.io";

pub static CONFIG_FILE: LazyLock<Option<String>> = LazyLock::new(|| {
    dirs_next::home_dir().map(|mut path| {
        path.extend([".config", "cookie", "install", "config.yml"]);
        path.to_str().unwrap().to_string()
    })
});

pub static USER_KEYPAIR: LazyLock<Option<String>> = LazyLock::new(|| {
    dirs_next::home_dir().map(|mut path| {
        path.extend([".config", "cookie", "id.json"]);
        path.to_str().unwrap().to_string()
    })
});

pub static DATA_DIR: LazyLock<Option<String>> = LazyLock::new(|| {
    dirs_next::home_dir().map(|mut path| {
        path.extend([".local", "share", "cookie", "install"]);
        path.to_str().unwrap().to_string()
    })
});
