# Omarchy Touch Controls

Bar controls for 360° convertibles and touch laptops on Omarchy.

## Controls

- `󰌌` **Touch Keyboard** — Toggles `wvkbd-mobintl` styled with the active Omarchy theme. `scripts/osk.sh` also takes `show`, `hide` and `reload` for key bindings.
- `󰑮` **Rotate Screen** — Cycles the built-in display through `0°`, `90°`, `180°` and `270°` and turns its own touchscreen and stylus with it. External displays, touchscreens and drawing tablets are left alone.
- `󰓡` **Lock Keyboard** — Toggles the built-in AT keyboard for tent, stand, and angled postures where the tablet-mode switch has not suspended it.

Built-in devices are the ones udev reports as `ID_INTEGRATION=internal`. Rotation and the keyboard lock last until Hyprland reloads. If a keyboard unlock fails, tap the button again to retry.

## Install

```bash
omarchy plugin add https://github.com/oz456/omarchy-touch-controls.git --enable
```

## Remove

Unlock the keyboard first, then:

```bash
omarchy plugin disable touch-controls
omarchy plugin remove touch-controls
```

If you added the theme hook, remove its link too:

```bash
rm -f ~/.config/omarchy/hooks/theme-set.d/20-osk-theme-sync.sh
```

## Theme hook (optional)

Reload `wvkbd-mobintl` colors when the Omarchy theme changes:

```bash
mkdir -p ~/.config/omarchy/hooks/theme-set.d
ln -sf ~/.config/omarchy/plugins/touch-controls/hooks/20-osk-theme-sync.sh ~/.config/omarchy/hooks/theme-set.d/20-osk-theme-sync.sh
```

## Dependencies

- Hyprland (`hyprctl`)
- `jq`
- `flock` (part of `util-linux`)
- `wvkbd` (provides `wvkbd-mobintl`)

## License

[MIT](LICENSE)
