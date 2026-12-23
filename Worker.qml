import QtQuick
import Quickshell
import Quickshell.Io
import "root:/plugins/kit"
import "js/Schema.js" as Schema

// The minimap's walled half: it keeps the settings. The half in the shell sends what was
// changed; it is cleaned here, saved to settings.json in the plugin's own folder, and told
// back. (The windows and workspaces come from the watchdog, not from here.)
Item {
  id: worker
  property var values: ({})
  property bool loaded: false
  property var early: ({})          // changed before settings.json was read

  function tell() { ch.publish({ settings: worker.values }) }
  function take(text) {
    if (worker.loaded) return;
    let saved = null;
    try { saved = JSON.parse(text); } catch (e) {}
    worker.values = Schema.merge(saved, worker.early);
    worker.loaded = true;
    if (Object.keys(worker.early).length > 0) worker.save();
    worker.early = ({});
    worker.tell();
  }
  function save() { file.setText(JSON.stringify(worker.values, null, 2) + "\n") }

  KitChannel {
    id: ch
    pluginId: "aequalyn-minimap"
    onCommand: (name, args) => {
      if (name !== "set" || !args || typeof args.values !== "object") return;
      if (!worker.loaded) { worker.early = Object.assign({}, worker.early, args.values); return; }
      worker.values = Schema.merge(worker.values, args.values);
      worker.save();
      worker.tell();
    }
  }
  FileView {
    id: file
    // (the channel makes the folder, then is ready)
    path: ch.ready ? (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state")
                     + "/aequalyn/aequalyn-minimap/settings.json" : ""
    atomicWrites: true
    printErrors: false
    onLoaded: worker.take(text())
    // none yet: the defaults
    onLoadFailed: if (ch.ready) worker.take("")
  }
}
