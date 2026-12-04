# Manual do Desenvolvedor — Circula Book (versão reduzida)

Esta versão contém só estes fluxos: login e autocadastro, busca de livros, detalhes do livro,
reserva (com retirada na própria biblioteca ou em outra), minhas reservas (acompanhar e
cancelar), meus empréstimos, empréstimo, devolução, cadastro de exemplares, transferências
(por reserva e avulsas), os cadastros do administrador (livros, categorias, bibliotecas e
bibliotecários) e notificações, com três perfis (COMUM, BIBLIOTECARIO e ADMIN).

## Sumário

1. [Visão geral e arquitetura](#1-visão-geral-e-arquitetura)
2. [Pré-requisitos](#2-pré-requisitos)
3. [Instalação do ambiente de desenvolvimento](#3-instalação-do-ambiente-de-desenvolvimento)
4. [Estrutura de pastas](#4-estrutura-de-pastas)
5. [Modelo de dados](#5-modelo-de-dados)
6. [Referência da API](#6-referência-da-api)
7. [Estados e regras](#7-estados-e-regras)
8. [Notificações](#8-notificações)
9. [Segurança](#9-segurança)
10. [Diagramas recomendados](#10-diagramas-recomendados)

---

## 1. Visão geral e arquitetura

| Componente | Tecnologia | Porta | Papel |
| --- | --- | --- | --- |
| Frontend | React 19 + TypeScript + Vite 8, Tailwind CSS 4, React Router 7 | 5173 | Telas; repassa `/api` ao backend pelo proxy do Vite |
| Backend | Java 17 + Spring Boot 4.1 (Web MVC, Data JPA, Security + OAuth2 Resource Server) | 8080 | API REST, regras de negócio, emissão e validação do JWT |
| Banco | PostgreSQL | 5432 | Tabelas recriadas a cada início e preenchidas pelo `data.sql` |

**Padrão Blackboard.** O banco é o "quadro" compartilhado e a coluna `exemplar.status` é o estado
central. Os services são especialistas que leem e escrevem esse estado:

- `EstadoExemplarService` é o único que muda `exemplar.status`, validando a transição na tabela de
  `StatusExemplar`, e mantém a marca de fila (`sincronizarMarcaDeFila`).
- `FilaEsperaService` é chamado de forma síncrona, na mesma transação, sempre que um exemplar fica
  livre (devolução, chegada de transferência, expiração ou cancelamento de reserva pronta,
  cadastro de exemplar). Sem fila, o exemplar fica `DISPONIVEL`. Com fila, fica `RESERVADO` e atende
  o 1º: se a retirada é na própria biblioteca, a reserva passa a `DISPONIVEL` com 3 dias; se há
  pedido de transferência, o exemplar é vinculado ao pedido e, se ele já está aprovado, é
  despachado na hora (`EM_TRANSFERENCIA`). Um `@Scheduled` (a cada minuto) expira as reservas
  prontas vencidas.
- `RegrasTransferenciaService` decide se uma transferência pode existir: a origem não pode ficar
  sem o título (RN15) e o destino precisa estar ativo e ter bibliotecário ativo (RN22).
- `TransferenciaService` cria o pedido gerado pela reserva, aprova/rejeita, cria as avulsas em lote
  (tudo ou nada) e confirma a chegada.
- `ReservaService` (entrar na fila, destinos possíveis, listar e cancelar as próprias reservas),
  `EmprestimoService` (empréstimo, devolução, atraso e bloqueio), `LivroService` (busca e
  disponibilidade por biblioteca), `ExemplarService` (entrada de exemplares no acervo, que passa
  pelo `FilaEsperaService`) e `ContaService` (Meus empréstimos).
- `NotificacaoService` é o único que cria notificações; os outros services o chamam dentro da
  transação de cada evento (seção 8).
- Cadastros sem efeito no estado dos exemplares: `AuthService` (login e autocadastro de COMUM),
  `CatalogoService` (livros e categorias) e `RedeService` (bibliotecas e bibliotecários).

Convenções: código, mensagens e telas em português; status são `String` comparadas por literal;
erros de regra voltam como `400` com texto puro, que o frontend mostra direto. Nas telas, azul é
informação, verde é confirmação de sucesso, amarelo é alerta de bloqueio/atraso e vermelho é erro.

---

## 2. Pré-requisitos

| Ferramenta | Versão |
| --- | --- |
| Java (JDK) | 17 ou superior (`java.version` = 17 no `pom.xml`) |
| Maven | 3.6.3 ou superior (não há Maven Wrapper); o Maven embutido do Eclipse também serve |
| Spring Boot | 4.1.1 (parent do `pom.xml`) |
| Node.js | 20.19+ ou 22.12+ (exigência do Vite 8), com npm |
| PostgreSQL | 15 ou superior |

---

## 3. Instalação do ambiente de desenvolvimento

1. **Clonar** o repositório e entrar na branch desejada.
2. **Banco:** criar o usuário `circula_user` e o banco `circula_book_db`, com o usuário como dono
   (ele cria e apaga as tabelas a cada início). Use o script
   [`backend/circula-book/criar-banco.sql`](backend/circula-book/criar-banco.sql), como superusuário:
   - **no SQL Shell (psql)** do PostgreSQL, conectado como `postgres`:
     `\i 'C:/caminho/do/repositorio/backend/circula-book/criar-banco.sql'` (caminho completo, entre aspas, com `/`);
   - ou **no Query Tool do pgAdmin**, conectado ao banco `postgres`, colando o script e executando
     **um comando por vez** (selecionar a linha + F5). Executar tudo junto dá o erro
     *"CREATE DATABASE cannot run inside a transaction block"* e nada é gravado.

   ```sql
   CREATE USER circula_user WITH PASSWORD 'circula_senha_123';
   CREATE DATABASE circula_book_db OWNER circula_user ENCODING 'UTF8';
   GRANT ALL PRIVILEGES ON DATABASE circula_book_db TO circula_user;
   ```

   Também dá para criar pela interface do pgAdmin (ver o README).
3. **Configuração** em `backend/circula-book/src/main/resources/application.properties`:

   | Propriedade | Padrão | Variável de ambiente |
   | --- | --- | --- |
   | `spring.datasource.url` | `jdbc:postgresql://localhost:5432/circula_book_db` | `DB_URL` |
   | `spring.datasource.username` | `circula_user` | `DB_USER` |
   | `spring.datasource.password` | `circula_senha_123` | `DB_PASSWORD` |
   | `circulabook.jwt.secret` | segredo só de desenvolvimento | `JWT_SECRET` (mínimo de 32 caracteres) |
   | `circulabook.jwt.expiracao-horas` | `8` | — |

   Para usar outro segredo: `$env:JWT_SECRET="..."` (PowerShell) ou `export JWT_SECRET=...` (Bash)
   antes de subir o backend.
4. **Backend:**

   ```
   cd backend/circula-book
   mvn spring-boot:run          # http://localhost:8080
   ```

   **No Eclipse:** *File → Import → Maven → Existing Maven Projects* → pasta `backend/circula-book`.
   Depois, *Run As → Run Configurations… → Java Application* com a classe principal
   `com.circulabook.CirculaBookApplication` e o JRE 17 (na aba *Environment* dá para definir as
   variáveis da tabela acima). Alternativa: *Run As → Maven build* com o goal `spring-boot:run`.

   Com `spring.jpa.hibernate.ddl-auto=create`, o Hibernate recria as tabelas a cada início e, como
   `spring.jpa.defer-datasource-initialization=true` e `spring.sql.init.mode=always`, o `data.sql`
   é executado em seguida. Tudo o que foi criado em tempo de execução se perde ao reiniciar.
5. **Frontend:**

   ```
   cd frontend
   npm install
   npm run dev                  # http://localhost:5173 (proxy /api -> localhost:8080)
   npm run build                # checagem de tipos (tsc -b) + build
   npm run lint
   ```

O `CorsConfig` libera a origem `http://localhost:5173` para `/api/**`.

---

## 4. Estrutura de pastas

```
backend/circula-book/
  criar-banco.sql   cria o usuário e o banco do PostgreSQL
  src/main/
    java/com/circulabook/
      config/       SecurityConfig (JWT e perfis), CorsConfig, Ator (quem chama, lido do token)
      controller/   Auth, Livro, Categoria, Biblioteca, Reserva, Emprestimo, Exemplar, Usuario,
                    Conta, Transferencia, Notificacao
      service/      AuthService, LivroService, ReservaService, EmprestimoService, ContaService,
                    FilaEsperaService, EstadoExemplarService, ExemplarService,
                    RegrasTransferenciaService, TransferenciaService, NotificacaoService,
                    CatalogoService, RedeService
      repository/   Spring Data JPA (consultas derivadas)
      model/        Entidades JPA (Lombok) e StatusExemplar
      dto/          Payloads de requisição e resposta
    resources/      application.properties, data.sql (seed)
frontend/src/
  api/client.ts   cliente HTTP único (token, 401 -> login, qs(), datas, todasAsPaginas())
  auth/           AuthContext, RotaProtegida, TELA_INICIAL por perfil
  components/     Layout, Header (menu por perfil), Sino (notificações), TabelaPaginada,
                  ModalConfirmacao, ui.tsx
  pages/          Login, Cadastro, BuscaLivros, ResultadosBusca, DetalhesLivro, ReservarLivro,
                  MinhasReservas, MeusEmprestimos, RegistrarEmprestimo, RegistrarDevolucao,
                  CadastrarExemplar, TransferenciasBiblioteca, TransferenciasAdmin,
                  AdminCatalogo, AdminCategorias, AdminBibliotecas, AdminBibliotecarios
  App.tsx         rotas agrupadas por perfil
  types.ts        espelho do JSON do backend
```

---

## 5. Modelo de dados

| Tabela | Colunas principais | Relacionamentos |
| --- | --- | --- |
| `categoria` | `id`, `nome`, `descricao` | 1 categoria → N livros |
| `livro` | `id`, `titulo`, `autor`, `isbn` (único), `editora`, `ano_publicacao`, `sinopse`, `categoria_id` | N livros → 1 categoria (opcional) |
| `biblioteca` | `id`, `nome`, `endereco`, `email`, `telefone`, `ativa`, `criada_em` | — |
| `usuario` | `id`, `nome`, `email` (único), `senha_hash` (BCrypt), `tipo` (`COMUM`/`BIBLIOTECARIO`/`ADMIN`), `biblioteca_id`, `ativo`, `bloqueado_ate`, `criado_em` | N bibliotecários → 1 biblioteca (nulo para COMUM e ADMIN) |
| `exemplar` | `id`, `livro_id`, `biblioteca_id`, `status`, `estado_conservacao` (`NOVO`/`BOM`/`USADO`), `adicionado_em` | N exemplares → 1 livro; N → 1 biblioteca (muda na chegada de uma transferência) |
| `emprestimo` | `id`, `exemplar_id`, `usuario_id`, `biblioteca_id`, `data_emprestimo`, `data_prev_devolucao`, `data_devolucao`, `status` | N → 1 exemplar; N → 1 usuário; N → 1 biblioteca |
| `reserva` | `id`, `livro_id`, `usuario_id`, `biblioteca_fila_id`, `biblioteca_destino_id`, `exemplar_id`, `data_reserva`, `data_expiracao`, `status` | N → 1 livro; N → 1 usuário; N → 1 biblioteca da fila; N → 1 biblioteca de retirada (igual à da fila quando não há transferência); N → 0..1 exemplar (preenchido quando um exemplar é separado) |
| `solicitacao_transferencia` | `id`, `livro_id`, `exemplar_id`, `biblioteca_origem_id`, `biblioteca_destino_id`, `solicitante_id`, `aprovador_id`, `reserva_id`, `status`, `data_solicitacao`, `data_conclusao`, `observacoes`, `motivo_rejeicao` | N → 1 livro; N → 0..1 exemplar (nulo até ser vinculado); N → 1 origem; N → 1 destino; N → 1 solicitante; N → 0..1 aprovador; N → 0..1 reserva (nula na avulsa) |
| `notificacao` | `id`, `usuario_id`, `titulo`, `mensagem`, `tipo`, `lida`, `criada_em`, `link`, `referencia_id` | N → 1 usuário (destinatário) |

Não há Flyway: mudanças de schema são feitas nas entidades e no `data.sql`. O seed usa IDs
explícitos, datas relativas a `CURRENT_TIMESTAMP` e termina com `setval` das sequences. O seed não
traz transferências nem notificações; elas nascem do uso (e a rotina de vencimento cria os avisos
de atraso cerca de 30 segundos depois que o backend sobe).

---

## 6. Referência da API

Base `/api`. Todas as rotas, menos o login e o autocadastro, exigem `Authorization: Bearer <token>`.
Qualquer rota fora desta tabela é negada (`401` sem token, `403` com token).

| Método e rota | Perfil | Descrição |
| --- | --- | --- |
| `POST /auth/login` | público | `{email, senha}` → `{token, expiraEm, usuario}`; `401` se inválido, `403` se o usuário está inativo |
| `POST /auth/cadastro` | público | `{nome, email, senha}` → mesma resposta do login; sempre cria `COMUM` (`tipo`/`perfil` enviados são ignorados); `400` com e-mail repetido ou senha com menos de 6 caracteres |
| `GET /auth/me` | autenticado | Dados da sessão do token |
| `GET /livros/busca?termo&autor&isbn&categoriaId&anoDe&anoAte` | COMUM | Busca com filtros opcionais |
| `GET /livros/{id}` | COMUM | Detalhes + `disponibilidade` por biblioteca |
| `GET /livros` | BIBLIOTECARIO, ADMIN | Catálogo completo (cadastro de exemplares e tela Livros) |
| `POST /livros`, `PUT /livros/{id}` | ADMIN | `{titulo, autor, isbn, editora, anoPublicacao, categoriaId, sinopse}`; ISBN único |
| `GET /categorias` | COMUM, ADMIN | Categorias (filtro e atalhos da busca; formulário de livro) |
| `POST /categorias`, `PUT /categorias/{id}` | ADMIN | `{nome, descricao}`; nome único (sem diferenciar maiúsculas) |
| `GET /bibliotecas` | ADMIN | Bibliotecas ativas |
| `GET /bibliotecas/todas` | ADMIN | Todas, inclusive as inativas |
| `POST /bibliotecas`, `PUT /bibliotecas/{id}` | ADMIN | `{nome, endereco, email, telefone}` |
| `PATCH /bibliotecas/{id}/desativar`, `PATCH /bibliotecas/{id}/ativar` | ADMIN | Só muda `ativa`; acervo e registros não são alterados |
| `GET /usuarios/bibliotecarios` | ADMIN | Bibliotecários da rede |
| `POST /usuarios/bibliotecarios` | ADMIN | `{nome, email, senha, bibliotecaId}`; biblioteca ativa obrigatória; `tipo`/`perfil` diferente de `BIBLIOTECARIO` → `400` |
| `PATCH /usuarios/bibliotecarios/{id}/desativar`, `PATCH /usuarios/bibliotecarios/{id}/ativar` | ADMIN | Muda `ativo`; inativo não faz login e o token dele deixa de valer |
| `GET /exemplares` | ADMIN | Exemplares de toda a rede (transferência avulsa) |
| `GET /exemplares/biblioteca/{id}` | BIBLIOTECARIO | Acervo da própria biblioteca (`403` para outra) |
| `POST /exemplares` | BIBLIOTECARIO | `{livroId, conservacao (NOVO, BOM, USADO), quantidade (pelo menos 1)}`; cria na biblioteca do token (`403` se `bibliotecaId` for outra) e devolve a lista criada |
| `GET /reservas/posicao/{livroId}?bibliotecaId` | COMUM | Posição que o usuário ocuparia na fila |
| `GET /reservas/destinos?livroId&bibliotecaFilaId` | COMUM | Bibliotecas para "retirar em outra biblioteca": `[{bibliotecaId, nome, permitido, motivo}]`; `400` se a fila não é válida |
| `POST /reservas` | COMUM | `{livroId, bibliotecaFilaId, bibliotecaDestinoId}` (sem destino = retirada na fila); o usuário vem do token; destino diferente cria o pedido de transferência; devolve a reserva com `posicaoFila` |
| `GET /reservas/minhas` | COMUM | Reservas ativas do usuário do token: `{id, livroId, titulo, autor, bibliotecaFilaId, bibliotecaFila, bibliotecaRetiradaId, bibliotecaRetirada, posicao, status, dataReserva, retireAte, transferencia: {id, status, etapa, descricao} \| null}` |
| `PATCH /reservas/{id}/cancelar` | COMUM | Cancela a própria reserva ativa (`403` se for de outro usuário, `400` se já encerrada); cancela o pedido de transferência ainda não enviado |
| `GET /conta/emprestimos` | COMUM | Meus empréstimos: `{emprestimos: [...], total, limite, bloqueado, bloqueadoAte}` |
| `GET /usuarios/comuns` | BIBLIOTECARIO | Usuários COMUM, para localizar o leitor |
| `GET /emprestimos/situacao/{usuarioId}` | BIBLIOTECARIO | `{apto, motivo, emprestimosAtivos, limite, bloqueado, bloqueadoAte}` |
| `POST /emprestimos/registrar` | BIBLIOTECARIO | `{exemplarId, usuarioId}`; só exemplar da própria biblioteca (`403`) |
| `GET /emprestimos/ativos` | BIBLIOTECARIO | Empréstimos em aberto da própria biblioteca |
| `POST /emprestimos/devolver` | BIBLIOTECARIO | `{emprestimoId}`; só da própria biblioteca (`403`); devolve o exemplar com o status final (`DISPONIVEL`, `RESERVADO` ou `EM_TRANSFERENCIA`) |
| `GET /transferencias/pedidos-pendentes` | ADMIN | Pedidos `PENDENTE`, com exemplar retido ou não e a situação da RN15 |
| `PATCH /transferencias/{id}/aprovar` | ADMIN | Sem exemplar → `APROVADA`; com exemplar retido → `EM_TRANSITO`; `400` se a RN15/RN22 não permite ou se já foi processado |
| `PATCH /transferencias/{id}/rejeitar?motivo` | ADMIN | `REJEITADA`, guarda o motivo; a reserva continua na fila com retirada na origem |
| `POST /transferencias/avulsa` | ADMIN | `{exemplarIds, bibliotecaDestinoId, observacoes}`; tudo ou nada; cria as transferências já `EM_TRANSITO` |
| `GET /transferencias/acompanhamento?status&pagina&tamanho` | ADMIN | Todas as transferências, paginadas (`{itens, pagina, tamanho, totalItens, totalPaginas}`) |
| `GET /transferencias/destinos-avulsa` | ADMIN | Bibliotecas ativas, com o motivo das que não podem receber |
| `GET /transferencias/resumo` | ADMIN | Totais por situação |
| `GET /transferencias/biblioteca/a-receber` | BIBLIOTECARIO | Em trânsito para a biblioteca do token |
| `GET /transferencias/biblioteca/saindo` | BIBLIOTECARIO | Abertas saindo da biblioteca do token |
| `PATCH /transferencias/{id}/confirmar-chegada` | BIBLIOTECARIO | Só o bibliotecário do destino (`403` para outro); `CONCLUIDA`, e o exemplar passa a ser do destino |
| `GET /notificacoes?pagina&tamanho` | autenticado | Notificações do usuário do token, mais recentes primeiro (paginadas) |
| `GET /notificacoes/nao-lidas/contagem` | autenticado | `{naoLidas}` |
| `PATCH /notificacoes/{id}/lida` | autenticado | Marca uma como lida (`404` se for de outro usuário) |
| `PATCH /notificacoes/marcar-todas-lidas` | autenticado | `{marcadas}` |
| `POST /notificacoes/verificar-vencimentos` | ADMIN | Dispara na hora a rotina de "vence em breve"/"atrasado" (que já roda a cada minuto) |

---

## 7. Estados e regras

### 7.1 Exemplar (`StatusExemplar`)

| De | Para | Quando |
| --- | --- | --- |
| (novo) | `DISPONIVEL` / `RESERVADO` | Cadastro do exemplar (sem fila / separado para o 1º da fila) |
| `DISPONIVEL` | `EMPRESTADO` | Empréstimo |
| `DISPONIVEL` | `EM_TRANSFERENCIA` | Transferência avulsa |
| `EMPRESTADO` | `DISPONIVEL` | Devolução sem fila |
| `EMPRESTADO` | `EMPRESTADO_RESERVADO` | Alguém entrou na fila do título na biblioteca |
| `EMPRESTADO_RESERVADO` | `RESERVADO` | Devolução com fila: separado para o 1º |
| `EMPRESTADO_RESERVADO` | `EMPRESTADO` | A fila esvaziou |
| `RESERVADO` | `EMPRESTADO` / `EMPRESTADO_RESERVADO` | Retirada pelo reservante (sem / com fila restante) |
| `RESERVADO` | `DISPONIVEL` / `RESERVADO` | Reserva pronta expirou ou foi cancelada (fila vazia / passa ao próximo) |
| `RESERVADO` | `EM_TRANSFERENCIA` | Transferência de reserva aprovada com o exemplar já separado |
| `EM_TRANSFERENCIA` | `RESERVADO` | Chegada com reserva esperando |
| `EM_TRANSFERENCIA` | `DISPONIVEL` | Chegada sem reserva esperando (avulsa ou reserva cancelada) |

O despacho na devolução (`EMPRESTADO_RESERVADO → RESERVADO → EM_TRANSFERENCIA`) acontece na mesma
transação, então o exemplar não aparece como `RESERVADO` para quem consulta.

**Invariante da fila:** para cada (livro, biblioteca), todo exemplar emprestado fica
`EMPRESTADO_RESERVADO` se e somente se há reserva `PENDENTE` naquela fila; é ressincronizada ao
fim de toda operação que mexe em fila ou empréstimo. Todo `RESERVADO` está ligado a uma reserva
`DISPONIVEL` ou `AGUARDANDO_TRANSFERENCIA`, e todo `EM_TRANSFERENCIA` a uma transferência `EM_TRANSITO`.

### 7.2 Reserva

`PENDENTE` (na fila) → `AGUARDANDO_TRANSFERENCIA` (exemplar separado, esperando a aprovação ou a
viagem) → `DISPONIVEL` (pronta, 3 dias para retirar) → `RETIRADA` (virou empréstimo) ou
`EXPIRADA` (prazo vencido; o exemplar fica onde está). Sem transferência, vai de `PENDENTE` direto
a `DISPONIVEL`. As ativas podem virar `CANCELADA` pelo próprio usuário. Regras ao criar: só COMUM;
a biblioteca da fila precisa ter o título e nenhum exemplar `DISPONIVEL`; sem reserva ativa do
mesmo título; sem o título emprestado. Retirar em outra biblioteca exige que ela não tenha o
título e que RN15 e RN22 permitam.

### 7.3 Transferência

`PENDENTE` → `APROVADA` (sem exemplar = "aprovada, aguardando exemplar") → `EM_TRANSITO` →
`CONCLUIDA`. Também `REJEITADA` (pelo Admin) e `CANCELADA` (reserva cancelada antes do envio, ou
RN15 deixou de valer no despacho — nesse caso a reserva é atendida na origem). A avulsa nasce
`APROVADA` e vai na hora a `EM_TRANSITO`, sem reserva.

**RN15:** por par (origem, título), `total` = exemplares do título na origem (qualquer status) e
`abertas` = transferências em `PENDENTE`, `APROVADA` ou `EM_TRANSITO`. Uma nova só cabe se
`abertas + 1 ≤ total − 1`. É validada ao criar a reserva, ao aprovar, no despacho e na avulsa
(por grupo, `abertas + selecionados ≤ total − 1`). **RN22:** destino ativo e com bibliotecário ativo.

### 7.4 Empréstimo

`ATIVO`/`ATRASADO` → `DEVOLVIDO`. Prazo fixo de 14 dias; máximo de 3 simultâneos; nunca dois
exemplares do mesmo título; usuário com `bloqueado_ate` futuro não pega livros; exemplar
`RESERVADO` só sai para o dono de uma reserva `DISPONIVEL`. Na devolução, cada dia de atraso soma
2 dias de bloqueio (somados a um bloqueio ainda vigente).

---

## 8. Notificações

Cada notificação pertence a um usuário; eventos para "bibliotecários da biblioteca" ou "Admins"
geram uma linha por destinatário ativo. O `link` leva à tela relacionada. O frontend consulta a
contagem a cada 30 segundos e a cada troca de rota (`components/Sino.tsx`).

| Tipo | Destinatário | Disparo (service) |
| --- | --- | --- |
| `PEDIDO_APROVADO` | leitor | `TransferenciaService.aprovar` |
| `PEDIDO_REJEITADO` | leitor (com o motivo) | `TransferenciaService.rejeitar` |
| `EXEMPLAR_A_CAMINHO` | leitor | `FilaEsperaService.despachar` (transferência de reserva) |
| `RESERVA_PRONTA` | leitor | `FilaEsperaService.liberarParaRetirada` |
| `RETIRADA_NA_BIBLIOTECA` | bibliotecários da retirada | `FilaEsperaService.liberarParaRetirada` |
| `RESERVA_EXPIRADA` | leitor | `FilaEsperaService.expirarVencidas` |
| `BLOQUEIO` | leitor | `EmprestimoService.devolver` (com atraso) |
| `EMPRESTIMO_VENCE` / `EMPRESTIMO_ATRASADO` | leitor | `NotificacaoService.verificarVencimentos` (`@Scheduled`, uma vez por empréstimo) |
| `TRANSFERENCIA_A_CAMINHO` | bibliotecários do destino | `FilaEsperaService.despachar` |
| `SEPARADO_PARA_ENVIO` | bibliotecários da origem | `FilaEsperaService.despachar` |
| `NOVO_PEDIDO` | Admins | `TransferenciaService.criarPedidoDeReserva` |
| `EXEMPLAR_RETIDO` | Admins | `FilaEsperaService` (devolução antes da decisão do pedido) |
| `PEDIDO_CANCELADO_CAPACIDADE` | Admins | `FilaEsperaService` (RN15 falhou no despacho) |

---

## 9. Segurança

- **JWT HS256** (Spring Security stateless + OAuth2 Resource Server). O login confere a senha com
  BCrypt e emite um token de 8 horas com `sub` = id do usuário, `perfil` e, para bibliotecários,
  `bibliotecaId`.
- O token só é aceito se a assinatura e a validade conferem e o usuário ainda existe na base e
  está ativo (desativar um bibliotecário derruba a sessão dele na hora).
- O autocadastro (`/auth/cadastro`) é público e só cria `COMUM`; bibliotecários são criados pelo
  ADMIN, e o ADMIN existe apenas no seed.
- O claim `perfil` vira a role (`ROLE_COMUM`, `ROLE_BIBLIOTECARIO`, `ROLE_ADMIN`), aplicada por rota no
  `SecurityConfig` (seção 6). O ator vem sempre do token (`Ator.de(jwt)`), nunca de parâmetros:
  reserva, cancelamento, Meus empréstimos e notificações usam o id do token, e o bibliotecário fica
  restrito à sua biblioteca nos controllers (cadastro de exemplares, empréstimo, devolução e
  confirmação de chegada só no destino).
- Respostas: `401` "Sessão inválida ou expirada. Faça login novamente." e `403` "Acesso negado
  para o seu perfil.". O frontend limpa a sessão e volta ao `/login` ao receber `401`.
- `JWT_SECRET` vem do ambiente; o valor padrão do `application.properties` é só para desenvolvimento.

---

## 10. Diagramas recomendados

Indicações do que desenhar (os diagramas não fazem parte deste repositório):

1. **Diagrama de implantação** — três nós: navegador com o frontend React (servido pelo Vite na
   porta 5173), backend Spring Boot (porta 8080) e PostgreSQL (porta 5432). Deve mostrar o proxy
   `/api` do Vite para o backend, o protocolo HTTP/JSON com JWT no header `Authorization` e a
   conexão JDBC do backend com o banco.
2. **Modelo lógico do banco** — as nove tabelas da seção 5 com chaves primárias, colunas-chave e
   chaves estrangeiras, e as cardinalidades: categoria 1–N livro; livro 1–N exemplar;
   biblioteca 1–N exemplar; biblioteca 1–N usuário (só bibliotecários, 0..1 do lado do usuário,
   nulo para COMUM e ADMIN); usuário 1–N empréstimo; exemplar 1–N empréstimo; biblioteca 1–N
   empréstimo; usuário 1–N reserva; livro 1–N reserva; biblioteca 1–N reserva (fila e retirada);
   exemplar 0..1–N reserva; reserva 0..1–N transferência; livro, bibliotecas (origem e destino) e
   usuários (solicitante e aprovador) 1–N transferência; usuário 1–N notificação.
3. **Diagrama de sequência da transferência por reserva** — participantes: Usuário, Admin,
   Bibliotecário da origem, Bibliotecário do destino, Frontend, `ReservaService`,
   `TransferenciaService`, `EmprestimoService`, `FilaEsperaService`, `EstadoExemplarService`,
   `NotificacaoService` e banco. Deve mostrar: a reserva com retirada em outra biblioteca criando o
   pedido `PENDENTE`; a aprovação (`APROVADA`, aguardando exemplar); a devolução chamando
   `FilaEsperaService.liberar` na mesma transação e despachando o exemplar (`EM_TRANSFERENCIA`,
   pedido `EM_TRANSITO`, reserva `AGUARDANDO_TRANSFERENCIA`); a confirmação de chegada (exemplar
   `RESERVADO` no destino, reserva `DISPONIVEL` com 3 dias); o empréstimo encerrando a reserva como
   `RETIRADA`; e as notificações de cada etapa.
4. **Diagrama de estados do exemplar** — a tabela da seção 7.1.
