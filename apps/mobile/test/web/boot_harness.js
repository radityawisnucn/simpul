// Runs web/boot.js against a fake page and prints what happened as JSON.
// usage: node boot_harness.js <language>
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');

const language = process.argv[2] || 'id-ID';
const listeners = {};
const intervals = [];
const timers = [];
const cleared = [];
let alarm = null;
let wasm = null;
const preloads = [];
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
    matchMedia: () => ({ matches: false }),
    addEventListener(type, fn) { listeners['window:' + type] = fn; },
  },
  document: {
    get hidden() { return hidden; },
    getElementById(id) { return id === 'boot' ? boot : null; },
    createElement: element,
    head: { appendChild(c) { preloads.push(c.href); } },
    body: { appendChild(c) { body.push(c); return c; } },
    addEventListener(type, fn) { listeners['document:' + type] = fn; },
  },
  navigator: { language, vendor: 'Apple Computer, Inc.' },
  location: { reload() { reloads++; } },
  setTimeout(fn, ms) {
    timers.push(ms);
    // Neither the load alarm nor Flutter itself goes off here.
    if (ms === 45000) alarm = fn;
    else if (ms !== 1250) fn();
    return ms;
  },
  clearTimeout(id) { cleared.push(id); },
  setInterval(fn, ms) { intervals.push(ms); },
  fetch(url, opts) {
    if (url.endsWith('.wasm')) {
      wasm = url;
      return Promise.resolve({ arrayBuffer: () => null });
    }
    fetches.push({ url, cache: opts && opts.cache });
    return Promise.resolve({ ok: true, text: () => Promise.resolve(version) });
  },
};
vm.createContext(sandbox);
vm.runInContext(fs.readFileSync(path.join(__dirname, '../../web/boot.js'), 'utf8'), sandbox);
listeners['window:load']();

const tick = () => new Promise((r) => setImmediate(r));
const flat = (el) => [el, ...el.children.flatMap(flat)];

(async () => {
  const out = {};
  await tick();
  out.fetchedAtLoad = fetches.length;
  out.fetchOptions = fetches[0];

  if (process.argv[3] === 'no-engine') {
    listeners['window:error']({ target: { src: 'https://accounts.google.com/gsi/client' } });
    out.barAfterOther = body.length;
    listeners['window:error']({ target: { src: 'http://x/main.dart.js' } });
    alarm();
    out.bars = body.length;
    out.text = flat(body[0]).map((n) => n.text).filter(Boolean);
    // It came after all.
    listeners['window:flutter-first-frame']();
    out.barRemoved = !!body[0].removed;
    console.log(JSON.stringify(out));
    return;
  }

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
  out.bootWait = timers.find((ms) => ms > 0 && ms <= 1700 && ms !== 1250 && ms !== 340);
  out.startWaits = timers.includes(1250);
  out.alarmCleared = cleared.includes(45000);
  out.wasm = wasm;
  out.preloads = preloads;
  out.intervals = intervals;
  console.log(JSON.stringify(out));
})();
