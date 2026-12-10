// Rafa Nail · recebe as notificações do Firebase com o app fechado.
// Deixe este arquivo na mesma pasta do index.html. Não precisa editar: ele lê o config.js.
self.window = self;

// Necessário para o navegador oferecer "Instalar app". Não guarda nada: as páginas continuam vindo da internet.
self.addEventListener('fetch', () => {});

// Toque na notificação: abre o app direto na tela do assunto (ex.: o card da cliente).
// Este trecho vem ANTES do Firebase para tratar o toque primeiro (e evitar abrir duas vezes).
const goOf = link => { try { const u = new URL(link, self.location.href); return u.searchParams.get('go') || (u.searchParams.has('manut') ? 'manut' : null); } catch (e) { return null; } };
self.addEventListener('notificationclick', e => {
  const d = (e.notification && e.notification.data) || {};
  const f = d.FCM_MSG || d;
  const link = (f.fcmOptions && f.fcmOptions.link) || (f.notification && f.notification.click_action) || d.link || (f.data && f.data.link) || '';
  const go = (f.data && f.data.go) || d.go || goOf(link);
  if (!go && !link) return; // sem destino: deixa o Firebase tratar
  e.stopImmediatePropagation();
  e.notification.close();
  const target = /^https?:/.test(link) ? link : self.registration.scope + (go ? '?go=' + encodeURIComponent(go) : '');
  e.waitUntil(clients.matchAll({ type: 'window', includeUncontrolled: true }).then(ws => {
    for (const w of ws) { if ('focus' in w) { if (go) w.postMessage({ type: 'rafa-go', go }); return w.focus(); } }
    return clients.openWindow(target);
  }));
});

importScripts('config.js');
importScripts(
  'https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js',
  'https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js'
);
const C = self.RAFA_CONFIG || {};
if (C.FIREBASE && C.FIREBASE.apiKey) {
  firebase.initializeApp(C.FIREBASE);
  firebase.messaging(); // o Firebase mostra a notificação e abre o app ao tocar
}
