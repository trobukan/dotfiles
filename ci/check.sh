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
./doctor.sh --links-only
./bootstrap.sh --dotfiles-only
./doctor.sh --links-only
