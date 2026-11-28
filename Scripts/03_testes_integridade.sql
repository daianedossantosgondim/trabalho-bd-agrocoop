-- =====================================================================
-- TRABALHO TÉCNICO DE BANCO DE DADOS - UNIPAM
-- Sistema: AgroCoop - Gestão de Cooperativa Agrícola
-- Aluna: Daiane dos Santos Gondim - RA 26002311
-- Arquivo: 03_testes_integridade.sql
-- Descrição: testes que validam chaves estrangeiras, UNIQUE, CHECK e as
--            regras de negócio implementadas por triggers e procedures.
--            Cada teste traz o RESULTADO ESPERADO em comentário.
--
-- COMO EXECUTAR: como vários testes PROPOSITALMENTE geram erro, rode com
--   a opção de continuar após erros:
--     mysql -u root --force agrocoop < 03_testes_integridade.sql
--   (no MySQL Workbench: menu Query > desmarcar "Stop Script Execution on Errors")
-- Os testes que deveriam funcionar são feitos dentro de transações com
-- ROLLBACK, para não alterar os dados de teste do banco.
-- =====================================================================

USE agrocoop;

-- ---------------------------------------------------------------------
-- PARTE 1 - CHAVES ESTRANGEIRAS (FK)
-- ---------------------------------------------------------------------

-- T01: município com estado inexistente (id_estado = 99)
-- ESPERADO: ERRO 1452 - Cannot add or update a child row (fk_municipio_estado)
INSERT INTO municipio (nome, id_estado) VALUES ('Cidade Fantasma', 99);

-- T02: recebimento de um cooperado inexistente (id_cooperado = 999)
-- ESPERADO: ERRO 1452 (fk_receb_cooperado)
INSERT INTO recebimento (id_cooperado, id_armazem, id_cultura, id_safra, data_hora, peso_kg)
VALUES (999, 1, 1, 3, '2026-04-01 08:00:00', 10000);

-- T03: item de pedido apontando para insumo inexistente
-- ESPERADO: ERRO 1452 (fk_item_insumo)
INSERT INTO item_pedido (id_pedido, id_insumo, quantidade, preco_unitario) VALUES (1, 500, 1, 10);

-- T04: excluir um estado que possui municípios vinculados
-- ESPERADO: ERRO 1451 - Cannot delete or update a parent row (integridade referencial preservada)
DELETE FROM estado WHERE sigla = 'MG';

-- ---------------------------------------------------------------------
-- PARTE 2 - RESTRIÇÕES UNIQUE
-- ---------------------------------------------------------------------

-- T05: cooperado com e-mail já cadastrado (RN01)
-- ESPERADO: ERRO 1062 - Duplicate entry ... for key 'uq_cooperado_email'
INSERT INTO cooperado (nome, cpf, email, data_nascimento, data_adesao, id_municipio)
SELECT 'Teste Duplicado', '000.000.000-00', email, '1990-01-01', '2020-01-01', 1
  FROM cooperado WHERE id_cooperado = 1;

-- T06: cooperado com CPF já cadastrado (RN01)
-- ESPERADO: ERRO 1062 (uq_cooperado_cpf)
INSERT INTO cooperado (nome, cpf, email, data_nascimento, data_adesao, id_municipio)
SELECT 'Teste CPF', cpf, 'novo.email@teste.com', '1990-01-01', '2020-01-01', 1
  FROM cooperado WHERE id_cooperado = 2;

-- T07: segundo pagamento para o mesmo recebimento (RN13 - sem pagamento em duplicidade)
-- ESPERADO: ERRO 1062 (uq_pagamento_recebimento)
INSERT INTO pagamento (id_recebimento, data_pagamento, valor) VALUES (1, '2026-01-01', 100);

-- T08: dois talhões com a mesma identificação na mesma propriedade
-- ESPERADO: ERRO 1062 (uq_talhao)
INSERT INTO talhao (id_propriedade, identificacao, area_ha, tipo_solo) VALUES (1, 'T01', 1, 'MISTO');

-- ---------------------------------------------------------------------
-- PARTE 3 - RESTRIÇÕES CHECK
-- ---------------------------------------------------------------------

-- T09: propriedade com área negativa (RN02)
-- ESPERADO: ERRO 4025 (MariaDB) / 3819 (MySQL) - CHECK constraint 'ck_propriedade_area' failed
INSERT INTO propriedade (id_cooperado, nome, codigo_car, area_total_ha, id_municipio)
VALUES (1, 'Área Inválida', 'CAR-TESTE-01', -10, 1);

