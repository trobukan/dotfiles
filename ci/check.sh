#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

git ls-files -z '*.sh' | xargs -0 -r shellcheck
shellcheck -s bash bash/.bashrc
git ls-files -z '*.lua' | xargs -0 -r -n1 luac -p
git ls-files -z '*.toml' | xargs -0 -r python3 -c '
import sys, tomllib
for path in sys.argv[1:]:
    with open(path, "rb") as stream:
        tomllib.load(stream)
'
if git grep -nIE '/(home|Users)/[[:alnum:]_.-]+/' -- . ':!*.md'; then
  echo "Use \$HOME instead of a personal path." >&2
  exit 1
else
  [[ $? == 1 ]] || exit 1
fi

scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
export HOME=$scratch
mkdir "$HOME/.config"
if ! TERM=xterm HISTFILE="$HOME/.bash_history" bash --noprofile --norc -ic '
  source bash/.bashrc
  history -s first-command
  _sync_history
  grep -Fxq first-command "$HISTFILE" || exit 1
  printf "%s\n" command-from-another-shell >> "$HISTFILE"
  _sync_history
  history | grep -q "command-from-another-shell$"
' 2>"$scratch/history-test.log"; then
  cat "$scratch/history-test.log" >&2
  echo "Bash did not save or reload shared history." >&2
  exit 1
fi

./bootstrap.sh --dry-run --profile base
./bootstrap.sh --dry-run --profile desktop --profile dev --profile optional --profile gaming --profile nvidia
[[ ! -e $HOME/.bashrc ]]
profile="$HOME/.config/librewolf/librewolf/Test Profile"
mkdir -p "$profile"/{extensions,chrome}
touch "$profile/extensions/{3c078156-979c-498b-8990-85f7987dd929}.xpi"
echo '/* Existing CSS */' > "$profile/chrome/userContent.css"
./bootstrap.sh --dotfiles-only
[[ ! -L $HOME/.librewolf && ! -L $HOME/.librewolf/managed-storage ]]
[[ $profile/chrome/userChrome.css -ef librewolf/.config/librewolf/olive/userChrome.css ]]
grep -q 'Existing CSS' "$profile/chrome/userContent.css"
[[ ! -L $HOME/.local && ! -L $HOME/.local/share && ! -L $HOME/.local/share/icons ]]
[[ ! -L $HOME/.config/gtk-3.0 && ! -L $HOME/.config/gtk-4.0 ]]
[[ -L $HOME/.config/nvim && -L $HOME/.config/kitty ]]
./doctor.sh --links-only
./bootstrap.sh --dotfiles-only
./doctor.sh --links-only
manual_profile="$HOME/.config/librewolf/librewolf/Manual Profile"
mkdir -p "$manual_profile/chrome"
ln -s ../../../olive/userChrome.css "$manual_profile/chrome/userChrome.css"
[[ $manual_profile/chrome/userChrome.css -ef $profile/chrome/userChrome.css ]]
preview=$(./bootstrap.sh --unlink --dry-run 2>&1)
grep -Fxq "UNLINK: $profile/chrome/userChrome.css" <<<"$preview"
if grep -Fxq "UNLINK: $manual_profile/chrome/userChrome.css" <<<"$preview"; then
  echo "The unlink preview should preserve the manual CSS symlink." >&2
  exit 1
fi
[[ $profile/chrome/userChrome.css -ef librewolf/.config/librewolf/olive/userChrome.css ]]
./bootstrap.sh --unlink
[[ ! -e $HOME/.bashrc && ! -L $HOME/.bashrc ]]
[[ ! -e $HOME/.config/nvim/init.lua && ! -L $HOME/.config/nvim/init.lua ]]
[[ ! -e $profile/chrome/userChrome.css && ! -L $profile/chrome/userChrome.css ]]
[[ -L $manual_profile/chrome/userChrome.css ]]
grep -q 'Existing CSS' "$profile/chrome/userContent.css"

if ./bootstrap.sh --dotfiles-only --unlink >/dev/null 2>&1; then
  echo "Expected --dotfiles-only --unlink to fail." >&2
  exit 1
fi
if ./bootstrap.sh --dotfiles-only --profile base >/dev/null 2>&1; then
  echo "Expected --dotfiles-only --profile to fail." >&2
  exit 1
fi

# --unlink acepta un subconjunto de módulos.
./bootstrap.sh --dotfiles-only
./bootstrap.sh --unlink --profile base
[[ ! -e $HOME/.bashrc && ! -L $HOME/.bashrc ]]
[[ $HOME/.config/niri/config.kdl -ef niri/.config/niri/config.kdl ]]
./bootstrap.sh --dotfiles-only
./doctor.sh --links-only

# Sustituye xbps-query y sudo para probar el filtrado de paquetes.
fakebin=$scratch/fakebin
mkdir -p "$fakebin"
cat > "$fakebin/xbps-query" <<'EOF'
#!/usr/bin/env bash
[[ $1 == btop || $1 == git ]]
EOF
cat > "$fakebin/sudo" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$HOME/sudo.log"
EOF
chmod +x "$fakebin/xbps-query" "$fakebin/sudo"
PATH=$fakebin:$PATH ./bootstrap.sh --profile base >/dev/null
grep -q '^xbps-install -Sy ' "$HOME/sudo.log"
[[ $(wc -l < "$HOME/sudo.log") == 1 ]]
if grep -qE ' (btop|git)( |$)' "$HOME/sudo.log"; then
  echo "Installed packages should not be requested." >&2
  exit 1
fi

: > "$HOME/sudo.log"
cat > "$fakebin/xbps-query" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
PATH=$fakebin:$PATH ./bootstrap.sh --profile base >/dev/null
[[ ! -s $HOME/sudo.log ]]

./bootstrap.sh --unlink
