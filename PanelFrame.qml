import QtQuick

// What is behind the rail and behind its panel: the look Atelier gives the bar widgets'
// panels (ends, surface, lines, shadow), or a plain frame. What it holds keeps `glow` (the
// shadow's room) from every side, and `reach` (its ends) from the two sides the ends are on:
// left and right, or top and bottom for a tall one.
Item {
  id: frame
  required property var theme
  property bool follow: true
  property var look: null
  property bool tall: false
  property int plainRadius: 16
  property real plainOpacity: 1
  property bool plainBorder: true

  readonly property bool wearing: frame.follow && !!frame.look && body.status === Loader.Ready && !!body.item
  readonly property int glow: frame.wearing ? body.item.glow : 0
  readonly property int reach: frame.wearing ? body.item.reach : 0
  readonly property int round: frame.wearing ? (frame.look.radius || 0) : frame.plainRadius

  Loader {
    id: body
    anchors.fill: parent
    active: frame.follow && !!frame.look
    visible: frame.wearing
    source: "WornBody.qml"
    Binding { target: body.item; when: !!body.item; property: "look"; value: frame.look || ({}) }
    Binding { target: body.item; when: !!body.item; property: "theme"; value: frame.theme }
    Binding { target: body.item; when: !!body.item; property: "vertical"; value: frame.tall }
  }
  Rectangle {
    anchors.fill: parent
    visible: !frame.wearing
    radius: frame.plainRadius
    color: Qt.alpha(frame.theme.bgBase, frame.plainOpacity)
    border.width: frame.plainBorder ? 1 : 0
    border.color: Qt.alpha(frame.theme.textMuted, 0.25)
  }
}
