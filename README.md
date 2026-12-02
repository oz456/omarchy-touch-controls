# Omarchy Touch Controls

Bar controls for 360° convertibles and touch laptops on Omarchy.

## Controls

- `󰌌` **Touch Keyboard** — Toggles `wvkbd-mobintl` styled with the active Omarchy theme.
- `󰑮` **Rotate Screen** — Cycles the internal display orientation (`0°`, `90°`, `180°`, `270°`) and aligns touch and stylus inputs.
- `󰓡` **Lock Keyboard** — Toggles the internal AT keyboard for tent, stand, and angled postures where the tablet-mode switch has not suspended it.

Rotation and keyboard lock last until the next Hyprland reload.

## Install

```bash
omarchy plugin add https://github.com/oz456/omarchy-touch-controls.git --enable
```

## Remove

```bash
omarchy plugin disable touch-controls
omarchy plugin remove touch-controls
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
- `wvkbd` (provides `wvkbd-mobintl`)

## License

[MIT](LICENSE)
