-- =====================================================================
-- TRABALHO TÉCNICO DE BANCO DE DADOS - UNIPAM
-- Sistema: AgroCoop - Gestão de Cooperativa Agrícola
-- Aluna: Daiane dos Santos Gondim - RA 26002311
-- Professor: Fabricio Silva
-- Arquivo: 01_criacao_banco_DDL.sql
-- Descrição: cria o banco de dados, as 28 tabelas, chaves primárias,
--            chaves estrangeiras, restrições (UNIQUE/CHECK), índices,
--            triggers de regras de negócio/auditoria e stored procedures.
-- Compatível com MySQL 8.0.16+ e MariaDB 10.4+ (CHECK constraints ativas).
-- =====================================================================

-- Remove o banco caso já exista (permite reexecutar o script do zero)
DROP DATABASE IF EXISTS agrocoop;

-- Cria o banco com codificação que suporta acentuação do português
CREATE DATABASE agrocoop
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE agrocoop;

-- =====================================================================
-- BLOCO 1 - LOCALIZAÇÃO
-- =====================================================================

-- Cria tabela Estado para armazenar as unidades federativas
CREATE TABLE estado (
  id_estado   INT AUTO_INCREMENT PRIMARY KEY,          -- identificador do estado
  sigla       CHAR(2)      NOT NULL,                   -- sigla da UF (ex.: MG)
  nome        VARCHAR(50)  NOT NULL,                   -- nome por extenso
  CONSTRAINT uq_estado_sigla UNIQUE (sigla)
) ENGINE=InnoDB;

-- Cria tabela Municipio; cada município pertence a um único estado
CREATE TABLE municipio (
  id_municipio INT AUTO_INCREMENT PRIMARY KEY,
  nome         VARCHAR(80) NOT NULL,
  id_estado    INT         NOT NULL,
  CONSTRAINT fk_municipio_estado FOREIGN KEY (id_estado) REFERENCES estado (id_estado),
  CONSTRAINT uq_municipio_nome_estado UNIQUE (nome, id_estado)   -- evita município duplicado na mesma UF
) ENGINE=InnoDB;

-- =====================================================================
-- BLOCO 2 - COOPERADOS E PROPRIEDADES
-- =====================================================================

-- Cria tabela Cooperado para armazenar os produtores associados à cooperativa
CREATE TABLE cooperado (
  id_cooperado    INT AUTO_INCREMENT PRIMARY KEY,
  nome            VARCHAR(100) NOT NULL,
  cpf             CHAR(14)     NOT NULL,                       -- formato 000.000.000-00
  email           VARCHAR(100) NOT NULL,
  data_nascimento DATE         NOT NULL,
  data_adesao     DATE         NOT NULL,
  status          ENUM('ATIVO','SUSPENSO','DESLIGADO') NOT NULL DEFAULT 'ATIVO',
  id_municipio    INT          NOT NULL,                       -- município de residência
  CONSTRAINT uq_cooperado_cpf   UNIQUE (cpf),
  CONSTRAINT uq_cooperado_email UNIQUE (email),
  CONSTRAINT fk_cooperado_municipio FOREIGN KEY (id_municipio) REFERENCES municipio (id_municipio),
  CONSTRAINT ck_cooperado_adesao CHECK (data_adesao > data_nascimento)   -- adesão sempre após o nascimento
) ENGINE=InnoDB;

-- Cria tabela Telefone_Cooperado (atributo multivalorado separado para respeitar a 1FN)
CREATE TABLE telefone_cooperado (
  id_telefone  INT AUTO_INCREMENT PRIMARY KEY,
  id_cooperado INT         NOT NULL,
  numero       VARCHAR(20) NOT NULL,
  tipo         ENUM('CELULAR','FIXO','WHATSAPP') NOT NULL DEFAULT 'CELULAR',
  CONSTRAINT fk_telefone_cooperado FOREIGN KEY (id_cooperado) REFERENCES cooperado (id_cooperado)
    ON DELETE CASCADE,                                        -- telefone não existe sem o cooperado
  CONSTRAINT uq_telefone UNIQUE (id_cooperado, numero)
) ENGINE=InnoDB;

