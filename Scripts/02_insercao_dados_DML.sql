-- =====================================================================
-- TRABALHO TÉCNICO DE BANCO DE DADOS - UNIPAM
-- Sistema: AgroCoop - Gestão de Cooperativa Agrícola
-- Aluna: Daiane dos Santos Gondim - RA 26002311
-- Arquivo: 02_insercao_dados_DML.sql
-- Descrição: popula o banco com dados fictícios de teste (mais de 100
--            registros distribuídos nas 28 tabelas). Os dados respeitam
--            todas as restrições e regras de negócio (triggers).
-- Pré-requisito: executar antes o 01_criacao_banco_DDL.sql
-- =====================================================================

USE agrocoop;

-- Estados (UFs) onde a cooperativa atua ou possui fornecedores
INSERT INTO estado (sigla, nome) VALUES
  ('MG', 'Minas Gerais'),
  ('GO', 'Goiás'),
  ('SP', 'São Paulo');

-- Municípios da região de atuação e dos fornecedores
INSERT INTO municipio (nome, id_estado) VALUES
  ('Patos de Minas', 1),
  ('Presidente Olegário', 1),
  ('Lagoa Formosa', 1),
  ('Carmo do Paranaíba', 1),
  ('São Gotardo', 1),
  ('Rio Paranaíba', 1),
  ('Cristalina', 2),
  ('Uberlândia', 1),
  ('Campinas', 3),
  ('Ribeirão Preto', 3);

-- Cooperados (13 ativos, 1 suspenso e 1 desligado, para testar as regras de status)
INSERT INTO cooperado (nome, cpf, email, data_nascimento, data_adesao, status, id_municipio) VALUES
  ('José Carlos Ferreira', '057.637.642-30', 'jose.ferreira@email.com', '1960-01-01', '2010-01-10', 'ATIVO', 1),
  ('Maria Aparecida Souza', '456.264.527-23', 'maria.souza@email.com', '1962-02-04', '2011-06-10', 'ATIVO', 2),
  ('Antônio Marcos Oliveira', '135.239.898-90', 'antonio.oliveira@email.com', '1964-03-07', '2012-11-10', 'ATIVO', 3),
  ('Ana Paula Rodrigues', '174.887.976-62', 'ana.rodrigues@email.com', '1966-04-10', '2013-04-10', 'ATIVO', 4),
  ('João Batista Almeida', '764.716.831-33', 'joao.almeida@email.com', '1968-05-13', '2014-09-10', 'ATIVO', 5),
  ('Francisca Lima Costa', '814.946.969-43', 'francisca.costa@email.com', '1970-06-16', '2015-02-10', 'ATIVO', 6),
  ('Paulo Henrique Martins', '026.669.804-31', 'paulo.martins@email.com', '1972-07-19', '2016-07-10', 'ATIVO', 1),
  ('Luciana Alves Pereira', '138.890.514-69', 'luciana.pereira@email.com', '1974-08-22', '2017-12-10', 'ATIVO', 1),
  ('Sebastião Gomes Ribeiro', '596.224.966-49', 'sebastiao.ribeiro@email.com', '1976-09-25', '2018-05-10', 'ATIVO', 3),
  ('Juliana Cristina Barbosa', '380.266.985-89', 'juliana.barbosa@email.com', '1978-10-01', '2019-10-10', 'ATIVO', 2),
  ('Geraldo Magela Rocha', '568.842.197-93', 'geraldo.rocha@email.com', '1980-11-04', '2020-03-10', 'ATIVO', 4),
  ('Patrícia Fernandes Dias', '657.780.937-17', 'patricia.dias@email.com', '1982-12-07', '2021-08-10', 'ATIVO', 5),
  ('Marcos Vinícius Teixeira', '189.912.041-23', 'marcos.teixeira@email.com', '1984-01-10', '2022-01-10', 'ATIVO', 6),
  ('Rosângela Mendes Cardoso', '415.927.670-77', 'rosangela.cardoso@email.com', '1986-02-13', '2023-06-10', 'SUSPENSO', 1),
  ('Wellington Araújo Nunes', '564.515.113-50', 'wellington.nunes@email.com', '1988-03-16', '2010-11-10', 'DESLIGADO', 7);

