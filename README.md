# Aequalyn Minimap

A rail on the left of the screen with every workspace of that output and the windows in
them, in the desktop's order: the Minimap from
[Pond Interface](https://github.com/bflycomputer/pond-interface), ported to the
[Aequalyn](https://github.com/Aequalyn/aequalyn) QuickShell desktop.

- Click a window to focus it, a workspace number to go there.
- Drag a window onto another workspace to move it (on niri, the column lands at the slot
  you dropped it on).
- Drag a workspace number onto another to reorder the workspaces (niri; Hyprland numbers
  its workspaces itself).
- The **+** beside the windows opens Aequalyn's apps menu on that workspace, so the app
  you pick starts there.
- Right-click a window to close it; hover it to read its title.
- The chevron collapses the rail to a strip of numbers, with the current workspace's
  windows stacked under it.
- Its mark on the bar opens a panel to turn the rail on or off, to collapse it, and to
  set everything else (below).
- It hugs its rows, and takes the whole screen height only from twelve workspaces on;
  past that the rows scroll.

## Settings

Left click the mark, then **Settings**, or middle click it. A right click shows or hides the
rail at once. Changes show and are saved as you make them, and there is a reset.

- **Look**: the theme's colours, the bar's or the dock's, with their accent or one of your
  own; the look of the bar widgets' panels (Atelier -> Panels) for the rail and its panel,
  or a plain frame with its own roundness, opacity and border.
- **The rail**: shown, collapsed, keeping its room or floating over the windows; its width,
  icons and gap; the title, the number of windows, the plus and the window titles.
- **On the bar**: what the left, middle and right click do.

## Requirements

- Aequalyn 0.1.3.0 or newer, on **niri** or **Hyprland** (labwc has no way to read its
  windows: the rail says so and stays empty).
- At install, the Store asks you to let it see your workspaces and open apps (with their
  window titles, shown on hover) and manage your windows when you use it.
- The bar panels' look needs Aequalyn 0.1.9.0 or newer; an older one keeps the plain frame.

## Install

From the Store (any section's page, "install from a git URL"):

```
aequalyn-store install plugin https://github.com/nightdevil00/aequalyn-plugin-aequalyn-minimap
```

Or by hand: copy this folder to `~/.local/share/aequalyn/plugins/aequalyn-minimap/`
and add `aequalyn-minimap` to `plugins` in `~/.config/aequalyn/settings.json`, then
`qs ipc call plugins rescan`.

## How it stays safe

It is a **split** plugin. The rail you see is its display half, checked by the Store to
only draw; `Worker.qml` is its walled half, which keeps the settings in the plugin's own
folder (`~/.local/state/aequalyn/aequalyn-minimap/settings.json`). It never touches the compositor: it declares
`"needs": { "compositor": "manage", "titles": true }`, and Aequalyn's watchdog hands it the
workspaces and windows and carries out its clicks and drops (focus, move, close, reorder,
the launcher) only right after you use the rail, at most five a second.

## Credits

The Minimap is from Pond Interface by Butterfly Interaction, Inc. (BSD 3-Clause); this
port keeps the same license, see [LICENSE](LICENSE).
