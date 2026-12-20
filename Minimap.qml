// Aequalyn Minimap: a rail on the left of the screen listing every workspace
// of that output and the windows in it, in niri's order (Pond's Minimap,
// ported to Aequalyn). Click a window to focus it, a workspace number to go
// there, drag a window onto another workspace to move it, drag a number to
// reorder workspaces, or press the plus to open Aequalyn's apps menu there.
// IPC: qs ipc call aequalyn-minimap toggle | open | close | collapse | expand | toggleCollapsed
import QtQuick
import Quickshell
import Quickshell.Io
import "."
import "root:/settings"

Scope {
  id: root
  property var theme: AequalynDefaultTheme {}
  property bool shown: true
  property bool collapsed: false

  // the bar widget and the quick panel reach the rail through this
  Component.onCompleted: AequalynMinimapHost.svc = root
  Component.onDestruction: if (AequalynMinimapHost.svc === root) AequalynMinimapHost.svc = null

  IpcHandler {
    target: "aequalyn-minimap"
    function toggle(): void { root.shown = !root.shown }
    function open(): void { root.shown = true }
    function close(): void { root.shown = false }
    function collapse(): void { root.collapsed = true }
    function expand(): void { root.collapsed = false }
    function toggleCollapsed(): void { root.collapsed = !root.collapsed }
  }

  Variants {
    model: root.shown ? Quickshell.screens : []
    delegate: MinimapScreen {
      required property var modelData
      screen: modelData
      theme: root.theme
      collapsed: root.collapsed
      onCollapseToggled: root.collapsed = !root.collapsed
    }
  }
}