-- Telefones dos cooperados (alguns possuem mais de um)
INSERT INTO telefone_cooperado (id_cooperado, numero, tipo) VALUES
  (1, '(34) 99489-2188', 'WHATSAPP'),
  (2, '(34) 99364-5503', 'WHATSAPP'),
  (3, '(34) 99187-7820', 'WHATSAPP'),
  (3, '(34) 3831-6849', 'FIXO'),
  (4, '(34) 98377-9623', 'WHATSAPP'),
  (5, '(34) 99125-5991', 'WHATSAPP'),
  (6, '(34) 99569-3344', 'WHATSAPP'),
  (6, '(34) 3896-6808', 'FIXO'),
  (7, '(34) 99953-8751', 'WHATSAPP'),
  (8, '(34) 98618-6369', 'WHATSAPP'),
  (9, '(34) 99246-1566', 'WHATSAPP'),
  (9, '(34) 3889-4917', 'FIXO'),
  (10, '(34) 99322-8673', 'WHATSAPP'),
  (11, '(34) 98866-5409', 'WHATSAPP'),
  (12, '(34) 98684-6586', 'WHATSAPP'),
  (12, '(34) 3835-9404', 'FIXO'),
  (13, '(34) 99823-5273', 'WHATSAPP'),
  (14, '(34) 98108-2293', 'WHATSAPP'),
  (15, '(34) 98579-6176', 'WHATSAPP'),
  (15, '(34) 3824-4154', 'FIXO');

-- Integralizações de cota capital
INSERT INTO cota_capital (id_cooperado, data_integralizacao, valor) VALUES
  (1, '2010-01-10', 6500),
  (2, '2011-06-10', 8000),
  (3, '2012-11-10', 9500),
  (4, '2013-04-10', 11000),
  (5, '2014-09-10', 5000),
  (6, '2015-02-10', 6500),
  (7, '2016-07-10', 8000),
  (8, '2017-12-10', 9500),
  (9, '2018-05-10', 11000),
  (10, '2019-10-10', 5000),
  (11, '2020-03-10', 6500),
  (12, '2021-08-10', 8000),
  (13, '2022-01-10', 9500),
  (14, '2023-06-10', 11000),
  (15, '2010-11-10', 5000),
  (1, '2024-02-15', 2000),
  (3, '2024-04-15', 2000),
  (5, '2024-06-15', 2000),
  (7, '2024-08-15', 2000),
  (9, '2024-01-15', 2000),
  (11, '2024-03-15', 2000),
  (13, '2024-05-15', 2000);

-- Propriedades rurais (uma por cooperado)
INSERT INTO propriedade (id_cooperado, nome, codigo_car, area_total_ha, id_municipio) VALUES
  (1, 'Fazenda Boa Vista', 'MG-310152763-AB01', 100, 1),
  (2, 'Sítio Santa Luzia', 'MG-310258872-AB02', 120, 2),
  (3, 'Fazenda Água Limpa', 'MG-310343789-AB03', 140, 3),
  (4, 'Fazenda São José', 'MG-310458669-AB04', 160, 4),
  (5, 'Sítio Recanto Verde', 'MG-310580754-AB05', 180, 5),
  (6, 'Fazenda Três Barras', 'MG-310699046-AB06', 200, 6),
  (7, 'Fazenda Bela Aurora', 'MG-310767791-AB07', 220, 1),
  (8, 'Sítio Capão Alto', 'MG-310851778-AB08', 240, 1),
  (9, 'Fazenda Serra Negra', 'MG-310922377-AB09', 260, 3),
  (10, 'Fazenda Paraíso', 'MG-311021267-AB10', 280, 2),
  (11, 'Sítio Córrego Fundo', 'MG-311156510-AB11', 300, 4),
  (12, 'Fazenda Santa Rita', 'MG-311255670-AB12', 320, 5),
  (13, 'Fazenda Mata Seca', 'MG-311369816-AB13', 340, 6),
  (14, 'Sítio Bom Jardim', 'MG-311460273-AB14', 360, 1),
  (15, 'Fazenda Vereda Grande', 'MG-311522190-AB15', 380, 7);

-- Talhões (2 por propriedade, somando 80% da área total - respeita a RN05)
INSERT INTO talhao (id_propriedade, identificacao, area_ha, tipo_solo) VALUES
  (1, 'T01', 45.0, 'ARENOSO'),
  (1, 'T02', 35.0, 'MISTO'),
  (2, 'T01', 54.0, 'MISTO'),
  (2, 'T02', 42.0, 'LATOSSOLO'),
  (3, 'T01', 63.0, 'LATOSSOLO'),
  (3, 'T02', 49.0, 'ARGILOSO'),
  (4, 'T01', 72.0, 'ARGILOSO'),
  (4, 'T02', 56.0, 'ARENOSO'),
  (5, 'T01', 81.0, 'ARENOSO'),
  (5, 'T02', 63.0, 'MISTO'),
  (6, 'T01', 90.0, 'MISTO'),
  (6, 'T02', 70.0, 'LATOSSOLO'),
  (7, 'T01', 99.0, 'LATOSSOLO'),
  (7, 'T02', 77.0, 'ARGILOSO'),
  (8, 'T01', 108.0, 'ARGILOSO'),
  (8, 'T02', 84.0, 'ARENOSO'),
  (9, 'T01', 117.0, 'ARENOSO'),
  (9, 'T02', 91.0, 'MISTO'),
  (10, 'T01', 126.0, 'MISTO'),
  (10, 'T02', 98.0, 'LATOSSOLO'),
  (11, 'T01', 135.0, 'LATOSSOLO'),
  (11, 'T02', 105.0, 'ARGILOSO'),
  (12, 'T01', 144.0, 'ARGILOSO'),
  (12, 'T02', 112.0, 'ARENOSO'),
  (13, 'T01', 153.0, 'ARENOSO'),
  (13, 'T02', 119.0, 'MISTO'),
  (14, 'T01', 162.0, 'MISTO'),
  (14, 'T02', 126.0, 'LATOSSOLO'),
  (15, 'T01', 171.0, 'LATOSSOLO'),
  (15, 'T02', 133.0, 'ARGILOSO');

-- Culturas trabalhadas e umidade padrão de recebimento
INSERT INTO cultura (nome, umidade_padrao) VALUES
  ('Milho', 14.0),
  ('Soja', 14.0),
  ('Café', 12.5),
  ('Feijão', 14.0),
  ('Sorgo', 13.0),
  ('Trigo', 13.0);

-- Safras agrícolas
INSERT INTO safra (descricao, ano_inicio, ano_fim) VALUES
  ('2023/2024', 2023, 2024),
  ('2024/2025', 2024, 2025),
  ('2025/2026', 2025, 2026);

-- Plantios realizados nos talhões
INSERT INTO plantio (id_talhao, id_cultura, id_safra, data_plantio, data_colheita_prevista) VALUES
  (1, 2, 2, '2024-10-06', '2025-03-06'),
  (2, 3, 2, '2024-10-07', '2025-03-07'),
  (3, 4, 3, '2025-10-08', '2026-03-08'),
  (4, 1, 2, '2024-10-09', '2025-03-09'),
  (5, 2, 2, '2024-10-10', '2025-03-10'),
  (6, 1, 3, '2025-10-11', '2026-03-11'),
  (7, 2, 2, '2024-10-12', '2025-03-12'),
  (8, 3, 2, '2024-10-13', '2025-03-13'),
  (9, 4, 3, '2025-10-14', '2026-03-14'),
  (10, 1, 2, '2024-10-15', '2025-03-15'),
  (11, 2, 2, '2024-10-16', '2025-03-16'),
  (12, 1, 3, '2025-10-17', '2026-03-17'),
  (13, 2, 2, '2024-10-18', '2025-03-18'),
  (14, 3, 2, '2024-10-19', '2025-03-19'),
  (15, 4, 3, '2025-10-20', '2026-03-20'),
  (16, 1, 2, '2024-10-21', '2025-03-21'),
  (17, 2, 2, '2024-10-22', '2025-03-22'),
  (18, 1, 3, '2025-10-23', '2026-03-23'),
  (19, 2, 2, '2024-10-24', '2025-03-24'),
  (20, 3, 2, '2024-10-05', '2025-03-05'),
  (21, 4, 3, '2025-10-06', '2026-03-06'),
  (22, 1, 2, '2024-10-07', '2025-03-07'),
  (23, 2, 2, '2024-10-08', '2025-03-08'),
  (24, 1, 3, '2025-10-09', '2026-03-09'),
  (25, 2, 2, '2024-10-10', '2025-03-10'),
  (26, 3, 2, '2024-10-11', '2025-03-11'),
  (27, 4, 3, '2025-10-12', '2026-03-12'),
  (28, 1, 2, '2024-10-13', '2025-03-13'),
  (29, 2, 2, '2024-10-14', '2025-03-14'),
  (30, 1, 3, '2025-10-15', '2026-03-15');

