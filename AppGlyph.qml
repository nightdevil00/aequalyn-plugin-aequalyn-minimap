import QtQuick
import Quickshell
import Quickshell.Widgets

// One app's icon, by the app id a niri window carries: the desktop entry's icon
// when there is one, else the app id itself, else a letter tile.
Item {
  id: root
  property string appId: ""
  property int size: 18
  property color fallbackColor: "#e0e0e0"
  implicitWidth: size
  implicitHeight: size

  function norm(value) {
    return String(value || "").toLowerCase().replace(/\.desktop$/, "").replace(/[^a-z0-9]+/g, "");
  }

  // Quickshell's own list of installed apps: by id, else by what the app calls itself
  // (an AppImage's window says EpicGamesLauncher while its entry is aequalyn-appimage-...)
  readonly property var entry: {
    if (root.appId === "") return null;
    const direct = DesktopEntries.byId(root.appId);
    if (direct) return direct;
    const want = root.norm(root.appId);
    if (want.length < 3) return null;
    for (const app of DesktopEntries.applications.values) {
      if (root.norm(app.id).includes(want)
          || (app.startupClass && root.norm(app.startupClass) === want))
        return app;
    }
    return DesktopEntries.heuristicLookup(root.appId);
  }
  readonly property string iconName: (root.entry && root.entry.icon) ? root.entry.icon : root.appId
  readonly property bool missing: root.iconName === "" || image.status !== Image.Ready

  IconImage {
    id: image
    anchors.centerIn: parent
    implicitSize: root.size
    source: Quickshell.iconPath(root.iconName, true)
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