-- T10: análise de qualidade com umidade acima de 40%
-- ESPERADO: ERRO de CHECK 'ck_analise_umidade'
INSERT INTO analise_qualidade (id_recebimento, id_funcionario, umidade_pct, impureza_pct, classificacao)
VALUES (29, 5, 45, 1, 'TIPO 2');

-- T11: safra com ano final menor que o inicial
-- ESPERADO: ERRO de CHECK 'ck_safra_anos'
INSERT INTO safra (descricao, ano_inicio, ano_fim) VALUES ('2027/2026', 2027, 2026);

-- T12: tentar zerar o estoque abaixo de zero
-- ESPERADO: ERRO de CHECK 'ck_insumo_estoque' (RN08)
UPDATE insumo SET estoque = -1 WHERE id_insumo = 1;

-- T13: agendamento com data final antes da inicial
-- ESPERADO: ERRO de CHECK 'ck_agend_datas'
INSERT INTO agendamento_maquina (id_maquina, id_cooperado, id_propriedade, data_inicio, data_fim)
VALUES (2, 11, 11, '2026-05-02 10:00:00', '2026-05-01 10:00:00');

-- ---------------------------------------------------------------------
-- PARTE 4 - REGRAS DE NEGÓCIO (TRIGGERS E PROCEDURES)
-- ---------------------------------------------------------------------

-- T14 (RN03): cooperado SUSPENSO (id 14) tentando entregar produção
-- ESPERADO: ERRO 1644 - 'RN03: apenas cooperados ATIVOS podem entregar producao.'
INSERT INTO recebimento (id_cooperado, id_armazem, id_cultura, id_safra, data_hora, peso_kg)
VALUES (14, 1, 1, 3, '2026-04-01 08:00:00', 10000);

-- T15 (RN04): exceder a capacidade de um armazém
-- Cria um armazém pequeno (50 t), aceita 40 t e recusa mais 20 t.
-- ESPERADO: 1º INSERT OK; 2º INSERT ERRO 'RN04: capacidade do armazem excedida.'
START TRANSACTION;
INSERT INTO armazem (nome, id_municipio, capacidade_kg) VALUES ('Armazem Teste', 1, 50000);
SET @arm := LAST_INSERT_ID();
INSERT INTO recebimento (id_cooperado, id_armazem, id_cultura, id_safra, data_hora, peso_kg)
VALUES (1, @arm, 1, 3, '2026-04-02 08:00:00', 40000);
INSERT INTO recebimento (id_cooperado, id_armazem, id_cultura, id_safra, data_hora, peso_kg)
VALUES (1, @arm, 1, 3, '2026-04-02 09:00:00', 20000);
ROLLBACK;

-- T16 (RN05): talhão que faria a soma das áreas passar da área da propriedade
-- Propriedade 1 tem 100 ha e já possui 80 ha em talhões; 30 ha a mais excedem.
-- ESPERADO: ERRO 'RN05: area dos talhoes excede a area total da propriedade.'
INSERT INTO talhao (id_propriedade, identificacao, area_ha, tipo_solo) VALUES (1, 'T03', 30, 'MISTO');
-- Controle positivo: 15 ha cabem (80 + 15 <= 100). ESPERADO: OK (desfeito pelo ROLLBACK)
START TRANSACTION;
INSERT INTO talhao (id_propriedade, identificacao, area_ha, tipo_solo) VALUES (1, 'T03', 15, 'MISTO');
ROLLBACK;

-- T17 (RN06): colheita com data anterior ao plantio
-- ESPERADO: ERRO 'RN06: data da colheita anterior a data de plantio.'
INSERT INTO colheita (id_plantio, data_colheita, quantidade_kg) VALUES (1, '2020-01-01', 1000);

-- T18 (RN08): pedir mais insumo do que há em estoque
-- ESPERADO: ERRO 'RN08: estoque insuficiente para o insumo solicitado.'
INSERT INTO item_pedido (id_pedido, id_insumo, quantidade, preco_unitario) VALUES (13, 6, 99999, 320);

