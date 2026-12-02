#!/bin/bash
# Launches or toggles wvkbd-mobintl styled with the active Omarchy theme.

export PATH="$PATH:/usr/local/bin:/usr/bin"
OSK_CMD="wvkbd-mobintl"
THEME_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy/current/theme/colors.toml"
[[ -d ${XDG_RUNTIME_DIR:-} ]] || exit 1
DIRTY_FLAG="$XDG_RUNTIME_DIR/omarchy-touch-controls-osk-dirty"
UID_NUM=$(id -u)

osk_visible() {
  hyprctl layers -j 2>/dev/null |
    jq -e '[.[].levels[]?[]? | select(.namespace? == "wvkbd")] | length > 0' >/dev/null 2>&1
}

declare -A THEME_PALETTE=()

load_theme_palette() {
  local key val
  [[ -f $THEME_FILE ]] || return 0
  command -v omarchy-theme-color >/dev/null 2>&1 || return 0

  while IFS=$'\t' read -r key val; do
    THEME_PALETTE["$key"]="${val#\#}"
  done < <(omarchy-theme-color --file "$THEME_FILE" --all 2>/dev/null)
}

get_theme_color() {
  local keys="$1"
  local default="$2"
  local val="" k
  local -a key_list

  IFS="," read -ra key_list <<< "$keys"
  for k in "${key_list[@]}"; do
    val="${THEME_PALETTE[$k]:-}"
    if [[ -z $val && -f $THEME_FILE ]]; then
      val=$(awk -F= -v target="$k" '$1 ~ "^[[:space:]]*"target"[[:space:]]*$" { gsub(/[^0-9a-fA-F]/, "", $2); print $2; exit }' "$THEME_FILE" 2>/dev/null)
    fi
    if [[ $val =~ ^[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$ ]]; then
      printf '%s\n' "$val"
      return 0
    fi
  done

  printf '%s\n' "$default"
}

start_osk() {
  local c_bg c_fg c_fg_sp c_text c_accent c_press_text

  load_theme_palette
  c_bg=$(get_theme_color "background" "1e1e2e")
  c_fg=$(get_theme_color "color8,dark_background,muted" "45475a")
  c_fg_sp=$(get_theme_color "color0,darker_background" "181825")
  c_text=$(get_theme_color "foreground,bright_foreground" "ffffff")
  c_accent=$(get_theme_color "accent,color4" "89b4fa")
  c_press_text=$(get_theme_color "selection_foreground,background" "1e1e2e")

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
    --text-press-sp "$c_press_text" </dev/null >/dev/null 2>&1 &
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
