#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

case "$*" in
  ""|--base|--dev|--links-only) ;;
  *) echo "Usage: ./doctor.sh [--base | --dev | --links-only]" >&2; exit 2 ;;
esac

passed=0 warnings=0 errors=0
check() {
  local severity=$1 label=$2
  shift 2
  if "$@" >/dev/null 2>&1; then
    printf '[OK]   %s\n' "$label"
    passed=$((passed+1))
  elif [[ $severity == warn ]]; then
    printf '[WARN] %s\n' "$label"
    warnings=$((warnings+1))
  else
    printf '[FAIL] %s\n' "$label"
    errors=$((errors+1))
  fi
}

check_kitty_config() {
  local output
  if ! output=$(kitty +runpy 'from kitty.config import load_config; load_config("kitty/.config/kitty/kitty.conf")' 2>&1) ||
     [[ $output == *"Ignoring unknown config key"* || $output == *"Could not find included config file:"* ]]; then
    printf '       %s\n' "$output" >&3
    return 1
  fi
}

modules=(bash git nvim starship)
commands=(stow nvim starship git zoxide fzf rg fd)
case ${1:-} in
  --dev) commands+=(go rustc node python3 lua shellcheck gh stylua) ;;
  ""|--links-only)
    modules+=(fuzzel kitty librewolf mako niri thunar)
    commands+=(fuzzel kitty mako makoctl niri notify-send thunar wpctl) ;;
esac

echo "Dotfiles health check"
if [[ ${1:-} != --links-only ]]; then
  for cmd in "${commands[@]}"; do
    check error "$cmd" command -v "$cmd"
  done
  check error "Bash startup syntax" bash -n bash/.bashrc
  check error "Bootstrap syntax" bash -n bootstrap.sh
  if [[ $# == 0 ]]; then
    check error "Niri config (run niri validate for details)" niri validate -c niri/.config/niri/config.kdl
    check error "Fuzzel config" fuzzel --config=fuzzel/.config/fuzzel/fuzzel.ini --check-config
    check error "Kitty config" check_kitty_config 3>&1
    check warn "3270 Nerd Font Mono" grep -Fq '3270 Nerd Font Mono' <<<"$(fc-match -f '%{family}' '3270 Nerd Font Mono' 2>/dev/null || :)"
    check warn "PipeWire connection" timeout 3 pw-cli info 0
    check warn "WirePlumber" pgrep -u "$UID" -x wireplumber
    check warn "Default audio output" timeout 3 wpctl get-volume @DEFAULT_AUDIO_SINK@
    check warn "Mako session" timeout 3 makoctl mode
    check warn "Optional wallpaper" test -r "$HOME/wallpapers/default.png"
  elif [[ $1 == --dev ]]; then
    check error "Lua formatting" stylua --check nvim/.config/nvim
  fi
fi

# Compare file identities so both folded directories and individual Stow links work.
check_links() {
  local module=$1 source target failed=0
  [[ -d $module ]] || return 1
  while IFS= read -r -d '' source; do
    target=$HOME/${source#*/}
    if [[ ! $source -ef $target ]]; then
      printf '       %s should point to %s/%s\n' "$target" "$PWD" "$source" >&3
      failed=1
    fi
  done < <(find "$module" -type f ! -name .gitignore -print0)
  return "$failed"
}
for module in "${modules[@]}"; do
  check error "$module links" check_links "$module" 3>&1
done
printf '%d checks passed, %d warnings, %d errors\n' "$passed" "$warnings" "$errors"
((errors == 0))
