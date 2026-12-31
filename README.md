# Dotfiles for Void Linux

Personal Bash, Git, Neovim, Starship, Fuzzel, Kitty, Mako, Niri and Thunar configuration managed with GNU Stow.

## Install

Start with a working Void system, Git and Bash. Run as a regular user. Package installation uses `sudo` and `xbps-install`. The preview and links-only modes require GNU Stow to be installed already.

```bash
git clone https://github.com/trobukan/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh --dry-run
./bootstrap.sh
```

The default installs `base` and `desktop` and links all modules. The script checks for conflicts before installing profile packages. If Stow itself is missing, a regular install installs it first. Before calling `sudo`, it skips packages that are already installed. Stow folds package folders where possible, so new files added inside them belong to this repository. Shared directories such as `~/.config/gtk-3.0` and `~/.librewolf/managed-storage` are kept real by creating them first. Back up conflicting files yourself and rerun the preview. `--dry-run` simulates Stow and prints package commands; it does not resolve dependencies or run sudo.

```bash
./bootstrap.sh --dotfiles-only                      # link all modules, skip XBPS
./bootstrap.sh --unlink                             # remove links and LibreWolf CSS symlinks
./bootstrap.sh --profile base                      # terminal environment only
./bootstrap.sh --profile desktop --profile dev     # desktop and development
./bootstrap.sh --profile desktop --profile gaming --dry-run
```

Providing any profile replaces the default selection. Every selection includes `base`. Only `desktop` adds the Fuzzel, Kitty, LibreWolf, Mako, Niri and Thunar links. Existing links for unselected modules are left alone.

`--unlink` removes the links managed by Stow and any LibreWolf profile CSS symlinks with the exact absolute destination used by the installer. It keeps packages, profile data, custom CSS files and symlinks with other destinations (including relative ones). Combine it with `--profile base` or `--profile desktop` to limit which modules are unlinked; other links are left alone. `--unlink --dry-run` previews both Stow and LibreWolf profile links.

The `thunar` module installs the Olive theme for GTK 3 and GTK 4 applications, including file choosers. Both versions import `~/.config/gtk-3.0/olive.css`. Thunar keeps its own 16 pt layout; other GTK windows use 14 pt. Back up and reconcile any existing `gtk.css` files or GTK 3 `settings.ini` before running Stow.

To request dark mode from desktop portals and compatible apps, select the Olive icons and enable monochrome icons in Thunar's sidebar, run the following in your desktop session:

```bash
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
gsettings set org.gnome.desktop.interface icon-theme Olive
xfconf-query -c thunar -p /misc-symbolic-icons-in-sidepane -n -t bool -s true
```

Reopen running apps to reload the CSS. If a portal still shows the previous file chooser theme, sign out and back in. Sandboxed apps or apps with their own themes may only honor the dark preference.

The details view uses fixed background stripes for 16 pt text and 38% zoom. Adjust the stripe size and offset in `gtk.css` if you change the row height.

| Profile | Contents |
| --- | --- |
| `base` | Bash, Git, Neovim, Starship and CLI tools |
| `desktop` | Niri, Kitty, Mako, Fuzzel, Thunar, Firefox, fonts and audio |
| `dev` | Compilers, language tools, GitHub CLI, ShellCheck, Docker and PostgreSQL |
| `optional` | Creative applications, extra utilities, editors and JDKs |
| `gaming` | Steam, Prism Launcher and 32-bit libraries |
| `nvidia` | Proprietary NVIDIA driver and 32-bit libraries |

`gaming` and `nvidia` enable nonfree and multilib repositories before installing packages. Use them only on compatible x86_64 glibc systems. Review `packages/*.txt` before installing. Keep one package per line; comments start with `#`. Removing a line never uninstalls software. Configure boot, storage, system services and hardware separately. Discord and LibreWolf require separate installation on this setup.

## LibreWolf and Sidebery

