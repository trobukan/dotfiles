#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SECRETS_DIR="$REPO_DIR/secrets"
SECRETS_FILE="$SECRETS_DIR/secrets.age"
KEY_FILE="${AGE_KEY_FILE:-$HOME/.config/age/keys.txt}"

usage() {
  cat <<'EOF'
Usage: scripts/secrets.sh <command>

Commands:
  init   Generate an age key if one does not exist
  edit   Decrypt, edit, and re-encrypt secrets/secrets.age
  show   Decrypt and print secrets/secrets.age
EOF
}

require_age() {
  if ! command -v age >/dev/null 2>&1 || ! command -v age-keygen >/dev/null 2>&1; then
    printf 'error: age is required (install with: sudo xbps-install -S age)\n' >&2
    exit 1
  fi
}

require_key() {
  if [[ ! -f "$KEY_FILE" ]]; then
    printf 'error: age key not found at %s\nRun: %s init\n' "$KEY_FILE" "$0" >&2
    exit 1
  fi
}

cmd="${1:-}"
case "$cmd" in
  init)
    require_age
    umask 077
    if [[ -f "$KEY_FILE" ]]; then
      printf 'key already exists: %s\n' "$KEY_FILE"
    else
      mkdir -p "$(dirname -- "$KEY_FILE")"
      age-keygen -o "$KEY_FILE"
    fi
    printf 'public key: %s\n' "$(age-keygen -y "$KEY_FILE")"
    ;;
  edit)
    require_age
    require_key
    umask 077
    mkdir -p "$SECRETS_DIR"
    tmp="$(mktemp)"
    out="$(mktemp "$SECRETS_DIR/.secrets.age.XXXXXX")"
    trap 'rm -f -- "$tmp" "$out"' EXIT
    if [[ -f "$SECRETS_FILE" ]]; then
      age -d -i "$KEY_FILE" -o "$tmp" "$SECRETS_FILE"
    fi
    "${EDITOR:-vi}" "$tmp"
    if [[ ! -s "$tmp" ]]; then
      printf 'error: refusing to encrypt an empty secrets file\n' >&2
      exit 1
    fi
    recipient="$(age-keygen -y "$KEY_FILE")"
    age -e -r "$recipient" -o "$out" "$tmp"
    mv -- "$out" "$SECRETS_FILE"
    ;;
  show)
    require_age
    require_key
    if [[ ! -f "$SECRETS_FILE" ]]; then
      printf 'error: secrets file not found: %s\n' "$SECRETS_FILE" >&2
      exit 1
    fi
    age -d -i "$KEY_FILE" "$SECRETS_FILE"
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac
