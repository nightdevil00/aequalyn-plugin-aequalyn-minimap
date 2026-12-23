.pragma library

// The settings and what they may be: a switch, a colour, a choice, or a whole number in a
// range. Both halves clean every value with this: the one that shows and the one that saves.
const items = {
    // the look
    accentFollow:   { kind: "bool", fallback: true },
    accentColor:    { kind: "color", fallback: "#7aa2f7" },
    colorsFrom:     { kind: "enum", fallback: "theme", options: ["theme", "bar", "dock"] },
    panelFollowBar: { kind: "bool", fallback: true },
    cardRadius:     { kind: "int", fallback: 16, min: 0, max: 28, step: 1 },
    cardOpacity:    { kind: "int", fallback: 92, min: 40, max: 100, step: 1 },
    cardBorder:     { kind: "bool", fallback: true },
    // the rail
    shown:          { kind: "bool", fallback: true },
    collapsed:      { kind: "bool", fallback: false },
    reserve:        { kind: "bool", fallback: true },
    railWidth:      { kind: "int", fallback: 196, min: 148, max: 360, step: 4 },
    iconSize:       { kind: "int", fallback: 32, min: 20, max: 48, step: 2 },
    gap:            { kind: "int", fallback: 8, min: 0, max: 40, step: 1 },
    showHeader:     { kind: "bool", fallback: true },
    showCount:      { kind: "bool", fallback: true },
    showPlus:       { kind: "bool", fallback: true },
    showTitles:     { kind: "bool", fallback: true },
    // its mark on the bar
    clickAction:    { kind: "enum", fallback: "panel", options: ["panel", "settings", "toggle", "collapse", "none"] },
    middleAction:   { kind: "enum", fallback: "settings", options: ["settings", "panel", "toggle", "collapse", "none"] },
    rightAction:    { kind: "enum", fallback: "toggle", options: ["toggle", "settings", "panel", "collapse", "none"] }
};

function isHex(v) { return typeof v === "string" && /^#[0-9a-fA-F]{6}$/.test(v); }

// one value, made safe; anything it may not be is the default
function clean(key, v) {
    const it = items[key];
    if (it.kind === "bool") return typeof v === "boolean" ? v : it.fallback;
    if (it.kind === "enum") return it.options.indexOf(v) >= 0 ? v : it.fallback;
    if (it.kind === "color") return isHex(v) ? v.toLowerCase() : it.fallback;
    return typeof v === "number" && isFinite(v) ? Math.max(it.min, Math.min(it.max, Math.round(v))) : it.fallback;
}
function known(key) { return Object.prototype.hasOwnProperty.call(items, key); }

// every setting, from what was saved
function resolve(saved) {
    const src = saved && typeof saved === "object" ? saved : {};
    const out = {};
    for (const k in items) out[k] = clean(k, src[k]);
    return out;
}

// what was saved with some values changed; keys that are no setting are left out
function merge(saved, changes) {
    const out = resolve(saved);
    const src = changes && typeof changes === "object" ? changes : {};
    for (const k in src) if (known(k)) out[k] = clean(k, src[k]);
    return out;
}

// the changes still on their way, once the saved settings say `saved`
function waiting(pending, saved) {
    const now = resolve(saved), out = {};
    for (const k in pending) if (now[k] !== pending[k]) out[k] = pending[k];
    return out;
}

// what a button does on the bar's mark ("left" | "middle" | "right"). One of them always
// leads to the settings (the panel has a way there): the right one when none was picked to.
function action(cfg, button) {
    const all = { left: cfg.clickAction, middle: cfg.middleAction, right: cfg.rightAction };
    const reach = ["left", "middle", "right"].some(b => all[b] === "settings" || all[b] === "panel");
    return button === "right" && !reach ? "settings" : all[button];
}

// how many windows fit side by side in a rail this wide
function columns(inner, icon, space) { return Math.max(1, Math.floor((inner + space) / (icon + space))); }
