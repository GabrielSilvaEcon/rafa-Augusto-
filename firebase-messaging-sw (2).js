// Rafa Nail · recebe as notificações do Firebase com o app fechado.
// Deixe este arquivo na mesma pasta do index.html. Não precisa editar: ele lê o config.js.
self.window = self;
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

// Ao tocar numa notificação mostrada com o app aberto, volta para o app e abre a tela certa
const goOf = link => { try { const u = new URL(link, self.location.href); return u.searchParams.get('go') || (u.searchParams.has('manut') ? 'manut' : null); } catch (e) { return null; } };
self.addEventListener('notificationclick', e => {
  const link = e.notification && e.notification.data && e.notification.data.link;
  if (!link || (e.notification.data && e.notification.data.FCM_MSG)) return; // as do Firebase ele mesmo abre
  e.notification.close();
  e.waitUntil(clients.matchAll({ type: 'window', includeUncontrolled: true }).then(ws => {
    for (const w of ws) { if ('focus' in w) { w.postMessage({ type: 'rafa-go', go: goOf(link) }); return w.focus(); } }
    return clients.openWindow(link);
  }));
});
