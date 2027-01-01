// shortcut: the browser's language, not the app's setting, which Flutter keeps; they differ only for a user who
// changed the language inside the app. Read the app's choice from storage if that matters.
var english = String(navigator.language || '').slice(0, 2) === 'en';

// A message with a reload button at the foot of the page.
function bar(message) {
  var box = document.createElement('div');
  box.setAttribute('role', 'status');
  box.style.cssText =
    'position:fixed;left:16px;right:16px;bottom:16px;max-width:398px;margin:0 auto;z-index:2147483647;' +
    'display:flex;align-items:center;justify-content:space-between;gap:12px;padding:12px 16px;' +
    'border-radius:16px;background:#4A20D8;color:#fff;font:600 14px/20px system-ui,sans-serif;' +
    'box-shadow:0 4px 16px rgba(0,0,0,.3)';
  var text = document.createElement('span');
  text.textContent = message;
  var button = document.createElement('button');
  button.textContent = english ? 'Reload' : 'Muat ulang';
  button.style.cssText =
    'border:0;border-radius:12px;padding:8px 14px;background:#fff;color:#341697;font:inherit;cursor:pointer';
  button.addEventListener('click', function () {
    location.reload();
  });
  box.appendChild(text);
  box.appendChild(button);
  document.body.appendChild(box);
  return box;
}

// The splash (ADR-0068). External, so the CSP needs no inline-script allowance.
(function () {
  var still = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var from = Date.now();
  var failed = null;

  function fail() {
    if (!failed) failed = bar(english ? 'Simpul could not load.' : 'Simpul belum bisa dibuka.');
  }
  // Scripts do not bubble their errors; the timer covers the engine, which reports nothing here.
  window.addEventListener('error', function (e) {
    if (e.target && /(main\.dart|flutter_bootstrap)\.js/.test(e.target.src)) fail();
  }, true);
  var slow = setTimeout(fail, 45000);

  // Safari paints nothing while the page has downloads open, and blanks a moving drawing once Flutter starts: so
  // paint, then download, then start Flutter when the drawing rests (1.5 s in index.html).
  function download(href, as) {
    var link = document.createElement('link');
    link.rel = 'preload';
    link.as = as;
    link.href = href;
    document.head.appendChild(link);
  }
  window.addEventListener('load', function () {
    var engine = navigator.vendor === 'Google Inc.' ? 'canvaskit/chromium/' : 'canvaskit/';
    download('main.dart.js', 'script');
    fetch(engine + 'canvaskit.wasm').then(function (r) { return r.arrayBuffer(); }).catch(function () {
      // Flutter asks again and reports it.
    });
    setTimeout(function () {
      var start = document.createElement('script');
      start.src = 'flutter_bootstrap.js';
      document.body.appendChild(start);
    }, still ? 0 : 1550);
  });

  // It goes once Flutter has painted and the drawing had its 1.8 s, or at once after a tap.
  var painted = false, tapped = false;
  function leave() {
    var boot = document.getElementById('boot');
    if (!boot || boot.className === 'gone') return;
    boot.className = 'gone';
    setTimeout(function () { boot.remove(); }, still ? 0 : 340);
  }
  window.addEventListener('pointerdown', function () {
    tapped = true;
    if (painted) leave();
  });
  window.addEventListener('flutter-first-frame', function () {
    clearTimeout(slow);
    if (failed) failed.remove();
    painted = true;
    setTimeout(leave, still || tapped ? 0 : Math.max(0, 1800 - (Date.now() - from)));
  });
})();

// New build prompt (ADR-0027). Flutter generates no service worker, so a tab or home-screen app that stays open keeps
// running the build it loaded. The page asks for version.json (never cached, see _headers), keeps the first answer
// and offers a reload when a later one differs. The deploy stamps build_number (`flutter build web --build-number`).
(function () {
  var loaded = null;
  var shown = false;

  function show() {
    shown = true;
    bar(english ? 'New version available.' : 'Versi baru tersedia.');
  }

  // A tab that is not on screen does not ask, except to learn its own build when it loads.
  function check(atLoad) {
    if (shown || (document.hidden && atLoad !== true)) return;
    fetch('version.json', { cache: 'no-store' })
      .then(function (r) {
        return r.ok ? r.text() : null;
      })
      .then(function (text) {
        if (text === null) return;
        if (loaded === null) loaded = text;
        else if (text !== loaded) show();
      })
      .catch(function () {
        // Offline or a blip: the next check tries again.
      });
  }

  check(true);
  document.addEventListener('visibilitychange', function () {
    check();
  });
  setInterval(check, 30 * 60 * 1000);
})();
