# shellcheck shell=bash
# Helpers shared by the Touch Controls scripts. Sourced, not executed.

# Every button press starts its own helper, so presses can overlap. Each script
# calls this first: a later press waits until the earlier one has finished and
# then works from the state it left. The lock is held on descriptor 9 until the
# script exits. Anything that outlives the script must be started with 9>&-, or
# it would keep the lock.
serialize() {
  [[ -d ${XDG_RUNTIME_DIR:-} ]] || return 1
  exec 9>"$XDG_RUNTIME_DIR/omarchy-touch-controls.lock" && flock -w 10 9
}

# Best-effort desktop notification, for failures.
notify() {
  command -v omarchy-notification-send >/dev/null || return 0
  omarchy-notification-send "Touch Controls" "$1" >/dev/null 2>&1 9>&- || true
}

# Best-effort on-screen confirmation of a state change.
osd() {
  command -v omarchy-osd >/dev/null || return 0
  omarchy-osd -i "$1" -m "$2" >/dev/null 2>&1 9>&- || true
}

# Prints $1 as a double-quoted Lua string literal. Fails if it holds a control
# character. Every name that comes from hardware goes through here before it
# reaches hyprctl eval.
lua_quote() {
  local s=$1
  [[ $s != *[[:cntrl:]]* ]] || return 1
  s=${s//\\/\\\\}
  s=${s//\"/\\\"}
  printf '"%s"' "$s"
}

# Runs Lua in Hyprland. Succeeds only when Hyprland answers "ok".
hypr_lua() {
  [[ $(hyprctl eval "$1" 2>/dev/null) == ok ]]
}

# hl.device() for one device. $1 is the device name, which is untrusted. $2 is
# Lua fields the caller builds from fixed text and validated values.
hypr_device() {
  local name
  [[ -n $1 ]] && name=$(lua_quote "$1") || return 1
  hypr_lua "hl.device({ name = $name, $2 })"
}
