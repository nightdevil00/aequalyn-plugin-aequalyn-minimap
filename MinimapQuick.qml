// The minimap's quick panel, opened from its mark on the bar: turn the rail on
// or off, and collapse it. A plain popup beside the mark, on the windows' side of the bar.
import QtQuick
import Quickshell
import "."

PopupWindow {
  id: q
  required property var bar
  required property Item anchorItem
  property bool open: false
  signal dismissed()
  readonly property var svc: AequalynMinimapHost.svc
  readonly property var theme: bar.theme
  readonly property string side: bar.position || "top"

  implicitWidth: 260
  implicitHeight: column.implicitHeight + 24
  color: "transparent"
  grabFocus: true
  visible: open
  // closed by a click elsewhere: the owner is told, and `visible` follows `open` again
  onVisibleChanged: if (!visible && open) { q.dismissed(); q.visible = Qt.binding(() => q.open) }

  anchor.item: anchorItem
  anchor.edges: side === "bottom" ? Edges.Top : side === "left" ? Edges.Right
              : side === "right" ? Edges.Left : Edges.Bottom
  anchor.gravity: anchor.edges
  // the widget's own rect, 18 px further out on the windows' side: the bar is
  // thicker than the widget (its shape adds the edge gap around the band), so
  // this clears it and leaves a gap -- as the bar's quick panels do, with a
  // real rect (margins would shrink it, not grow it)
  readonly property bool sideways: side === "left" || side === "right"
  anchor.rect.x: side === "right" ? -18 : 0
  anchor.rect.y: side === "bottom" ? -18 : 0
  anchor.rect.width: anchorItem ? anchorItem.width + (sideways ? 18 : 0) : 0
  anchor.rect.height: anchorItem ? anchorItem.height + (sideways ? 0 : 18) : 0
  anchor.adjustment: PopupAdjustment.Slide

  Rectangle {
    anchors.fill: parent
    radius: 14
    color: q.theme.bgBase
    border.width: 1
    border.color: Qt.alpha(q.theme.textMuted, 0.25)

    Column {
      id: column
      x: 12; y: 12
      width: parent.width - 24
      spacing: 8

      Row {
        spacing: 8
        Text { text: "\u{F0C9}"; font.family: q.bar.iconFont; font.pixelSize: 16; color: q.theme.accentPrimary }
        Column {
          Text { text: "Window minimap"; color: q.theme.textPrimary; font.family: q.bar.font; font.pixelSize: 12; font.bold: true }
          Text {
            text: !q.svc ? "Not running"
                : q.svc.shown ? (q.svc.collapsed ? "Collapsed, on the left" : "On the left of the screen")
                : "Hidden"
            color: q.theme.textMuted; font.family: q.bar.font; font.pixelSize: 10
          }
        }
      }

      Repeater {
        model: [
          { title: "Show the rail", on: q.svc ? q.svc.shown : false, key: "shown" },
          { title: "Collapse it", on: q.svc ? q.svc.collapsed : false, key: "collapsed" }
        ]
        delegate: Rectangle {
          required property var modelData
          width: column.width
          height: 36
          radius: 10
          color: tileHover.hovered ? q.theme.bgSelected : q.theme.bgSurface
          Text {
            anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter
            text: modelData.title; color: q.theme.textPrimary; font.family: q.bar.font; font.pixelSize: 11
          }
          Rectangle {
            anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
            width: 30; height: 16; radius: 8
            color: modelData.on ? q.theme.accentPrimary : Qt.alpha(q.theme.textMuted, 0.35)
            Rectangle {
              width: 12; height: 12; radius: 6; y: 2
              x: modelData.on ? parent.width - width - 2 : 2
              color: q.theme.bgBase
              Behavior on x { NumberAnimation { duration: 120 } }
            }
          }
          HoverHandler { id: tileHover; cursorShape: Qt.PointingHandCursor }
          TapHandler { onTapped: if (q.svc) q.svc[modelData.key] = !q.svc[modelData.key] }
        }
      }
    }
  }
}
