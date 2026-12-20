// What the Store shows on the item's page: a drawing of the minimap, in the
// shell's theme. Nothing runs here -- no windows, no processes, no state.
import QtQuick

Item {
  id: preview
  property var theme: null
  implicitWidth: 360
  implicitHeight: 220

  function ink(key, fallback) { return preview.theme && preview.theme[key] !== undefined ? preview.theme[key] : fallback; }
  readonly property color bg: ink("bgBase", "#1a1b26")
  readonly property color surface: ink("bgSurface", "#24283b")
  readonly property color text: ink("textPrimary", "#c0caf5")
  readonly property color muted: ink("textMuted", "#565f89")
  readonly property color accent: ink("accentPrimary", "#7aa2f7")

  Rectangle {
    anchors.fill: parent
    radius: 12
    color: preview.bg
  }

  // the rail
  Rectangle {
    id: rail
    x: 12
    y: 12
    width: 118
    height: 196
    radius: 10
    color: Qt.alpha(preview.surface, 0.7)
    border.width: 1
    border.color: Qt.alpha(preview.muted, 0.3)

    Text {
      id: title
      x: 8
      y: 8
      text: "Windows"
      color: preview.text
      font.pixelSize: 9
      font.bold: true
    }

    Column {
      y: 26
      spacing: 5

      Repeater {
        model: [{ n: "1", windows: 2, current: true }, { n: "2", windows: 1, current: false },
                { n: "3", windows: 0, current: false }]

        delegate: Rectangle {
          required property var modelData
          required property int index
          x: 6
          width: rail.width - 12
          height: 46
          radius: 8
          color: modelData.current ? Qt.alpha(preview.accent, 0.16) : "transparent"

          Rectangle {
            id: badge
            x: 4
            y: 5
            width: 14
            height: 14
            radius: 7
            color: modelData.current ? preview.accent : Qt.alpha(preview.muted, 0.25)
            Text {
              anchors.centerIn: parent
              text: modelData.n
              color: modelData.current ? preview.bg : preview.text
              font.pixelSize: 7
            }
          }

          Row {
            x: 4
            y: 23
            spacing: 4
            Repeater {
              model: modelData.windows
              Rectangle {
                required property int index
                width: 18
                height: 18
                radius: 9
                color: Qt.alpha(preview.accent, 0.22)
                border.width: index === 0 ? 1 : 0
                border.color: preview.accent
              }
            }
            Rectangle {
              width: 18
              height: 18
              radius: 9
              color: "transparent"
              border.width: 1
              border.color: Qt.alpha(preview.muted, 0.5)
              Text {
                anchors.centerIn: parent
                text: "+"
                color: preview.muted
                font.pixelSize: 9
              }
            }
          }
        }
      }
    }
  }

  // what it does, beside the rail
  Column {
    x: 146
    y: 18
    spacing: 9
    width: 200

    Text {
      text: "Your workspaces,\nall in one rail"
      color: preview.text
      font.pixelSize: 13
      font.bold: true
      lineHeight: 0.95
    }
    Repeater {
      model: ["click a window to focus it",
              "drag it onto another workspace",
              "drag a number to reorder",
              "+ opens the apps menu there",
              "12+ workspaces: it fills and scrolls"]
      delegate: Row {
        required property string modelData
        spacing: 6
        Rectangle {
          y: 5
          width: 4
          height: 4
          radius: 2
          color: preview.accent
        }
        Text {
          text: parent.modelData
          color: preview.muted
          font.pixelSize: 9
        }
      }
    }
  }
}
