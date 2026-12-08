#!/bin/bash
# Toggles the built-in AT keyboard for tent, stand, and angled postures where
# the tablet-mode switch has not already suspended it.

set -u
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

[[ -d ${XDG_RUNTIME_DIR:-} ]] || exit 1
serialize || { notify "Touch Controls is busy. Try again."; exit 1; }

# Holds the name of the keyboard this script disabled. Hyprland does not report
# whether a device is enabled, so the record is the only way back: it exists
# whenever the keyboard might be off, and goes only once it is confirmed on.
# Taking the lock first means no other press can read or change it meanwhile.
RECORD="$XDG_RUNTIME_DIR/omarchy-touch-controls-keyboard"

detect_keyboard() {
  hyprctl devices -j 2>/dev/null | jq -r '
    [.keyboards[]?.name | select(type == "string" and test("^at-translated") and (test("[[:cntrl:]]") | not))]
    | sort_by(. != "at-translated-set-2-keyboard") | first // empty' 2>/dev/null
}

unlock() {
  local name=""
  IFS= read -r name <"$RECORD"
  [[ -n $name && $name != *[[:cntrl:]]* ]] || name=$(detect_keyboard)

  # A record naming nothing we can find leaves nothing to restore.
  [[ -n $name ]] || { rm -f "$RECORD"; return 0; }

  if hypr_device "$name" "enabled = true"; then
    rm -f "$RECORD"
    osd keyboard "Keyboard unlocked"
  else
    notify "Could not unlock the keyboard. Tap again to retry."
    exit 1
  fi
}

lock() {
  local name
  name=$(detect_keyboard)
  [[ -n $name ]] || { notify "No built-in AT keyboard found"; exit 1; }

  printf '%s\n' "$name" >"$RECORD" || { notify "Could not lock the keyboard"; exit 1; }

  if hypr_device "$name" "enabled = false"; then
    osd keyboard "Keyboard locked"
  else
    # Drop the record only once the keyboard is known to be on.
    hypr_device "$name" "enabled = true" && rm -f "$RECORD"
    notify "Could not lock the keyboard"
    exit 1
  fi
}

if [[ -f $RECORD ]]; then unlock; else lock; fi