-- Colheitas registradas (produção real)
INSERT INTO colheita (id_plantio, data_colheita, quantidade_kg) VALUES
  (1, '2025-04-06', 174443.55),
  (2, '2025-04-07', 67706.55),
  (3, '2026-04-08', 82554.98),
  (4, '2025-04-09', 237398.95),
  (5, '2025-04-10', 237196.05),
  (6, '2026-04-11', 316904.38),
  (7, '2025-04-12', 254282.1),
  (8, '2025-04-13', 106317.31),
  (9, '2026-04-14', 133483.6),
  (10, '2025-04-15', 420237.57),
  (11, '2025-04-16', 290293.6),
  (12, '2026-04-17', 484984.29),
  (13, '2025-04-18', 356677.97),
  (14, '2025-04-19', 151362.19),
  (15, '2026-04-20', 140071.6),
  (16, '2025-04-21', 591561.68),
  (17, '2025-04-22', 385323.67),
  (18, '2026-04-23', 573053.66),
  (19, '2025-04-24', 389963.07),
  (20, '2025-04-05', 182391.25),
  (21, '2026-04-06', 182137.01),
  (22, '2025-04-07', 658341.81);

-- Cargos dos funcionários (nomes sem acento para padronizar comparações nas triggers)
INSERT INTO cargo (nome, salario_base) VALUES
  ('Engenheiro Agronomo', 9500),
  ('Tecnico Agricola', 4800),
  ('Classificador de Graos', 3600),
  ('Atendente de Loja', 2400),
  ('Gerente Administrativo', 8200);

-- Funcionários (o último está inativo, para testar a RN12)
INSERT INTO funcionario (nome, cpf, email, id_cargo, data_admissao, ativo) VALUES
  ('Ricardo Tavares Lopes', '279.570.439-66', 'ricardo.lopes@agrocoop.coop.br', 1, '2015-02-01', 1),
  ('Camila Prado Moreira', '086.484.550-00', 'camila.moreira@agrocoop.coop.br', 1, '2019-08-12', 1),
  ('Diego Rezende Silva', '299.748.997-54', 'diego.silva@agrocoop.coop.br', 2, '2017-03-20', 1),
  ('Fernanda Couto Reis', '305.413.855-30', 'fernanda.reis@agrocoop.coop.br', 2, '2021-06-01', 1),
  ('Leandro Pires Campos', '531.878.890-10', 'leandro.campos@agrocoop.coop.br', 3, '2016-01-11', 1),
  ('Aline Batista Furtado', '056.226.125-97', 'aline.furtado@agrocoop.coop.br', 3, '2022-09-05', 1),
  ('Rafael Nogueira Melo', '903.129.200-86', 'rafael.melo@agrocoop.coop.br', 4, '2020-04-15', 1),
  ('Sandra Vieira Antunes', '640.608.128-54', 'sandra.antunes@agrocoop.coop.br', 5, '2012-07-01', 1),
  ('Otávio Brandão Cunha', '832.483.859-68', 'otavio.cunha@agrocoop.coop.br', 2, '2014-05-10', 0);

-- Armazéns da cooperativa
INSERT INTO armazem (nome, id_municipio, capacidade_kg) VALUES
  ('Unidade Patos de Minas', 1, 5000000),
  ('Unidade São Gotardo', 5, 3000000),
  ('Unidade Presidente Olegário', 2, 1000000);

-- Histórico de preços por saca de 60 kg
INSERT INTO preco_cultura (id_cultura, data_vigencia, valor_saca) VALUES
  (1, '2024-01-01', 62.0),
  (1, '2025-01-01', 65.72),
  (1, '2025-07-01', 63.86),
  (2, '2024-01-01', 128.0),
  (2, '2025-01-01', 135.68),
  (2, '2025-07-01', 131.84),
  (3, '2024-01-01', 1450.0),
  (3, '2025-01-01', 1537.0),
  (3, '2025-07-01', 1493.5),
  (4, '2024-01-01', 290.0),
  (4, '2025-01-01', 307.4),
  (4, '2025-07-01', 298.7),
  (5, '2024-01-01', 55.0),
  (5, '2025-01-01', 58.3),
  (5, '2025-07-01', 56.65),
  (6, '2024-01-01', 85.0),
  (6, '2025-01-01', 90.1),
  (6, '2025-07-01', 87.55);

