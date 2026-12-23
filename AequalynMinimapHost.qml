pragma Singleton
import Quickshell

// The link between the minimap's parts in the shell: the rail (Minimap.qml)
// registers itself here, and its bar widget and quick panel read and set it.
// The widget also brings the bar's edge, size and fonts, which the rail keeps clear of.
// Everything checks for null: the plugin may be off.
Singleton {
  property var svc: null
  // the one way to the desktop (MinimapDesk), which every screen's rail reads
  property var desk: null
  property string barEdge: "top"
  property int barThickness: 0
  // the bar widgets' panel look; null from a bar too old to say
  property var panelLook: null
  property string uiFont: "sans-serif"
  property string monoFont: "monospace"
}
