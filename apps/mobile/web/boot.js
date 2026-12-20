// Removes the purple boot cover once Flutter paints. External, so the CSP needs no inline-script allowance.
window.addEventListener('flutter-first-frame', function () {
  var boot = document.getElementById('boot');
  if (boot) boot.remove();
});
