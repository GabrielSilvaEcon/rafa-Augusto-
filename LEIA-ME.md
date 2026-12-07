# App da Rafa Augusto: como colocar no ar (custo R$ 0 por mês)

Você vai usar 3 coisas grátis: **Supabase** (contas, agenda e painel), **GitHub** (guarda os arquivos) e **Cloudflare Pages** (publica o site). Dá para fazer tudo pelo navegador, sem computador.

## Arquivos
- `index.html`: o app inteiro (cliente e painel da Rafa).
- `config.js`: onde você cola as chaves e a chave Pix.
- `supabase.sql`: cria o banco de dados e as regras de segurança.

## 1. Supabase (banco e login)
1. Crie uma conta em supabase.com e toque em **New project**. Escolha a região **South America (São Paulo)** e guarde a senha do banco.
2. No menu, abra **SQL Editor**, toque em **New query**, cole o conteúdo de `supabase.sql` e toque em **Run**. Deve aparecer "Success".
3. Abra **Project Settings > API** e copie o **Project URL** e a chave **anon public**.
4. Abra **Authentication > Providers > Email**. Para a cliente entrar logo após criar a conta, desligue **Confirm email**. Se deixar ligado, ela precisa clicar num link no e-mail antes do primeiro login.
5. Abra **Authentication > URL Configuration** e, em **Site URL**, coloque o endereço do seu site (passo 3). Em **Redirect URLs**, coloque o mesmo endereço.

## 2. Login com Google (opcional, mas recomendado)
1. Em console.cloud.google.com crie um projeto, abra **APIs e serviços > Credenciais > Criar credenciais > ID do cliente OAuth** e escolha **Aplicativo da Web**.
2. Em **URIs de redirecionamento autorizados**, cole o endereço que o Supabase mostra em **Authentication > Providers > Google** (termina em `/auth/v1/callback`).
3. Copie o **ID do cliente** e a **chave secreta** do Google para essa mesma tela do Supabase, ative o provedor e salve.

Sem este passo, o botão "Continuar com Google" não funciona, mas e-mail e senha funcionam normalmente.

## 3. Publicar o site
1. Edite o `config.js` e cole o **Project URL**, a chave **anon**, a **chave Pix** da Rafa e o WhatsApp dela.
2. Crie um repositório no GitHub e suba os 3 arquivos (pelo site: **Add file > Upload files**).
3. Em dash.cloudflare.com abra **Workers & Pages > Create > Pages > Connect to Git**, escolha o repositório e deixe **Build command** vazio e **Output directory** como `/`. Toque em **Save and Deploy**.
4. O Cloudflare dá um endereço `.pages.dev`. Depois, em **Custom domains**, ligue o seu domínio.
5. Volte ao passo 1.5 e coloque o endereço final no Supabase.

A cada mudança que você salvar no GitHub, o site atualiza sozinho.

## 4. Tornar a Rafa administradora
1. A Rafa abre o site e toca em **Meus Horários > Entrar ou criar conta**, e cria a conta dela.
2. No Supabase, abra o **SQL Editor** e rode (trocando o e-mail pelo dela):
   `update public.profiles set role = 'admin' where email = 'EMAIL_DA_RAFA@exemplo.com';`
3. Ela sai e entra de novo. Aparece a aba **Painel** na barra de baixo.

## O que o painel faz
- **Agenda:** hoje, próximos e histórico. Marcar sinal Pix como recebido, concluir atendimento (dá 1 selo para a cliente), cancelar e chamar no WhatsApp. Mostra também a lista de espera.
- **Bloqueios:** bloquear horários ou o dia inteiro.
- **Clientes:** buscar, ver selos e ajustar com + e - (ao passar do 3º e do 6º selo, a cliente ganha o prêmio).
- **Serviços:** mudar preço e duração, ou esconder um serviço do app.

## Indique e ganhe
Rode o arquivo `indicacao.sql` no SQL Editor do Supabase (cole tudo e toque em Run). Pode rodar de novo sem problema. Depois suba o `index.html` novo.

- Cada cliente tem um código e um link (`seusite/?ref=CODIGO`) em **Meus Horários**.
- A amiga indicada usa o link ou digita o código ao agendar. Só vale para quem ainda não agendou.
- A indicação conta quando a Rafa toca em **Concluir** no primeiro atendimento da amiga.
- A cada 3 indicadas concluídas (3, 6, 9...) a cliente ganha 50% de desconto em 1 atendimento. A cada 5 (5, 10, 15...) ganha 1 atendimento grátis.
- A cliente escolhe o prêmio na hora de agendar. Cada prêmio vale para 1 agendamento, e volta se o agendamento for cancelado.
- No painel, **Clientes** mostra quem indicou quem e os prêmios disponíveis, a **Agenda** avisa o valor a cobrar, e o **Financeiro** soma os descontos.
- Depois de rodar o `indicacao.sql`, o comando de tornar alguém administrador passa a funcionar direto no SQL Editor.

