import QtQuick
import "."

// A line of text in the panel, in the bar's font and the plugin's colours.
Text {
  required property var svc
  property bool quiet: false
  color: quiet ? svc.palette.textMuted : svc.palette.textPrimary
  font.family: AequalynMinimapHost.uiFont
  font.pixelSize: quiet ? 10 : 11
  textFormat: Text.PlainText
  wrapMode: Text.WordWrap
}
