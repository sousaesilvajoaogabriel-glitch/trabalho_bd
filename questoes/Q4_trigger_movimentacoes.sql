-- =====================================================================
-- Atividade-04 · Questão 4 (2,0) – Trigger trg_mov_bi (BEFORE INSERT)
-- Aluno(s): João Gabriel
-- =====================================================================
-- Crie o trigger trg_mov_bi, que dispara ANTES de cada INSERT em
-- movimentacoes e arruma/valida a linha que vai entrar (NEW):
--
--   1. tipo em minúsculo e sem espaços nas pontas: LOWER(TRIM(NEW.tipo));
--   2. o tipo só pode ser 'credito' ou 'debito'  -> senão SIGNAL 'Tipo inválido';
--   3. o valor precisa ser maior que zero         -> senão SIGNAL 'Valor inválido';
--   4. se a descrição vier vazia ou NULL, grave 'Sem descrição'.
--
-- Lembre: no BEFORE INSERT dá para mudar a linha com SET NEW.coluna = ...
-- =====================================================================
USE DBatividade4;

-- --------------------------- SUA RESPOSTA ----------------------------
DROP TRIGGER IF EXISTS trg_mov_bi;
DELIMITER $$
CREATE TRIGGER trg_mov_bi
BEFORE INSERT ON movimentacoes
FOR EACH ROW
BEGIN

  -- 1. tipo em minúsculo e sem espaços nas pontas
  SET NEW.tipo = LOWER(TRIM(NEW.tipo));

  -- 2. só aceita credito ou debito
  IF NEW.tipo IS NULL OR NEW.tipo NOT IN ('credito', 'debito') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo inválido';
  END IF;

  -- 3. o valor precisa ser maior que zero
  IF NEW.valor IS NULL OR NEW.valor <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Valor inválido';
  END IF;

  -- 4. descrição vazia ou NULL vira 'Sem descrição'
  IF NEW.descricao IS NULL OR TRIM(NEW.descricao) = '' THEN
    SET NEW.descricao = 'Sem descrição';
  END IF;

END $$
DELIMITER ;

-- ------------------------------ TESTES -------------------------------
-- Antes, rode sql/02_voltar_dados_iniciais.sql. Depois, um por vez:
--
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, ' CREDITO ', 50, 'Bônus');
--   -- gravou com tipo 'credito'
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, 'debito', 20, '');
--   -- gravou com descricao 'Sem descrição'
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, 'pix', 10, 'Teste');
--   -- ERROR 1644 (45000): Tipo inválido
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, 'debito', 0, 'Teste');
--   -- ERROR 1644 (45000): Valor inválido
-- SELECT * FROM movimentacoes WHERE id_mov > 6;   -- só as 2 primeiras entraram
--
-- Pergunta: este trigger também vale quando a procedure sacar (Q1)
-- grava uma movimentação? Por quê?
-- Resposta: Sim. O trigger dispara em todo INSERT na tabela movimentacoes, não importa
--           de onde ele venha. O INSERT feito dentro da procedure sacar passa por ele também.

-- ------------------------- RESULTADO OBTIDO --------------------------
-- Cole aqui (como comentário) o que o MySQL mostrou nos testes,
-- ou salve um print em evidencias/Q4.png
--
-- RESULTADO COLADO DO TERMINAL (mysql 5.7, cliente de linha de comando)
-- --------------
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, ' CREDITO ', 50, 'Bônus')
-- --------------
--
-- Query OK, 1 row affected (0.00 sec)
--
-- --------------
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, 'debito', 20, '')
-- --------------
--
-- Query OK, 1 row affected (0.00 sec)
--
-- --------------
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, 'pix', 10, 'Teste')
-- --------------
-- ERROR 1644 (45000): Tipo inválido
--
-- --------------
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, 'debito', 0, 'Teste')
-- --------------
-- ERROR 1644 (45000): Valor inválido
--
-- --------------
-- SELECT * FROM movimentacoes WHERE id_mov > 6
-- --------------
--
-- +--------+----------+---------+-------+-----------------+---------------------+
-- | id_mov | id_conta | tipo    | valor | descricao       | data_hora           |
-- +--------+----------+---------+-------+-----------------+---------------------+
-- |      7 |        1 | credito | 50.00 | Bônus           | 2026-11-26 17:20:50 |
-- |      8 |        1 | debito  | 20.00 | Sem descrição   | 2026-11-26 17:20:50 |
-- +--------+----------+---------+-------+-----------------+---------------------+
-- 2 rows in set (0.00 sec)
