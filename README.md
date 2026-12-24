## Dotfiles Setup
These are my personal dotfiles for Void Linux, managed with [GNU Stow](https://www.gnu.org/software/stow/).

Included packages: `bash`, `fuzzel`, `kitty`, `niri`, `nvim`, `starship`.

## Requirements
Void Linux with `xbps-install`, `git`, `stow`, `age`, and `sudo`. The bootstrap script installs missing base tools.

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
- installs base tools (`git`, `stow`, `age`)
- installs the packages listed in `packages.txt` with `xbps-install`
- enables the runit services listed in `services.txt` by symlinking them into `/var/service`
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

## Runit services
`services.txt` lists the runit services enabled on this system. Disable a service by removing its symlink:
```bash
sudo rm /var/service/<service>
```

## Secrets
Secrets are encrypted with [age](https://github.com/FiloSottile/age). The age private key is kept at `~/.config/age/keys.txt` (outside the repository); `secrets/secrets.age` is safe to commit.

```bash
./scripts/secrets.sh init   # create the age key if needed
./scripts/secrets.sh edit   # decrypt, edit, and re-encrypt secrets/secrets.age
./scripts/secrets.sh show   # print the decrypted secrets
```
Store shell-compatible lines (for example `export API_KEY=...`) and load them with:
```bash
eval "$(./scripts/secrets.sh show)"
```
Back up the age key separately; without it the encrypted secrets cannot be recovered.
