import assert from "node:assert/strict";
import { test } from "node:test";
import * as rt from "../js-out/$runtime.mjs";
import { Op, decode_store, store } from "../js-out/app.schema.mjs";
import { updater } from "../js-out/app.updater.mjs";
import { comp_container, comp_mono, comp_title } from "../js-out/app.comp.container.mjs";
import { event__GT_edn } from "../js-out/respo.util.format.mjs";
import { component_$q_, component_tree, child_pair_value } from "../js-out/respo.util.detect.mjs";
import { make_string } from "../js-out/respo.render.html.mjs";
import { new_reel } from "../js-out/reel.typed.mjs";
const t = rt.$compatInitTags(["states", "editor", "data", "drafts", "id", "text", "touch-id", "mono?", "version", "pointer", "store", "base", "event", "children", "input", "click", "value"]);
const map = rt.$compatMap;
const get = (value, key) => rt.$optionUnwrap(rt.$get(value, key));
const op = (tag, ...payload) => rt.$compatEnumConstruct(Op, rt.$compatInitTags([tag])[tag], ...payload);
const newReel = (db) => new_reel(db);
const draftAt = (db, id) => get(get(db, t.drafts), id);
function handlers(node, kind, found = []) {
  if (component_$q_(node)) return handlers(rt.$optionUnwrap(component_tree(node)), kind, found);
  if (Array.isArray(node)) {
    for (const item of node) handlers(item, kind, found);
    return found;
  }
  const events = rt.$get(node, t.event);
  if (rt.$compatOptionSomeQ(events)) {
    const handler = rt.$get(rt.$optionUnwrap(events), kind);
    if (rt.$compatOptionSomeQ(handler)) found.push(rt.$optionUnwrap(handler));
  }
  const children = rt.$get(node, t.children);
  if (rt.$compatOptionSomeQ(children)) {
    for (const pair of rt.$optionUnwrap(children)) handlers(child_pair_value(pair), kind, found);
  }
  return found;
}
test("initial and edited Store Structs render without being decoded as Maps", () => {
  assert.ok(make_string(comp_container(newReel(store), () => {})).includes("new..."));
  const edited = updater(store, op("text", "First note\nsecond line"), "next", 100);
  const html = make_string(comp_container(newReel(edited), () => {}));
  assert.ok(html.includes("First note"));
  assert.ok(html.includes("second line"));
});
test("actual textarea callback reads the normalized event Map and dispatches one Enum", () => {
  let db = store;
  const event = event__GT_edn({ type: "input", target: { value: "typed input", checked: false } });
  const inputs = handlers(comp_container(newReel(db), () => {}), t.input);
  assert.equal(inputs.length, 1);
  inputs[0](event, (...args) => {
    assert.equal(args.length, 1);
    db = updater(db, args[0], "new-empty", 100);
  });
  assert.equal(get(draftAt(db, "zero"), t.text), "typed input");
  assert.equal(get(draftAt(db, "zero"), t["touch-id"]), 100);
  assert.equal(get(draftAt(db, "new-empty"), t.text), "");
});
test("draft editing keeps exactly one empty draft without discarding active text", () => {
  let db = updater(store, op("text", "kept note"), "empty-1", 100);
  db = updater(db, op("pointer", "empty-1"), "unused", 200);
  db = updater(db, op("text", "second note"), "empty-2", 300);
  assert.equal(rt.$count(get(db, t.drafts)), 3);
  db = updater(db, op("text", ""), "unused", 400);
  assert.equal(rt.$count(get(db, t.drafts)), 2);
  assert.equal(get(draftAt(db, "zero"), t.text), "kept note");
  assert.equal(get(draftAt(db, "empty-1"), t.text), "");
  assert.equal(rt.$compatOptionSomeQ(rt.$get(get(db, t.drafts), "empty-2")), false);
});
test("actual mono callback toggles the current draft through a single Enum", () => {
  let db = store;
  const clicks = handlers(comp_mono(false), t.click);
  assert.equal(clicks.length, 1);
  clicks[0](null, (...args) => { assert.equal(args.length, 1); db = updater(db, args[0], "fixture", 100); });
  assert.equal(get(draftAt(db, "zero"), t["mono?"]), true);
  assert.ok(make_string(comp_container(newReel(db), () => {})).includes('spellcheck="false"'));
});
test("titles retain first-line and private-title behavior", () => {
  const draft = rt.$assoc(draftAt(store, "zero"), t.text, "Title\nbody");
  assert.ok(make_string(comp_title(draft, 0, "zero")).includes("Title"));
  assert.ok(make_string(comp_title(rt.$assoc(draft, t.text, "\nprivate body"), 0, "zero")).includes("&lt;private&gt;"));
});
test("whole-store nested state update keeps notes, pointer and version intact", () => {
  const edited = updater(store, op("text", "saved note"), "empty", 100);
  const next = updater(edited, op("states", [t.editor], "UI draft"), "fixture", 200);
  assert.ok(rt.$eq(get(next, t.drafts), get(edited, t.drafts)));
  assert.equal(get(next, t.pointer), get(edited, t.pointer));
  assert.equal(get(next, t.version), get(edited, t.version));
  assert.equal(get(get(get(next, t.states), t.editor), t.data), "UI draft");
});
function legacyStore() {
  return map(t.states, map(), t.drafts, map("saved", map(t.id, "saved", t.text, "historical note", t["touch-id"], 42, t["mono?"], true)), t.pointer, "saved", t.version, "legacy");
}
test("legacy Map notes decode into a typed Store and hydrate without data loss", () => {
  const states = map(t.editor, map(t.data, "tag"), "draft", map(t.data, "string"), 2, map(t.data, "number"));
  const archive = rt.$assoc(legacyStore(), t.states, states);
  const restored = decode_store(rt.$parseCirruEdnRaw(rt.$formatCirruEdn(archive)));
  assert.ok(rt.$eq(get(restored, t.states), states));
  const next = updater(store, op("hydrate-storage", restored), "fixture", 0);
  assert.equal(get(draftAt(next, "saved"), t.text), "historical note");
  assert.equal(get(draftAt(next, "saved"), t["mono?"]), true);
  assert.equal(get(next, t.version), "legacy");
  assert.ok(make_string(comp_container(newReel(next), () => {})).includes("historical note"));
});
test("new saved Store and nested Draft Structs round-trip through the external decoder", () => {
  const edited = updater(store, op("text", "round trip"), "empty", 100);
  const decoded = decode_store(edited);
  const activeId = get(edited, t.pointer);
  const activeDraft = draftAt(edited, activeId);
  assert.strictEqual(draftAt(decoded, activeId), activeDraft);
  const mismatched = rt.$assoc(legacyStore(), t.drafts, map("wrong-id", activeDraft));
  assert.throws(() => decode_store(mismatched), /Draft key and ID differ/);
  const restored = decode_store(rt.$parseCirruEdnRaw(rt.$formatCirruEdn(edited)));
  assert.ok(rt.$eq(restored, edited));
});
test("external decoder rejects missing fields, wrong state/key types and malformed nested notes", () => {
  assert.throws(() => decode_store(map()));
  assert.throws(() => decode_store(rt.$assoc(legacyStore(), t.states, "not states")));
  assert.throws(() => decode_store(rt.$assoc(legacyStore(), t.states, map(true, "invalid state key"))), /decode-map-as/);
  assert.throws(() => decode_store(rt.$assoc(legacyStore(), t.pointer, 1)));
  const draft = get(get(legacyStore(), t.drafts), "saved");
  for (const [key, bad] of [[t.id, 1], [t.text, false], [t["touch-id"], "wrong"], [t["mono?"], "wrong"]]) {
    assert.throws(() => decode_store(rt.$assoc(legacyStore(), t.drafts, map("saved", rt.$assoc(draft, key, bad)))));
  }
  assert.throws(() => decode_store(rt.$assoc(legacyStore(), t.drafts, map(1, draft))));
  assert.throws(() => decode_store(rt.$assoc(legacyStore(), t.drafts, map("saved", rt.$assoc(draft, t.id, "other")))));
  assert.throws(() => decode_store(rt.$assoc(legacyStore(), t.drafts, map("saved", rt.$dissoc(draft, t.text)))));
});
