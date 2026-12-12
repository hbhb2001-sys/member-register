// JSPT 앱 서비스 워커
// 화면(HTML)은 항상 최신을 먼저 받아오고, 인터넷이 끊겼을 때만 저장본을 보여줍니다.
// 회원 데이터(Supabase)는 저장하지 않습니다.
const CACHE = "jspt-v2";
const SHELL = ["/", "/index.html", "/logo.png", "/manifest.webmanifest", "/icons/icon-192.png", "/icons/icon-512.png"];

self.addEventListener("install", e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting()));
});
self.addEventListener("activate", e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener("fetch", e => {
  const req = e.request, url = new URL(req.url);
  if (req.method !== "GET" || url.origin !== location.origin) return; // Supabase 등 외부 요청은 건드리지 않음
  if (req.mode === "navigate") {
    const key = url.pathname.startsWith("/checkin") ? "/checkin/" : "/index.html"; // 출석 화면은 따로 저장
    e.respondWith(fetch(req).then(r => { const c = r.clone(); if (r.ok) caches.open(CACHE).then(x => x.put(key, c)); return r; })
      .catch(() => caches.match(key)));
    return;
  }
  e.respondWith(caches.match(req).then(hit => hit || fetch(req)));
});
