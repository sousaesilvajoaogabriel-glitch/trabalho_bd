-- =====================================================================
-- Atividade-04 · Questão 1 (2,0) – Procedure sacar
-- Aluno(s): João Gabriel
-- =====================================================================
-- Crie a procedure  sacar(IN p_conta INT, IN p_valor DECIMAL(10,2))
-- que faz um saque na conta p_conta.
--
-- Antes de sacar, verifique (nesta ordem) e, se algo estiver errado,
-- pare com  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '...':
--   1. p_valor precisa ser maior que zero  -> 'Valor inválido'
--   2. a conta precisa existir              -> 'Conta não encontrada'
--   3. a conta precisa estar 'ATIVA'        -> 'Conta bloqueada'
--   4. o saldo precisa ser >= p_valor       -> 'Saldo insuficiente'
-- Se estiver tudo certo:
--   * diminua o saldo da conta (UPDATE);
--   * registre em movimentacoes: (p_conta, 'debito', p_valor, 'Saque').
--
-- Dica: guarde o saldo e o status numa variável:
--   SELECT saldo, status INTO v_saldo, v_status FROM contas WHERE ...;
--   Se a conta não existir, as variáveis ficam NULL.
-- =====================================================================
USE DBatividade4;

-- --------------------------- SUA RESPOSTA ----------------------------
DROP PROCEDURE IF EXISTS sacar;
DELIMITER $$
CREATE PROCEDURE sacar(IN p_conta INT, IN p_valor DECIMAL(10,2))
BEGIN
  DECLARE v_saldo  DECIMAL(10,2);
  DECLARE v_status VARCHAR(10);

  -- 1. o valor precisa ser maior que zero
  IF p_valor IS NULL OR p_valor <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Valor inválido';
  END IF;

  -- busca a conta; se ela não existir, as variáveis continuam NULL
  SELECT saldo, status INTO v_saldo, v_status
  FROM contas
  WHERE id_conta = p_conta;

  -- 2. a conta precisa existir
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Conta não encontrada';
  END IF;

  -- 3. a conta precisa estar ATIVA
  IF v_status <> 'ATIVA' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Conta bloqueada';
  END IF;

  -- 4. o saldo precisa ser suficiente
  IF v_saldo < p_valor THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente';
  END IF;

  -- tudo certo: diminui o saldo e registra o saque
  UPDATE contas SET saldo = saldo - p_valor WHERE id_conta = p_conta;

  INSERT INTO movimentacoes (id_conta, tipo, valor, descricao)
  VALUES (p_conta, 'debito', p_valor, 'Saque');

END $$
DELIMITER ;

-- ------------------------------ TESTES -------------------------------
-- Antes, rode sql/02_voltar_dados_iniciais.sql. Depois, um teste por vez:
--
-- CALL sacar(2, 150);
-- SELECT * FROM contas WHERE id_conta = 2;          -- Bruno: 350.00
-- SELECT * FROM movimentacoes WHERE id_conta = 2;   -- nova linha: debito 150.00 Saque
--
-- CALL sacar(1, 0);       -- ERROR 1644 (45000): Valor inválido
-- CALL sacar(9, 10);      -- ERROR 1644 (45000): Conta não encontrada
-- CALL sacar(5, 10);      -- ERROR 1644 (45000): Conta bloqueada
-- CALL sacar(3, 500);     -- ERROR 1644 (45000): Saldo insuficiente

-- ------------------------- RESULTADO OBTIDO --------------------------
-- Cole aqui (como comentário) o que o MySQL mostrou nos testes,
-- ou salve um print em evidencias/Q1.png
--
-- RESULTADO COLADO DO TERMINAL (mysql 5.7, cliente de linha de comando)
-- --------------
-- CALL sacar(2, 150)
-- --------------
--
-- Query OK, 1 row affected (0.00 sec)
--
-- --------------
-- SELECT * FROM contas WHERE id_conta = 2
-- --------------
--
-- +----------+---------+--------+--------+
-- | id_conta | titular | saldo  | status |
-- +----------+---------+--------+--------+
-- |        2 | Bruno   | 350.00 | ATIVA  |
-- +----------+---------+--------+--------+
-- 1 row in set (0.00 sec)
--
-- --------------
-- SELECT * FROM movimentacoes WHERE id_conta = 2
-- --------------
--
-- +--------+----------+---------+--------+-------------------+---------------------+
-- | id_mov | id_conta | tipo    | valor  | descricao         | data_hora           |
-- +--------+----------+---------+--------+-------------------+---------------------+
-- |      2 |        2 | credito | 600.00 | Depósito inicial  | 2026-11-02 09:10:00 |
-- |      3 |        2 | debito  | 100.00 | Saque             | 2026-11-05 14:30:00 |
-- |      7 |        2 | debito  | 150.00 | Saque             | 2026-11-26 17:20:47 |
-- +--------+----------+---------+--------+-------------------+---------------------+
-- 3 rows in set (0.00 sec)
--
-- --------------
-- CALL sacar(1, 0)
-- --------------
-- ERROR 1644 (45000): Valor inválido
--
-- --------------
-- CALL sacar(9, 10)
-- --------------
-- ERROR 1644 (45000): Conta não encontrada
--
-- --------------
-- CALL sacar(5, 10)
-- --------------
-- ERROR 1644 (45000): Conta bloqueada
--
-- --------------
-- CALL sacar(3, 500)
-- --------------
-- ERROR 1644 (45000): Saldo insuficiente
