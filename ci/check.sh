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
./bootstrap.sh --dotfiles-only
[[ ! -L $HOME/.local && ! -L $HOME/.local/share && ! -L $HOME/.local/share/icons ]]
[[ ! -L $HOME/.config/gtk-3.0 && ! -L $HOME/.config/gtk-4.0 ]]
./doctor.sh --links-only
./bootstrap.sh --dotfiles-only
./doctor.sh --links-only