Install LibreWolf and Sidebery separately. Enable `toolkit.legacyUserProfileCustomizations.stylesheets` in `about:config`, then run `./bootstrap.sh --dotfiles-only` and restart LibreWolf. The desktop profile links the shared CSS into profiles under `~/.config/librewolf/librewolf/` with Sidebery installed. It preserves existing CSS files; back them up and merge any custom rules before replacing them.

The layout hides the native tabs in favor of Sidebery. It highlights unread tabs, playing or muted audio, discarded tabs and collapsed groups. The user-level Sidebery settings in `~/.librewolf/managed-storage/` enable unread marks and arrange pinned icons at the top. Browser profiles and session data stay outside the repository.

## Health checks

Run `./doctor.sh` after installation. It checks commands, Bash syntax, Niri, Fuzzel and Kitty configuration and the installed files for every Stow module. Session services, the font and the optional wallpaper produce warnings. A missing command, invalid configuration or mismatched file returns a nonzero exit code. The checks do not repair files or install packages.

Use `./doctor.sh --base` for a terminal-only installation. `./doctor.sh --dev` adds Go, Rust, Node.js, Python, Lua, ShellCheck, GitHub CLI and StyLua formatting checks to the base checks without requiring a desktop. Use `./doctor.sh --links-only` to check all desktop and base links without a running session or configuration validation.

GitHub Actions runs `bash ci/check.sh` on pushes and pull requests. Run it locally on Linux with Git, ShellCheck, Python 3.11+, Lua (`luac`) and GNU Stow. It checks tracked shell, Lua and TOML files, flags personal home paths, previews the bootstrap profiles, applies and removes links in a temporary home, and tests package filtering with fake XBPS tools. It does not install Void packages or start a desktop session.

## Local settings

- Bash reads `~/.bashrc.local` for machine-specific overrides, such as tool-specific `bin` directories, and reloads shared history only when another shell changed it. Tab completion ignores case and highlights matches.
- Fzf provides `Ctrl+R` for history, `Ctrl+T` to insert paths and `Alt+C` to change directories.
- Git loads shared defaults from `~/.config/git/config`, including fast-forward-only pulls and automatic upstream setup on push. Keep your identity and personal overrides in `~/.gitconfig.local` or an existing `~/.gitconfig`. On a fresh installation, use `git config --file ~/.gitconfig.local user.name "Your Name"` and set `user.email` the same way to keep personal data out of the tracked file.
- Starship shows the Git branch, working tree status, durations from 3 seconds and nonzero exit codes.
- Niri uses `~/wallpapers/default.png` when available. `Mod+B` prefers LibreWolf and falls back to Firefox. Use `Print` for interactive screenshots.
- Kitty loads its palette from `theme.conf` and Nerd Font mappings from `symbolmap.conf`.
- Niri starts Mako for desktop notifications. Kitty sends a notification when a command finishes after at least 10 seconds while the terminal is unfocused. Test delivery inside Kitty with `kitten notify "Kitty" "Test"`.
- Neovim installs plugins with MiniDeps on first launch. Run `:InstallTools` to install missing servers, formatters, Delve and CodeLLDB with Mason. Check `:Mason` and `:ConformInfo` for details. Some installers require the Go or Node.js toolchains from `dev`. `asmfmt` runs only on `.s` files inside Go modules.

## Niri shortcuts

| Keys | Action |
| --- | --- |
| `Mod+Up/Down` | Change volume by 10% with a short Mako indicator (100% cap) |
| `Mod+Left/Right` | Toggle speaker / microphone mute |
| `Mod+I` | Show time, CPU, RAM, root disk usage, audio and uptime |
| `Mod+Esc` | Open the power menu. Suspend, logout, reboot and shutdown all require confirmation. |
| `Mod+D` | Pick `~/dotfiles` or a Git or Go project up to four levels below `~/Projects` in Fuzzel. Always opens the generic Kitty session. |
| `Mod+N` | Restore the latest notification |
| `Mod+Shift+N` | Dismiss all notifications |
| `Mod+Ctrl+N` | Toggle Do Not Disturb |

