// node tests/schema.test.js
const fs = require("fs"), path = require("path"), vm = require("vm"), assert = require("assert");
const src = fs.readFileSync(path.join(__dirname, "..", "js", "Schema.js"), "utf8").replace(/^\.pragma.*$/m, "");
const S = vm.runInThisContext("(() => {" + src + "\nreturn { items, clean, resolve, merge, waiting, action, columns }; })()");

const d = S.resolve(null);
for (const k in S.items) {
    assert.strictEqual(d[k], S.items[k].fallback, k);
    assert.strictEqual(S.clean(k, d[k]), d[k], k + ": its default is a value it may have");
    for (const bad of [undefined, null, {}, [], NaN, Infinity, "<b>"]) assert.strictEqual(S.clean(k, bad), d[k], k);
}
assert.strictEqual(S.clean("gap", 999), 40);
assert.strictEqual(S.clean("gap", -3), 0);
assert.strictEqual(S.clean("accentColor", "#ABCDEF"), "#abcdef");
assert.strictEqual(S.clean("accentColor", "red"), "#7aa2f7");

const m = S.merge({ gap: 20, junk: 1 }, { shown: false, constructor: 1, other: 2 });
assert.strictEqual(m.gap, 20); assert.strictEqual(m.shown, false);
assert.deepStrictEqual(Object.keys(m).sort(), Object.keys(S.items).sort());

// a stale answer keeps the newer change; the matching one lets it go
assert.deepStrictEqual(S.waiting({ gap: 12, shown: false }, { gap: 10, shown: false }), { gap: 12 });
assert.deepStrictEqual(S.waiting({ gap: 12 }, { gap: 12 }), {});

assert.strictEqual(S.action(d, "left"), "panel");
assert.strictEqual(S.action(d, "right"), "toggle");
for (const l of S.items.clickAction.options) for (const c of S.items.middleAction.options) for (const r of S.items.rightAction.options) {
    const cfg = S.merge({}, { clickAction: l, middleAction: c, rightAction: r });
    assert(["left", "middle", "right"].some(b => ["panel", "settings"].includes(S.action(cfg, b))), [l, c, r].join());
}
// 4 windows a row as the rail always had, and 1 at the least
assert.strictEqual(S.columns(196 - 28, 32, 6), 4);
assert.strictEqual(S.columns(10, 48, 6), 1);
console.log("schema: ok");
