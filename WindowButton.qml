import QtQuick
import "root:/settings"

// One open window in the minimap: its app's icon, a ring when it has focus,
// a red ring when it asks for attention, and a dot when it is its
// workspace's active window. Click focuses it, right click closes it,
// dragging it onto another workspace moves it there.
Item {
  id: root
  required property var theme
  required property var windowData
  property int size: 32
  property int rowIndex: -1
  property int slotIndex: -1
  property bool draggable: true
  signal activated(int windowId)
  signal closeRequested(int windowId)
  signal hoverStarted(string title)
  signal hoverEnded(string title)
  signal dragStarted(var windowData, int rowIndex, int slotIndex, point scenePosition)
  signal dragMoved(point scenePosition)
  signal dragFinished(bool canceled)

  implicitWidth: size
  implicitHeight: size
  opacity: drag.active ? 0.35 : 1

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    color: hover.hovered ? Qt.alpha(root.theme.accentPrimary, 0.30)
         : root.windowData.focused ? Qt.alpha(root.theme.accentPrimary, 0.20)
         : Qt.alpha(root.theme.textPrimary, 0.06)
    border.width: root.windowData.urgent ? 1.5 : root.windowData.focused ? 1 : 0
    border.color: root.windowData.urgent ? root.theme.accentRed : root.theme.accentPrimary
    Behavior on color { ColorAnimation { duration: 120 } }
  }

  AppGlyph {
    anchors.centerIn: parent
    appId: root.windowData.appId || ""
    size: Math.round(root.size * 0.55)
    fallbackColor: root.theme.textPrimary
  }

  // the workspace's active window
  Rectangle {
    visible: root.windowData.active
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 2
    width: 4
    height: 4
    radius: 2
    color: root.theme.accentPrimary
  }

  HoverHandler {
    id: hover
    cursorShape: Qt.PointingHandCursor
    onHoveredChanged: hover.hovered
        ? root.hoverStarted(String(root.windowData.title || ""))
        : root.hoverEnded(String(root.windowData.title || ""))
  }

  TapHandler {
    acceptedButtons: Qt.LeftButton
    onTapped: root.activated(Number(root.windowData.id))
  }

  TapHandler {
    acceptedButtons: Qt.RightButton
    onTapped: root.closeRequested(Number(root.windowData.id))
  }

  DragHandler {
    id: drag
    target: null
    enabled: root.draggable
    acceptedButtons: Qt.LeftButton
    dragThreshold: 6
    onActiveChanged: {
      if (active) root.dragStarted(root.windowData, root.rowIndex, root.slotIndex, centroid.scenePosition)
      else root.dragFinished(false)
    }
    onCentroidChanged: if (active) root.dragMoved(centroid.scenePosition)
    onCanceled: root.dragFinished(true)
  }
}
