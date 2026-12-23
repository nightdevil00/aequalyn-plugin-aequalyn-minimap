// The minimap's place on the bar: its mark, and the panel that turns the rail
// on or off and holds its settings. Left click opens the panel, middle click its settings,
// right click shows or hides the rail, or what the settings say.
import QtQuick
import Quickshell
import "."
import "js/Schema.js" as Schema

Rectangle {
  id: w
  required property var bar
  // the colour the bar gives it, transparent for its own
  property color ink: "transparent"
  readonly property var svc: AequalynMinimapHost.svc
  // the rail keeps clear of the bar: it learns where the bar is from here
  Binding { target: AequalynMinimapHost; property: "barEdge"; value: w.bar.position || "top" }
  Binding { target: AequalynMinimapHost; property: "barThickness"; value: w.bar.barSize || 0 }
  Binding { target: AequalynMinimapHost; property: "panelLook"; value: w.bar.panelLook || null }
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
    color: w.svc && w.svc.cfg.shown ? w.bar.inked(w.ink, w.bar.theme.accentPrimary)
         : w.bar.theme.textMuted
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: mouse => {
      if (!w.svc) return;
      const button = mouse.button === Qt.RightButton ? "right" : mouse.button === Qt.MiddleButton ? "middle" : "left";
      const what = Schema.action(w.svc.cfg, button);
      if (what === "toggle") w.svc.flip("shown");
      else if (what === "collapse") w.svc.flip("collapsed");
      else if (what === "panel") w.openPanel("");
      else if (what === "settings") w.openPanel("look");
    }
  }

  // the panel at its switches ("") or at the settings; the same click again closes it
  function openPanel(page) {
    const settings = page !== "";
    const swap = quick.open && settings !== (w.svc.page !== "");
    if (!quick.open || swap) w.svc.page = page;
    if (swap) return;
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
