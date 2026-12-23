// Aequalyn Minimap: a rail on the left of the screen listing every workspace
// of that output and the windows in it, in niri's order (Pond's Minimap,
// ported to Aequalyn). Click a window to focus it, a workspace number to go
// there, drag a window onto another workspace to move it, drag a number to
// reorder workspaces, or press the plus to open Aequalyn's apps menu there.
// Its bar mark shows or hides it and opens its panel, which holds the settings.
import QtQuick
import Quickshell
import "."
import "root:/plugins/kit"

Scope {
  id: root
  // the shell sets the theme; these stand in until it does
  property var theme: ({ bgBase: "#11141a", bgSurface: "#1a1e26", bgSelected: "#262b36", textPrimary: "#e6e9ef",
                         textMuted: "#8a93a6", accentPrimary: "#7aa2f7", accentCyan: "#7dcfff", accentGreen: "#9ece6a",
                         accentOrange: "#ff9e64", accentRed: "#f7768e", borderColors: [] })

  // what its panel shows: "" for the switches, or a page of the settings (look, rail, bar)
  property string page: ""

  // ---- the settings, saved by the plugin's other half ----
  MinimapStore { id: store }
  readonly property var cfg: store.cfg
  function setValue(key, value) { store.setValue(key, value) }
  function flip(key) { store.setValue(key, !store.cfg[key]) }
  function resetSettings() { store.reset() }

  // ---- the colours: the theme's, or those of the bar or the dock, and an accent of its own ----
  function mix(a, b, t) {
    const x = Qt.color(a), y = Qt.color(b);
    return Qt.rgba(x.r + (y.r - x.r) * t, x.g + (y.g - x.g) * t, x.b + (y.b - x.b) * t, 1);
  }
  readonly property var worn: root.cfg.colorsFrom === "theme" ? null : KitFollow.colors("minimap", root.cfg.colorsFrom)
  readonly property var palette: {
    const t = root.theme, c = root.worn;
    const out = {
      bgBase: c ? c.bg : t.bgBase, bgSurface: c ? root.mix(c.bg, c.fg, 0.06) : t.bgSurface,
      bgSelected: c ? root.mix(c.bg, c.fg, 0.14) : t.bgSelected,
      textPrimary: c ? c.fg : t.textPrimary, textMuted: c ? root.mix(c.fg, c.bg, 0.4) : t.textMuted,
      accentPrimary: c ? c.ac : t.accentPrimary, accentRed: c ? c.hot : t.accentRed,
      accentCyan: t.accentCyan, accentGreen: t.accentGreen, accentOrange: t.accentOrange,
      borderColors: c ? c.borders || [] : t.borderColors || []
    };
    if (!root.cfg.accentFollow) out.accentPrimary = root.cfg.accentColor;
    return out;
  }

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
      theme: root.palette
      cfg: root.cfg
      onCollapseToggled: root.flip("collapsed")
    }
  }
}
