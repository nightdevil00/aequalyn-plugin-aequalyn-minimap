// Aequalyn Minimap: a rail on the left of the screen listing every workspace
// of that output and the windows in it, in niri's order (Pond's Minimap,
// ported to Aequalyn). Click a window to focus it, a workspace number to go
// there, drag a window onto another workspace to move it, drag a number to
// reorder workspaces, or press the plus to open Aequalyn's apps menu there.
// Show or hide it with a right click on its bar mark, or from its quick panel.
import QtQuick
import Quickshell
import "."

Scope {
  id: root
  // the shell sets the theme; these stand in until it does
  property var theme: ({ bgBase: "#11141a", bgSurface: "#1a1e26", bgSelected: "#262b36", textPrimary: "#e6e9ef",
                         textMuted: "#8a93a6", accentPrimary: "#7aa2f7", accentRed: "#f7768e" })

  // ---- the settings, saved by the plugin's other half ----
  MinimapStore { id: store }
  readonly property var cfg: store.cfg
  function setValue(key, value) { store.setValue(key, value) }
  function flip(key) { store.setValue(key, !store.cfg[key]) }
  function resetSettings() { store.reset() }

  // the bar widget and the quick panel reach the rail through this
  Component.onCompleted: AequalynMinimapHost.svc = root
  Component.onDestruction: if (AequalynMinimapHost.svc === root) AequalynMinimapHost.svc = null

  // one way to the desktop, shared by every screen's rail (through AequalynMinimapHost)
  MinimapDesk {}

  Variants {
    model: store.ready && root.cfg.shown ? Quickshell.screens : []
    delegate: MinimapScreen {
      required property var modelData
      screen: modelData
      theme: root.theme
      cfg: root.cfg
      onCollapseToggled: root.flip("collapsed")
    }
  }
}
