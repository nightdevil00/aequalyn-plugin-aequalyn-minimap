import QtQuick
import "root:/plugins/kit"
import "js/Schema.js" as Schema

// The settings, as the half in the shell has them: what the walled half saved, with what was
// just changed over it, so a change shows at once and an older answer never brings the old
// value back.
Item {
  id: store
  readonly property var saved: ch.state && ch.state.settings ? ch.state.settings : null
  property var pending: ({})
  readonly property var cfg: Schema.merge(store.saved, store.pending)
  // the saved settings are read (or there are none): the rail waits, not to come up as it was not left
  property bool waited: false
  readonly property bool ready: store.saved !== null || store.waited
  Timer { interval: 1500; running: true; onTriggered: store.waited = true }

  onSavedChanged: if (store.saved) store.pending = Schema.waiting(store.pending, store.saved)

  function setValue(key, value) { store.change({ [key]: value }) }
  function reset() { store.change(Schema.resolve(null)) }
  function change(values) {
    const next = Object.assign({}, store.pending);
    for (const k in values) next[k] = Schema.clean(k, values[k]);
    store.pending = next;
    if (!later.running) { store.flush(); later.restart(); } else later.again = true;
  }
  // all that is on its way goes each time, so none can be lost to a later one
  function flush() {
    later.again = !ch.ready;
    if (ch.ready && Object.keys(store.pending).length > 0) ch.send("set", { values: store.pending });
  }
  // a slider sends a few times a second, not at every pixel
  Timer {
    id: later
    property bool again: false
    interval: 150
    onTriggered: if (later.again) { store.flush(); later.restart(); }
  }
  KitChannel { id: ch; pluginId: "aequalyn-minimap" }
}