-- Recebimentos de produção (apenas cooperados ATIVOS - respeita a RN03). A trigger de auditoria registra cada um.
INSERT INTO recebimento (id_cooperado, id_armazem, id_cultura, id_safra, data_hora, peso_kg) VALUES
  (1, 2, 2, 2, '2025-04-02 08:07:00', 31334.45),
  (2, 3, 1, 2, '2025-05-03 09:14:00', 24425.7),
  (3, 1, 3, 2, '2025-06-04 10:21:00', 8339.42),
  (4, 2, 2, 2, '2025-03-05 11:28:00', 14754.71),
  (5, 3, 4, 2, '2025-04-06 12:35:00', 21030.5),
  (6, 1, 1, 2, '2025-05-07 13:42:00', 15061.04),
  (7, 2, 2, 2, '2025-06-08 14:49:00', 31096.74),
  (8, 3, 1, 2, '2025-03-09 15:56:00', 11594.39),
  (9, 1, 3, 2, '2025-04-10 16:03:00', 8317.62),
  (10, 2, 2, 2, '2025-05-11 07:10:00', 18583.39),
  (11, 3, 4, 2, '2025-06-12 08:17:00', 25116.7),
  (12, 1, 1, 2, '2025-03-13 09:24:00', 19883.92),
  (13, 2, 2, 2, '2025-04-14 10:31:00', 18764.6),
  (1, 3, 1, 2, '2025-05-15 11:38:00', 24543.76),
  (2, 1, 3, 2, '2025-06-16 12:45:00', 4502.68),
  (3, 2, 2, 2, '2025-03-17 13:52:00', 29608.31),
  (4, 3, 4, 2, '2025-04-18 14:59:00', 11116.76),
  (5, 1, 1, 2, '2025-05-19 15:06:00', 17723.96),
  (6, 2, 2, 3, '2026-06-20 16:13:00', 31746.92),
  (7, 3, 1, 3, '2026-03-21 07:20:00', 25422.57),
  (8, 1, 3, 3, '2026-04-22 08:27:00', 8017.29),
  (9, 2, 2, 3, '2026-05-23 09:34:00', 13659.39),
  (10, 3, 4, 3, '2026-06-24 10:41:00', 19909.44),
  (11, 1, 1, 3, '2026-03-25 11:48:00', 31271.42),
  (12, 2, 2, 3, '2026-04-26 12:55:00', 28617.05),
  (13, 3, 1, 3, '2026-05-27 13:02:00', 23446.73),
  (1, 1, 3, 3, '2026-06-01 14:09:00', 3329.66),
  (2, 2, 2, 3, '2026-03-02 15:16:00', 21014.54),
  (3, 3, 4, 3, '2026-04-03 16:23:00', 37152.09),
  (4, 1, 1, 3, '2026-05-04 07:30:00', 19682.08);

-- Laudos de qualidade (dois recebimentos ficaram FORA DE PADRAO)
INSERT INTO analise_qualidade (id_recebimento, id_funcionario, umidade_pct, impureza_pct, classificacao) VALUES
  (1, 5, 12.1, 1.01, 'TIPO 2'),
  (2, 6, 16.16, 2.78, 'TIPO 2'),
  (3, 5, 12.91, 2.4, 'TIPO 2'),
  (4, 6, 16.35, 2.19, 'TIPO 2'),
  (5, 5, 14.37, 1.5, 'TIPO 2'),
  (6, 6, 15.26, 1.32, 'TIPO 2'),
  (7, 5, 24.5, 6.8, 'FORA DE PADRAO'),
  (8, 6, 15.48, 0.49, 'TIPO 2'),
  (9, 5, 12.6, 1.77, 'TIPO 2'),
  (10, 6, 16.0, 0.46, 'TIPO 2'),
  (11, 5, 17.05, 0.59, 'TIPO 2'),
  (12, 6, 12.85, 0.41, 'TIPO 1'),
  (13, 5, 12.18, 2.73, 'TIPO 2'),
  (14, 6, 13.76, 2.2, 'TIPO 2'),
  (15, 5, 17.09, 1.68, 'TIPO 2'),
  (16, 6, 12.97, 1.45, 'TIPO 2'),
  (17, 5, 16.49, 1.98, 'TIPO 2'),
  (18, 6, 17.25, 2.04, 'TIPO 2'),
  (19, 5, 15.81, 1.99, 'TIPO 2'),
  (20, 6, 15.66, 2.22, 'TIPO 2'),
  (21, 5, 15.04, 0.77, 'TIPO 2'),
  (22, 6, 24.5, 6.8, 'FORA DE PADRAO'),
  (23, 5, 16.73, 0.9, 'TIPO 2'),
  (24, 6, 15.07, 1.27, 'TIPO 2'),
  (25, 5, 12.33, 0.65, 'TIPO 1'),
  (26, 6, 16.45, 1.87, 'TIPO 2'),
  (27, 5, 11.93, 2.3, 'TIPO 2'),
  (28, 6, 13.71, 1.83, 'TIPO 2'),
  (29, 5, 17.05, 2.32, 'TIPO 2'),
  (30, 6, 12.1, 2.7, 'TIPO 2');

