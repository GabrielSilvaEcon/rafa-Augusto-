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
   - `CRON_SECRET`: o valor gerado pelo `029b_novo_segredo.sql` (fica guardado no Vault do Supabase; nunca escreva ele em arquivo nem no GitHub)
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

## Horário de atendimento e duração (migração 011)
- Rafa edita em Painel > Bloqueios > "Horário de atendimento": dias abertos, abertura/fechamento e intervalo (30 min ou 1 h).
- Cada atendimento ocupa o tempo somado dos serviços (normalmente 2h30). Marcou 08:00 → próximo horário livre 10:30.
- O último horário respeita o fechamento (ex.: fecha 21:00 e o atendimento dura 2h30 → último início 18:30).
- Rodar `migrations/011_horarios.sql` no SQL Editor (seguro repetir) e subir o `index.html`.

## Promos e Presentes e questionário
- Home: botão "Promos e Presentes" abre um carrossel (Promoção, Indique e ganhe, Cartão Fidelidade) com setas e arrastar.
- Expediente padrão 07:00 às 20:00 (migração 012). Último início = fechamento menos a duração.
- Questionário "Ajude a Rafa a se preparar" agora é pop-up com Responder agora ou Pular.

## Rodada final (migração 013)
- Fundo novo em todas as telas (embutido no index.html, sem arquivo extra).
- Agendamento em calendário do mês com horários por Manhã, Tarde e Noite.
- Pop-ups ao finalizar: 1) questionário (Responder ou Pular), 2) agendamento confirmado, 3) pedir avisos no celular.
- Meus Horários: sem Indique e ganhe e sem Cartão Fidelidade (ficam em Promos e Presentes). Horários passados vão para o Histórico.
- Cuidados: um cartão fixo. Manutenção: lembretes no topo direito, sem download de calendário.
- Painel da Rafa: agenda em Lista ou Calendário; "Agendar para alguém" (nome e WhatsApp, sem conta); troca da foto de cada serviço.
- Rodar `migrations/013_agenda_rafa_fotos.sql` no SQL Editor (seguro repetir) e subir o `index.html`.

## Segurança (migração 029)

- Quem decide preço, desconto, prêmio e carimbo é o banco de dados (Supabase), nunca o celular da cliente.
- O segredo dos avisos (`CRON_SECRET`) fica no Vault do Supabase. Para trocar: rode `029b_novo_segredo.sql`, copie o valor mostrado e cole em **Edge Functions > Secrets > CRON_SECRET**.
- Não rode de novo as migrações 005, 008, 009, 013, 016, 019, 021, 025 e 026: a 029 substitui as partes delas que enviavam avisos.
- Para conferir a segurança a qualquer momento: rode `029c_testes_seguranca.sql` (não altera nada, tudo é desfeito no final). Todos os testes devem dar OK.
- Livro-razão de carimbos/prêmios (`stamp_ledger`) e registro das ações da Rafa (`admin_audit`) não podem ser apagados nem editados.

## Promoções por card e extras (migrações 030 e 031)

- A promoção só vale quando a cliente toca em "Adicionar ao carrinho" no card da promoção (030). Serviços avulsos pagam o preço normal.
- Promoção sem nenhum serviço marcado vira um **extra** (ex.: Nail Art): entra como linha própria no carrinho, soma o preço com desconto e, se quiser, "Tempo extra na agenda". A cliente ainda precisa escolher pelo menos um serviço (031).

## Agenda (migração 032)

- O banco recusa: horário ocupado ou sobreposto, fora do expediente, fora da grade, em formato inválido, no passado, sem antecedência mínima, bloqueado, e aumento de duração por cima do atendimento seguinte.
- Bloquear um horário específico onde já existe atendimento é recusado (bloquear o dia inteiro continua permitido).
- "Hoje" e a antecedência mínima usam sempre o horário de São Paulo. Os horários ocupados também.
- Ordem das migrações novas: 029, 029b, 030, 031, 032. Depois, rode `029c_testes_seguranca.sql`: esperado "Passaram: 34 | Falharam: 0".

## Aplicativo de reservas robusto: validação, LGPD e fila de avisos (migrações 033 a 036)

- 033 anti-abuso, 034 nome e telefone validados no servidor, 035 LGPD (aceites, baixar dados, excluir conta), 036 fila de avisos.
- Ordem: 029, 029b, 030, 031, 032, 033, 034, 035, 036. Depois rode `029c_testes_seguranca.sql`: esperado "Passaram: 59 | Falharam: 0".
- `_headers`, `404.html`, `privacidade.html` e `termos.html` ficam na raiz do repositório.