-- T19 (RN08): baixa automática de estoque
-- ESPERADO: o estoque do insumo 7 diminui exatamente 10 unidades
START TRANSACTION;
SELECT estoque AS estoque_antes FROM insumo WHERE id_insumo = 7;
INSERT INTO item_pedido (id_pedido, id_insumo, quantidade, preco_unitario) VALUES (13, 7, 10, 38.90);
SELECT estoque AS estoque_depois FROM insumo WHERE id_insumo = 7;
ROLLBACK;

-- T20 (RN09): agendar máquina para propriedade de outro cooperado
-- ESPERADO: ERRO 'RN09: a propriedade nao pertence ao cooperado.'
INSERT INTO agendamento_maquina (id_maquina, id_cooperado, id_propriedade, data_inicio, data_fim)
VALUES (2, 11, 1, '2026-05-01 07:00:00', '2026-05-01 17:00:00');

-- T21 (RN10): reservar máquina em período sobreposto (máquina 3 já reservada em 10-11/03/2026)
-- ESPERADO: ERRO 'RN10: maquina ja reservada neste periodo.'
INSERT INTO agendamento_maquina (id_maquina, id_cooperado, id_propriedade, data_inicio, data_fim)
VALUES (3, 11, 11, '2026-03-11 08:00:00', '2026-03-11 12:00:00');

-- T22 (RN11): quarto agendamento PENDENTE do mesmo cooperado
-- ESPERADO: três primeiros INSERTs OK; o quarto gera ERRO 'RN11: cooperado ja possui 3 agendamentos pendentes.'
START TRANSACTION;
INSERT INTO agendamento_maquina (id_maquina, id_cooperado, id_propriedade, data_inicio, data_fim)
VALUES (1, 11, 11, '2026-06-01 07:00:00', '2026-06-01 17:00:00');
INSERT INTO agendamento_maquina (id_maquina, id_cooperado, id_propriedade, data_inicio, data_fim)
VALUES (1, 11, 11, '2026-06-02 07:00:00', '2026-06-02 17:00:00');
INSERT INTO agendamento_maquina (id_maquina, id_cooperado, id_propriedade, data_inicio, data_fim)
VALUES (1, 11, 11, '2026-06-03 07:00:00', '2026-06-03 17:00:00');
INSERT INTO agendamento_maquina (id_maquina, id_cooperado, id_propriedade, data_inicio, data_fim)
VALUES (1, 11, 11, '2026-06-04 07:00:00', '2026-06-04 17:00:00');
ROLLBACK;

-- T23 (RN12): visita técnica feita por atendente de loja (funcionário 7)
-- ESPERADO: ERRO 'RN12: visita tecnica exige agronomo ou tecnico agricola ativo.'
INSERT INTO visita_tecnica (id_propriedade, id_funcionario, data_visita) VALUES (1, 7, '2026-02-01');

-- T24 (RN12): visita por técnico agrícola INATIVO (funcionário 9)
-- ESPERADO: ERRO 'RN12: ...'
INSERT INTO visita_tecnica (id_propriedade, id_funcionario, data_visita) VALUES (1, 9, '2026-02-01');

-- T25 (RN13): pagar recebimento classificado como FORA DE PADRAO (recebimento 7)
-- ESPERADO: ERRO 'RN13: recebimento fora de padrao nao pode ser pago.'
CALL sp_pagar_recebimento(7, 'PIX');

-- T26 (RN13): pagar recebimento sem análise de qualidade
-- ESPERADO: ERRO 'RN13: recebimento sem analise de qualidade.'
START TRANSACTION;
INSERT INTO recebimento (id_cooperado, id_armazem, id_cultura, id_safra, data_hora, peso_kg)
VALUES (2, 1, 1, 3, '2026-04-03 08:00:00', 15000);
CALL sp_pagar_recebimento(LAST_INSERT_ID(), 'PIX');
ROLLBACK;

-- T27 (RN13): pagamento válido calculado pela procedure (recebimento 29, sem pagamento ainda)
-- ESPERADO: 1 linha criada em pagamento, com valor já descontado por umidade/impureza
START TRANSACTION;
CALL sp_pagar_recebimento(29, 'PIX');
SELECT id_recebimento, valor, data_pagamento FROM pagamento WHERE id_recebimento = 29;
ROLLBACK;

-- T28 (AUDITORIA): o log deve conter um registro por recebimento e as mudanças de status
-- ESPERADO: 30 linhas de 'recebimento' e 2 linhas de 'cooperado'
SELECT tabela, operacao, COUNT(*) AS registros FROM log_auditoria GROUP BY tabela, operacao;

-- Fim dos testes de integridade
