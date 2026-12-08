#!/bin/bash
# Launches or toggles wvkbd-mobintl styled with the active Omarchy theme.

set -u
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

OSK_CMD="wvkbd-mobintl"
UID_NUM=$(id -u)

[[ -d ${XDG_RUNTIME_DIR:-} ]] || exit 1
# Two overlapping presses could otherwise both start a keyboard.
serialize || { notify "Touch Controls is busy. Try again."; exit 1; }

# Set by the theme hook while the keyboard is on screen, so the next toggle
# restarts it with the new colors.
DIRTY_FLAG="$XDG_RUNTIME_DIR/omarchy-touch-controls-osk-dirty"

osk_visible() {
  hyprctl layers -j 2>/dev/null |
    jq -e '[.[].levels[]?[]? | select(.namespace? == "wvkbd")] | length > 0' >/dev/null 2>&1
}

declare -A PALETTE=()

load_palette() {
  local key val
  command -v omarchy-theme-color >/dev/null || return 0
  while IFS=$'\t' read -r key val; do
    PALETTE[$key]=${val#\#}
  done < <(omarchy-theme-color --all 2>/dev/null)
}

# color KEY[,KEY...] DEFAULT: the first key the theme resolves to a hex color.
color() {
  local key
  for key in ${1//,/ }; do
    if [[ ${PALETTE[$key]:-} =~ ^[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$ ]]; then
      printf '%s\n' "${PALETTE[$key]}"
      return
    fi
  done
  printf '%s\n' "$2"
}

start_osk() {
  local c_bg c_fg c_fg_sp c_text c_accent c_press_text

  command -v "$OSK_CMD" >/dev/null || { notify "$OSK_CMD is not installed"; exit 1; }

  load_palette
  c_bg=$(color "background" "1e1e2e")
  c_fg=$(color "color8,dark_background,muted" "45475a")
  c_fg_sp=$(color "color0,darker_background" "181825")
  c_text=$(color "foreground,bright_foreground" "ffffff")
  c_accent=$(color "accent,color4" "89b4fa")
  c_press_text=$(color "selection_foreground,background" "1e1e2e")

  rm -f "$DIRTY_FLAG"

  nohup "$OSK_CMD" \
    -L 340 \
    -H 420 \
    -R 10 \
    --bg "$c_bg" \
    --fg "$c_fg" \
    --fg-sp "$c_fg_sp" \
    --text "$c_text" \
    --text-sp "$c_accent" \
    --press "$c_accent" \
    --press-sp "$c_accent" \
    --text-press "$c_press_text" \
    --text-press-sp "$c_press_text" </dev/null >/dev/null 2>&1 9>&- &
  disown
}

action="${1:-toggle}"

case "$action" in
  reload)
    pkill -u "$UID_NUM" -x "$OSK_CMD" 2>/dev/null || true
    rm -f "$DIRTY_FLAG"
    start_osk
    ;;

  show)
    if [[ -f $DIRTY_FLAG ]]; then
      pkill -u "$UID_NUM" -x "$OSK_CMD" 2>/dev/null || true
      start_osk
    elif pgrep -u "$UID_NUM" -x "$OSK_CMD" >/dev/null; then
      pkill -USR2 -u "$UID_NUM" -x "$OSK_CMD"
    else
      start_osk
    fi
    ;;

  hide)
    if [[ -f $DIRTY_FLAG ]]; then
      pkill -u "$UID_NUM" -x "$OSK_CMD" 2>/dev/null || true
      rm -f "$DIRTY_FLAG"
    elif pgrep -u "$UID_NUM" -x "$OSK_CMD" >/dev/null; then
      pkill -USR1 -u "$UID_NUM" -x "$OSK_CMD"
    fi
    ;;

  toggle|*)
    if [[ -f $DIRTY_FLAG ]]; then
      pkill -u "$UID_NUM" -x "$OSK_CMD" 2>/dev/null || true
      rm -f "$DIRTY_FLAG"
    elif pgrep -u "$UID_NUM" -x "$OSK_CMD" >/dev/null; then
      if osk_visible; then
        pkill -USR1 -u "$UID_NUM" -x "$OSK_CMD"
      else
        pkill -USR2 -u "$UID_NUM" -x "$OSK_CMD"
      fi
    else
      start_osk
    fi
    ;;
esac
