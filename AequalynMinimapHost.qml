pragma Singleton
import Quickshell

// The link between the minimap's parts in the shell: the rail (Minimap.qml)
// registers itself here, and its bar widget and quick panel read and set it.
// Everything checks for null: the plugin may be off.
Singleton {
  property var svc: null
}
