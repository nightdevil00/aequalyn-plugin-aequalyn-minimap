import QtQuick
import Quickshell
import Quickshell.Widgets
import "root:/settings"

// One app's icon, by the app id a niri window carries: the desktop entry's icon
// when there is one, else the app id itself, else a letter tile.
Item {
  id: root
  property string appId: ""
  property int size: 18
  property color fallbackColor: "#e0e0e0"
  implicitWidth: size
  implicitHeight: size

  // reading rev re-runs this when the apps change, so it never goes stale
  readonly property var entry: { AppEntries.rev; return AppEntries.lookup(root.appId); }
  readonly property string iconName: (root.entry && root.entry.icon) ? root.entry.icon : root.appId
  readonly property string source: root.iconName
      ? String(Quickshell.iconPath(root.iconName, "") || "") : ""
  readonly property bool missing: source === "" || image.status === Image.Error

  IconImage {
    id: image
    anchors.centerIn: parent
    implicitSize: root.size
    source: root.source
    visible: !root.missing
    asynchronous: true
  }

  Text {
    anchors.centerIn: parent
    visible: root.missing
    text: (root.appId || "?").charAt(0).toUpperCase()
    color: root.fallbackColor
    font.pixelSize: Math.max(8, Math.round(root.size * 0.6))
    font.bold: true
  }
}
