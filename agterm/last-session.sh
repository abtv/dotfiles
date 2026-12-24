#!/bin/sh
# Jump to the previously used agterm session; press again to jump back.
# Bound to cmd+e in keymap.conf.
set -eu

id=$(agtermctl tree --json --socket "$AGT_SOCKET" --window "$AGT_WINDOW_ID" | jq -r '
  [.. | objects | select(has("sessions")) | .sessions[]
   | select((.active | not) and .lastSelectedAt != null)]
  | max_by(.lastSelectedAt) | .id // empty')

[ -n "$id" ] || exit 0
agtermctl session select --target "$id" --socket "$AGT_SOCKET" --window "$AGT_WINDOW_ID"
