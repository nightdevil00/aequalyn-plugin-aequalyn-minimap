// The minimap's quick panel, opened from its mark on the bar: turn the rail on
// or off, and collapse it.
import QtQuick
import QtQuick.Layouts
import Quickshell
import "."
import "root:/plugins/bar/quick"

QuickPopup {
  id: q
  required property var bar
  readonly property var svc: AequalynMinimapHost.svc

  glyph: "\u{F0C9}"
  title: "Window minimap"
  sub: !q.svc ? "Not running"
     : q.svc.shown ? (q.svc.collapsed ? "Collapsed, on the left" : "On the left of the screen")
     : "Hidden"

  QuickTile {
    glyph: "\u{F0C9}"
    title: "Show the rail"
    sub: q.svc && q.svc.shown ? "On" : "Off"
    on: q.svc ? q.svc.shown : false
    onToggled: if (q.svc) q.svc.shown = !q.svc.shown
  }
  QuickTile {
    glyph: "\u{F0142}"
    title: "Collapse it"
    sub: q.svc && q.svc.collapsed ? "Numbers only" : "Full rows"
    on: q.svc ? q.svc.collapsed : false
    onToggled: if (q.svc) q.svc.collapsed = !q.svc.collapsed
  }
}
