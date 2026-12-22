// Runs web/boot.js against a fake page and prints what happened as JSON.
// usage: node boot_harness.js <language>
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');

const language = process.argv[2] || 'id-ID';
const listeners = {};
const intervals = [];
const body = [];
let reloads = 0;
let version = '{"version":"0.1.0","build_number":"1"}';
let fetches = [];
const hiddenAtLoad = process.argv[3] === 'hidden-at-load';
let hidden = hiddenAtLoad;

function element(tag) {
  const el = {
    tag, children: [], style: {}, attrs: {}, text: '', handlers: {},
    setAttribute(k, v) { this.attrs[k] = v; },
    appendChild(c) { this.children.push(c); return c; },
    addEventListener(type, fn) { this.handlers[type] = fn; },
    remove() { this.removed = true; },
    set textContent(v) { this.text = v; },
    get textContent() { return this.text; },
  };
  return el;
}
const boot = element('div');
const sandbox = {
  window: {
    addEventListener(type, fn) { listeners['window:' + type] = fn; },
  },
  document: {
    get hidden() { return hidden; },
    getElementById(id) { return id === 'boot' ? boot : null; },
    createElement: element,
    body: { appendChild(c) { body.push(c); return c; } },
    addEventListener(type, fn) { listeners['document:' + type] = fn; },
  },
  navigator: { language },
  location: { reload() { reloads++; } },
  setInterval(fn, ms) { intervals.push(ms); },
  fetch(url, opts) {
    fetches.push({ url, cache: opts && opts.cache });
    return Promise.resolve({ ok: true, text: () => Promise.resolve(version) });
  },
};
vm.createContext(sandbox);
vm.runInContext(fs.readFileSync(path.join(__dirname, '../../web/boot.js'), 'utf8'), sandbox);

const tick = () => new Promise((r) => setImmediate(r));
const flat = (el) => [el, ...el.children.flatMap(flat)];

(async () => {
  const out = {};
  await tick();
  out.fetchedAtLoad = fetches.length;
  out.fetchOptions = fetches[0];

  if (hiddenAtLoad) {
    // Opened in a background tab, then a deploy, then the user looks.
    hidden = false;
    version = '{"version":"0.1.0","build_number":"2"}';
    listeners['document:visibilitychange']();
    await tick();
    out.barAfterBackgroundLoad = body.length;
    console.log(JSON.stringify(out));
    return;
  }

  // Same build when the tab comes back: no bar.
  listeners['document:visibilitychange']();
  await tick();
  out.barWhenSame = body.length;

  // A tab in the background does not ask.
  hidden = true;
  const before = fetches.length;
  listeners['document:visibilitychange']();
  await tick();
  out.askedWhileHidden = fetches.length - before;
  hidden = false;

  // A new build.
  version = '{"version":"0.1.0","build_number":"2"}';
  listeners['document:visibilitychange']();
  await tick();
  out.barWhenNew = body.length;
  const bar = body[0];
  const nodes = bar ? flat(bar) : [];
  out.text = nodes.map((n) => n.text).filter(Boolean);
  out.role = bar && bar.attrs.role;
  const button = nodes.find((n) => n.tag === 'button');
  out.hasButton = !!button;
  if (button) button.handlers.click();
  out.reloads = reloads;

  // Once shown it is not stacked again.
  listeners['document:visibilitychange']();
  await tick();
  out.barsAfterThird = body.length;

  // The old cover removal still works.
  listeners['window:flutter-first-frame']();
  out.bootRemoved = !!boot.removed;
  out.intervals = intervals;
  console.log(JSON.stringify(out));
})();