-- Cria tabela Cota_Capital para registrar as integralizações de capital social do cooperado
CREATE TABLE cota_capital (
  id_cota              INT AUTO_INCREMENT PRIMARY KEY,
  id_cooperado         INT           NOT NULL,
  data_integralizacao  DATE          NOT NULL,
  valor                DECIMAL(12,2) NOT NULL,
  CONSTRAINT fk_cota_cooperado FOREIGN KEY (id_cooperado) REFERENCES cooperado (id_cooperado),
  CONSTRAINT ck_cota_valor CHECK (valor > 0)
) ENGINE=InnoDB;

-- Cria tabela Propriedade (fazendas/sítios pertencentes aos cooperados)
CREATE TABLE propriedade (
  id_propriedade INT AUTO_INCREMENT PRIMARY KEY,
  id_cooperado   INT           NOT NULL,
  nome           VARCHAR(100)  NOT NULL,
  codigo_car     VARCHAR(30)   NOT NULL,                       -- Cadastro Ambiental Rural
  area_total_ha  DECIMAL(10,2) NOT NULL,
  id_municipio   INT           NOT NULL,
  CONSTRAINT uq_propriedade_car UNIQUE (codigo_car),
  CONSTRAINT fk_propriedade_cooperado FOREIGN KEY (id_cooperado) REFERENCES cooperado (id_cooperado),
  CONSTRAINT fk_propriedade_municipio FOREIGN KEY (id_municipio) REFERENCES municipio (id_municipio),
  CONSTRAINT ck_propriedade_area CHECK (area_total_ha > 0)
) ENGINE=InnoDB;

-- Cria tabela Talhao (subdivisões de plantio dentro de uma propriedade)
CREATE TABLE talhao (
  id_talhao      INT AUTO_INCREMENT PRIMARY KEY,
  id_propriedade INT           NOT NULL,
  identificacao  VARCHAR(20)   NOT NULL,                       -- ex.: T01, T02
  area_ha        DECIMAL(10,2) NOT NULL,
  tipo_solo      ENUM('ARGILOSO','ARENOSO','MISTO','LATOSSOLO') NOT NULL,
  CONSTRAINT fk_talhao_propriedade FOREIGN KEY (id_propriedade) REFERENCES propriedade (id_propriedade)
    ON DELETE CASCADE,
  CONSTRAINT uq_talhao UNIQUE (id_propriedade, identificacao),
  CONSTRAINT ck_talhao_area CHECK (area_ha > 0)
) ENGINE=InnoDB;

-- =====================================================================
-- BLOCO 3 - PRODUÇÃO AGRÍCOLA
-- =====================================================================

-- Cria tabela Cultura (produtos agrícolas trabalhados pela cooperativa)
CREATE TABLE cultura (
  id_cultura     INT AUTO_INCREMENT PRIMARY KEY,
  nome           VARCHAR(50) NOT NULL,
  umidade_padrao DECIMAL(4,2) NOT NULL,                        -- umidade máxima sem desconto (%)
  CONSTRAINT uq_cultura_nome UNIQUE (nome),
  CONSTRAINT ck_cultura_umidade CHECK (umidade_padrao BETWEEN 0 AND 30)
) ENGINE=InnoDB;

-- Cria tabela Safra (período agrícola, ex.: 2025/2026)
CREATE TABLE safra (
  id_safra    INT AUTO_INCREMENT PRIMARY KEY,
  descricao   VARCHAR(20) NOT NULL,
  ano_inicio  YEAR        NOT NULL,
  ano_fim     YEAR        NOT NULL,
  CONSTRAINT uq_safra_descricao UNIQUE (descricao),
  CONSTRAINT ck_safra_anos CHECK (ano_fim >= ano_inicio AND ano_fim - ano_inicio <= 1)
) ENGINE=InnoDB;

-- Cria tabela Plantio (qual cultura foi plantada em qual talhão em qual safra)
CREATE TABLE plantio (
  id_plantio             INT AUTO_INCREMENT PRIMARY KEY,
  id_talhao              INT  NOT NULL,
  id_cultura             INT  NOT NULL,
  id_safra               INT  NOT NULL,
  data_plantio           DATE NOT NULL,
  data_colheita_prevista DATE NOT NULL,
  CONSTRAINT fk_plantio_talhao  FOREIGN KEY (id_talhao)  REFERENCES talhao (id_talhao),
  CONSTRAINT fk_plantio_cultura FOREIGN KEY (id_cultura) REFERENCES cultura (id_cultura),
  CONSTRAINT fk_plantio_safra   FOREIGN KEY (id_safra)   REFERENCES safra (id_safra),
  CONSTRAINT uq_plantio UNIQUE (id_talhao, id_safra, id_cultura),
  CONSTRAINT ck_plantio_datas CHECK (data_colheita_prevista > data_plantio)
) ENGINE=InnoDB;

