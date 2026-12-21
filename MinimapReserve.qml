import QtQuick
import Quickshell
import Quickshell.Wayland

// Invisible 1x1 window carrying the rail's exclusive zone for one screen.
// The compositor only honours an exclusive zone from a single-edge window,
// so the rail (which sits under the bar, with the bar's room as margin)
// does not reserve it itself.
PanelWindow {
  id: reserve
  required property int zone

  anchors { left: true }
  implicitWidth: 1
  implicitHeight: 1
  color: "transparent"
  exclusionMode: ExclusionMode.Normal
  exclusiveZone: reserve.zone
  // never in the way of the mouse
  mask: Region {}
  // on the top-most layer, so its room is taken after the bar's and the bar
  // keeps the whole edge
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "minimap-reserve"
}
