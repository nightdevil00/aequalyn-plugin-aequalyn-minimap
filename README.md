# Aequalyn Minimap

A rail on the left of the screen with every workspace of that output and the windows in
them, in niri's order: the Minimap from
[Pond Interface](https://github.com/bflycomputer/pond-interface), ported to the
[Aequalyn](https://github.com/Aequalyn/aequalyn) QuickShell desktop.

- Click a window to focus it, a workspace number to go there.
- Drag a window onto another workspace to move it (the column lands at the slot you
  dropped it on).
- Drag a workspace number onto another to reorder the workspaces.
- The **+** beside the windows opens Aequalyn's apps menu on that workspace, so the app
  you pick starts there.
- Right-click a window to close it; hover it to read its title.
- The chevron collapses the rail to a strip of numbers, with the current workspace's
  windows stacked under it.
- Its mark on the bar opens a panel to turn the rail on or off and to collapse it
  (right click the mark shows or hides the rail at once).
- It hugs its rows, and takes the whole screen height only from twelve workspaces on;
  past that the rows scroll.

## Requirements

- The Aequalyn shell (QuickShell), on niri. It uses the shell's `NiriService`,
  `AppEntries` and theme.
- `bubblewrap` is not needed: this plugin runs inside the shell, not in the sandbox.

## Install

From the Store (any section's page, "install from a git URL"):

```
aequalyn-store install plugin:https://github.com/nightdevil00/aequalyn-plugin-aequalyn-minimap
```

Or by hand: copy this folder to `~/.local/share/aequalyn/plugins/aequalyn-minimap/`
and add `aequalyn-minimap` to `plugins` in `~/.config/aequalyn/settings.json`, then
`qs ipc call plugins rescan`.

## Commands

```
qs ipc call aequalyn-minimap toggle
qs ipc call aequalyn-minimap open
qs ipc call aequalyn-minimap close
qs ipc call aequalyn-minimap collapse
qs ipc call aequalyn-minimap expand
qs ipc call aequalyn-minimap toggleCollapsed
```

## Why it is not a boxed plugin

It is a `screen` plugin: it runs inside the shell, because it drives niri (focusing and
moving windows and workspaces) and reads its state, which a walled `background` plugin
cannot reach -- the sandbox has no niri socket.

## Credits

The Minimap is from Pond Interface by Butterfly Interaction, Inc. (BSD 3-Clause); this
port keeps the same license, see [LICENSE](LICENSE).
