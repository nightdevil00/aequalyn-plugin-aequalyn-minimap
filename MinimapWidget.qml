// The minimap's place on the bar: its mark, and the panel that turns the rail
// on or off. Left click opens the panel, right click shows or hides the rail.
import QtQuick
import Quickshell
import "."

Rectangle {
  id: w
  required property var bar
  // the colour the bar gives it, transparent for its own
  property color ink: "transparent"
  readonly property var svc: AequalynMinimapHost.svc
  // the rail keeps clear of the bar: it learns where the bar is from here
  Binding { target: AequalynMinimapHost; property: "barEdge"; value: w.bar.position || "top" }
  Binding { target: AequalynMinimapHost; property: "barThickness"; value: w.bar.barSize || 0 }
  Binding { target: AequalynMinimapHost; property: "uiFont"; value: w.bar.font || "sans-serif" }
  Binding { target: AequalynMinimapHost; property: "monoFont"; value: w.bar.monoFont || "monospace" }

  width: bar.vertical ? bar.chipAcross : 28
  height: bar.vertical ? 28 : 24
  radius: 8
  color: quick.visible ? bar.theme.bgSelected : bar.chipColor

  Text {
    anchors.centerIn: parent
    text: "\u{F0C9}"
    font.family: w.bar.iconFont
    font.pixelSize: 14
    color: w.svc && w.svc.shown ? w.bar.inked(w.ink, w.bar.theme.accentPrimary)
         : w.bar.theme.textMuted
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: mouse => {
      if (mouse.button === Qt.RightButton) {
        if (w.svc) w.svc.shown = !w.svc.shown;
      } else {
        w.toggleQuick();
      }
    }
  }

  function toggleQuick() {
    const win = w.QsWindow.window;
    w.bar.toggleWidgetPopup("aequalyn-minimap", win ? win.screen : null);
  }

  MinimapQuick {
    id: quick
    bar: w.bar
    anchorItem: w
    open: !!w.svc && w.bar.widgetPopup === "aequalyn-minimap" && !!w.QsWindow.window
          && w.QsWindow.window.screen === w.bar.popupScreen
    onDismissed: w.bar.widgetPopup = ""
  }
}