### Fila de avisos (036): como funciona
1. Ao criar, cancelar ou remarcar um horário, o banco grava o aviso na tabela `outbox` NA MESMA operação. O aviso não se perde se o WhatsApp ou o servidor estiverem fora.
2. A cada minuto (e na hora do agendamento) o banco chama as funções `whatsapp` (confirmação) e `lembrete` (notificações), que esvaziam a fila.
3. Falhou? Tenta de novo depois de 1, 2, 4, 8 e 16 minutos. Na 6ª falha o aviso vai para "falhou": aparece para a Rafa na Agenda ("Avisos com falha") com o botão Reenviar.
4. Antes de enviar, cada aviso confere o banco: reserva cancelada, remarcada ou horário que já passou = o aviso antigo é descartado.
5. Lembretes: 24 h e 2 h antes, só por notificação no celular. Quem marcou ou remarcou em cima da hora não recebe o lembrete que já não faz sentido. Remarcou = lembretes novos para o novo horário.
6. Falha de aviso nunca cancela nem altera uma reserva confirmada.

Para ligar: rode a `036_fila_avisos.sql` no SQL Editor e cole de novo o arquivo `supabase/functions/lembretes/index.ts` na função `lembrete` (deixe "Verify JWT" desligado, como antes).

WhatsApp automático: fica DESLIGADO por padrão, porque a função `whatsapp` só existe depois de publicada e configurada (token da Meta). Se um dia for usar: publique a função `whatsapp` com o arquivo `supabase/functions/whatsapp/index.ts`, cadastre os segredos dela e rode `update public.settings set whatsapp_on = true where id = 1;`. Enquanto estiver desligado, nenhuma confirmação de WhatsApp entra na fila nem aparece como falha.

Conferir a fila no SQL Editor (só leitura):
`select status, kind, count(*) from public.outbox group by 1, 2 order by 1, 2;`
`select kind, target, attempts, last_error, created_at from public.outbox where status = 'dead' order by created_at desc;`

### Não existe integração com calendário
O app não sincroniza com Google Agenda. O que existe é o botão "Salvar na Agenda" na tela de confirmação, que cria um evento avulso (não acompanha remarcações). Nenhuma falha de calendário pode afetar a reserva.

### Modelos de mensagem sugeridos (WhatsApp)
Os modelos do WhatsApp precisam ser aprovados pela Meta antes de usar; os atuais (`agendamento_confirmado` e `novo_agendamento`) continuam valendo. Sugestões para modelos novos, se um dia quiser (podem ter custo por mensagem):
- Confirmação: "Oi, {{1}}! Seu horário com a Rafa está confirmado: {{2}} às {{3}} ({{4}}). Valor: {{5}}, pago no local. Endereço: {{6}}. Código: {{7}}. Para remarcar ou cancelar, use o app com até 24 horas de antecedência."
- Lembrete: "Oi, {{1}}! Passando para lembrar do seu horário com a Rafa: {{2}} às {{3}}. Te esperamos! Se tiver algum imprevisto, responda esta mensagem."
- Cancelamento: "Oi, {{1}}. Seu horário de {{2}} às {{3}} foi cancelado. Se quiser, escolha um novo horário pelo app."
- Remarcação: "Oi, {{1}}! Seu horário foi remarcado para {{2}} às {{3}}. Se esse horário não servir, é só escolher outro pelo app."
- Falha na confirmação (a Rafa envia manualmente pelo WhatsApp): "Oi, {{1}}! Seu horário está confirmado no app, mas não conseguimos enviar a mensagem automática. Ele é {{2}} às {{3}}. Qualquer dúvida, é só chamar."
- Orientações antes do atendimento: já saem no lembrete de 2 horas ("Se tiver algum imprevisto, avise a Rafa pelo WhatsApp"). Orientações específicas de preparo (por exemplo, sobre esmalte antigo) dependem da Rafa definir; não foram inventadas.


## Migração 037 · Regras de serviços e preços

- O preço de 1º atendimento vale **uma vez só** por cliente (some depois do primeiro horário confirmado/concluído/com falta; cancelado não conta).
- Cada agendamento novo guarda um "retrato" do que foi contratado (nome, minutos e preço de cada item). Mudar ou excluir o serviço depois não altera o histórico.
- Limites: duração de 5 a 480 minutos e preço até R$ 10.000.
- Rode DEPOIS da 036. Pode rodar de novo. Depois rode a 029c (esperado: "Passaram: 64 | Falharam: 0").
- Decisões da Rafa: sem intervalo entre atendimentos; o atendimento pode passar do horário de fechamento.

## Compartilhamento, velocidade e acessibilidade

- O `index.html` agora tem título, descrição, prévia de link (Open Graph e Twitter Card), ícone da aba e endereço canônico. A imagem da prévia é o `og-image.jpg` (1200x630, com a logo real em bege e dourado).
- **Quando o domínio próprio estiver pronto**, troque `https://rafa-augusto.econo-gsilva.workers.dev/` pelo endereço novo nas linhas `canonical`, `og:url`, `og:image` e `twitter:image` do `index.html` (e rode o app de novo para gerar o arquivo final).
- Depois de publicar, o WhatsApp guarda a prévia antiga por um tempo. Para testar, envie o link para uma conversa sua ou use outro link com `?v=2` no final.
- `robots.txt` libera a página para o Google. O `_headers` ganhou cache para as imagens.
- Enquanto o app carrega, aparece o nome da Rafa (tela de carregamento), e as fontes não travam mais a abertura.

