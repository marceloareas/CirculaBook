# Circula Book 📚

Sistema de Gestão de Rede de Bibliotecas Comunitárias desenvolvido como
projeto da disciplina de Projeto e Construção de Sistemas — CEFET/RJ 2026.2.

## Sobre esta versão

Esta é a **versão reduzida** do Circula Book, preparada para avaliação. Ela contém
apenas estes fluxos:

1. **Login** e **autocadastro** de usuários comuns na tela de login;
2. **Busca de livros** em todo o acervo da rede;
3. **Detalhes do livro**, com a disponibilidade em cada biblioteca;
4. **Reserva** (fila de espera por biblioteca), com retirada na própria biblioteca ou em outra que não tenha o título;
5. **Minhas reservas**, onde o usuário acompanha a fila e a transferência e cancela as próprias reservas;
6. **Meus empréstimos**, com os prazos, os atrasos e o bloqueio do usuário;
7. **Empréstimo** registrado pelo bibliotecário;
8. **Devolução** registrada pelo bibliotecário, que atende automaticamente o 1º da fila (ou envia o exemplar em transferência);
9. **Cadastro de exemplares** pelo bibliotecário, na própria biblioteca;
10. **Transferências** entre bibliotecas: pedidas na reserva e aprovadas ou rejeitadas pelo administrador, ou avulsas, criadas pelo administrador; a chegada é confirmada pelo bibliotecário do destino;
11. **Cadastros do administrador**: livros, categorias, bibliotecas e bibliotecários;
12. **Notificações** no sino do cabeçalho, para todos os perfis.

## Documentação

- [Manual do Usuário](MANUAL_DO_USUARIO.md): como usar cada tela, regras, notificações e passo a passo com o seed.
- [Manual do Desenvolvedor](MANUAL_DO_DESENVOLVEDOR.md): arquitetura, instalação, modelo de dados, estados e API.

## Perfis de usuário

| Perfil            | O que faz                                                                                                                                                                                                    |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Usuário comum** | Cria a própria conta, busca livros, vê os detalhes, reserva quando não há exemplar livre (podendo pedir retirada em outra biblioteca), acompanha e cancela as próprias reservas e vê os próprios empréstimos |
| **Bibliotecário** | Registra empréstimos e devoluções, cadastra exemplares e confirma a chegada das transferências na própria biblioteca                                                                                         |
| **Administrador** | Aprova ou rejeita os pedidos de transferência e cria transferências avulsas; cadastra e edita livros, categorias e bibliotecas; cadastra, desativa e reativa bibliotecários                                  |

Todos os perfis recebem **notificações** dos eventos que os envolvem (reserva pronta, livro a caminho, novo pedido de transferência, atraso etc.).

## Tecnologias utilizadas

- **Backend**: Java 17 + Spring Boot 4.1 (Spring Security com JWT, Spring Data JPA)
- **Banco de dados**: PostgreSQL
- **Frontend**: React 19 com TypeScript e Vite (Tailwind CSS, React Router)
- **Build**: Maven (backend) e npm (frontend)

## Pré-requisitos

- Java 17 ou superior
- Maven 3.6.3 ou superior
- PostgreSQL 15 ou superior
- Node.js 20.19+ com npm

## Configuração do banco

O backend espera um PostgreSQL local (porta 5432) com o banco `circula_book_db` e o usuário
`circula_user` (senha `circula_senha_123`), dono do banco. Escolha uma das opções:

**Opção 1 — script SQL** ([`backend/circula-book/criar-banco.sql`](backend/circula-book/criar-banco.sql)),
executado uma vez como superusuário (ex.: `postgres`). Ele pode ser rodado de duas formas:

#### a) No SQL Shell (psql) do PostgreSQL

1. Abra o **SQL Shell (psql)**, instalado junto com o PostgreSQL (no Windows, pelo menu Iniciar).
2. Tecle **Enter** para aceitar os padrões de _Server_ (`localhost`), _Database_ (`postgres`),
   _Port_ (`5432`) e _Username_ (`postgres`) e digite a senha do usuário `postgres`.
3. Execute o script com o comando `\i` e o caminho completo do arquivo, entre aspas e com barras `/`:

```
\i 'C:/caminho/do/repositorio/backend/circula-book/criar-banco.sql'
```

A saída deve ser `CREATE ROLE`, `CREATE DATABASE` e `GRANT`.

#### b) No Query Tool do pgAdmin

Conectado ao banco `postgres`, abra o **Query Tool** e cole o script abaixo. Execute **um comando
por vez**, na ordem: selecione a linha e tecle **F5** (o pgAdmin executa só o trecho selecionado).

```sql
CREATE USER circula_user WITH PASSWORD 'circula_senha_123';
CREATE DATABASE circula_book_db OWNER circula_user ENCODING 'UTF8';
GRANT ALL PRIVILEGES ON DATABASE circula_book_db TO circula_user;
```

> Executar tudo de uma vez dá o erro _"CREATE DATABASE cannot run inside a transaction block"_:
> o Query Tool envia os comandos juntos, numa única transação, e o PostgreSQL não cria banco dentro
> de transação. Nesse caso nada é gravado (nem o usuário); basta executar um comando por vez.

**Opção 2 — pela interface do pgAdmin (sem script):**

1. Em **Login/Group Roles**, crie o usuário `circula_user` com a senha `circula_senha_123` e a permissão **Can login?**.
2. Em **Databases**, crie o banco `circula_book_db` com **Owner** `circula_user`.

As tabelas não precisam ser criadas: o backend as cria e carrega os dados de demonstração a cada início.

## Como rodar

```
cd backend/circula-book && mvn spring-boot:run     # http://localhost:8080
cd frontend && npm install && npm run dev          # http://localhost:5173
```

No Eclipse, o backend pode ser importado em _File → Import → Maven → Existing Maven Projects_
(pasta `backend/circula-book`) e executado como _Java Application_ com a classe principal
`com.circulabook.CirculaBookApplication` (Java 17).

O backend recria o banco a cada início e carrega o seed de demonstração (`data.sql`). Tudo o que for feito pela interface se perde ao reiniciar.

## Credenciais de demonstração

Senha de todos: `senha123`.

| Perfil        | Nome                                         | E-mail                                    |
| ------------- | -------------------------------------------- | ----------------------------------------- |
| Administrador | Admin                                        | `admin@circulabook.com`                   |
| Bibliotecário | Bibliotecário Central                        | `bibliotecariocentral@circulabook.com`    |
| Bibliotecário | Bibliotecário Vila Isabel                    | `bibliotecariovilaisabel@circulabook.com` |
| Usuário       | Usuário 1 (sem nenhum registro)              | `usuario1@circulabook.com`                |
| Usuário       | Usuário 2 (3 empréstimos, 1 atrasado)        | `usuario2@circulabook.com`                |
| Usuário       | Usuário 3 (reserva pronta e reserva na fila) | `usuario3@circulabook.com`                |

## Equipe

| Nome            | Matrícula  |
| --------------- | ---------- |
| João Kongevold  | 2311996BCC |
| Milena Soares   | 2312314BCC |
| Otavio Medeiros | 2417852BCC |
| Sarah Campos    | 2311893BCC |

## Repositório

https://github.com/marceloareas/CirculaBook