-- Pagamentos gerados pela stored procedure sp_pagar_recebimento (aplica preço vigente e descontos)
CALL sp_pagar_recebimento(1, 'TED');
CALL sp_pagar_recebimento(2, 'CREDITO_EM_CONTA');
CALL sp_pagar_recebimento(3, 'PIX');
CALL sp_pagar_recebimento(4, 'TED');
CALL sp_pagar_recebimento(5, 'CREDITO_EM_CONTA');
CALL sp_pagar_recebimento(6, 'PIX');
CALL sp_pagar_recebimento(8, 'CREDITO_EM_CONTA');
CALL sp_pagar_recebimento(9, 'PIX');
CALL sp_pagar_recebimento(10, 'TED');
CALL sp_pagar_recebimento(11, 'CREDITO_EM_CONTA');
CALL sp_pagar_recebimento(12, 'PIX');
CALL sp_pagar_recebimento(13, 'TED');
CALL sp_pagar_recebimento(14, 'CREDITO_EM_CONTA');
CALL sp_pagar_recebimento(15, 'PIX');
CALL sp_pagar_recebimento(16, 'TED');
CALL sp_pagar_recebimento(17, 'CREDITO_EM_CONTA');
CALL sp_pagar_recebimento(18, 'PIX');
CALL sp_pagar_recebimento(19, 'TED');
CALL sp_pagar_recebimento(20, 'CREDITO_EM_CONTA');
CALL sp_pagar_recebimento(21, 'PIX');
CALL sp_pagar_recebimento(23, 'CREDITO_EM_CONTA');
CALL sp_pagar_recebimento(24, 'PIX');
CALL sp_pagar_recebimento(25, 'TED');
CALL sp_pagar_recebimento(26, 'CREDITO_EM_CONTA');
CALL sp_pagar_recebimento(27, 'PIX');
CALL sp_pagar_recebimento(28, 'TED');

-- Categorias de insumos
INSERT INTO categoria_insumo (nome) VALUES
  ('Fertilizante'),
  ('Semente'),
  ('Defensivo'),
  ('Corretivo de Solo'),
  ('Nutrição Animal');

-- Fornecedores de insumos
INSERT INTO fornecedor (razao_social, cnpj, email, id_municipio) VALUES
  ('AgroNutri Fertilizantes Ltda', '11.222.333/0001-01', 'vendas@agronutri.com.br', 8),
  ('Sementes Cerrado S.A.', '22.333.444/0001-02', 'comercial@sementescerrado.com.br', 1),
  ('Proteção Verde Defensivos Ltda', '33.444.555/0001-03', 'contato@protecaoverde.com.br', 9),
  ('Calcário Alto Paranaíba Ltda', '44.555.666/0001-04', 'vendas@calcarioap.com.br', 3),
  ('Nutri Gado Rações Ltda', '55.666.777/0001-05', 'pedidos@nutrigado.com.br', 10),
  ('Grão Forte Insumos Agrícolas', '66.777.888/0001-06', 'sac@graoforte.com.br', 7);