## Histórico, manutenção, informações e cuidados (migração 003)
Rode `migrations/003_atendimentos.sql` no SQL Editor do Supabase (cole tudo e toque em Run), **depois** de `supabase.sql` e `indicacao.sql`. Pode rodar de novo sem problema e não apaga nada. Depois suba o `index.html` novo. Enquanto o SQL não for rodado, o app continua funcionando como antes e as novidades ficam escondidas.

- **Cliente, em Meus Horários:** abas Horários, Manutenção, Histórico e Cuidados.
  - *Manutenção:* último serviço, data prevista, dias que faltam e situação (em dia, próxima, recomendada), com botão que já abre o agendamento do serviço certo. Aviso na tela inicial alguns dias antes, no dia e alguns dias depois, uma vez cada, e nunca se ela já tiver horário marcado. Ela pode desligar os lembretes e baixar a data para o calendário do celular.
  - *Histórico:* atendimentos concluídos com técnica, formato, comprimento, cor, observações e fotos, 5 por vez, com comparação de duas datas. Fotos só com autorização dela; ao retirar a autorização, as fotos são apagadas.
  - *Cuidados:* cartões enviados pela Rafa, com opção de salvar ou compartilhar como imagem.
  - *Informações para o atendimento:* depois de agendar, ela pode (se quiser) responder perguntas rápidas e mandar uma foto. Nunca bloqueia nem cancela o horário. Não é diagnóstico médico.
- **Rafa, no Painel:**
  - *Agenda:* mostra as respostas e o aviso "Avaliação prévia recomendada". Ao concluir, oferece registrar fotos e detalhes e gerar o cartão de cuidados.
  - *Clientes > Abrir ficha:* previsão de manutenção, próximos horários, histórico com registro (fotos, anotações para a cliente e anotações só dela) e cartão de cuidados (rascunho, enviar, avisar no WhatsApp, imagem).
  - *Serviços:* intervalo de manutenção por serviço, qual serviço agendar na volta, quais perguntas fazer e os textos do cartão. Também os dias dos lembretes.
- As fotos ficam no armazenamento privado do Supabase (bucket `nail-photos`, criado pelo SQL), reduzidas antes do envio e sem duplicar.
- Os lembretes aparecem quando a cliente abre o app e, se ela ativar, também como notificação no celular (veja abaixo).

## Avisos no celular (Firebase Cloud Messaging)
Grátis. A cliente ativa em **Meus Horários > Manutenção > Ativar avisos no celular**. Todo dia às 10h o Supabase confere quem está na hora (dias antes, no dia, dias depois) e manda a notificação, uma vez por etapa. No iPhone só funciona com o app adicionado à Tela de Início (iOS 16.4 ou mais novo).

Arquivos: `migrations/004_notificacoes.sql`, `migrations/005_agendar_lembretes.sql`, `supabase/functions/lembretes/index.ts`, `firebase-messaging-sw.js`, `manifest.webmanifest`, `icon-192.png`, `icon-512.png`.

1. **Firebase** (console.firebase.google.com): criar projeto (pode desligar o Analytics) > ícone `</>` para adicionar app Web > copiar o `firebaseConfig`.
2. No Firebase: **Configurações do projeto > Cloud Messaging > Certificados push da Web > Gerar par de chaves** > copiar a chave.
3. No Firebase: **Configurações do projeto > Contas de serviço > Gerar nova chave privada** > baixa um arquivo .json. Ele é secreto: não mande para ninguém.
4. **Supabase > SQL Editor:** rodar `004_notificacoes.sql`.
5. **Supabase > Edge Functions > Deploy a new function > Via Editor**, nome `lembrete`, colar o `index.ts` e publicar. Na página da função, **desligar "Verify JWT"**.
6. **Supabase > Edge Functions > Secrets**, criar:
   - `FCM_SERVICE_ACCOUNT`: o conteúdo inteiro do .json do passo 3
   - `CRON_SECRET`: `OzzNkIibFKLMn_GhT2dLTCZ5IViNB9IT6w1ZrOHD_9s`
   - `APP_URL`: o endereço do site (ex.: `https://seusite.workers.dev/`)
7. **Supabase > SQL Editor:** rodar `005_agendar_lembretes.sql`.
8. Colocar no `config.js` o `FIREBASE` (passo 1) e a `FCM_VAPID_KEY` (passo 2) e subir todos os arquivos na mesma pasta do `index.html`.
9. Testar: entrar como cliente, ativar os avisos e tocar em **Enviar teste**.

Sem o passo 8 a opção não aparece no app, e nada quebra.

## Portfólio, promoções e Cartão Fidelidade (migrações 006 e 007)
Rode no SQL Editor do Supabase, nesta ordem: `migrations/006_portfolio.sql` e `migrations/007_promocoes_fidelidade.sql`. Os dois podem rodar de novo sem problema.

