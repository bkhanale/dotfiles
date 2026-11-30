#!/usr/bin/env bash
# bat now uses only built-in themes. Remove the old custom-theme cache, so a
# bat upgrade cannot fail on a stale cache.
if command -v bat >/dev/null 2>&1; then
  bat cache --clear
elif command -v batcat >/dev/null 2>&1; then
  batcat cache --clear
fi