## Neovim

Press **Space** and pause for the shortcut menu. The pairs below follow Space.

| Keys | Actions, in order |
| --- | --- |
| `ff` `fg` `fw` `fb` | Files, live grep, word under cursor, buffers |
| `fr` `fd` `fs` `fk` | Recent files, diagnostics, document symbols, keymaps |
| `gg` `gd` `gb` `gl` | LazyGit, diff overlay, blame, commits |
| `gs` `gr` | Stage or reset the current hunk. Navigate with `[h` and `]h`. |
| `ca` `cr` `cf` `ci` `cw` | Code actions, rename, format, inlay hints, trim trailing spaces |
| `rr` `rf` `rt` `rb` `rl` | Run, run file, test, build, repeat last command |
| `rs` `ro` | Stop a task, reopen the last task's output |
| `ss` `sr` `sl` | Save, restore or list sessions (keyed by working directory) |
| `du` `dt` | Toggle debug panels, stop debugging |
| `bd` | Close buffer while keeping the window layout |
| `bb` `bn` `bp` | Alternate, next and previous buffers |
| `bo` | Close other saved buffers, retaining modified and special buffers |
| `bv` `bh` | Pick a buffer and press Enter to open it in a vertical or horizontal split |

Use `Alt+h/j/k/l` to move lines or selections, `sa`/`sd`/`sr` to add/delete/replace surroundings, and `Ctrl+/` to toggle the terminal or hide the active floating task. With an attached language server, use `gd`, `gD`, `gi`, `grr` and `K` for definitions, declarations, implementations, references and hover.

The runner saves the current file before starting a task. Explicit `run`, `test` and `build` Makefile targets take priority; build falls back to the default Make target. Otherwise it uses Go, Cargo, Python, Lua or a single-file compiler for C, C++, Rust or `.s`/`.S`. For NASM and custom build systems, provide Make targets.

Each action has its own terminal per Neovim instance. Start a server with `Space rr`, hide it with `Ctrl+/`, then run tests with `Space rt`. Repeating an active action reopens its terminal. `Space rs` stops the only active task or lets you choose when several are running. `Space ro` shows the last command's output while its terminal buffer exists; hide it with `Ctrl+/` to keep it available.

Debug with `F5` (start/continue), `F9` (breakpoint), `F10` (over), `F11` (into) and `Shift+F11` (out). Go offers package and test launches. For C, C++ or Rust, build with debug symbols and select the executable when prompted.

## Kitty

| Keys | Action |
| --- | --- |
| `Ctrl+Shift+Enter` / `Ctrl+Shift+-` | Split right / below in the current directory |
| `Ctrl+Alt+h/j/k/l` | Focus a neighboring pane |
| `Ctrl+Shift+Z` | Toggle a maximized pane |
| `Ctrl+Shift+H` | Open history in Neovim (`/` to search, `q` to close) |
| `Ctrl+Shift+Up/Down` | Previous / next prompt |
| `Ctrl+Shift+U` | Select a URL to open |
| `Ctrl+Shift+P` then `f` / `l` | Paste a path / line |
| `Ctrl+Alt+-` / `Ctrl+Alt+U` | Decrease font size / enter Unicode |

Run from a project directory. The first layout opens Neovim, two shells and LazyGit. The Go layout immediately runs project code and tests, so use it only in trusted projects.

```bash
kitty --session ~/.config/kitty/sessions/project.conf
kitty --session ~/.config/kitty/sessions/go.conf
```

## Maintain links

From the repository root:

```bash
stow -nRv -t "$HOME" nvim  # preview
stow -R -t "$HOME" nvim   # restow
stow -D -t "$HOME" nvim   # unlink
```
