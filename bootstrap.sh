#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

if [[ ${EUID} -eq 0 ]]; then
  printf 'error: run this script as your normal user (it uses sudo where needed)\n' >&2
  exit 1
fi

if command -v sudo >/dev/null 2>&1; then
  SUDO=sudo
else
  printf 'error: sudo is required to install packages\n' >&2
  exit 1
fi

$SUDO xbps-install -Sy git stow age

if [[ -f packages.txt ]]; then
  mapfile -t packages < <(awk 'NF && $1 !~ /^#/' packages.txt)
  if ((${#packages[@]} > 0)); then
    $SUDO xbps-install -Sy "${packages[@]}"
  fi
else
  printf 'warning: packages.txt not found, skipping package installation\n' >&2
fi

shopt -s nullglob
for pkg_dir in */; do
  pkg="${pkg_dir%/}"
  case "$pkg" in
    scripts|secrets) continue ;;
  esac
  stow --restow --target="$HOME" "$pkg"
done

printf 'Done. Run scripts/secrets.sh init if you need encrypted secrets.\n'