-- Insumos da loja
INSERT INTO insumo (nome, id_categoria, id_fornecedor, unidade, preco_unitario, estoque) VALUES
  ('Adubo NPK 04-14-08', 1, 1, 'SACO', 189.9, 900),
  ('Ureia 45%', 1, 1, 'SACO', 165.0, 700),
  ('Cloreto de Potássio', 1, 6, 'SACO', 158.5, 500),
  ('Semente de Milho Híbrido AG-8088', 2, 2, 'SACO', 780.0, 300),
  ('Semente de Soja RR 7739', 2, 2, 'SACO', 410.0, 350),
  ('Semente de Feijão Carioca', 2, 2, 'SACO', 320.0, 150),
  ('Herbicida Glifosato 480', 3, 3, 'LITRO', 38.9, 2000),
  ('Fungicida Triazol', 3, 3, 'LITRO', 112.0, 800),
  ('Inseticida Piretroide', 3, 6, 'LITRO', 74.5, 600),
  ('Calcário Dolomítico', 4, 4, 'KG', 0.18, 400000),
  ('Gesso Agrícola', 4, 4, 'KG', 0.22, 250000),
  ('Sal Mineral Bovino', 5, 5, 'SACO', 135.0, 400),
  ('Ração Vaca Leiteira 22%', 5, 5, 'SACO', 98.0, 500),
  ('Sulfato de Amônio', 1, 6, 'SACO', 142.0, 450),
  ('Óleo Mineral Adjuvante', 3, 3, 'LITRO', 22.0, 1000);

-- Pedidos de insumos
INSERT INTO pedido_insumo (id_cooperado, data_pedido, status) VALUES
  (1, '2025-02-03', 'FATURADO'),
  (2, '2025-03-05', 'FATURADO'),
  (3, '2025-04-07', 'FATURADO'),
  (4, '2025-05-09', 'ABERTO'),
  (5, '2025-06-11', 'FATURADO'),
  (6, '2025-07-13', 'FATURADO'),
  (7, '2025-08-15', 'FATURADO'),
  (8, '2025-09-17', 'ABERTO'),
  (9, '2025-01-19', 'FATURADO'),
  (10, '2025-02-21', 'FATURADO'),
  (11, '2025-03-23', 'FATURADO'),
  (12, '2025-04-25', 'ABERTO'),
  (13, '2025-09-10', 'CANCELADO');

-- Itens dos pedidos (a trigger trg_item_pedido_ai baixa o estoque automaticamente)
INSERT INTO item_pedido (id_pedido, id_insumo, quantidade, preco_unitario) VALUES
  (1, 2, 9, 165.0),
  (1, 15, 17, 22.0),
  (2, 5, 34, 410.0),
  (2, 12, 32, 135.0),
  (2, 10, 20000, 0.18),
  (3, 3, 5, 158.5),
  (3, 4, 24, 780.0),
  (4, 4, 13, 780.0),
  (4, 5, 10, 410.0),
  (4, 8, 23, 112.0),
  (5, 2, 15, 165.0),
  (5, 13, 29, 98.0),
  (6, 6, 27, 320.0),
  (6, 2, 12, 165.0),
  (6, 7, 40, 38.9),
  (7, 12, 32, 135.0),
  (7, 6, 6, 320.0),
  (8, 8, 38, 112.0),
  (8, 9, 27, 74.5),
  (8, 12, 16, 135.0),
  (9, 12, 30, 135.0),
  (9, 3, 19, 158.5),
  (10, 2, 8, 165.0),
  (10, 5, 31, 410.0),
  (10, 9, 25, 74.5),
  (11, 7, 13, 38.9),
  (11, 10, 20000, 0.18),
  (12, 9, 15, 74.5),
  (12, 3, 36, 158.5),
  (12, 10, 20000, 0.18),
  (13, 4, 5, 780.0),
  (13, 6, 16, 320.0);

