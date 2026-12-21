// Removes the purple boot cover once Flutter paints. External, so the CSP needs no inline-script allowance.
window.addEventListener('flutter-first-frame', function () {
  var boot = document.getElementById('boot');
  if (boot) boot.remove();
});

// New build prompt (ADR-0027). Flutter generates no service worker, so a tab or home-screen app that stays open keeps
// running the build it loaded. The page asks for version.json (never cached, see _headers), keeps the first answer
// and offers a reload when a later one differs. The deploy stamps build_number (`flutter build web --build-number`).
(function () {
  var loaded = null;
  var shown = false;

  // shortcut: the browser's language, not the app's setting, which Flutter keeps; they differ only for a user who
  // changed the language inside the app. Read the app's choice from storage if that matters.
  var english = String(navigator.language || '').slice(0, 2) === 'en';
  var words = english
    ? ['New version available.', 'Reload']
    : ['Versi baru tersedia.', 'Muat ulang'];

  function show() {
    shown = true;
    var bar = document.createElement('div');
    bar.setAttribute('role', 'status');
    bar.style.cssText =
      'position:fixed;left:16px;right:16px;bottom:16px;max-width:398px;margin:0 auto;z-index:2147483647;' +
      'display:flex;align-items:center;justify-content:space-between;gap:12px;padding:12px 16px;' +
      'border-radius:16px;background:#4A20D8;color:#fff;font:600 14px/20px system-ui,sans-serif;' +
      'box-shadow:0 4px 16px rgba(0,0,0,.3)';
    var text = document.createElement('span');
    text.textContent = words[0];
    var button = document.createElement('button');
    button.textContent = words[1];
    button.style.cssText =
      'border:0;border-radius:12px;padding:8px 14px;background:#fff;color:#341697;font:inherit;cursor:pointer';
    button.addEventListener('click', function () {
      location.reload();
    });
    bar.appendChild(text);
    bar.appendChild(button);
    document.body.appendChild(bar);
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
