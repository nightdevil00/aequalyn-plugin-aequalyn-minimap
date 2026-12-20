import QtQuick
import Quickshell
import Quickshell.Wayland
import "root:/settings"
import "root:/plugins/compositor"

// One screen's minimap: the left rail and the invisible spacer that reserves
// its width (the compositor only honours an exclusive zone from a
// single-edge window, see plugins/docks/Spacer.qml). The rail is expanded or
// collapsed as a whole; the spacer follows.
Scope {
  id: root
  required property var screen
  required property var theme
  property var service: NiriService
  property bool collapsed: false
  signal collapseToggled
  readonly property int panelWidth: 196
  readonly property int collapsedWidth: 52
  readonly property int gap: 8

  MinimapPanel {
    id: rail
    screen: root.screen
    theme: root.theme
    service: root.service
    collapsed: root.collapsed
    expandedWidth: root.panelWidth
    collapsedWidth: root.collapsedWidth
    gap: root.gap
    onCollapseToggled: root.collapseToggled()
  }

  MinimapReserve {
    screen: root.screen
    zone: rail.wantedWidth + root.gap
  }
}
