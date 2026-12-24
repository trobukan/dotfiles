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
  printf 'error: sudo is required to install packages and enable services\n' >&2
  exit 1
fi

# Base tools required by the bootstrap and secrets helper.
$SUDO xbps-install -Sy git stow age

# Install manually installed system packages.
if [[ -f packages.txt ]]; then
  mapfile -t packages < <(awk 'NF && $1 !~ /^#/' packages.txt)
  if ((${#packages[@]} > 0)); then
    $SUDO xbps-install -Sy "${packages[@]}"
  fi
else
  printf 'warning: packages.txt not found, skipping package installation\n' >&2
fi

# Enable runit services.
if [[ -f services.txt ]]; then
  if [[ -d /var/service ]]; then
    mapfile -t services < <(awk 'NF && $1 !~ /^#/' services.txt)
    for svc in "${services[@]}"; do
      if [[ ! -d "/etc/sv/$svc" ]]; then
        printf 'warning: service %s not found in /etc/sv, skipping\n' "$svc" >&2
        continue
      fi
      if [[ -e "/var/service/$svc" || -L "/var/service/$svc" ]]; then
        continue
      fi
      $SUDO ln -s "/etc/sv/$svc" "/var/service/$svc"
      printf 'enabled service: %s\n' "$svc"
    done
  else
    printf 'warning: /var/service not found, skipping service setup\n' >&2
  fi
else
  printf 'warning: services.txt not found, skipping service setup\n' >&2
fi

# Stow every package directory except helper/secret directories.
shopt -s nullglob
for pkg_dir in */; do
  pkg="${pkg_dir%/}"
  case "$pkg" in
    scripts|secrets) continue ;;
  esac
  stow --restow --target="$HOME" "$pkg"
done

printf 'Done. Run scripts/secrets.sh init if you need encrypted secrets.\n'
