// Service worker do app "Equipamentos".
// Página e arquivos do próprio site: busca na rede primeiro (sempre a versão nova)
// e guarda uma cópia para abrir mesmo com internet ruim. Dados do Supabase nunca são guardados.
const CACHE = 'equipamentos-v3';
const BASICOS = ['./', './index.html', './manifest.json', './icones/icone-192.png', './icones/icone-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(BASICOS)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(
    caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.hostname.endsWith('supabase.co')) return; // login e dados: sempre ao vivo

  const doSite = url.origin === self.location.origin;
  const biblioteca = /cdn\.jsdelivr\.net|cdnjs\.cloudflare\.com|fonts\.(googleapis|gstatic)\.com/.test(url.hostname);
  if (!doSite && !biblioteca) return;

  e.respondWith(
    fetch(req).then(resp => {
      if (resp && (resp.ok || resp.type === 'opaque')) {
        const copia = resp.clone();
        caches.open(CACHE).then(c => c.put(req, copia));
      }
      return resp;
    }).catch(() => caches.match(req, { ignoreSearch: doSite }).then(r => r || (req.mode === 'navigate' ? caches.match('./index.html') : undefined)))
  );
});
