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
