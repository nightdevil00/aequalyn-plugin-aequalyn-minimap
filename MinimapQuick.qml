// The minimap's quick panel, opened from its mark on the bar: turn the rail on
// or off, collapse it, and set everything else. Beside the mark, on the windows' side of the
// bar, in the look of the bar widgets' panels unless the settings say a plain frame.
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
  readonly property var theme: q.svc ? q.svc.palette : bar.theme
  readonly property bool settings: !!q.svc && q.svc.page !== ""
  // what it holds, without its margins and the room the look's ends and shadow take
  readonly property int innerWidth: q.settings ? 376 : 236
  readonly property int innerHeight: q.settings ? Math.min(440, q.room) : column.implicitHeight
  readonly property int room: bar.popupScreen ? bar.popupScreen.height - 140 : 440
  readonly property int insetX: frame.reach + frame.glow
  readonly property int insetY: frame.glow
  readonly property string side: bar.position || "top"

  implicitWidth: q.innerWidth + 24 + 2 * q.insetX
  implicitHeight: q.innerHeight + 24 + 2 * q.insetY
  color: "transparent"
  grabFocus: true
  visible: open
  // closed by a click elsewhere: the owner is told, and `visible` follows `open` again
  onVisibleChanged: if (!visible && open) { q.dismissed(); q.visible = Qt.binding(() => q.open) }

  anchor.item: anchorItem
  anchor.edges: side === "bottom" ? Edges.Top : side === "left" ? Edges.Right
              : side === "right" ? Edges.Left : Edges.Bottom
  anchor.gravity: anchor.edges
  // (the look's shadow already stands that far off, so it counts)
  readonly property int off: Math.max(0, 13 - q.insetY)
  // the widget's own rect, 13 px further out on the windows' side: the bar is
  // thicker than the widget (its shape adds the edge gap around the band), so
  // this clears it and leaves a gap -- as the bar's quick panels do, with a
  // real rect (margins would shrink it, not grow it)
  readonly property bool sideways: side === "left" || side === "right"
  anchor.rect.x: side === "right" ? -off : 0
  anchor.rect.y: side === "bottom" ? -off : 0
  anchor.rect.width: anchorItem ? anchorItem.width + (sideways ? off : 0) : 0
  anchor.rect.height: anchorItem ? anchorItem.height + (sideways ? 0 : off) : 0
  anchor.adjustment: PopupAdjustment.Slide

  PanelFrame {
    id: frame
    anchors.fill: parent
    theme: q.theme
    follow: !q.svc || q.svc.cfg.panelFollowBar
    look: AequalynMinimapHost.panelLook
    plainRadius: q.svc ? Math.max(0, q.svc.cfg.cardRadius - 2) : 14
    plainBorder: !q.svc || q.svc.cfg.cardBorder
  }
  Shortcut { sequence: "Escape"; onActivated: q.dismissed() }

  Item {
    id: inner
    x: q.insetX + 12
    y: q.insetY + 12
    width: q.innerWidth
    height: q.innerHeight

    Column {
      id: column
      visible: !q.settings
      width: parent.width
      spacing: 8

      Row {
        spacing: 8
        Text { text: "\u{F0C9}"; font.family: q.bar.iconFont; font.pixelSize: 16; color: q.theme.accentPrimary }
        Column {
          Text { text: "Window minimap"; color: q.theme.textPrimary; font.family: q.bar.font; font.pixelSize: 12; font.bold: true }
          Text {
            text: !q.svc ? "Not running"
                : q.svc.cfg.shown ? (q.svc.cfg.collapsed ? "Collapsed, on the left" : "On the left of the screen")
                : "Hidden"
            color: q.theme.textMuted; font.family: q.bar.font; font.pixelSize: 10
          }
        }
      }
      Loader {
        width: column.width
        active: q.open && !!q.svc
        sourceComponent: Column {
          spacing: 8
          SetToggle { svc: q.svc; key: "shown"; title: "Show the rail" }
          SetToggle { svc: q.svc; key: "collapsed"; title: "Collapse it" }
          Rectangle {
            width: parent.width
            height: 36
            radius: 10
            color: more.hovered ? q.theme.bgSelected : q.theme.bgSurface
            Accessible.role: Accessible.Button
            Accessible.name: "Settings"
            SetLabel { svc: q.svc; anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter } text: "Settings" }
            SetLabel { svc: q.svc; quiet: true; font.pixelSize: 15; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } text: "\u203A" }
            HoverHandler { id: more; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: q.svc.page = "look" }
          }
        }
      }
    }
    Loader {
      anchors.fill: parent
      active: q.open && q.settings
      sourceComponent: SettingsPages { svc: q.svc }
    }
  }
}
