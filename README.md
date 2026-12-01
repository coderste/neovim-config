# NeoVim config setup

Contains all the stuff for getting neovim looking and working how I prefer

[Keybinding reference for VS Code users](KEYBINDINGS.md)

## Install or update the local config

Run `./setup.sh` from this checkout. It uses Git and rsync to copy the tracked
`init.lua`, `lazy-lock.json`, and Lua config files into `~/.config/nvim`. It
honors `XDG_CONFIG_HOME` and `NVIM_APPNAME` when set.

Each run saves any files it replaces in a sibling backup directory and prints
its path. Local-only files such as `lua/coderste/secrets.lua` stay in place.

Open Neovim after setup so Lazy and Mason can install the configured plugins
and tools. For Rust, open a `.rs` file in a Cargo project and use `:LspInfo` to
check that `rust_analyzer` attached once Mason finishes installing it.