-- Cria tabela Colheita (resultado real de produção de cada plantio)
CREATE TABLE colheita (
  id_colheita     INT AUTO_INCREMENT PRIMARY KEY,
  id_plantio      INT           NOT NULL,
  data_colheita   DATE          NOT NULL,
  quantidade_kg   DECIMAL(12,2) NOT NULL,
  CONSTRAINT fk_colheita_plantio FOREIGN KEY (id_plantio) REFERENCES plantio (id_plantio),
  CONSTRAINT ck_colheita_qtd CHECK (quantidade_kg > 0)
) ENGINE=InnoDB;

-- =====================================================================
-- BLOCO 4 - FUNCIONÁRIOS
-- =====================================================================

-- Cria tabela Cargo (funções exercidas pelos funcionários da cooperativa)
CREATE TABLE cargo (
  id_cargo     INT AUTO_INCREMENT PRIMARY KEY,
  nome         VARCHAR(60)   NOT NULL,
  salario_base DECIMAL(10,2) NOT NULL,
  CONSTRAINT uq_cargo_nome UNIQUE (nome),
  CONSTRAINT ck_cargo_salario CHECK (salario_base > 0)
) ENGINE=InnoDB;

-- Cria tabela Funcionario
CREATE TABLE funcionario (
  id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
  nome           VARCHAR(100) NOT NULL,
  cpf            CHAR(14)     NOT NULL,
  email          VARCHAR(100) NOT NULL,
  id_cargo       INT          NOT NULL,
  data_admissao  DATE         NOT NULL,
  ativo          BOOLEAN      NOT NULL DEFAULT TRUE,
  CONSTRAINT uq_funcionario_cpf   UNIQUE (cpf),
  CONSTRAINT uq_funcionario_email UNIQUE (email),
  CONSTRAINT fk_funcionario_cargo FOREIGN KEY (id_cargo) REFERENCES cargo (id_cargo)
) ENGINE=InnoDB;

-- =====================================================================
-- BLOCO 5 - RECEBIMENTO DE GRÃOS E PAGAMENTOS
-- =====================================================================

-- Cria tabela Armazem (unidades de armazenagem de grãos)
CREATE TABLE armazem (
  id_armazem    INT AUTO_INCREMENT PRIMARY KEY,
  nome          VARCHAR(60)   NOT NULL,
  id_municipio  INT           NOT NULL,
  capacidade_kg DECIMAL(14,2) NOT NULL,
  CONSTRAINT uq_armazem_nome UNIQUE (nome),
  CONSTRAINT fk_armazem_municipio FOREIGN KEY (id_municipio) REFERENCES municipio (id_municipio),
  CONSTRAINT ck_armazem_capacidade CHECK (capacidade_kg > 0)
) ENGINE=InnoDB;

-- Cria tabela Recebimento (entrega de produção do cooperado no armazém)
CREATE TABLE recebimento (
  id_recebimento INT AUTO_INCREMENT PRIMARY KEY,
  id_cooperado   INT           NOT NULL,
  id_armazem     INT           NOT NULL,
  id_cultura     INT           NOT NULL,
  id_safra       INT           NOT NULL,
  data_hora      DATETIME      NOT NULL,
  peso_kg        DECIMAL(12,2) NOT NULL,
  CONSTRAINT fk_receb_cooperado FOREIGN KEY (id_cooperado) REFERENCES cooperado (id_cooperado),
  CONSTRAINT fk_receb_armazem   FOREIGN KEY (id_armazem)   REFERENCES armazem (id_armazem),
  CONSTRAINT fk_receb_cultura   FOREIGN KEY (id_cultura)   REFERENCES cultura (id_cultura),
  CONSTRAINT fk_receb_safra     FOREIGN KEY (id_safra)     REFERENCES safra (id_safra),
  CONSTRAINT ck_receb_peso CHECK (peso_kg > 0 AND peso_kg <= 60000)   -- limite de uma carreta
) ENGINE=InnoDB;

