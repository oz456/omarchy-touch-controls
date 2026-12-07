#!/bin/bash
# Flags a running on-screen keyboard to reload theme colors on next toggle.

OSK_CMD="wvkbd-mobintl"
UID_NUM=$(id -u)

[[ -d ${XDG_RUNTIME_DIR:-} ]] || exit 0
DIRTY_FLAG="$XDG_RUNTIME_DIR/omarchy-touch-controls-osk-dirty"

osk_visible() {
  hyprctl layers -j 2>/dev/null |
    jq -e '[.[].levels[]?[]? | select(.namespace? == "wvkbd")] | length > 0' >/dev/null 2>&1
}

if pgrep -u "$UID_NUM" -x "$OSK_CMD" >/dev/null; then
  if osk_visible; then
    : >"$DIRTY_FLAG"
  else
    pkill -u "$UID_NUM" -x "$OSK_CMD"
  fi
fi
