-- ============================================================================
-- Circula Book — criação do banco e do usuário exigidos pelo application.properties
--
-- Execute UMA vez, conectado ao PostgreSQL como superusuário (ex.: postgres):
--   no SQL Shell (psql):  \i 'C:/caminho/do/repositorio/backend/circula-book/criar-banco.sql'
--   ou cole no Query Tool do pgAdmin (banco "postgres") e execute UM COMANDO POR VEZ
--   (selecione a linha + F5): tudo junto dá "CREATE DATABASE cannot run inside a transaction block".
-- ============================================================================

CREATE USER circula_user WITH PASSWORD 'circula_senha_123';
CREATE DATABASE circula_book_db OWNER circula_user ENCODING 'UTF8';
GRANT ALL PRIVILEGES ON DATABASE circula_book_db TO circula_user;
