import QtQuick
import Quickshell
import Quickshell.Wayland
import "."
import "js/Schema.js" as Schema

// The rail itself. It never reserves space (MinimapReserve does), so it can sit
// against the real screen edge while the reserved band stays clear. It hugs its
// rows and only takes the whole height once twelve workspaces are open; past
// that the rows scroll. Collapsed, it is a narrow strip of workspace numbers
// with the current workspace's windows stacked under it. Windows can be
// dragged onto another workspace, workspace numbers dragged to reorder them,
// and the plus opens Aequalyn's apps menu on that workspace.
PanelWindow {
  id: win
  required property var theme
  // the desktop, as MinimapDesk sees it; null until it is there
  readonly property var service: AequalynMinimapHost.desk
  // the settings (js/Schema.js)
  required property var cfg
  readonly property bool collapsed: win.cfg.collapsed
  readonly property int expandedWidth: win.cfg.railWidth
  // a strip as wide as its icons need, and never thinner than its numbers want
  readonly property int collapsedWidth: Math.max(52, win.compactIconSize + 24)
  readonly property int gap: win.cfg.gap
  // the room it asks for at the left edge
  readonly property int takes: win.edgeGap + frame.glow + win.wantedWidth
  // the look's shadow stands in the gap, so the card stays where it was
  readonly property int edgeGap: Math.max(0, win.gap - frame.glow)
  readonly property int wantedWidth: collapsed ? collapsedWidth : expandedWidth
  signal collapseToggled

  readonly property int barThickness: AequalynMinimapHost.barThickness
  readonly property string barEdge: AequalynMinimapHost.barEdge
  readonly property string uiFont: AequalynMinimapHost.uiFont
  readonly property string monoFont: AequalynMinimapHost.monoFont
  readonly property string outputName: screen ? screen.name : ""
  readonly property bool deskAvailable: !!win.service && win.service.available
  // the first look takes a moment: don't say "not supported" before it arrives
  property bool hadLook: false
  readonly property bool unsupported: !win.deskAvailable && win.hadLook
  Timer { interval: 1500; running: !win.deskAvailable; onTriggered: win.hadLook = true }

  // ---- sizes -------------------------------------------------------------
  readonly property int iconSize: win.cfg.iconSize
  readonly property int iconGap: 6
  readonly property int windowColumns: Schema.columns(win.expandedWidth - 2 * win.cardPad - 2 * win.rowPad, win.iconSize, win.iconGap)
  readonly property int rowPad: 6
  readonly property int rowHeaderH: 18
  readonly property int rowGap: 4
  readonly property int headerH: win.cfg.showHeader ? 22 : 0
  readonly property int footerH: win.cfg.showTitles && !win.collapsed ? 14 : 0
  readonly property int columnGap: 8
  // where the rows start, and what the footer takes under them
  readonly property int rowsTop: win.cardPad + (win.headerH > 0 ? win.headerH + win.columnGap : 0)
  readonly property int footerRoom: win.footerH > 0 ? win.footerH + win.columnGap : 0
  readonly property int cardPad: 8
  // from this many workspace rows on, the rail takes the whole height
  readonly property int fullHeightAt: 12
  // the map shows at most this many workspaces (the first ones, in niri's order)
  readonly property int maxWorkspaces: 10
  readonly property int compactHeaderH: 37
  readonly property int compactIconSize: win.iconSize - 4
  readonly property int compactGap: 6
  readonly property int compactPitch: compactIconSize + compactGap
  readonly property int unsupportedHeight: 40

  // ---- the model ---------------------------------------------------------
  // The Pond minimap's model, in niri's terms: every workspace of this output
  // that has windows or is active, plus one empty workspace to start in.
  readonly property var rows: {
    const svc = win.service;
    if (!svc) return [];
    const out = win.outputName;
    const mine = Array.from(svc.workspaces || [])
      .filter(w => !out || w.output === out)
      .sort((a, b) => Number(a.index) - Number(b.index));
    const byWs = {};
    for (const w of Array.from(svc.windows || []))
      (byWs[w.workspace] = byWs[w.workspace] || []).push(w);
    // left to right, then top to bottom, as they are on the screen
    function pos(w) { return [Number(w.x) || 0, Number(w.y) || 0]; }
    for (const k in byWs) byWs[k].sort((a, b) => {
      const ap = pos(a), bp = pos(b);
      return ap[0] !== bp[0] ? ap[0] - bp[0] : ap[1] !== bp[1] ? ap[1] - bp[1] : String(a.id).localeCompare(String(b.id));
    });
    const shown = [];
    let empty = null;
    for (const w of mine) {
      const list = byWs[w.id] || [];
      if (list.length > 0 || w.active) shown.push(w);
      if (list.length === 0 && w.active) empty = w;
    }
    if (!empty) for (const w of mine) if ((byWs[w.id] || []).length === 0) { empty = w; break; }
    if (empty && shown.indexOf(empty) < 0) shown.push(empty);
    shown.sort((a, b) => Number(a.index) - Number(b.index));
    // numbered 1..10 in the order they are drawn (as Pond's rows are), so the map
    // reads cleanly even when niri's own numbers have gaps past the tenth
    return shown.slice(0, win.maxWorkspaces).map((w, i) => {
      const list = byWs[w.id] || [];
      const windows = list.map(x => ({
        id: String(x.id),
        title: String(x.title || ""),
        appId: String(x.app || ""),
        focused: !!x.focused,
        urgent: !!x.urgent,
        active: !!x.focused
      }));
      return {
        workspaceId: Number(w.id),
        idx: Number(w.index),
        number: String(i + 1),
        isActive: !!w.active,
        isFocused: !!w.active,
        windowCount: windows.length,
        windowsJson: JSON.stringify(windows)
      };
    });
  }

  // The list keeps its delegates (and a drag) alive while the state updates:
  // rows are matched by workspace id instead of being rebuilt as a plain array.
  ListModel { id: rowsModel }
  onRowsChanged: Qt.callLater(win.syncRows)
  Component.onCompleted: win.syncRows()
  function syncRows() {
    const desired = win.rows;
    for (let i = 0; i < desired.length; i++) {
      const d = desired[i];
      let j = -1;
      for (let s = i; s < rowsModel.count; s++) {
        if (rowsModel.get(s).workspaceId === d.workspaceId) { j = s; break; }
      }
      if (j === -1) { rowsModel.insert(i, d); continue; }
      if (j !== i) rowsModel.move(j, i, 1);
      const cur = rowsModel.get(i);
      for (const key of Object.keys(d))
        if (cur[key] !== d[key]) rowsModel.setProperty(i, key, d[key]);
    }
    while (rowsModel.count > desired.length) rowsModel.remove(rowsModel.count - 1);
  }

  // ---- geometry ----------------------------------------------------------
  // the plus takes a slot too, so a row that is already full needs one more
  readonly property int plusSlots: win.cfg.showPlus ? 1 : 0
  function windowRows(count) { return Math.max(1, Math.ceil((count + win.plusSlots) / win.windowColumns)); }
  function expandedRowHeight(count) {
    const r = win.windowRows(count);
    return win.rowPad + win.rowHeaderH + 6 + r * win.iconSize + (r - 1) * win.iconGap + win.rowPad;
  }
  function collapsedRowHeight(active, count) {
    const icons = active ? Math.max(0, (count + win.plusSlots) * win.compactPitch - win.compactGap) : 0;
    return (active ? win.compactHeaderH : 41) + icons + 4;
  }
  readonly property int expandedContentHeight: {
    if (!win.deskAvailable) return win.unsupported ? win.unsupportedHeight : 0;
    let h = 0;
    for (let i = 0; i < win.rows.length; i++) h += win.expandedRowHeight(win.rows[i].windowCount) + (i > 0 ? win.rowGap : 0);
    return h;
  }
  readonly property int collapsedContentHeight: {
    if (!win.deskAvailable) return win.unsupported ? win.unsupportedHeight : 0;
    let h = 0;
    for (let i = 0; i < win.rows.length; i++)
      h += win.collapsedRowHeight(win.rows[i].isActive || win.rows[i].isFocused, win.rows[i].windowCount);
    return h;
  }
  readonly property int naturalHeight: win.rowsTop + win.cardPad + win.footerRoom
      + (win.collapsed ? win.collapsedContentHeight : win.expandedContentHeight)
  // the room under (or over) the bar, worked out from the screen: the window
  // is only as tall as the card, so it cannot measure itself
  readonly property int availableHeight: Math.max(0, (win.screen ? win.screen.height : 0)
      - win.margins.top - win.margins.bottom - 2 * (frame.glow + frame.reach))
  readonly property int cardHeight: win.rows.length >= win.fullHeightAt
      ? win.availableHeight
      : Math.max(win.rowsTop + win.cardPad, Math.min(win.availableHeight, win.naturalHeight))
  readonly property int contentHeight: Math.max(0, win.cardHeight - win.rowsTop - win.cardPad - win.footerRoom)

  // ---- dragging ----------------------------------------------------------
  property var dragSource: null
  property point dragPoint: Qt.point(0, 0)
  property int dragTargetRow: -1
  property int dragTargetSlot: -1
  readonly property bool dragging: win.dragSource !== null
  property string hoverTitle: ""

  function beginDrag(kind, data, scenePoint) {
    win.dragSource = Object.assign({ kind: kind }, data);
    win.moveDrag(scenePoint);
  }
  function moveDrag(scenePoint) {
    if (!win.dragSource) return;
    const p = card.mapFromItem(null, scenePoint.x, scenePoint.y);
    win.dragPoint = Qt.point(p.x, p.y);
    win.updateTarget();
  }
  function updateTarget() {
    if (!win.dragSource || win.collapsed) { win.dragTargetRow = -1; win.dragTargetSlot = -1; return; }
    const origin = expandedList.mapToItem(card, 0, 0);
    const contentY = win.dragPoint.y - origin.y + expandedList.contentY;
    let acc = 0, hit = -1;
    for (let i = 0; i < win.rows.length; i++) {
      const h = win.expandedRowHeight(win.rows[i].windowCount);
      if (contentY >= acc && contentY < acc + h) { hit = i; break; }
      acc += h + win.rowGap;
    }
    win.dragTargetRow = hit;
    if (hit < 0) { win.dragTargetSlot = -1; return; }
    const x = win.dragPoint.x - origin.x - win.rowPad;
    win.dragTargetSlot = Math.max(0, Math.min(win.rows[hit].windowCount,
        Math.floor((x + win.iconGap / 2) / (win.iconSize + win.iconGap))));
  }
  function finishDrag(canceled) {
    if (!win.dragSource) return;
    const source = win.dragSource;
    const target = win.dragTargetRow >= 0 && win.dragTargetRow < win.rows.length
        ? win.rows[win.dragTargetRow] : null;
    const slot = win.dragTargetSlot;
    win.dragSource = null;
    win.dragTargetRow = -1;
    win.dragTargetSlot = -1;
    if (canceled || !target) return;
    if (source.kind === "workspace") {
      if (target.workspaceId === source.workspaceId) return;
      win.service.orderWorkspace(source.workspaceId, target.idx);
      return;
    }
    if (source.kind !== "window") return;
    const index = Math.max(0, Math.min(target.windowCount, slot));
    if (target.workspaceId === source.workspaceId && index === source.slot) return;
    win.service.moveWindow(source.windowId, target.workspaceId, index);
  }

  // the plus: go to that workspace, then open Aequalyn's apps menu there
  function openLauncherOn(workspaceId) { win.service.openLauncher(workspaceId); }

  // ---- the window --------------------------------------------------------
  // only as tall as the card, so nothing see-through runs down the screen
  anchors { left: true; top: true }
  margins {
    top: win.barEdge === "top" ? win.barThickness + win.edgeGap : win.edgeGap
    bottom: win.barEdge === "bottom" ? win.barThickness + win.edgeGap : win.edgeGap
    left: win.barEdge === "left" ? win.barThickness + win.edgeGap : win.edgeGap
  }
  implicitWidth: win.wantedWidth + 2 * frame.glow
  implicitHeight: Math.max(1, win.cardHeight + 2 * (frame.glow + frame.reach))
  Behavior on implicitWidth { enabled: !frame.wearing; NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  exclusiveZone: 0
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "minimap-rail"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region { item: solid }

  PanelFrame {
    id: frame
    width: parent.width
    height: card.height + 2 * (frame.glow + frame.reach)
    theme: win.theme
    follow: win.cfg.panelFollowBar
    look: AequalynMinimapHost.panelLook
    tall: true
    plainRadius: win.cfg.cardRadius
    plainOpacity: win.cfg.cardOpacity / 100
    plainBorder: win.cfg.cardBorder
  }
  // what takes the mouse: the frame without its shadow
  Item {
    id: solid
    x: frame.glow
    y: frame.glow
    width: card.width
    height: card.height + 2 * frame.reach
  }

  Item {
    id: card
    // the rows' own corners go with the frame's
    readonly property int innerRadius: Math.min(12, Math.round(frame.round * 0.75))
    x: frame.glow
    y: frame.glow + frame.reach
    width: parent.width - 2 * frame.glow
    height: win.cardHeight
    // (a painted frame is painted once, not at every step)
    Behavior on height { enabled: !frame.wearing; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    // ---- header ----------------------------------------------------------
    Item {
      id: header
      x: win.cardPad
      y: win.cardPad
      width: card.width - win.cardPad * 2
      height: win.headerH
      visible: win.cfg.showHeader

      Text {
        visible: !win.collapsed
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        text: "Windows"
        color: win.theme.textPrimary
        font.family: win.uiFont
        font.pixelSize: 12
        font.bold: true
      }

      Text {
        visible: !win.collapsed
        x: header.width - width - 26
        anchors.verticalCenter: parent.verticalCenter
        text: win.outputName
        color: win.theme.textMuted
        font.family: win.monoFont
        font.pixelSize: 9
      }

      Item {
        id: collapseButton
        x: win.collapsed ? (header.width - width) / 2 : header.width - width
        y: (header.height - height) / 2
        width: 20
        height: 20
        Rectangle {
          anchors.fill: parent
          radius: 6
          color: collapseHover.hovered ? Qt.alpha(win.theme.textPrimary, 0.1) : "transparent"
        }
        Text {
          anchors.centerIn: parent
          text: win.collapsed ? "\u203A" : "\u2039"
          color: win.theme.textMuted
          font.pixelSize: 15
        }
        HoverHandler { id: collapseHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: win.collapseToggled() }
      }
    }

    // ---- not supported on this desktop -----------------------------------
    Text {
      visible: win.unsupported
      x: win.cardPad
      y: win.rowsTop
      width: card.width - win.cardPad * 2
      height: win.unsupportedHeight
      text: win.collapsed ? "Not supported\nhere" : "This desktop doesn't share its windows"
      color: win.theme.textMuted
      font.family: win.uiFont
      wrapMode: Text.WordWrap
      verticalAlignment: Text.AlignVCenter
      font.pixelSize: 10
    }

    // ---- expanded: workspace rows ---------------------------------------
    ListView {
      id: expandedList
      visible: !win.collapsed && win.deskAvailable
      x: win.cardPad
      y: win.rowsTop
      width: card.width - win.cardPad * 2
      height: win.contentHeight
      spacing: win.rowGap
      clip: true
      boundsBehavior: Flickable.StopAtBounds
      model: rowsModel

      delegate: Item {
        id: rowItem
        required property int index
        required property int workspaceId
        required property int idx
        required property string number
        required property bool isActive
        required property bool isFocused
        required property int windowCount
        required property string windowsJson

        readonly property var windows: {
          try { return JSON.parse(windowsJson); } catch (e) { return []; }
        }
        readonly property bool hovered: rowHover.hovered
        readonly property bool dropTarget: win.dragging && win.dragTargetRow === rowItem.index

        width: expandedList.width
        height: win.expandedRowHeight(rowItem.windowCount)

        Rectangle {
          anchors.fill: parent
          radius: card.innerRadius
          color: rowItem.dropTarget ? Qt.alpha(win.theme.accentPrimary, 0.22)
               : rowItem.isFocused ? Qt.alpha(win.theme.accentPrimary, 0.16)
               : rowItem.hovered ? Qt.alpha(win.theme.textPrimary, 0.06) : "transparent"
          border.width: rowItem.dropTarget ? 1 : 0
          border.color: win.theme.accentPrimary
          Behavior on color { ColorAnimation { duration: 120 } }
        }
        HoverHandler { id: rowHover }

        Row {
          id: rowHeader
          x: win.rowPad
          y: win.rowPad
          spacing: 6

          Rectangle {
            id: numberBadge
            width: 18
            height: 18
            radius: 9
            color: rowItem.isFocused ? win.theme.accentPrimary : Qt.alpha(win.theme.textMuted, 0.18)
            Behavior on color { ColorAnimation { duration: 120 } }
            Text {
              anchors.centerIn: parent
              text: rowItem.number
              color: rowItem.isFocused ? win.theme.bgBase : win.theme.textPrimary
              font.family: win.monoFont
              font.pixelSize: 10
            }
            HoverHandler { cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: win.service.focusWorkspace(rowItem.workspaceId) }
            DragHandler {
              target: null
              // hypr numbers its workspaces itself: there is no order to change there
              enabled: !!win.service && win.service.canOrder
              acceptedButtons: Qt.LeftButton
              dragThreshold: 6
              onActiveChanged: {
                if (active) win.beginDrag("workspace", { workspaceId: rowItem.workspaceId, number: rowItem.number }, centroid.scenePosition);
                else win.finishDrag(false);
              }
              onCentroidChanged: if (active) win.moveDrag(centroid.scenePosition)
              onCanceled: win.finishDrag(true)
            }
          }

          Text {
            visible: win.cfg.showCount
            anchors.verticalCenter: parent.verticalCenter
            text: rowItem.windowCount > 0
                  ? rowItem.windowCount + (rowItem.windowCount === 1 ? " window" : " windows")
                  : "empty"
            color: win.theme.textMuted
            font.family: win.uiFont
            font.pixelSize: 10
          }
        }

        Grid {
          id: windowGrid
          x: win.rowPad
          y: win.rowPad + win.rowHeaderH + 6
          columns: win.windowColumns
          columnSpacing: win.iconGap
          rowSpacing: win.iconGap

          Repeater {
            model: rowItem.windows

            delegate: WindowButton {
              required property int index
              required property var modelData
              theme: win.theme
              windowData: modelData
              size: win.iconSize
              rowIndex: rowItem.index
              slotIndex: index
              onActivated: windowId => win.service.focusWindow(windowId)
              onCloseRequested: windowId => win.service.closeWindow(windowId)
              onHoverStarted: title => win.hoverTitle = title
              onHoverEnded: title => { if (win.hoverTitle === title) win.hoverTitle = ""; }
              onDragStarted: (windowData, rowIndex, slotIndex, scenePosition) => win.beginDrag("window", {
                windowId: windowData.id, workspaceId: rowItem.workspaceId, slot: slotIndex,
                appId: windowData.appId, title: windowData.title }, scenePosition)
              onDragMoved: scenePosition => win.moveDrag(scenePosition)
              onDragFinished: canceled => win.finishDrag(canceled)
            }
          }

          // the plus opens the apps menu on this workspace, for a new app there
          Item {
            visible: win.cfg.showPlus
            width: win.iconSize
            height: win.iconSize

            Rectangle {
              anchors.fill: parent
              radius: width / 2
              color: plusHover.hovered ? Qt.alpha(win.theme.accentPrimary, 0.25) : "transparent"
              border.width: 1
              border.color: Qt.alpha(win.theme.textMuted, 0.5)
              Text {
                anchors.centerIn: parent
                text: "+"
                color: win.theme.textMuted
                font.pixelSize: 15
              }
            }
            HoverHandler { id: plusHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: win.openLauncherOn(rowItem.workspaceId) }
          }
        }
      }
    }

    // ---- collapsed: numbers, windows stacked under the current one ------
    Flickable {
      id: collapsedList
      visible: win.collapsed && win.deskAvailable
      x: win.cardPad
      y: win.rowsTop
      width: card.width - win.cardPad * 2
      height: win.contentHeight
      contentWidth: width
      contentHeight: collapsedColumn.height
      clip: true
      boundsBehavior: Flickable.StopAtBounds

      Column {
        id: collapsedColumn
        width: collapsedList.width

        Repeater {
          model: rowsModel

          delegate: Item {
            id: compactRow
            required property int index
            required property int workspaceId
            required property int idx
            required property string number
            required property bool isActive
            required property bool isFocused
            required property int windowCount
            required property string windowsJson

            readonly property var windows: {
              try { return JSON.parse(windowsJson); } catch (e) { return []; }
            }
            readonly property bool current: compactRow.isActive || compactRow.isFocused

            width: collapsedColumn.width
            height: win.collapsedRowHeight(compactRow.current, compactRow.windowCount)

            Rectangle {
              width: parent.width
              height: Math.max(0, parent.height - 4)
              radius: card.innerRadius
              visible: compactRow.current
              color: Qt.alpha(win.theme.accentPrimary, 0.12)
            }

            Rectangle {
              id: compactNumber
              anchors.horizontalCenter: parent.horizontalCenter
              y: (win.compactHeaderH - height) / 2
              width: 18
              height: 18
              radius: 9
              color: compactRow.current ? win.theme.accentPrimary : Qt.alpha(win.theme.textMuted, 0.18)
              Behavior on color { ColorAnimation { duration: 120 } }
              Text {
                anchors.centerIn: parent
                text: compactRow.number
                color: compactRow.current ? win.theme.bgBase : win.theme.textPrimary
                font.family: win.monoFont
                font.pixelSize: 10
              }
              HoverHandler { cursorShape: Qt.PointingHandCursor }
              TapHandler { onTapped: win.service.focusWorkspace(compactRow.workspaceId) }
            }

            Row {
              visible: !compactRow.current && compactRow.windowCount > 0
              anchors.horizontalCenter: parent.horizontalCenter
              y: win.compactHeaderH - 4
              spacing: 2
              Repeater {
                model: Math.min(4, compactRow.windowCount)
                Rectangle {
                  required property int index
                  width: 4
                  height: 4
                  radius: 2
                  color: win.theme.textMuted
                }
              }
            }

            Column {
              y: win.compactHeaderH
              anchors.horizontalCenter: parent.horizontalCenter
              spacing: win.compactGap
              Repeater {
                model: compactRow.current ? compactRow.windows : []
                delegate: WindowButton {
                  required property var modelData
                  theme: win.theme
                  windowData: modelData
                  size: win.compactIconSize
                  draggable: false
                  onActivated: windowId => win.service.focusWindow(windowId)
                  onCloseRequested: windowId => win.service.closeWindow(windowId)
                  onHoverStarted: title => win.hoverTitle = title
                  onHoverEnded: title => { if (win.hoverTitle === title) win.hoverTitle = ""; }
                }
              }
              // and the plus, to open a new app on this workspace
              Item {
                width: win.compactIconSize
                height: win.compactIconSize
                visible: compactRow.current && win.cfg.showPlus
                Rectangle {
                  anchors.fill: parent
                  radius: width / 2
                  color: compactPlusHover.hovered ? Qt.alpha(win.theme.accentPrimary, 0.25) : "transparent"
                  border.width: 1
                  border.color: Qt.alpha(win.theme.textMuted, 0.5)
                  Text {
                    anchors.centerIn: parent
                    text: "+"
                    color: win.theme.textMuted
                    font.pixelSize: 13
                  }
                }
                HoverHandler { id: compactPlusHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: win.openLauncherOn(compactRow.workspaceId) }
              }
            }
          }
        }
      }
    }

    // ---- footer: the hovered window's title -----------------------------
    Item {
      id: footer
      visible: win.footerH > 0
      x: win.cardPad
      y: card.height - win.cardPad - win.footerH
      width: card.width - win.cardPad * 2
      height: win.footerH
      Text {
        anchors.fill: parent
        text: win.hoverTitle
        visible: text !== ""
        color: win.theme.textMuted
        elide: Text.ElideRight
        font.family: win.uiFont
        font.pixelSize: 10
      }
    }

    // ---- the thing being dragged ----------------------------------------
    Item {
      id: ghost
      visible: win.dragging
      x: win.dragPoint.x - width / 2
      y: win.dragPoint.y - height / 2
      width: win.iconSize
      height: win.iconSize
      z: 50
      opacity: 0.92

      Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Qt.alpha(win.theme.bgSurface, 0.95)
        border.width: 1
        border.color: win.theme.accentPrimary
      }
      AppGlyph {
        anchors.centerIn: parent
        visible: !win.dragSource || win.dragSource.kind === "window"
        appId: win.dragSource && win.dragSource.appId ? win.dragSource.appId : ""
        size: Math.round(parent.width * 0.55)
        fallbackColor: win.theme.textPrimary
      }
      Text {
        anchors.centerIn: parent
        visible: win.dragSource && win.dragSource.kind === "workspace"
        text: win.dragSource && win.dragSource.number !== undefined ? win.dragSource.number : ""
        color: win.theme.textPrimary
        font.family: win.monoFont
        font.pixelSize: 11
      }
    }
  }

  // rows scroll while something is dragged near the rail's edge
  Timer {
    interval: 50
    repeat: true
    running: win.dragging && !win.collapsed
    onTriggered: {
      const top = win.rowsTop;
      const bottom = top + expandedList.height;
      if (win.dragPoint.y < top + 24) expandedList.flick(0, 600);
      else if (win.dragPoint.y > bottom - 24) expandedList.flick(0, -600);
    }
  }
  Connections {
    target: expandedList
    function onContentYChanged() { if (win.dragging) win.updateTarget(); }
  }
}
