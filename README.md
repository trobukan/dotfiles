# Dotfiles for Void Linux

Personal Bash, Neovim, Starship, Fuzzel, Kitty and Niri configuration managed with GNU Stow.

## Install

Start with a working Void system, Git and Bash. Run as a regular user. Package installation uses `sudo` and `xbps-install`. The preview and links-only modes require GNU Stow to be installed already.

```bash
git clone https://github.com/trobukan/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh --dry-run
./bootstrap.sh
```

The default installs `base` and `desktop` and links all six modules. The script checks for conflicts before installing profile packages. If Stow itself is missing, a regular install installs it first. Back up conflicting files yourself and rerun the preview. `--dry-run` simulates Stow and prints package commands; it does not resolve dependencies or run sudo.

```bash
./bootstrap.sh --dotfiles-only                      # link all modules, skip XBPS
./bootstrap.sh --profile base                      # terminal environment only
./bootstrap.sh --profile desktop --profile dev     # desktop and development
./bootstrap.sh --profile desktop --profile gaming --dry-run
```

Providing any profile replaces the default selection. Every selection includes `base`. Only `desktop` adds the Fuzzel, Kitty and Niri links. Existing links for unselected modules are left alone.

| Profile | Contents |
| --- | --- |
| `base` | Bash, Neovim, Starship and CLI tools |
| `desktop` | Niri, Kitty, Fuzzel, Firefox, fonts and audio |
| `dev` | Compilers, language tools, Docker and PostgreSQL |
| `optional` | Creative applications, extra utilities, editors and JDKs |
| `gaming` | Steam, Prism Launcher and 32-bit libraries |
| `nvidia` | Proprietary NVIDIA driver and 32-bit libraries |

`gaming` and `nvidia` enable nonfree and multilib repositories before installing packages. Use them only on compatible x86_64 glibc systems. Review `packages/*.txt` before installing. Keep one package per line; comments start with `#`. Removing a line never uninstalls software. Configure boot, storage, system services and hardware separately. Discord and LibreWolf require separate installation on this setup.

## Local settings

- Bash reads `~/.bashrc.local` for machine-specific overrides.
- Niri uses `~/wallpapers/default.png` when available. `Mod+B` prefers LibreWolf and falls back to Firefox. Use `Print` for interactive screenshots.
- Kitty loads its palette from `theme.conf` and Nerd Font mappings from `symbolmap.conf`.
- Neovim installs plugins with MiniDeps on first launch. Run `:InstallTools` to install missing servers and formatters with Mason. Check `:Mason` and `:ConformInfo` for details. Some installers require the Go or Node.js toolchains from `dev`. `asmfmt` runs only on `.s` files inside Go modules.

## Maintain links

From the repository root:

```bash
stow -nRv -t "$HOME" nvim  # preview
stow -R -t "$HOME" nvim   # restow
stow -D -t "$HOME" nvim   # unlink
```
