#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

usage() {
  echo "Usage: ./bootstrap.sh [--dry-run] [--dotfiles-only]"
  echo "       ./bootstrap.sh [--dry-run] [--unlink] [--profile NAME ...]"
  echo "Profiles: base, desktop (default), dev, optional, gaming, nvidia"
}

dry_run=false
links_only=false
unlink=false
profiles=()
while (($#)); do
  case $1 in
    --dry-run) dry_run=true ;;
    --dotfiles-only) links_only=true ;;
    --unlink) unlink=true ;;
    --profile)
      case ${2:-} in
        base|desktop|dev|optional|gaming|nvidia) profiles+=("$2"); shift ;;
        *) usage >&2; exit 2 ;;
      esac ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done

if $links_only && $unlink; then
  usage >&2
  exit 2
fi
if $links_only && ((${#profiles[@]})); then
  usage >&2
  exit 2
fi
if ((EUID == 0)) && ! $dry_run; then
  echo "Run as your normal user." >&2
  exit 1
fi

modules=(bash git nvim starship)
files=(packages/base.txt)
packages=()
repos=()
if $links_only || ((${#profiles[@]} == 0)); then
  profiles=(desktop)
fi
for profile in "${profiles[@]}"; do
  case $profile in
    base) continue ;;
    desktop) modules+=(fuzzel kitty librewolf mako niri thunar) ;;
    gaming|nvidia)
      repos=(void-repo-nonfree void-repo-multilib void-repo-multilib-nonfree) ;;
  esac
  files+=("packages/$profile.txt")
done

install_packages() {
  if $dry_run; then
    printf 'sudo xbps-install -Sy %s\n' "$*"
    return
  fi
  local package
  local -a missing=()
  for package in "$@"; do
    xbps-query "$package" >/dev/null 2>&1 || missing+=("$package")
  done
  ((${#missing[@]})) || return 0
  sudo xbps-install -Sy "${missing[@]}"
}

if ! $links_only && ! $unlink; then
  for file in "${files[@]}"; do
    [[ -s $file ]] || { echo "Missing or empty: $file" >&2; exit 1; }
  done
  mapfile -t packages < <(awk 'NF && $1 !~ /^#/ && !seen[$1]++ {print $1}' "${files[@]}")
fi

if ! command -v stow >/dev/null; then
  if $links_only || $unlink || $dry_run; then
    echo "Install GNU Stow to check or remove symlinks." >&2
    exit 1
  fi
  install_packages stow
fi

remove_librewolf_css_links() {
  local profile css source_css target_css
  for profile in "$HOME"/.config/librewolf/librewolf/*; do
    [[ -d $profile ]] || continue
    for css in userChrome.css userContent.css; do
      source_css="$HOME/.config/librewolf/olive/$css"
      target_css="$profile/chrome/$css"
      # Compara el destino exacto que instala el script, incluso si ya no existe.
      [[ -L $target_css && $(readlink -- "$target_css") == "$source_css" ]] || continue
      if $dry_run; then
        printf 'UNLINK: %s\n' "$target_css"
      else
        rm -- "$target_css"
      fi
    done
  done
}

if $unlink; then
  delete_links=(stow --delete --target="$HOME" "${modules[@]}")
  if $dry_run; then
    delete_links+=(--simulate --verbose)
  fi
  "${delete_links[@]}"
  if [[ " ${modules[*]} " == *" librewolf "* ]]; then
    remove_librewolf_css_links
  fi
  exit 0
fi

links=(stow --restow --target="$HOME" "${modules[@]}")
if ! sim_output=$("${links[@]}" --simulate --verbose 2>&1); then
  printf '%s\n' "$sim_output" >&2
  exit 1
fi

# Un restow sin cambios solo muestra desenlaces y enlaces revertidos.
links_changed=false
unlinks=0 reverts=0
while IFS= read -r line; do
  [[ -z $line ]] && continue
  if [[ $line == 'WARNING: in simulation mode so not modifying filesystem.' ]]; then
    continue
  fi
  case $line in
    'UNLINK: '*) unlinks=$((unlinks+1)) ;;
    'LINK: '*'(reverts previous action)') reverts=$((reverts+1)) ;;
    *) links_changed=true ;;
  esac
done <<<"$sim_output"
if ((unlinks != reverts)); then
  links_changed=true
fi
if $links_changed; then
  while IFS= read -r line; do
    [[ -z $line || $line == 'WARNING: in simulation mode so not modifying filesystem.' ]] && continue
    printf '%s\n' "$line"
  done <<<"$sim_output"
fi

if ! $links_only; then
  if ((${#repos[@]})); then
    install_packages "${repos[@]}"
  fi
  install_packages "${packages[@]}"
fi
if ! $dry_run; then
  # Mantén los datos compartidos de GTK y otras aplicaciones fuera del repositorio.
  if [[ " ${modules[*]} " == *" thunar "* ]]; then
    mkdir -p "$HOME/.local/share/icons" "$HOME/.config"/gtk-{3,4}.0 "$HOME/.config/fontconfig/conf.d"
  fi
  if [[ " ${modules[*]} " == *" librewolf "* ]]; then
    mkdir -p "$HOME/.config/librewolf" "$HOME/.librewolf/managed-storage"
  fi
  if $links_changed; then
    "${links[@]}"
  fi
  if [[ " ${modules[*]} " == *" librewolf "* ]]; then
    # Solo enlazar estilos en perfiles con Sidebery; conservar archivos propios.
    for profile in "$HOME"/.config/librewolf/librewolf/*; do
      [[ -f "$profile/extensions/{3c078156-979c-498b-8990-85f7987dd929}.xpi" ]] || continue
      mkdir -p "$profile/chrome"
      for css in userChrome.css userContent.css; do
        source_css="$HOME/.config/librewolf/olive/$css"
        target_css="$profile/chrome/$css"
        if [[ ! -e $target_css && ! -L $target_css ]]; then
          ln -s "$source_css" "$target_css"
        elif [[ ! $source_css -ef $target_css ]]; then
          echo "Keeping existing file: $target_css" >&2
        fi
      done
    done
  fi
fi
