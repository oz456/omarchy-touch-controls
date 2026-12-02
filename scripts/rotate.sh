#!/bin/bash
# Cycles internal display rotation and aligns touch and stylus inputs.

set -u

lua_quote() {
  local s="$1"
  [[ $s != *[[:cntrl:]]* ]] || return 1
  s=${s//\\/\\\\}
  s=${s//\"/\\\"}
  printf '%s' "$s"
}

lua() {
  [[ $(hyprctl eval "$1" 2>/dev/null) == ok ]]
}

IFS=$'\t' read -r monitor transform scale width height refresh x y < <(
  hyprctl monitors -j 2>/dev/null | jq -r '
    [.[] | select(.name | test("^(eDP|LVDS|DSI)"))] | first // empty
    | [.name, (.transform // 0), (.scale // 1), .width, .height, .refreshRate, .x, .y] | @tsv' 2>/dev/null
) || exit 1

[[ $monitor =~ ^[A-Za-z0-9._-]+$ ]] || exit 1
[[ $transform =~ ^[0-7]$ ]] || transform=0
[[ $scale =~ ^[0-9]+([.][0-9]+)?$ ]] || scale=1
[[ $width =~ ^[0-9]+$ && $height =~ ^[0-9]+$ ]] || exit 1
[[ $refresh =~ ^[0-9]+([.][0-9]+)?$ ]] || exit 1
[[ $x =~ ^-?[0-9]+$ && $y =~ ^-?[0-9]+$ ]] || exit 1

next=$(( (transform + 1) % 4 ))

lua "hl.monitor({ output = \"$monitor\", mode = \"${width}x${height}@${refresh}\", position = \"${x}x${y}\", scale = $scale, transform = $next })" || exit 1
lua "hl.config({ input = { touchdevice = { transform = $next, output = \"$monitor\" }, tablet = { transform = $next, output = \"$monitor\" } } })"

while IFS= read -r dev; do
  quoted=$(lua_quote "$dev") || continue
  lua "hl.device({ name = \"$quoted\", output = \"$monitor\", transform = $next })"
done < <(hyprctl devices -j 2>/dev/null | jq -r '(.touch[]?.name, .tablets[]?.name) | select(type == "string" and length > 0 and (test("[[:cntrl:]]") | not))' 2>/dev/null)
