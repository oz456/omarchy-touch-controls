#!/bin/bash
# Cycles the built-in display's rotation and rotates its own touchscreen and
# stylus with it. Other monitors and input devices are left alone.

set -u
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# The next angle comes from the current one, so overlapping presses must not
# interleave: the screen and its touch mapping would end up at different angles.
serialize || { notify "Touch Controls is busy. Try again."; exit 1; }

# Succeeds when udev marks every input device with this Hyprland name as built
# in (ID_INTEGRATION=internal). External and unknown devices never match.
built_in() {
  local node name found=1
  for node in /sys/class/input/input*; do
    [[ -r $node/name ]] || continue
    IFS= read -r name <"$node/name"
    name=${name,,}
    [[ ${name// /-} == "$1" ]] || continue
    udevadm info -q property -p "$node" 2>/dev/null | grep -qx 'ID_INTEGRATION=internal' || return 1
    found=0
  done
  return "$found"
}

IFS=$'\t' read -r monitor transform scale width height refresh x y < <(
  hyprctl monitors -j 2>/dev/null | jq -r '
    [.[] | select(.name | test("^(eDP|LVDS|DSI)-"))] | first // empty
    | [.name, (.transform // 0), (.scale // 1), .width, .height, .refreshRate, .x, .y] | @tsv' 2>/dev/null
) || { notify "No built-in display found"; exit 1; }

[[ $monitor =~ ^[A-Za-z0-9._-]+$ && $transform =~ ^[0-7]$ &&
   $scale =~ ^[0-9]+([.][0-9]+)?$ && $refresh =~ ^[0-9]+([.][0-9]+)?$ &&
   $width =~ ^[0-9]+$ && $height =~ ^[0-9]+$ && $x =~ ^-?[0-9]+$ && $y =~ ^-?[0-9]+$ ]] ||
  { notify "Unexpected display data from Hyprland"; exit 1; }

next=$(( (transform + 1) % 4 ))

hypr_lua "hl.monitor({ output = \"$monitor\", mode = \"${width}x${height}@${refresh}\", position = \"${x}x${y}\", scale = $scale, transform = $next })" ||
  { notify "Could not rotate the display"; exit 1; }

failed=0
while IFS= read -r dev; do
  built_in "$dev" || continue
  hypr_device "$dev" "output = \"$monitor\", transform = $next" || failed=1
done < <(hyprctl devices -j 2>/dev/null | jq -r '
  (.touch[]?.name, .tablets[]?.name)
  | select(type == "string" and length > 0 and (test("[[:cntrl:]]") | not))' 2>/dev/null)

(( failed )) && notify "Rotated, but touch input could not be aligned"
exit 0
