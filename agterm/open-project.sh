#!/bin/sh
# Pick a project folder and go to its agterm workspace, creating it if needed.
# Projects are the folders in ~/work plus ~/dotfiles. Bound to cmd+o in keymap.conf.
set -eu

ctl() {
  cmd=$1 sub=$2
  shift 2
  agtermctl "$cmd" "$sub" --socket "$AGT_SOCKET" --window "$AGT_WINDOW_ID" "$@"
}

tree=$(agtermctl tree --json --socket "$AGT_SOCKET" --window "$AGT_WINDOW_ID")

# Folder path is the item id, folder name is the label; open projects go first.
items=$(
  for dir in "$HOME"/work/*/ "$HOME/dotfiles/"; do
    [ -d "$dir" ] && printf '%s\n' "${dir%/}"
  done | jq -Rn --argjson tree "$tree" '
    [$tree | .. | objects | select(has("sessions") and (.root | not)) | .name] as $open
    | [inputs | {id: ., label: (split("/") | last)}
       | if .label as $l | $open | index($l) then . + {subtitle: "open"} else . end]
    | sort_by(.subtitle == null)'
)

# Poll the picker ourselves: the blocking `pick` checks only every 0.5s, which feels slow.
pick=$(printf '%s' "$items" | ctl pick open --prompt "Open project" --no-block | jq -r .id)
while :; do
  # `pick result` exits non-zero while pending, so look at the JSON instead
  choice=$(ctl pick result "$pick") || true
  case $(printf '%s' "$choice" | jq -r .result) in
    pending) sleep 0.05 ;;
    picked) break ;;
    cancelled) exit 0 ;;
    *) echo "unexpected picker result: $choice" >&2; exit 1 ;;
  esac
done
dir=$(printf '%s' "$choice" | jq -r .id)
name=${dir##*/}

# "<id> <number of sessions>" of the workspace with this name, empty if there is none
found=$(printf '%s' "$tree" | jq -r --arg name "$name" '
  [.. | objects | select(has("sessions") and (.root | not) and .name == $name)][0]
  | select(. != null) | "\(.id) \(.sessions | length)"')

if [ -z "$found" ]; then
  id=$(ctl workspace new "$name")
  ctl session new --workspace "$id" --cwd "$dir"
elif [ "${found#* }" -eq 0 ]; then
  ctl session new --workspace "${found% *}" --cwd "$dir"
else
  ctl workspace select --target "${found% *}"
fi
