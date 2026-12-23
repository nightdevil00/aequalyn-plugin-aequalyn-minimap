import QtQuick
import "."
import "js/Schema.js" as Schema

// The settings, a page at a time: the look, the rail, and its mark on the bar. Everything is
// saved as it is changed, and shows at once.
Item {
  id: view
  required property var svc
  readonly property var pages: [
    { key: "look", label: "Look" }, { key: "rail", label: "The rail" }, { key: "bar", label: "On the bar" }
  ]
  readonly property int at: Math.max(0, view.pages.findIndex(p => p.key === view.svc.page))
  function step(n) { view.svc.page = view.pages[(view.at + n + view.pages.length) % view.pages.length].key }

  Shortcut { sequence: "PgDown"; onActivated: view.step(1) }
  Shortcut { sequence: "PgUp"; onActivated: view.step(-1) }

  Row {
    id: tabs
    spacing: 4
    Rectangle {
      width: 26; height: 28; radius: 8
      color: backHover.hovered ? view.svc.palette.bgSelected : "transparent"
      Accessible.role: Accessible.Button
      Accessible.name: "Back"
      SetLabel { svc: view.svc; anchors.centerIn: parent; text: "\u2039"; font.pixelSize: 16 }
      HoverHandler { id: backHover; cursorShape: Qt.PointingHandCursor }
      TapHandler { onTapped: view.svc.page = "" }
    }
    Repeater {
      model: view.pages
      delegate: Rectangle {
        id: tab
        required property var modelData
        required property int index
        readonly property bool on: view.at === tab.index
        width: word.implicitWidth + 22
        height: 28
        radius: 8
        color: tab.on ? view.svc.palette.bgSelected : tabHover.hovered ? view.svc.palette.bgSurface : "transparent"
        Accessible.role: Accessible.PageTab
        Accessible.name: tab.modelData.label
        SetLabel { id: word; svc: view.svc; anchors.centerIn: parent; text: tab.modelData.label; font.bold: tab.on; wrapMode: Text.NoWrap }
        HoverHandler { id: tabHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: view.svc.page = tab.modelData.key }
      }
    }
  }

  Flickable {
    id: scroll
    anchors { left: parent.left; right: parent.right; top: tabs.bottom; topMargin: 10; bottom: foot.top; bottomMargin: 8 }
    contentWidth: width
    contentHeight: page.item ? page.item.implicitHeight : 0
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    Loader {
      id: page
      width: scroll.width
      sourceComponent: [lookPage, railPage, barPage][view.at]
      onLoaded: scroll.contentY = 0
    }
  }

  Item {
    id: foot
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
    height: 26
    SetLabel { svc: view.svc; quiet: true; anchors.verticalCenter: parent.verticalCenter; text: "Saved as you change it" }
    Rectangle {
      id: resetButton
      anchors.right: parent.right
      width: resetWord.implicitWidth + 20; height: 26; radius: 8
      color: resetHover.hovered ? view.svc.palette.bgSelected : view.svc.palette.bgSurface
      // asked again first
      property bool sure: false
      Accessible.role: Accessible.Button
      Accessible.name: resetWord.text
      SetLabel { id: resetWord; svc: view.svc; anchors.centerIn: parent; text: resetButton.sure ? "Sure? Press again" : "Reset to defaults"; wrapMode: Text.NoWrap }
      HoverHandler { id: resetHover; cursorShape: Qt.PointingHandCursor }
      TapHandler { onTapped: { if (resetButton.sure) view.svc.resetSettings(); resetButton.sure = !resetButton.sure } }
      Timer { interval: 3000; running: resetButton.sure; onTriggered: resetButton.sure = false }
    }
  }

  // ---- the look ----------------------------------------------------------
  Component {
    id: lookPage
    Column {
      spacing: 8
      SetChoice {
        svc: view.svc; key: "colorsFrom"; title: "Colours"
        options: [{ key: "theme", label: "The theme's" }, { key: "bar", label: "The bar's" }, { key: "dock", label: "The dock's" }]
      }
      SetToggle { svc: view.svc; key: "accentFollow"; title: "Follow their accent"; sub: "Off: an accent of your own." }
      Row {
        visible: !view.svc.cfg.accentFollow
        spacing: 8
        Repeater {
          model: ["#7aa2f7", "#39d353", "#bc8cff", "#ff6b2c", "#f85149", "#e3b341"]
          delegate: Rectangle {
            id: dot
            required property string modelData
            readonly property bool on: view.svc.cfg.accentColor === dot.modelData
            width: 26; height: 26; radius: 13
            color: dot.modelData
            border.width: dot.on ? 2 : 0
            border.color: view.svc.palette.textPrimary
            Accessible.role: Accessible.RadioButton
            Accessible.name: dot.modelData
            Accessible.checked: dot.on
            HoverHandler { cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: view.svc.setValue("accentColor", dot.modelData) }
          }
        }
        Rectangle {
          width: 84; height: 26; radius: 8
          color: view.svc.palette.bgSurface
          border.width: hex.activeFocus ? 1 : 0
          border.color: Schema.isHex(hex.text.trim()) ? view.svc.palette.accentPrimary : view.svc.palette.accentRed
          TextInput {
            id: hex
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: view.svc.cfg.accentColor
            color: view.svc.palette.textPrimary
            font.family: AequalynMinimapHost.monoFont
            font.pixelSize: 11
            maximumLength: 7
            selectByMouse: true
            clip: true
            Accessible.name: "Accent as a hex colour"
            onEditingFinished: {
              if (Schema.isHex(text.trim())) view.svc.setValue("accentColor", text.trim());
              text = Qt.binding(() => view.svc.cfg.accentColor);
            }
          }
        }
      }
      SetToggle {
        svc: view.svc; key: "panelFollowBar"; title: "Follow the bar's panels"
        sub: "The rail and this panel in the shape, surface, lines and shadow Atelier gives the bar widgets' panels. Off: a plain frame."
      }
      Column {
        visible: !view.svc.cfg.panelFollowBar
        width: parent.width
        spacing: 8
        SetAmount { svc: view.svc; key: "cardRadius"; title: "Roundness" }
        SetAmount { svc: view.svc; key: "cardOpacity"; title: "The rail's opacity"; unit: "%" }
        SetToggle { svc: view.svc; key: "cardBorder"; title: "Border" }
      }
    }
  }

  // ---- the rail ----------------------------------------------------------
  Component {
    id: railPage
    Column {
      spacing: 8
      SetToggle { svc: view.svc; key: "shown"; title: "Show the rail" }
      SetToggle { svc: view.svc; key: "collapsed"; title: "Collapse it"; sub: "A strip of numbers, with the current workspace's windows." }
      SetToggle { svc: view.svc; key: "reserve"; title: "Keep its room"; sub: "Off: it floats over the windows." }
      SetAmount { svc: view.svc; key: "railWidth"; title: "Width" }
      SetAmount { svc: view.svc; key: "iconSize"; title: "Icons" }
      SetAmount { svc: view.svc; key: "gap"; title: "Gap to the edges" }
      SetToggle { svc: view.svc; key: "showHeader"; title: "Title"; sub: "With the arrow that collapses the rail." }
      SetToggle { svc: view.svc; key: "showCount"; title: "Number of windows" }
      SetToggle { svc: view.svc; key: "showPlus"; title: "The plus"; sub: "Opens the apps menu on that workspace." }
      SetToggle { svc: view.svc; key: "showTitles"; title: "Window titles"; sub: "At the foot, for the window under the mouse." }
    }
  }

  // ---- its mark on the bar -------------------------------------------------
  Component {
    id: barPage
    Column {
      spacing: 12
      readonly property var words: ({ panel: "Open the panel", settings: "Open the settings", toggle: "Show or hide the rail",
                                      collapse: "Collapse the rail", none: "Nothing" })
      function choices(key) { return Schema.items[key].options.map(k => ({ key: k, label: words[k] })) }
      SetChoice { svc: view.svc; key: "clickAction"; title: "Left click"; options: parent.choices(key) }
      SetChoice { svc: view.svc; key: "middleAction"; title: "Middle click"; options: parent.choices(key) }
      SetChoice { svc: view.svc; key: "rightAction"; title: "Right click"; options: parent.choices(key) }
      SetLabel {
        svc: view.svc; quiet: true; width: parent.width
        text: "When no click opens the panel or the settings, the right one opens the settings. Where the mark stands is in the control center, under Bar."
      }
    }
  }
}
