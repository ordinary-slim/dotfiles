#!/bin/sh
# Refuse to launch distracting apps while a termdown timer is running.
if pgrep -x termdown >/dev/null; then
  notify-send -t 4000 "Focus mode" "Timer running, not launching."
  exit 1
fi
exec "$@"
