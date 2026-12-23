import QtQuick
import "."

// A switch of the settings, by its key.
Rectangle {
  id: t
  required property var svc
  required property string key
  property string title: ""
  property string sub: ""
  readonly property bool on: t.svc.cfg[t.key] === true

  width: parent ? parent.width : 0
  height: Math.max(36, words.implicitHeight + 14)
  radius: 10
  color: hover.hovered ? t.svc.palette.bgSelected : t.svc.palette.bgSurface
  Accessible.role: Accessible.CheckBox
  Accessible.name: t.title
  Accessible.checked: t.on

  Column {
    id: words
    anchors { left: parent.left; leftMargin: 12; right: knob.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
    spacing: 1
    SetLabel { svc: t.svc; width: parent.width; text: t.title }
    SetLabel { svc: t.svc; width: parent.width; text: t.sub; quiet: true; visible: t.sub !== "" }
  }
  Rectangle {
    id: knob
    anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
    width: 30; height: 16; radius: 8
    color: t.on ? t.svc.palette.accentPrimary : Qt.alpha(t.svc.palette.textMuted, 0.35)
    Rectangle {
      width: 12; height: 12; radius: 6; y: 2
      x: t.on ? parent.width - width - 2 : 2
      color: t.svc.palette.bgBase
      Behavior on x { NumberAnimation { duration: 120 } }
    }
  }
  HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
  TapHandler { onTapped: t.svc.flip(t.key) }
}
