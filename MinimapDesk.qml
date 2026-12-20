import QtQuick
import "."
import "root:/plugins/kit"

// The minimap's way to the desktop. It never touches the compositor: Aequalyn's watchdog
// does, for a plugin that declares "needs": { "compositor": "manage" }, and only right
// after someone uses the rail (KitCompositor). Works on hypr and niri; on labwc `available` is false.
// The calls keep the names the rail has always used.
Item {
  id: desk
  readonly property bool available: kit.available
  readonly property var workspaces: kit.workspaces
  readonly property var windows: kit.windows
  // hypr numbers its workspaces and arranges windows itself: no order to change there
  readonly property bool canOrder: kit.can("order")
  readonly property bool canPlace: kit.can("place")

  KitCompositor { id: kit; pluginId: "aequalyn-minimap" }

  // every screen's rail finds it here, however the shell builds them
  Component.onCompleted: AequalynMinimapHost.desk = desk
  Component.onDestruction: if (AequalynMinimapHost.desk === desk) AequalynMinimapHost.desk = null

  function focusWorkspace(id) { kit.showWorkspace(id) }
  function focusWindow(id) { kit.focus(String(id)) }
  function closeWindow(id) { kit.close(String(id)) }
  // shows the workspace, then opens Aequalyn's app launcher there: the user picks the app
  function openLauncher(workspaceId) { kit.openLauncher(workspaceId) }
  // index counts from 1, a workspace's place on its output
  function orderWorkspace(id, index) { if (desk.canOrder) kit.orderWorkspace(id, index) }
  // slot counts from 0, the window's place on the workspace it goes to
  function moveWindow(id, workspaceId, slot) {
    kit.move(String(id), workspaceId);
    if (desk.canPlace) kit.place(String(id), slot + 1);
  }
}
