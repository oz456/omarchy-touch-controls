#!/bin/bash
# Toggles the internal AT keyboard for tent, stand, and angled postures
# where hardware tablet-mode switching does not automatically suspend it.

set -u

[[ -d ${XDG_RUNTIME_DIR:-} ]] || exit 1
STATE_FILE="$XDG_RUNTIME_DIR/omarchy-touch-controls-keyboard"

notify() {
  command -v omarchy-notification-send >/dev/null || return 0
  omarchy-notification-send "Touch Controls" "$1" >/dev/null 2>&1 || true
}

set_enabled() {
  local name="$1" quoted
  [[ -n $name && $name != *[[:cntrl:]]* ]] || return 1
  quoted=${name//\\/\\\\}
  quoted=${quoted//\"/\\\"}
  [[ $(hyprctl eval "hl.device({ name = \"$quoted\", enabled = $2 })" 2>/dev/null) == ok ]]
}

detect_keyboard() {
  hyprctl devices -j 2>/dev/null | jq -r '
    [.keyboards[]?.name | select(type == "string" and test("^at-translated") and (test("[[:cntrl:]]") | not))]
    | sort_by(. != "at-translated-set-2-keyboard") | first // empty' 2>/dev/null
}

if [[ -f $STATE_FILE ]]; then
  IFS= read -r locked <"$STATE_FILE" || locked=""
  # Clear first so a device that disappears can never wedge the lock in place.
  rm -f "$STATE_FILE"
  [[ -n $locked ]] || locked=$(detect_keyboard)
  set_enabled "$locked" true || notify "Could not re-enable the keyboard"
else
  kbd=$(detect_keyboard)
  [[ -n $kbd ]] || { notify "No internal keyboard found"; exit 1; }
  if set_enabled "$kbd" false; then
    printf '%s\n' "$kbd" >"$STATE_FILE"
  else
    notify "Could not lock the keyboard"
    exit 1
  fi
fi
