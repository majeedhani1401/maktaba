/* مكتبة الإحقاقي — service worker
   Network pass-through for everything. Only the small PWA shell files
   (the two icons, the maskable icon, and the manifest) are cached.
   index.html — the library itself (~20 MB) — is NEVER cached, so every
   open fetches the currently published version from the network. */
'use strict';

var SHELL_CACHE = 'maktaba-shell-v9';
var SHELL_FILES = ['icon-192.png', 'icon-512.png', 'icon-maskable-512.png', 'manifest.json'];

self.addEventListener('install', function (event) {
  event.waitUntil(
    caches.open(SHELL_CACHE).then(function (cache) {
      return Promise.all(SHELL_FILES.map(function (f) {
        return cache.add(f).catch(function () { /* a missing shell file must not break install */ });
      }));
    }).then(function () { return self.skipWaiting(); })
  );
});

self.addEventListener('activate', function (event) {
  event.waitUntil(
    caches.keys().then(function (keys) {
      return Promise.all(keys.map(function (k) {
        return k === SHELL_CACHE ? null : caches.delete(k);
      }));
    }).then(function () { return self.clients.claim(); })
  );
});

self.addEventListener('fetch', function (event) {
  if (event.request.method !== 'GET') return;
  var path = new URL(event.request.url).pathname;
  var isShell = SHELL_FILES.some(function (f) { return path.slice(-f.length) === f; });
  if (isShell) {
    event.respondWith(
      caches.match(event.request).then(function (hit) { return hit || fetch(event.request); })
    );
    return;
  }
  /* Everything else — including index.html — goes straight to the network. */
  event.respondWith(fetch(event.request));
});