-- Visitas técnicas (feitas apenas por agrônomos/técnicos ativos - respeita a RN12)
INSERT INTO visita_tecnica (id_propriedade, id_funcionario, data_visita, observacoes) VALUES
  (1, 2, '2025-02-04', 'Avaliação de lavoura de milho; presença de cigarrinha em baixa infestação.'),
  (2, 3, '2025-03-06', 'Análise de solo indica necessidade de calagem.'),
  (3, 4, '2025-04-08', 'Soja em estádio R3, recomenda-se fungicida preventivo.'),
  (4, 1, '2025-05-10', 'Café com sinais de ferrugem; aplicar triazol.'),
  (5, 2, '2025-06-12', 'Planejamento de adubação para a próxima safra.'),
  (6, 3, '2025-07-14', 'Feijão com bom desenvolvimento, sem pragas relevantes.'),
  (7, 4, '2025-08-16', 'Orientação sobre regulagem de pulverizador.'),
  (8, 1, '2025-09-18', 'Monitoramento de lagarta-do-cartucho no milho.'),
  (9, 2, '2025-10-20', 'Recomendação de gessagem em área de cerrado.'),
  (10, 3, '2025-11-22', 'Avaliação pós-colheita e manejo de palhada.'),
  (11, 4, '2025-01-24', 'Vistoria para financiamento de custeio.'),
  (12, 1, '2025-02-26', 'Acompanhamento de plantio direto.');

-- Recomendações de insumos por visita
INSERT INTO recomendacao_tecnica (id_visita, id_insumo, dose_por_ha) VALUES
  (1, 9, 0.15),
  (2, 10, 2000),
  (3, 8, 0.5),
  (4, 8, 0.6),
  (5, 1, 400),
  (5, 2, 150),
  (8, 9, 0.2),
  (8, 15, 0.5),
  (9, 11, 1500),
  (12, 7, 3.0),
  (7, 15, 0.3),
  (3, 15, 0.5);

-- Máquinas da cooperativa
INSERT INTO maquina (descricao, tipo, patrimonio, valor_hora) VALUES
  ('Trator John Deere 6125J', 'TRATOR', 'PAT-0001', 250),
  ('Trator Massey Ferguson 4292', 'TRATOR', 'PAT-0002', 210),
  ('Colheitadeira Case 7150', 'COLHEITADEIRA', 'PAT-0003', 680),
  ('Pulverizador Jacto Uniport 3030', 'PULVERIZADOR', 'PAT-0004', 420),
  ('Plantadeira Stara Absoluta 32', 'PLANTADEIRA', 'PAT-0005', 360),
  ('Colheitadeira New Holland CR5.85', 'COLHEITADEIRA', 'PAT-0006', 720);

-- Agendamentos de máquinas (sem sobreposição - respeita RN09, RN10 e RN11)
INSERT INTO agendamento_maquina (id_maquina, id_cooperado, id_propriedade, data_inicio, data_fim, status) VALUES
  (1, 1, 1, '2025-10-01 07:00:00', '2025-10-01 17:00:00', 'CONCLUIDO'),
  (1, 2, 2, '2025-10-02 07:00:00', '2025-10-02 15:00:00', 'CONCLUIDO'),
  (3, 3, 3, '2026-03-10 07:00:00', '2026-03-11 18:00:00', 'CONFIRMADO'),
  (3, 4, 4, '2026-03-12 07:00:00', '2026-03-12 18:00:00', 'PENDENTE'),
  (4, 5, 5, '2025-11-05 06:00:00', '2025-11-05 12:00:00', 'CONCLUIDO'),
  (5, 6, 6, '2025-10-15 07:00:00', '2025-10-16 17:00:00', 'CONCLUIDO'),
  (5, 1, 1, '2025-10-20 07:00:00', '2025-10-20 17:00:00', 'CANCELADO'),
  (6, 7, 7, '2026-03-20 07:00:00', '2026-03-21 18:00:00', 'PENDENTE'),
  (2, 8, 8, '2025-12-01 07:00:00', '2025-12-01 16:00:00', 'CONCLUIDO'),
  (4, 9, 9, '2026-01-15 06:00:00', '2026-01-15 11:00:00', 'CONFIRMADO'),
  (2, 10, 10, '2026-02-03 07:00:00', '2026-02-03 17:00:00', 'PENDENTE'),
  (6, 12, 12, '2026-03-25 07:00:00', '2026-03-25 18:00:00', 'PENDENTE');

-- Alteração de status para gerar registro de auditoria pela trigger trg_cooperado_au
UPDATE cooperado SET status = 'SUSPENSO' WHERE id_cooperado = 14;  -- sem mudança real (já estava suspenso): não gera log
UPDATE cooperado SET status = 'ATIVO'    WHERE id_cooperado = 14;  -- reativação: gera log
UPDATE cooperado SET status = 'SUSPENSO' WHERE id_cooperado = 14;  -- nova suspensão: gera log

-- Fim do script DML
