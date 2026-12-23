import QtQuick
import "."
import "js/Schema.js" as Schema

// An amount of the settings, by its key: a slider, live as it is dragged.
Item {
  id: a
  required property var svc
  required property string key
  property string title: ""
  property string unit: " px"
  readonly property var item: Schema.items[a.key]
  readonly property int value: a.svc.cfg[a.key]
  readonly property real part: (a.value - a.item.min) / (a.item.max - a.item.min)

  width: parent ? parent.width : 0
  height: 38
  Accessible.role: Accessible.Slider
  Accessible.name: a.title

  function put(v) {
    const n = a.item.min + Math.round((v - a.item.min) / a.item.step) * a.item.step;
    const safe = Schema.clean(a.key, n);
    if (safe !== a.value) a.svc.setValue(a.key, safe);
  }

  SetLabel { svc: a.svc; text: a.title }
  SetLabel { svc: a.svc; quiet: true; anchors.right: parent.right; text: a.value + a.unit }
  Item {
    id: track
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
    height: 20
    readonly property real run: Math.max(1, width - 14)
    Rectangle {
      width: parent.width; height: 4; radius: 2
      anchors.verticalCenter: parent.verticalCenter
      color: Qt.alpha(a.svc.palette.textMuted, 0.3)
      Rectangle { width: 7 + a.part * track.run; height: 4; radius: 2; color: a.svc.palette.accentPrimary }
    }
    Rectangle {
      width: 14; height: 14; radius: 7
      x: a.part * track.run
      anchors.verticalCenter: parent.verticalCenter
      color: a.svc.palette.accentPrimary
    }
    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      preventStealing: true          // the page under it scrolls
      function at(x) { a.put(a.item.min + Math.max(0, Math.min(1, (x - 7) / track.run)) * (a.item.max - a.item.min)) }
      onPressed: mouse => at(mouse.x)
      onPositionChanged: mouse => at(mouse.x)
    }
  }
}
