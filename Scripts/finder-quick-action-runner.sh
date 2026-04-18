#!/bin/zsh

set -u

SCRIPT_DIR=${0:A:h}
CLI_PATH="$SCRIPT_DIR/lrv-to-mp4-cli"
TITLE="LRV to MP4"

show_dialog() {
  local title="$1"
  local message="$2"
  local mode="$3"

  /usr/bin/osascript - "$title" "$message" "$mode" <<'APPLESCRIPT'
on run argv
    set dialogTitle to item 1 of argv
    set dialogMessage to item 2 of argv
    set dialogMode to item 3 of argv

    if dialogMode is "critical" then
        display alert dialogTitle message dialogMessage as critical buttons {"OK"} default button "OK"
    else
        display dialog dialogMessage with title dialogTitle buttons {"OK"} default button "OK"
    end if
end run
APPLESCRIPT
}

if [[ ! -x "$CLI_PATH" ]]; then
  show_dialog "$TITLE" "The Finder Quick Action could not find the installed CLI helper at:\n$CLI_PATH" "critical"
  exit 1
fi

if [[ "$#" -eq 0 ]]; then
  show_dialog "$TITLE" "No folder was passed from Finder." "critical"
  exit 1
fi

OUTPUT="$("$CLI_PATH" "$@" 2>&1)"
STATUS=$?

if [[ $STATUS -eq 0 ]]; then
  show_dialog "$TITLE" "$OUTPUT" "informational"
else
  show_dialog "$TITLE" "$OUTPUT" "critical"
fi

print -r -- "$OUTPUT"
exit $STATUS