- **Painel › Portfólio:** a Rafa troca a foto de perfil e adiciona fotos. Antes de enviar, cada foto abre para enquadrar: dá para arrastar, aproximar, usar "Foto inteira" (sem cortar nada) ou "Preencher". Fotos já enviadas têm o botão "Ajustar". Cada foto pode ter nome e serviço; com serviço, a cliente toca em "Agendar este modelo".
- **Painel › Promoções:** criar, editar, pausar e apagar quantas promoções quiser. Com serviços e preço promocional, o desconto entra sozinho no carrinho. Sem serviços, a promoção aparece só como aviso.
- **Cartão Fidelidade:** 6 selos, 1 por atendimento concluído. No 3º selo, prêmio de R$ 15 de desconto. No 6º, Manutenção de Alongamento grátis (só vale para a manutenção) e o cartão recomeça. Os prêmios aparecem na hora de agendar e o banco confere o desconto.
- **Indique e ganhe:** em Promoções e em Meus Horários, a cliente vê o link de convite e pode copiar, mandar no WhatsApp ou compartilhar. Quem abre o link vê "Você recebeu um convite!" e o código da amiga fica guardado.

## Confirmação do agendamento e avisos no app (sem custo)

Decidimos **não** usar a API oficial do WhatsApp (a Meta bloqueia números dos EUA para o Brasil e a coexistência com o WhatsApp da Rafa só vem com mensalidade de provedor). Por isso **não rode** a migração `008_whatsapp.sql` nem crie a função `whatsapp`. O que vale:

- **Cliente:** ao confirmar o agendamento aparece um pop-up com **Ok, tudo certo** e **Tirar dúvida no WhatsApp** (abre o WhatsApp da Rafa com a mensagem pronta).
- **Rafa:** na Agenda, cada horário confirmado tem o botão **Chamar [nome] no WhatsApp**, que abre a conversa com a cliente já com a confirmação escrita (data, hora, serviços, endereço e código). Basta tocar em enviar.
- **Notificação para a Rafa:** quando alguém agenda, chega um aviso do app no celular dela. Ela ativa em **Painel > Agenda > Avisos de novos agendamentos** (uma vez, no aparelho dela).
- **Notificação para a cliente:** cerca de 24 horas antes do horário, a cliente recebe o lembrete (se ativou os avisos em Meus Horários). Quem agenda com menos de 24h de antecedência não recebe esse lembrete.

Para ligar os avisos:
1. No Supabase, abra a função **lembrete** > Code, apague tudo, cole o novo `supabase/functions/lembretes/index.ts` e clique em **Deploy**.
2. No SQL Editor, rode `migrations/009_avisos_agenda.sql` (pode rodar mais de uma vez).
3. Suba o novo `index.html` no GitHub.
4. A Rafa entra com a conta dela, abre Painel > Agenda e toca em **Ativar avisos neste aparelho**.

## Serviços e curtidas do portfólio (migração 010)

Rode `migrations/010_servicos_likes.sql` no SQL Editor (pode rodar de novo sem problema).

- **Serviços (Painel > Serviços):** a Rafa cria (**Novo serviço**), edita (nome, categoria, descrição, preço, duração) e exclui. Serviço excluído some do app, mas os atendimentos antigos continuam mostrando o nome certo. Categorias novas aparecem sozinhas para a cliente.
- **Avaliações:** a nota "4.9 · 150 avaliações" saiu da tela inicial.
- **Curtidas:** cada cliente logada curte cada foto uma vez (toque de novo para descurtir). A contagem começa do zero. Em **Painel > Portfólio**, a Rafa vê o total, os modelos mais curtidos e os tipos de unha (serviços) mais curtidos. Para o ranking por tipo funcionar, cada foto precisa ter o serviço escolhido.

## Pix
Com a `PIX_KEY` preenchida, o app gera o QR Code e o Copia e Cola reais, com o valor do sinal (30%). O dinheiro cai direto na conta da Rafa. Como não há integração com o banco, a cliente toca em "Já paguei" e a Rafa confere e marca **sinal recebido** no painel.

## Avisos
- **Supabase grátis pausa** o projeto depois de cerca de 1 semana sem nenhum acesso. Com clientes usando, isso não acontece. Se pausar, é só tocar em Restore no painel do Supabase.
- **Cartão de crédito** no app é só um formulário de demonstração. Para cobrar de verdade, é preciso integrar Mercado Pago ou Asaas (sem mensalidade, só taxa por venda). Por enquanto, deixe só Pix e Pagar no atendimento, ou peça que eu faça essa integração.
- **Fotos reais:** hoje as unhas e o perfil são ilustrações. Podemos trocar pelas fotos da Rafa depois.
- **Lembrete automático por WhatsApp** exige a API oficial, que cobra por mensagem. O painel já tem o botão para chamar a cliente com um toque.