-- Cria tabela Analise_Qualidade (laudo de classificação de cada recebimento, feito pelo laboratório)
CREATE TABLE analise_qualidade (
  id_analise     INT AUTO_INCREMENT PRIMARY KEY,
  id_recebimento INT          NOT NULL,
  id_funcionario INT          NOT NULL,                       -- classificador responsável
  umidade_pct    DECIMAL(4,2) NOT NULL,
  impureza_pct   DECIMAL(4,2) NOT NULL,
  classificacao  ENUM('TIPO 1','TIPO 2','FORA DE PADRAO') NOT NULL,
  CONSTRAINT uq_analise_recebimento UNIQUE (id_recebimento),  -- no máximo um laudo por recebimento
  CONSTRAINT fk_analise_recebimento FOREIGN KEY (id_recebimento) REFERENCES recebimento (id_recebimento),
  CONSTRAINT fk_analise_funcionario FOREIGN KEY (id_funcionario) REFERENCES funcionario (id_funcionario),
  CONSTRAINT ck_analise_umidade  CHECK (umidade_pct  BETWEEN 0 AND 40),
  CONSTRAINT ck_analise_impureza CHECK (impureza_pct BETWEEN 0 AND 20)
) ENGINE=InnoDB;

-- Cria tabela Preco_Cultura (histórico de preço por saca de 60 kg de cada cultura)
CREATE TABLE preco_cultura (
  id_preco       INT AUTO_INCREMENT PRIMARY KEY,
  id_cultura     INT           NOT NULL,
  data_vigencia  DATE          NOT NULL,
  valor_saca     DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_preco_cultura FOREIGN KEY (id_cultura) REFERENCES cultura (id_cultura),
  CONSTRAINT uq_preco UNIQUE (id_cultura, data_vigencia),
  CONSTRAINT ck_preco_valor CHECK (valor_saca > 0)
) ENGINE=InnoDB;

-- Cria tabela Pagamento (valor pago ao cooperado por um recebimento)
CREATE TABLE pagamento (
  id_pagamento   INT AUTO_INCREMENT PRIMARY KEY,
  id_recebimento INT           NOT NULL,
  data_pagamento DATE          NOT NULL,
  valor          DECIMAL(12,2) NOT NULL,
  forma          ENUM('PIX','TED','CREDITO_EM_CONTA') NOT NULL DEFAULT 'PIX',
  CONSTRAINT uq_pagamento_recebimento UNIQUE (id_recebimento),  -- impede pagamento em duplicidade
  CONSTRAINT fk_pagamento_recebimento FOREIGN KEY (id_recebimento) REFERENCES recebimento (id_recebimento),
  CONSTRAINT ck_pagamento_valor CHECK (valor > 0)
) ENGINE=InnoDB;

-- =====================================================================
-- BLOCO 6 - INSUMOS E ASSISTÊNCIA TÉCNICA
-- =====================================================================

-- Cria tabela Categoria_Insumo (fertilizante, semente, defensivo etc.)
CREATE TABLE categoria_insumo (
  id_categoria INT AUTO_INCREMENT PRIMARY KEY,
  nome         VARCHAR(50) NOT NULL,
  CONSTRAINT uq_categoria_nome UNIQUE (nome)
) ENGINE=InnoDB;

-- Cria tabela Fornecedor de insumos
CREATE TABLE fornecedor (
  id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
  razao_social  VARCHAR(120) NOT NULL,
  cnpj          CHAR(18)     NOT NULL,                       -- formato 00.000.000/0000-00
  email         VARCHAR(100) NOT NULL,
  id_municipio  INT          NOT NULL,
  CONSTRAINT uq_fornecedor_cnpj UNIQUE (cnpj),
  CONSTRAINT fk_fornecedor_municipio FOREIGN KEY (id_municipio) REFERENCES municipio (id_municipio)
) ENGINE=InnoDB;

