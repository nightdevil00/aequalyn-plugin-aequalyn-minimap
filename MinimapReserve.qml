import QtQuick
import Quickshell
import Quickshell.Wayland

// Invisible 1x1 window carrying the rail's exclusive zone for one screen.
// The compositor only honours an exclusive zone from a single-edge window,
// so the visible rail (which spans the whole height) can't reserve it.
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
  WlrLayershell.layer: WlrLayer.Background
  WlrLayershell.namespace: "aequalyn-minimap-reserve"
}
