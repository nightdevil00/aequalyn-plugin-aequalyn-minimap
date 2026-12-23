import QtQuick
import "."

// One of a few, of the settings, by its key. options: [{ key, label }]
Column {
  id: c
  required property var svc
  required property string key
  property string title: ""
  property var options: []
  width: parent ? parent.width : 0
  spacing: 5

  SetLabel { svc: c.svc; text: c.title; visible: c.title !== "" }
  Flow {
    width: c.width
    spacing: 6
    Repeater {
      model: c.options
      delegate: Rectangle {
        id: opt
        required property var modelData
        readonly property bool on: c.svc.cfg[c.key] === opt.modelData.key
        width: word.implicitWidth + 20
        height: 26
        radius: 8
        color: opt.on ? Qt.alpha(c.svc.palette.accentPrimary, 0.22)
             : hover.hovered ? c.svc.palette.bgSelected : c.svc.palette.bgSurface
        border.width: opt.on ? 1 : 0
        border.color: c.svc.palette.accentPrimary
        Accessible.role: Accessible.RadioButton
        Accessible.name: opt.modelData.label
        Accessible.checked: opt.on
        SetLabel { id: word; svc: c.svc; anchors.centerIn: parent; text: opt.modelData.label; wrapMode: Text.NoWrap }
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: c.svc.setValue(c.key, opt.modelData.key) }
      }
    }
  }
}
