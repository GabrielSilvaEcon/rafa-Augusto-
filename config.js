// Configuração do app da Rafa. Edite só os valores entre aspas.
// Deixe SUPABASE_URL e SUPABASE_ANON_KEY vazios para rodar em modo demonstração.
// A chave "anon" é pública por natureza: quem protege os dados são as regras do supabase.sql.
window.RAFA_CONFIG = {
  SUPABASE_URL: 'https://mamruvaongkcxwnskwnq.supabase.co',
  SUPABASE_ANON_KEY: 'sb_publishable_AUqR5IvF05qZQWF1p_obfw_KN6xlxFE',

  PIX_KEY: '+5511992434008', // chave Pix celular: sempre com +55 na frente
  PIX_NAME: 'RAFA AUGUSTO',  // nome que aparece no Pix, sem acento
  PIX_CITY: 'SAO PAULO',     // cidade, sem acento

  WHATSAPP: '5511917685005', // WhatsApp da Rafa com 55 + DDD, só números
  ADDRESS: 'Rua Augusta, 1250, sala 32 · Consolação, São Paulo - SP',

  // Avisos no celular (Firebase). Esses dados são públicos. Deixe vazio para não usar.
  FIREBASE: {
    apiKey: 'AIzaSyAWQQHDIAGoI3147kl0V0PhzYeIh-POYw4',
    authDomain: 'rafa-nail.firebaseapp.com',
    projectId: 'rafa-nail',
    storageBucket: 'rafa-nail.firebasestorage.app',
    messagingSenderId: '841364606019',
    appId: '1:841364606019:web:28b51dbd274fc2bd2758f6'
  },
  FCM_VAPID_KEY: 'BGE-kmG0chitalL1fp3grMhouaeMTJB_OSniCpTG2nOg0_lLlfLoiz5Tuu5xA384xuqpMjFqu4j85XY_1K41LXE' // chave do "Certificados push da Web"
};