## Migração 038 · Painel da Rafa: Desfazer, Remarcar e linha do dia

- **Desfazer (1 hora):** em atendimentos Concluídos, Cancelados pela Rafa ou marcados como Faltou aparece "Desfazer · faltam N min". Concluído: tira o selo e registra no livro-razão; se a conclusão já gerou prêmio, o banco recusa. Cancelado: o horário só volta se ninguém pegou, e a cliente recebe o aviso "Seu horário foi mantido". Cancelado pela própria cliente não pode ser desfeito.
- **Remarcar:** botão no card de cada horário confirmado. Escolhe novo dia e horário livres; a cliente recebe o aviso de remarcação.
- **Linha do dia:** na agenda (modo Calendário), abaixo do calendário, mostra horas ocupadas, bloqueadas e livres. Tocar num horário livre abre "Agendar para alguém" já com o dia e a hora.
- **Como aplicar:** 1) SQL Editor: rode `038_painel_desfazer.sql`; 2) rode `029c_testes_seguranca.sql` (esperado: Passaram: 72 | Falharam: 0); 3) Edge Functions: publique de novo a função `lembrete` com o arquivo `funcao_lembrete.ts`; 4) suba o `index.html`.

## Migração 039 · Controle financeiro no balcão (sem pagamento online)

- **Concluir** agora abre uma tela com o valor recebido (já vem com o total combinado) e a forma de pagamento (Pix, Cartão ou Dinheiro). Só dá para concluir depois que o horário começou; antes disso o botão mostra "Concluir depois".
- **Relatório financeiro:** a receita conta no dia em que o atendimento foi concluído e usa o valor realmente recebido. Aparecem avisos de "valor diferente do combinado" e de faltas (quanto deixou de entrar).
- **Desfazer a conclusão** apaga valor recebido, forma e data.
- **Horário criado pela Rafa para quem não tem conta:** o servidor recusa total acima da soma dos serviços ou negativo.
- **Como aplicar:** 1) SQL Editor: rode `039_financeiro.sql`; 2) rode `029c_testes_seguranca.sql` (esperado: Passaram: 78 | Falharam: 0); 3) suba o `index.html`. A função de avisos não muda.
- **Ordem:** rode o 039 primeiro e suba o `index.html` logo depois. Com o app antigo e o banco novo, o Concluir ainda funciona (usa o total como recebido), mas já recusa horário futuro.

## Indicadores do negócio (só no `index.html`, sem migração)

- Em **Painel > Financeiro**, abaixo do resumo, aparece "Indicadores do período" (muda junto com o filtro Este mês, Mês passado, 30 dias, Tudo).
- **Agendamentos:** total do período e quantos foram concluídos, confirmados, cancelados (pela cliente ou por você) e faltas. O percentual de faltas e de cancelamentos só aparece com 10 ou mais casos; com menos, mostra só os números.
- **Dias e horários mais cheios:** barras por dia da semana e por faixa (manhã, tarde, noite). Conta concluídos, confirmados e faltas; cancelados ficam de fora.
- **Clientes:** novas e recorrentes no período (em "Tudo": vieram uma vez e voltaram) e o tempo típico entre retornos (mediana, com base em todo o histórico). A cliente é reconhecida pelo WhatsApp, inclusive nos horários criados pela Rafa.
- **Serviços menos pedidos:** os 3 serviços ativos com menos pedidos (aparece quando há mais de 5 serviços ativos).
- Não coleta nada novo: tudo é calculado com o que o app já guarda. Origem do agendamento, visitas e abandono ficam para outra etapa, porque exigem coleta nova.

## Bibliotecas embutidas e CSP (10/12/2026)

- O app não carrega mais nada de CDN para rodar: React, ReactDOM, supabase-js, lucide e qrcode-generator ficam em `libs.js` (versões fixas: react 18.3.1, react-dom 18.3.1, supabase-js 2.45.4, lucide 0.454.0, qrcode-generator 1.4.4).
- O código do app fica em `app.js` e as imagens embutidas (logo) em `logo.js`. O `index.html` só aponta para eles (`?v=` muda a cada versão para o navegador não usar cópia velha).
- O `_headers` agora tem uma CSP fechada: só roda script do próprio site, o Firebase (`www.gstatic.com`) e o pequeno script inline do botão "instalar" (identificado por hash). Se mexer nesse script inline do `index.html`, o hash do `_headers` precisa ser recalculado.
- **Sempre suba juntos, no mesmo commit:** `index.html`, `app.js`, `logo.js`, `libs.js` e `_headers`.
- Fontes continuam vindo do Google Fonts (permitido na CSP). Firebase continua vindo do `gstatic.com` (permitido).