-- Cria tabela Insumo (produtos vendidos pela loja da cooperativa aos cooperados)
CREATE TABLE insumo (
  id_insumo      INT AUTO_INCREMENT PRIMARY KEY,
  nome           VARCHAR(100)  NOT NULL,
  id_categoria   INT           NOT NULL,
  id_fornecedor  INT           NOT NULL,
  unidade        ENUM('KG','LITRO','SACO','UNIDADE') NOT NULL,
  preco_unitario DECIMAL(10,2) NOT NULL,
  estoque        DECIMAL(12,2) NOT NULL DEFAULT 0,
  CONSTRAINT fk_insumo_categoria  FOREIGN KEY (id_categoria)  REFERENCES categoria_insumo (id_categoria),
  CONSTRAINT fk_insumo_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedor (id_fornecedor),
  CONSTRAINT uq_insumo UNIQUE (nome, id_fornecedor),
  CONSTRAINT ck_insumo_preco   CHECK (preco_unitario >= 0),
  CONSTRAINT ck_insumo_estoque CHECK (estoque >= 0)          -- estoque nunca fica negativo
) ENGINE=InnoDB;

-- Cria tabela Pedido_Insumo (cabeçalho da compra feita pelo cooperado)
CREATE TABLE pedido_insumo (
  id_pedido    INT AUTO_INCREMENT PRIMARY KEY,
  id_cooperado INT  NOT NULL,
  data_pedido  DATE NOT NULL,
  status       ENUM('ABERTO','FATURADO','CANCELADO') NOT NULL DEFAULT 'ABERTO',
  CONSTRAINT fk_pedido_cooperado FOREIGN KEY (id_cooperado) REFERENCES cooperado (id_cooperado)
) ENGINE=InnoDB;

-- Cria tabela Item_Pedido (itens de cada pedido; resolve o N:N entre pedido e insumo)
CREATE TABLE item_pedido (
  id_item        INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido      INT           NOT NULL,
  id_insumo      INT           NOT NULL,
  quantidade     DECIMAL(10,2) NOT NULL,
  preco_unitario DECIMAL(10,2) NOT NULL,                       -- preço congelado no momento da venda
  CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedido_insumo (id_pedido) ON DELETE CASCADE,
  CONSTRAINT fk_item_insumo FOREIGN KEY (id_insumo) REFERENCES insumo (id_insumo),
  CONSTRAINT uq_item UNIQUE (id_pedido, id_insumo),
  CONSTRAINT ck_item_qtd   CHECK (quantidade > 0),
  CONSTRAINT ck_item_preco CHECK (preco_unitario >= 0)
) ENGINE=InnoDB;

-- Cria tabela Visita_Tecnica (atendimento de agrônomos/técnicos nas propriedades)
CREATE TABLE visita_tecnica (
  id_visita      INT AUTO_INCREMENT PRIMARY KEY,
  id_propriedade INT  NOT NULL,
  id_funcionario INT  NOT NULL,
  data_visita    DATE NOT NULL,
  observacoes    VARCHAR(500),
  CONSTRAINT fk_visita_propriedade FOREIGN KEY (id_propriedade) REFERENCES propriedade (id_propriedade),
  CONSTRAINT fk_visita_funcionario FOREIGN KEY (id_funcionario) REFERENCES funcionario (id_funcionario)
) ENGINE=InnoDB;

-- Cria tabela Recomendacao_Tecnica (insumos recomendados em cada visita)
CREATE TABLE recomendacao_tecnica (
  id_recomendacao INT AUTO_INCREMENT PRIMARY KEY,
  id_visita       INT           NOT NULL,
  id_insumo       INT           NOT NULL,
  dose_por_ha     DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_recom_visita FOREIGN KEY (id_visita) REFERENCES visita_tecnica (id_visita) ON DELETE CASCADE,
  CONSTRAINT fk_recom_insumo FOREIGN KEY (id_insumo) REFERENCES insumo (id_insumo),
  CONSTRAINT uq_recomendacao UNIQUE (id_visita, id_insumo),
  CONSTRAINT ck_recom_dose CHECK (dose_por_ha > 0)
) ENGINE=InnoDB;

-- =====================================================================
-- BLOCO 7 - MÁQUINAS
-- =====================================================================

-- Cria tabela Maquina (patrimônio da cooperativa alugado por hora aos cooperados)
CREATE TABLE maquina (
  id_maquina  INT AUTO_INCREMENT PRIMARY KEY,
  descricao   VARCHAR(100)  NOT NULL,
  tipo        ENUM('TRATOR','COLHEITADEIRA','PULVERIZADOR','PLANTADEIRA') NOT NULL,
  patrimonio  VARCHAR(20)   NOT NULL,
  valor_hora  DECIMAL(10,2) NOT NULL,
  CONSTRAINT uq_maquina_patrimonio UNIQUE (patrimonio),
  CONSTRAINT ck_maquina_valor CHECK (valor_hora > 0)
) ENGINE=InnoDB;

