# Manual do Usuário — Circula Book (versão reduzida)

O Circula Book conecta bibliotecas comunitárias: o usuário encontra um livro em qualquer
biblioteca da rede e, se todos os exemplares estiverem emprestados, entra na fila de espera
daquela biblioteca. Ele pode retirar o livro na própria biblioteca da fila ou pedir para
retirar em outra, por meio de uma transferência. O bibliotecário registra empréstimos e
devoluções no balcão, dá entrada nos exemplares e confirma a chegada das transferências.
O administrador decide os pedidos de transferência e cuida dos cadastros da rede.

## Sumário

1. [Acesso](#1-acesso)
2. [Funcionalidades por perfil](#2-funcionalidades-por-perfil)
3. [Notificações](#3-notificações)
4. [Regras principais](#4-regras-principais)
5. [Passo a passo com o seed](#5-passo-a-passo-com-o-seed)
6. [Mensagens de erro frequentes](#6-mensagens-de-erro-frequentes)

---

## 1. Acesso

- **Entrar:** abra `http://localhost:5173`, informe e-mail e senha e clique em **Entrar**.
  O Usuário comum vai para **Buscar livros**; o Bibliotecário, para **Empréstimo**; o
  Administrador, para **Livros**.
- **Criar conta:** na tela de login, clique em **Cadastre-se**. Informe nome, e-mail, senha
  (mínimo de 6 caracteres) e a confirmação da senha e clique em **Cadastrar**. A conta criada é
  sempre de **Usuário comum** e você já entra no sistema. Bibliotecários são cadastrados pelo
  Administrador.
- **Sair:** botão **Sair** no topo da tela.
- A sessão dura 8 horas. Depois disso o sistema pede login de novo.
- Um bibliotecário desativado pelo Administrador não consegue entrar, e a sessão aberta dele
  deixa de valer na hora.

### Contas de demonstração

Senha de todas: `senha123`.

| Perfil | Nome | E-mail | Situação inicial |
| --- | --- | --- | --- |
| Administrador | Admin | `admin@circulabook.com` | Administração da rede |
| Bibliotecário | Bibliotecário Central | `bibliotecariocentral@circulabook.com` | Biblioteca Central |
| Bibliotecário | Bibliotecário Vila Isabel | `bibliotecariovilaisabel@circulabook.com` | Biblioteca Comunitária de Vila Isabel |
| Usuário | Usuário 1 | `usuario1@circulabook.com` | Nenhum empréstimo nem reserva |
| Usuário | Usuário 2 | `usuario2@circulabook.com` | 3 empréstimos na Central (Duna atrasado há 6 dias, O Hobbit, Grande Sertão: Veredas) |
| Usuário | Usuário 3 | `usuario3@circulabook.com` | Duna emprestado; Harry Potter pronto para retirada na Vila Isabel; na fila de O Hobbit na Central |

O sistema é reiniciado com estes dados sempre que o servidor sobe.

### Cores das mensagens

- **Azul:** informação (como funciona a tela, situação de uma reserva, regras).
- **Verde:** confirmação de que uma ação deu certo (ex.: "Devolução registrada").
- **Amarelo:** alerta de bloqueio ou atraso do leitor.
- **Vermelho:** erro; a ação não foi feita e a mensagem explica o motivo.

---

## 2. Funcionalidades por perfil

### 2.1 Usuário comum (menu: **Buscar livros**, **Meus empréstimos** e **Minhas reservas**)

- **Buscar livros:** digite título, autor ou ISBN, ou use os filtros (categoria, autor, ano, ISBN)
  e os atalhos de categoria. O resultado mostra cada título com a situação na rede
  (disponível, aguardando ou sem exemplares).
- **Ver detalhes:** ficha do livro (editora, ano, ISBN, categoria, sinopse) e a tabela
  **Disponibilidade na rede**, com quantos exemplares estão livres em cada biblioteca.
  - Biblioteca com exemplar livre: botão **Como retirar**, que explica que o empréstimo é
    presencial, com o bibliotecário (não é preciso reservar).
  - Biblioteca sem exemplar livre: botão **Entrar na fila**, que leva à reserva.
- **Reservar:**
  1. Escolha a biblioteca da fila (só aparecem as que têm o título e estão com todos os
     exemplares emprestados) e confira a sua posição.
  2. Escolha onde retirar: **🏠 Na própria biblioteca** ou **🚚 Em outra biblioteca**. A segunda
     opção só fica liberada para bibliotecas que **não têm o título**, que podem receber
     (estão ativas e têm bibliotecário ativo) e quando a biblioteca da fila pode ceder um
     exemplar sem ficar sem o livro. Quando não está liberada, a tela explica o motivo.
  3. Clique em **📌 Entrar na fila** e confirme. A tela mostra a confirmação com o livro, a
     fila, o local de retirada e a posição. Retirar em outra biblioteca gera um **pedido de
     transferência** que o Administrador precisa aprovar.
- **Minhas reservas:** lista as suas reservas em andamento. Cada uma mostra o livro, a
  biblioteca da fila e a de retirada, e a situação:
  - **NA FILA**, com a sua posição atual (ela sobe quando alguém à frente é atendido ou cancela);
  - **AGUARDANDO TRANSFERÊNCIA**: um exemplar já foi separado para você e está esperando a
    aprovação do Administrador ou está a caminho da biblioteca de retirada;
  - **PRONTA PARA RETIRADA**, com a data limite ("Retire na … até dd/mm/aaaa").

  Quando há transferência, um selo mostra a etapa: **Transferência pendente**, **Exemplar
  separado, aguardando aprovação**, **Aprovada, aguardando exemplar**, **Em trânsito**,
  **Transferência concluída**, **Transferência rejeitada** ou **Transferência cancelada**. Se o
  pedido for rejeitado, a caixa de texto da reserva termina com **"Motivo da rejeição: …"**
  quando o Administrador informou um motivo.

  Para desistir, clique em **Cancelar reserva** e confirme (ou **Manter reserva** para voltar).
  Cancelar também cancela o pedido de transferência ainda não enviado. Se o exemplar já estiver
  em trânsito, a viagem continua e ele fica disponível no destino para qualquer leitor.
- **Meus empréstimos:** os livros que estão com você, com a biblioteca, o número do exemplar, a
  data de retirada e a de devolução, e um selo com o prazo ("Faltam N dias", "Vence hoje" ou
  "Atrasado há N dias"). O resumo mostra quantos empréstimos você tem (máximo 3), quantos estão
  atrasados e se você pode pegar mais livros. Avisos em amarelo aparecem quando há atraso ou
  bloqueio. A devolução é sempre presencial, na biblioteca onde você retirou.

### 2.2 Bibliotecário (menu: **Empréstimo**, **Devolução**, **Cadastrar Exemplares** e **Transferências**)

- **Empréstimo:** (1) digite ao menos 2 letras do nome ou e-mail do usuário e selecione-o;
  a coluna da direita mostra se ele está apto ou bloqueado; (2) escolha o exemplar na lista
  do acervo da sua biblioteca (disponíveis e reservados); (3) confira o prazo (14 dias) e
  clique em **Confirmar Empréstimo**.
- **Devolução:** escolha um dos empréstimos em aberto da sua biblioteca (atrasados aparecem
  com selo vermelho), confira os dias de atraso e o bloqueio calculado e clique em
  **Confirmar Devolução**. A mensagem final informa se o exemplar voltou ao acervo, se ficou
  reservado para o 1º da fila ou se **seguiu direto para transferência** (quando o 1º da fila
  pediu retirada em outra biblioteca e o pedido já estava aprovado).
- **Cadastrar Exemplares:** (1) busque o livro no catálogo e clique em **Selecionar** (só
  aparecem livros já cadastrados pelo Administrador); (2) escolha a conservação (**Novo**,
  **Bom** ou **Usado**) e a quantidade (pelo menos 1, sem limite máximo); (3) clique em
  **Cadastrar Exemplares** e confirme. Os exemplares entram sempre na sua biblioteca e a
  mensagem lista os números criados. Se houver fila do título na sua biblioteca, os primeiros
  exemplares já ficam reservados para quem está na fila.
- **Transferências:**
  - Aba **A receber:** exemplares a caminho da sua biblioteca, com a origem e para quem estão
    reservados (ou "Acervo (sem reserva)"). Ao receber o livro, clique em **Confirmar chegada** e
    confirme: o exemplar passa a ser da sua biblioteca e, se estiver reservado, fica pronto para
    o leitor retirar em até 3 dias; senão, entra no acervo.
  - Aba **Saindo:** transferências abertas que saem da sua biblioteca (somente consulta).

  Só o bibliotecário da biblioteca de destino confirma a chegada.

### 2.3 Administrador (menu: **Transferências**, **Livros**, **Categorias**, **Bibliotecas** e **Bibliotecários**)

- **Transferências:**
  - **1. Pedidos aguardando decisão:** cada pedido mostra o livro, quem pediu, a origem e o
    destino, se o exemplar já está separado ("Exemplar já separado") ou se "Será vinculado na
    devolução", e se a origem pode ceder o livro. **✅ Aprovar:** sem exemplar separado, o pedido
    fica "aprovado, aguardando exemplar" e sai sozinho na próxima devolução; com exemplar
    separado, ele sai em trânsito na hora. **❌ Rejeitar:** você pode escrever um motivo, que o
    leitor vê em Minhas reservas; a reserva continua na fila e a retirada volta para a biblioteca
    da fila.
  - **2. Transferência avulsa:** clique em **➕ Nova transferência avulsa**, marque um ou mais
    exemplares **disponíveis** (busca por título, autor, biblioteca ou número), escolha a
    biblioteca de destino, escreva uma observação (opcional) e clique em **🚚 Transferir
    selecionados**. É tudo ou nada: se algum exemplar não puder sair, nada é criado e a mensagem
    lista os motivos. Os exemplares saem em trânsito na hora.
  - **3. Acompanhamento:** todas as transferências, filtráveis por situação, e um resumo com os
    totais.
- **Livros:** cadastra livros (título e autor obrigatórios; ISBN, editora, ano, categoria e
  sinopse opcionais) e edita os existentes pelo botão **Editar** da lista. O ISBN não pode se
  repetir. Um livro novo aparece na busca como "Indisponível: sem exemplares" até algum
  bibliotecário cadastrar exemplares dele.
- **Categorias:** cadastra e edita categorias (nome obrigatório e único, descrição opcional).
- **Bibliotecas:** cadastra e edita bibliotecas (nome obrigatório; endereço, e-mail e telefone
  opcionais). **Desativar** só marca a biblioteca como inativa: o acervo e os registros não
  mudam, ela deixa de aparecer na escolha de biblioteca do cadastro de bibliotecário e não pode
  receber transferências. **Reativar** desfaz.
- **Bibliotecários:** cadastra bibliotecários com nome, e-mail, senha inicial (mínimo de 6
  caracteres) e biblioteca, que precisa estar ativa. **Desativar** impede o login dele;
  **Reativar** devolve o acesso. O Administrador não cadastra usuários comuns: eles se cadastram
  na tela de login.

Cada perfil só abre as próprias telas: se tentar abrir uma tela de outro perfil, o sistema
volta para a sua tela inicial.

---

## 3. Notificações

O **sino 🔔** no topo da tela mostra, em vermelho, quantas notificações você ainda não leu (o
número se atualiza sozinho a cada 30 segundos e ao trocar de tela). Clique no sino para abrir a
lista, da mais recente para a mais antiga:

- clicar numa notificação marca como lida e abre a tela relacionada;
- **Marcar como lida** marca só aquela, sem sair da tela;
- **Marcar todas como lidas** zera o contador.

| Perfil | Notificação | Quando chega |
| --- | --- | --- |
| Usuário | Transferência aprovada | O Administrador aprova o seu pedido de retirada em outra biblioteca |
| Usuário | Transferência não aprovada | O pedido é rejeitado (com o motivo, quando informado) |
| Usuário | Seu livro está a caminho | O exemplar da sua reserva sai em transferência |
| Usuário | Reserva pronta para retirada | O exemplar fica separado para você; mostra até quando retirar |
| Usuário | Reserva expirada | Os 3 dias para retirar acabaram |
| Usuário | Devolução em breve | Faltam 2 dias ou menos para devolver um livro |
| Usuário | Empréstimo atrasado | O prazo de devolução passou |
| Usuário | Empréstimos bloqueados | Você devolveu com atraso e ficou bloqueado; mostra até quando |
| Bibliotecário | Transferência a caminho | Um exemplar está vindo para a sua biblioteca |
| Bibliotecário | Exemplar separado para envio | Um exemplar da sua biblioteca saiu em transferência |
| Bibliotecário | Reserva aguardando retirada | Uma reserva ficou pronta para retirada na sua biblioteca |
| Administrador | Novo pedido de transferência | Um usuário reservou pedindo retirada em outra biblioteca |
| Administrador | Urgente: exemplar retido aguardando decisão | Um exemplar foi devolvido e está separado esperando você aprovar ou rejeitar o pedido |
| Administrador | Transferência cancelada no envio | Um pedido aprovado não pôde sair porque a origem ficaria sem o livro; o leitor retira na origem |

---

## 4. Regras principais

- **Limite:** cada usuário pode ter no máximo **3 empréstimos** ao mesmo tempo, e nunca dois
  exemplares do mesmo título.
- **Prazo:** todo empréstimo vale **14 dias corridos**.
- **Bloqueio por atraso:** cada dia de atraso na devolução gera **2 dias** sem poder pegar
  livros emprestados (ex.: 6 dias de atraso = 12 dias de bloqueio).
- **Só reserva quando não há exemplar disponível:** a reserva vale para uma biblioteca que tem
  o título e onde todos os exemplares estão emprestados. Havendo exemplar livre, o empréstimo é
  feito direto no balcão.
- **Fila por biblioteca:** cada biblioteca tem a sua fila de cada título, atendida por ordem de
  chegada. Não é possível reservar duas vezes o mesmo título nem reservar um título que você
  já está com emprestado.
- **Reserva pronta:** quando um exemplar é devolvido e há fila, ele fica separado para o 1º da
  fila, que tem **3 dias** para retirá-lo na biblioteca de retirada. Se não retirar, a reserva
  expira automaticamente e o exemplar passa para o próximo da fila (ou volta a ficar
  disponível), na biblioteca onde ele está.
- **Retirada em outra biblioteca:** só para bibliotecas que **não têm o título**, estão ativas e
  têm bibliotecário ativo. Depende da **aprovação do Administrador**; se for rejeitada, a reserva
  continua na fila e a retirada volta para a biblioteca da fila.
- **Nenhuma biblioteca fica sem o livro:** uma transferência só pode sair se a biblioteca de
  origem continuar com pelo menos um exemplar do título, contando as transferências já em
  andamento. Vale ao reservar, ao aprovar, no envio e nas transferências avulsas.
- **Transferência avulsa:** só o Administrador cria, só com exemplares disponíveis, para
  qualquer biblioteca apta a receber (mesmo que ela já tenha o título).
- **Chegada:** só o bibliotecário da biblioteca de destino confirma.
- **Cancelamento:** você pode cancelar a sua reserva a qualquer momento enquanto ela estiver
  ativa; quem estava atrás na fila sobe uma posição.
- **Exemplar reservado** só pode ser emprestado para quem o reservou, e só depois de liberado
  para retirada; o empréstimo encerra a reserva.
- O bibliotecário só registra empréstimos, devoluções e novos exemplares da **própria
  biblioteca**.
- **Cadastros da rede:** só o Administrador cadastra livros, categorias, bibliotecas e
  bibliotecários.

---

## 5. Passo a passo com o seed

### 5.1 Usuário 1 reserva Duna

1. Entre como `usuario1@circulabook.com`.
2. Busque **Duna** e clique em **Ver detalhes**: a Biblioteca Central tem 0 de 2 disponíveis
   (os dois exemplares estão com o Usuário 2 e o Usuário 3).
3. Clique em **Entrar na fila**. A tela de reserva já vem com a Biblioteca Central e mostra
   "1º lugar".
4. Deixe **Na própria biblioteca**, clique em **📌 Entrar na fila** e confirme. A tela mostra:
   Duna, Biblioteca Central, 1º lugar.
5. Clique em **Ver minhas reservas** (ou no menu **Minhas reservas**): Duna aparece como
   **NA FILA**, 1º na fila, na Biblioteca Central.

### 5.2 Bibliotecário devolve Duna com atraso

1. Entre como `bibliotecariocentral@circulabook.com` e abra **Devolução**.
2. Escolha **Duna — Usuário 2** (selo "Atrasado"). A tela mostra 6 dias de atraso e o bloqueio
   até daqui a 12 dias.
3. Clique em **Confirmar Devolução** e confirme. A mensagem informa o bloqueio do Usuário 2 e
   que o exemplar ficou reservado para o 1º da fila (o Usuário 1).

### 5.3 Bibliotecário empresta ao 1º da fila

1. Ainda como Bibliotecário Central, abra **Empréstimo**.
2. Busque **Usuário 1** e selecione-o (aparece "Nenhuma pendência encontrada").
3. Filtre o acervo por **Duna**: o exemplar aparece como **Reservado**. Clique em **Selecionar**.
4. Clique em **Confirmar Empréstimo** e confirme. A reserva do Usuário 1 é encerrada e o
   empréstimo vale por 14 dias.
5. Para ver os bloqueios: selecione o **Usuário 2** — o empréstimo aparece bloqueado (limite ou
   atraso).

### 5.4 Transferência por reserva (comece com o sistema recém-iniciado)

1. **Usuário 1:** abra **Duna** → **Entrar na fila** na Central → escolha **🚚 Em outra
   biblioteca** (Vila Isabel) → **📌 Entrar na fila** → confirme. Em **Minhas reservas**, Duna
   aparece com **Transferência pendente**.
2. **Admin:** o sino mostra **Novo pedido de transferência**. Em **Transferências**, clique em
   **✅ Aprovar** no pedido de Duna e confirme: ele fica "aprovado, aguardando exemplar".
3. **Bibliotecário Central:** em **Devolução**, devolva **Duna — Usuário 2**. A mensagem diz que
   o exemplar **seguiu direto para transferência**. Em **Transferências → Saindo**, Duna está
   **Em trânsito**.
4. **Bibliotecário Vila Isabel:** o sino mostra **Transferência a caminho**. Em **Transferências
   → A receber**, clique em **Confirmar chegada** e confirme.
5. **Usuário 1:** o sino mostra **Transferência aprovada**, **Seu livro está a caminho** e
   **Reserva pronta para retirada**; em **Minhas reservas**, Duna está **PRONTA PARA RETIRADA** na
   Vila Isabel.
6. **Bibliotecário Vila Isabel:** em **Empréstimo**, selecione o **Usuário 1** e o exemplar
   **Reservado** de Duna e confirme.

### 5.5 Transferência avulsa

1. **Admin:** **Transferências** → **➕ Nova transferência avulsa** → busque **Dom Casmurro**.
2. Marque os **3** exemplares da Biblioteca Central, escolha a **Vila Isabel** como destino e
   clique em **🚚 Transferir selecionados (3)**: aparece "Nenhuma transferência foi criada",
   porque a Central ficaria sem o livro.
3. Desmarque 2 e transfira **1**: o exemplar sai em trânsito.
4. **Bibliotecário Vila Isabel:** em **Transferências → A receber**, confirme a chegada ("Acervo
   (sem reserva)"): o exemplar entra no acervo da Vila Isabel.

### 5.6 Outros exemplos prontos

- **Retirada em outra biblioteca bloqueada:** como Usuário 1, abra **O Hobbit** → **Entrar na
  fila**: a opção "Em outra biblioteca" fica desabilitada, porque a Central tem só 1 exemplar.
- **Pedido rejeitado:** depois de um pedido como o do item 5.4, o Admin clica em **❌ Rejeitar**,
  escreve um motivo e confirma. O leitor recebe **Transferência não aprovada** e vê o motivo em
  **Minhas reservas**; a retirada volta para a biblioteca da fila.
- **Retirada de reserva pronta:** entre como `bibliotecariovilaisabel@circulabook.com`, abra
  **Empréstimo**, selecione o **Usuário 3** e o exemplar reservado de **Harry Potter e a Pedra
  Filosofal**.
- **Devolução que atende a fila:** como Bibliotecário Central, devolva **O Hobbit — Usuário 2**:
  o exemplar fica reservado para o Usuário 3, que estava na fila.
- **Acompanhar e cancelar reservas:** entre como `usuario3@circulabook.com` e abra **Minhas
  reservas**: Harry Potter aparece **PRONTA PARA RETIRADA** na Vila Isabel e O Hobbit **NA FILA**
  (1º) na Central. Cancele o Harry Potter: o exemplar volta a ficar disponível na Vila Isabel.
- **Empréstimos e alertas:** entre como `usuario2@circulabook.com` e abra **Meus empréstimos**:
  3 de 3 empréstimos, com Duna atrasado e o aviso em amarelo.
- **Devolução sem fila:** devolva **Grande Sertão: Veredas — Usuário 2**: o exemplar volta a ficar
  disponível.
- **Novo livro até a estante:** entre como `admin@circulabook.com`, cadastre um livro em **Livros**;
  depois entre como `bibliotecariovilaisabel@circulabook.com` e, em **Cadastrar Exemplares**,
  selecione esse livro e cadastre 2 exemplares. Na busca do usuário comum o livro passa a aparecer
  disponível na Vila Isabel.
- **Cadastro de exemplar que atende a fila:** entre como `bibliotecariocentral@circulabook.com` e
  cadastre 1 exemplar de **O Hobbit**: ele já fica reservado para o Usuário 3, que estava na fila.
- **Criar conta:** na tela de login, clique em **Cadastre-se** e crie um usuário novo.

> Sugestão de diagrama: um **diagrama de sequência** do ciclo "reserva com retirada em outra
> biblioteca → aprovação → devolução → chegada → empréstimo" ajuda a entender o item 5.4.

---

## 6. Mensagens de erro frequentes

| Mensagem | O que significa |
| --- | --- |
| E-mail ou senha inválidos | E-mail ou senha errados. |
| Sessão inválida ou expirada. Faça login novamente. | A sessão venceu (8 h) ou o servidor foi reiniciado. Entre de novo. |
| Acesso negado para o seu perfil. | A ação não pertence ao seu perfil. |
| A … tem N exemplar(es) disponível(is). A reserva só vale quando todos estão emprestados… | Há exemplar livre: faça o empréstimo no balcão. |
| A … não possui exemplares deste título, então não há fila para entrar. | Aquela biblioteca não tem o livro. |
| Você já possui uma reserva ativa para este título. | Você já está na fila (ou tem a reserva pronta) desse livro. |
| Você já está com um exemplar de "…" emprestado e não pode reservar o mesmo título. | Devolva o livro antes de reservá-lo de novo. |
| A … já possui exemplares deste título. Para retirar lá, entre na fila dessa biblioteca… | Só dá para pedir retirada em uma biblioteca que não tem o título. |
| A … tem só 1 exemplar deste título, e ele não pode sair de lá… | A biblioteca da fila ficaria sem o livro. |
| A … já tem N transferência(s) deste título em andamento; mais uma a deixaria sem o livro. | Já há transferências demais saindo daquela biblioteca para esse título. |
| A … ainda não tem bibliotecário ativo para receber o livro. | O destino não tem quem confirme a chegada. |
| Nenhuma transferência foi criada: … | Transferência avulsa recusada; a lista explica cada exemplar ou grupo que não pôde sair. |
| Esta solicitação já foi processada (status: …). | O pedido já foi aprovado, rejeitado ou cancelado. |
| Apenas um bibliotecário da … pode confirmar a chegada. | Só o destino da transferência confirma a chegada. |
| Este exemplar está separado para uma reserva e ainda não foi liberado para retirada. | O exemplar está separado esperando a transferência; não pode ser emprestado na origem. |
| Limite de 3 empréstimos simultâneos atingido. | O usuário precisa devolver algum livro. |
| Usuário bloqueado para novos empréstimos até dd/mm/aaaa. | Bloqueio por devolução em atraso. |
| O usuário já possui um exemplar de "…" emprestado. | Não é permitido ter dois exemplares do mesmo título. |
| Este exemplar está reservado para … | O exemplar está separado para outra pessoa da fila. |
| Esta reserva não pode mais ser cancelada. | A reserva já foi retirada, expirou ou foi cancelada. |
| Só é possível registrar empréstimos/devoluções … da sua biblioteca. | O exemplar ou empréstimo é de outra biblioteca. |
| Já existe uma conta com este e-mail. | O e-mail informado no cadastro já está em uso. |
| A confirmação não confere com a senha. | A senha e a confirmação digitadas no cadastro são diferentes. |
| Usuário inativo. Procure a administração da rede. | O bibliotecário foi desativado pelo Administrador. |
| Já existe um livro com o ISBN … | O ISBN informado já pertence a outro livro. |
| Já existe a categoria "…". | Já há uma categoria com esse nome. |
| A … está inativa. | Não é possível cadastrar bibliotecário em biblioteca desativada. |
| A quantidade deve ser de pelo menos 1 exemplar. | A quantidade de exemplares precisa ser 1 ou mais. |
