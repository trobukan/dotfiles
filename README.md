## Dotfiles Setup
These are my personal dotfiles for Void Linux, managed with [GNU Stow](https://www.gnu.org/software/stow/).

Included packages: `bash`, `fuzzel`, `kitty`, `niri`, `nvim`, `starship`.

## Requirements
Void Linux with `xbps-install`, `git`, `stow`, and `sudo`. The bootstrap script installs missing base tools.

## Installation
1. Clone this repository into your `$HOME` directory:
```bash
git clone git@github.com:trobukan/dotfiles.git ~/dotfiles
```
2. Change into the dotfiles directory and run the bootstrap script:
```bash
cd ~/dotfiles
./bootstrap.sh
```
The bootstrap script:
- installs base tools (`git`, `stow`)
- installs the packages listed in `packages.txt` with `xbps-install`
- restows every package directory into `$HOME` with `stow --restow`

## Manual Stow usage
Restow a package after adding or removing files:
```bash
stow -R <package>
```
Remove a package's symlinks from `$HOME`:
```bash
stow -D <package>
```

## Updating the package list
`packages.txt` contains manually installed XBPS packages without version numbers. Regenerate it with:
```bash
xbps-query -m | while IFS= read -r pkg; do xbps-uhelper getpkgname "$pkg"; done | sort -u > packages.txt
```
