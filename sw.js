/* English Radio — 앱 껍데기만 캐시하는 서비스워커.
   라디오 스트림과 검색 API는 교차 출처라 이 워커를 그냥 통과한다. */
const CACHE  = "engradio-v1";
const ASSETS = [
  "./", "./index.html", "./hls.min.js", "./manifest.webmanifest",
  "./icons/icon-180.png", "./icons/icon-192.png", "./icons/icon-512.png"
];

self.addEventListener("install", e => {
  e.waitUntil(
    caches.open(CACHE)
      .then(c => Promise.all(ASSETS.map(u => c.add(u).catch(() => {}))))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", e => {
  e.waitUntil(
    caches.keys()
      .then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", e => {
  const url = new URL(e.request.url);
  // 같은 출처의 GET만 처리 — 스트림/API는 건드리지 않는다
  if (e.request.method !== "GET" || url.origin !== location.origin) return;

  // HTML은 네트워크 우선(업데이트 반영), 실패하면 캐시
  if (e.request.mode === "navigate" || url.pathname.endsWith(".html")) {
    e.respondWith(
      fetch(e.request)
        .then(r => {
          const copy = r.clone();
          caches.open(CACHE).then(c => c.put(e.request, copy));
          return r;
        })
        .catch(() => caches.match(e.request).then(r => r || caches.match("./index.html")))
    );
    return;
  }

  // 나머지 정적 파일은 캐시 우선
  e.respondWith(caches.match(e.request).then(r => r || fetch(e.request)));
});