-- Cria tabela Agendamento_Maquina (reserva de máquina para uso em uma propriedade)
CREATE TABLE agendamento_maquina (
  id_agendamento INT AUTO_INCREMENT PRIMARY KEY,
  id_maquina     INT      NOT NULL,
  id_cooperado   INT      NOT NULL,
  id_propriedade INT      NOT NULL,
  data_inicio    DATETIME NOT NULL,
  data_fim       DATETIME NOT NULL,
  status         ENUM('PENDENTE','CONFIRMADO','CONCLUIDO','CANCELADO') NOT NULL DEFAULT 'PENDENTE',
  CONSTRAINT fk_agend_maquina     FOREIGN KEY (id_maquina)     REFERENCES maquina (id_maquina),
  CONSTRAINT fk_agend_cooperado   FOREIGN KEY (id_cooperado)   REFERENCES cooperado (id_cooperado),
  CONSTRAINT fk_agend_propriedade FOREIGN KEY (id_propriedade) REFERENCES propriedade (id_propriedade),
  CONSTRAINT ck_agend_datas CHECK (data_fim > data_inicio)
) ENGINE=InnoDB;

-- =====================================================================
-- BLOCO 8 - AUDITORIA
-- =====================================================================

-- Cria tabela Log_Auditoria, alimentada automaticamente por triggers
CREATE TABLE log_auditoria (
  id_log      INT AUTO_INCREMENT PRIMARY KEY,
  tabela      VARCHAR(50)  NOT NULL,
  operacao    ENUM('INSERT','UPDATE','DELETE') NOT NULL,
  id_registro INT          NOT NULL,
  descricao   VARCHAR(255) NOT NULL,
  usuario_bd  VARCHAR(100) NOT NULL,
  data_hora   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================================
-- ÍNDICES ADICIONAIS (otimizam as consultas mais frequentes)
-- Obs.: o InnoDB já cria índices automaticamente para PKs, UNIQUEs e FKs.
-- =====================================================================

-- Acelera relatórios de recebimento por período
CREATE INDEX idx_recebimento_data ON recebimento (data_hora);
-- Acelera a busca do preço vigente (cultura + data mais recente)
CREATE INDEX idx_preco_cultura_data ON preco_cultura (id_cultura, data_vigencia DESC);
-- Acelera a verificação de conflito de agenda das máquinas
CREATE INDEX idx_agend_maquina_periodo ON agendamento_maquina (id_maquina, data_inicio, data_fim);
-- Acelera filtros por status de cooperado
CREATE INDEX idx_cooperado_status ON cooperado (status);

-- =====================================================================
-- TRIGGERS (regras de negócio que não podem ser expressas só com CHECK)
-- =====================================================================
DELIMITER $$

-- RN03 e RN04: só cooperado ATIVO entrega produção, e o armazém não pode exceder a capacidade
CREATE TRIGGER trg_recebimento_bi
BEFORE INSERT ON recebimento
FOR EACH ROW
BEGIN
  DECLARE v_status VARCHAR(10);
  DECLARE v_ocupado DECIMAL(14,2);
  DECLARE v_capacidade DECIMAL(14,2);

  SELECT status INTO v_status FROM cooperado WHERE id_cooperado = NEW.id_cooperado;
  IF v_status <> 'ATIVO' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN03: apenas cooperados ATIVOS podem entregar producao.';
  END IF;

  SELECT COALESCE(SUM(peso_kg), 0) INTO v_ocupado FROM recebimento WHERE id_armazem = NEW.id_armazem;
  SELECT capacidade_kg INTO v_capacidade FROM armazem WHERE id_armazem = NEW.id_armazem;
  IF v_ocupado + NEW.peso_kg > v_capacidade THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN04: capacidade do armazem excedida.';
  END IF;
END$$

-- Auditoria (extra): registra cada recebimento inserido
CREATE TRIGGER trg_recebimento_ai
AFTER INSERT ON recebimento
FOR EACH ROW
BEGIN
  INSERT INTO log_auditoria (tabela, operacao, id_registro, descricao, usuario_bd)
  VALUES ('recebimento', 'INSERT', NEW.id_recebimento,
          CONCAT('Recebimento de ', NEW.peso_kg, ' kg do cooperado ', NEW.id_cooperado,
                 ' no armazem ', NEW.id_armazem),
          CURRENT_USER());
END$$

-- Auditoria (extra): registra toda mudança de status de um cooperado
CREATE TRIGGER trg_cooperado_au
AFTER UPDATE ON cooperado
FOR EACH ROW
BEGIN
  IF OLD.status <> NEW.status THEN
    INSERT INTO log_auditoria (tabela, operacao, id_registro, descricao, usuario_bd)
    VALUES ('cooperado', 'UPDATE', NEW.id_cooperado,
            CONCAT('Status alterado de ', OLD.status, ' para ', NEW.status),
            CURRENT_USER());
  END IF;
END$$

-- RN05: a soma das áreas dos talhões não pode ultrapassar a área total da propriedade
CREATE TRIGGER trg_talhao_bi
BEFORE INSERT ON talhao
FOR EACH ROW
BEGIN
  DECLARE v_usada DECIMAL(10,2);
  DECLARE v_total DECIMAL(10,2);
  SELECT COALESCE(SUM(area_ha), 0) INTO v_usada FROM talhao WHERE id_propriedade = NEW.id_propriedade;
  SELECT area_total_ha INTO v_total FROM propriedade WHERE id_propriedade = NEW.id_propriedade;
  IF v_usada + NEW.area_ha > v_total THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN05: area dos talhoes excede a area total da propriedade.';
  END IF;
END$$

-- RN06: a colheita não pode ser registrada antes da data de plantio
CREATE TRIGGER trg_colheita_bi
BEFORE INSERT ON colheita
FOR EACH ROW
BEGIN
  DECLARE v_data_plantio DATE;
  SELECT data_plantio INTO v_data_plantio FROM plantio WHERE id_plantio = NEW.id_plantio;
  IF NEW.data_colheita < v_data_plantio THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN06: data da colheita anterior a data de plantio.';
  END IF;
END$$

-- RN08: item de pedido só é aceito com estoque suficiente
CREATE TRIGGER trg_item_pedido_bi
BEFORE INSERT ON item_pedido
FOR EACH ROW
BEGIN
  DECLARE v_estoque DECIMAL(12,2);
  SELECT estoque INTO v_estoque FROM insumo WHERE id_insumo = NEW.id_insumo;
  IF NEW.quantidade > v_estoque THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN08: estoque insuficiente para o insumo solicitado.';
  END IF;
END$$

-- RN08 (continuação): baixa automática do estoque após a venda
CREATE TRIGGER trg_item_pedido_ai
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
  UPDATE insumo SET estoque = estoque - NEW.quantidade WHERE id_insumo = NEW.id_insumo;
END$$

-- RN09, RN10 e RN11: regras de agendamento de máquinas
CREATE TRIGGER trg_agendamento_bi
BEFORE INSERT ON agendamento_maquina
FOR EACH ROW
BEGIN
  DECLARE v_conflitos INT;
  DECLARE v_pendentes INT;
  DECLARE v_dono INT;

  -- RN09: a propriedade precisa pertencer ao cooperado que agenda
  SELECT id_cooperado INTO v_dono FROM propriedade WHERE id_propriedade = NEW.id_propriedade;
  IF v_dono <> NEW.id_cooperado THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN09: a propriedade nao pertence ao cooperado.';
  END IF;

  -- RN10: a mesma máquina não pode ter dois agendamentos sobrepostos
  SELECT COUNT(*) INTO v_conflitos FROM agendamento_maquina
   WHERE id_maquina = NEW.id_maquina
     AND status <> 'CANCELADO'
     AND NEW.data_inicio < data_fim
     AND NEW.data_fim > data_inicio;
  IF v_conflitos > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN10: maquina ja reservada neste periodo.';
  END IF;

  -- RN11: no máximo 3 agendamentos PENDENTES por cooperado
  SELECT COUNT(*) INTO v_pendentes FROM agendamento_maquina
   WHERE id_cooperado = NEW.id_cooperado AND status = 'PENDENTE';
  IF NEW.status = 'PENDENTE' AND v_pendentes >= 3 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN11: cooperado ja possui 3 agendamentos pendentes.';
  END IF;
END$$

-- RN12: visita técnica só pode ser feita por agrônomo ou técnico agrícola ativo
CREATE TRIGGER trg_visita_bi
BEFORE INSERT ON visita_tecnica
FOR EACH ROW
BEGIN
  DECLARE v_ok INT;
  SELECT COUNT(*) INTO v_ok
    FROM funcionario f JOIN cargo c ON c.id_cargo = f.id_cargo
   WHERE f.id_funcionario = NEW.id_funcionario
     AND f.ativo = TRUE
     AND c.nome IN ('Engenheiro Agronomo', 'Tecnico Agricola');
  IF v_ok = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN12: visita tecnica exige agronomo ou tecnico agricola ativo.';
  END IF;
END$$

-- =====================================================================
-- STORED PROCEDURES
-- =====================================================================

-- sp_pagar_recebimento: calcula e registra o pagamento de um recebimento (RN13)
--   valor = (peso_kg / 60) * preço vigente da saca * fator de desconto
--   desconto de 1,5% por ponto de umidade acima do padrão da cultura
--   desconto de 1% por ponto de impureza acima de 1%
--   recebimento classificado como FORA DE PADRAO não é pago
CREATE PROCEDURE sp_pagar_recebimento (
  IN p_id_recebimento INT,
  IN p_forma VARCHAR(20)
)
BEGIN
  DECLARE v_peso DECIMAL(12,2);
  DECLARE v_cultura INT;
  DECLARE v_data DATE;
  DECLARE v_preco DECIMAL(10,2);
  DECLARE v_umid DECIMAL(4,2);
  DECLARE v_imp DECIMAL(4,2);
  DECLARE v_padrao DECIMAL(4,2);
  DECLARE v_classe VARCHAR(20);
  DECLARE v_fator DECIMAL(6,4);

  SELECT r.peso_kg, r.id_cultura, DATE(r.data_hora), c.umidade_padrao
    INTO v_peso, v_cultura, v_data, v_padrao
    FROM recebimento r JOIN cultura c ON c.id_cultura = r.id_cultura
   WHERE r.id_recebimento = p_id_recebimento;

  SELECT umidade_pct, impureza_pct, classificacao INTO v_umid, v_imp, v_classe
    FROM analise_qualidade WHERE id_recebimento = p_id_recebimento;

  IF v_classe IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN13: recebimento sem analise de qualidade.';
  END IF;
  IF v_classe = 'FORA DE PADRAO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN13: recebimento fora de padrao nao pode ser pago.';
  END IF;

  -- preço vigente: o mais recente com vigência até a data do recebimento
  SELECT valor_saca INTO v_preco FROM preco_cultura
   WHERE id_cultura = v_cultura AND data_vigencia <= v_data
   ORDER BY data_vigencia DESC LIMIT 1;

  SET v_fator = 1
      - GREATEST(v_umid - v_padrao, 0) * 0.015
      - GREATEST(v_imp - 1, 0) * 0.01;

  INSERT INTO pagamento (id_recebimento, data_pagamento, valor, forma)
  VALUES (p_id_recebimento, DATE_ADD(v_data, INTERVAL 5 DAY),
          ROUND(v_peso / 60 * v_preco * v_fator, 2), p_forma);
END$$

-- sp_extrato_cooperado: resumo financeiro e produtivo de um cooperado em uma safra
CREATE PROCEDURE sp_extrato_cooperado (
  IN p_id_cooperado INT,
  IN p_id_safra INT
)
BEGIN
  SELECT co.nome                                  AS cooperado,
         s.descricao                              AS safra,
         cu.nome                                  AS cultura,
         COUNT(r.id_recebimento)                  AS entregas,
         ROUND(SUM(r.peso_kg) / 60, 1)            AS sacas_entregues,
         COALESCE(SUM(pg.valor), 0)               AS total_recebido
    FROM recebimento r
    JOIN cooperado co ON co.id_cooperado = r.id_cooperado
    JOIN safra s      ON s.id_safra      = r.id_safra
    JOIN cultura cu   ON cu.id_cultura   = r.id_cultura
    LEFT JOIN pagamento pg ON pg.id_recebimento = r.id_recebimento
   WHERE r.id_cooperado = p_id_cooperado AND r.id_safra = p_id_safra
   GROUP BY co.nome, s.descricao, cu.nome;
END$$

DELIMITER ;

-- Fim do script DDL
