#!/bin/sh
image="$HOME/wallpapers/default.png"
[ -r "$image" ] || exit 0

# The compositor starts the daemon and this script concurrently.
for attempt in 1 2 3 4 5 6 7 8 9 10; do
  if awww query >/dev/null 2>&1; then
    exec awww img "$image"
  fi
  sleep 0.2
done
echo "awww-daemon did not become ready" >&2
exit 1
