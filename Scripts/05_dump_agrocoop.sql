-- Dump completo do banco agrocoop (AgroCoop - Gestao de Cooperativa Agricola)
-- Aluna: Daiane dos Santos Gondim - RA 26002311
-- Gerado com mysqldump (MariaDB 10.11) apos executar os scripts 01 e 02.
-- Restaurar com: mysql -u root < 05_dump_agrocoop.sql

/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `agrocoop` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `agrocoop`;
DROP TABLE IF EXISTS `agendamento_maquina`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `agendamento_maquina` (
  `id_agendamento` int(11) NOT NULL AUTO_INCREMENT,
  `id_maquina` int(11) NOT NULL,
  `id_cooperado` int(11) NOT NULL,
  `id_propriedade` int(11) NOT NULL,
  `data_inicio` datetime NOT NULL,
  `data_fim` datetime NOT NULL,
  `status` enum('PENDENTE','CONFIRMADO','CONCLUIDO','CANCELADO') NOT NULL DEFAULT 'PENDENTE',
  PRIMARY KEY (`id_agendamento`),
  KEY `fk_agend_cooperado` (`id_cooperado`),
  KEY `fk_agend_propriedade` (`id_propriedade`),
  KEY `idx_agend_maquina_periodo` (`id_maquina`,`data_inicio`,`data_fim`),
  CONSTRAINT `fk_agend_cooperado` FOREIGN KEY (`id_cooperado`) REFERENCES `cooperado` (`id_cooperado`),
  CONSTRAINT `fk_agend_maquina` FOREIGN KEY (`id_maquina`) REFERENCES `maquina` (`id_maquina`),
  CONSTRAINT `fk_agend_propriedade` FOREIGN KEY (`id_propriedade`) REFERENCES `propriedade` (`id_propriedade`),
  CONSTRAINT `ck_agend_datas` CHECK (`data_fim` > `data_inicio`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `agendamento_maquina` WRITE;
/*!40000 ALTER TABLE `agendamento_maquina` DISABLE KEYS */;
INSERT INTO `agendamento_maquina` VALUES
(1,1,1,1,'2025-10-01 07:00:00','2025-10-01 17:00:00','CONCLUIDO'),
(2,1,2,2,'2025-10-02 07:00:00','2025-10-02 15:00:00','CONCLUIDO'),
(3,3,3,3,'2026-03-10 07:00:00','2026-03-11 18:00:00','CONFIRMADO'),
(4,3,4,4,'2026-03-12 07:00:00','2026-03-12 18:00:00','PENDENTE'),
(5,4,5,5,'2025-11-05 06:00:00','2025-11-05 12:00:00','CONCLUIDO'),
(6,5,6,6,'2025-10-15 07:00:00','2025-10-16 17:00:00','CONCLUIDO'),
(7,5,1,1,'2025-10-20 07:00:00','2025-10-20 17:00:00','CANCELADO'),
(8,6,7,7,'2026-03-20 07:00:00','2026-03-21 18:00:00','PENDENTE'),
(9,2,8,8,'2025-12-01 07:00:00','2025-12-01 16:00:00','CONCLUIDO'),
(10,4,9,9,'2026-01-15 06:00:00','2026-01-15 11:00:00','CONFIRMADO'),
(11,2,10,10,'2026-02-03 07:00:00','2026-02-03 17:00:00','PENDENTE'),
(12,6,12,12,'2026-03-25 07:00:00','2026-03-25 18:00:00','PENDENTE');
/*!40000 ALTER TABLE `agendamento_maquina` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_agendamento_bi
BEFORE INSERT ON agendamento_maquina
FOR EACH ROW
BEGIN
  DECLARE v_conflitos INT;
  DECLARE v_pendentes INT;
  DECLARE v_dono INT;

  
  SELECT id_cooperado INTO v_dono FROM propriedade WHERE id_propriedade = NEW.id_propriedade;
  IF v_dono <> NEW.id_cooperado THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN09: a propriedade nao pertence ao cooperado.';
  END IF;

  
  SELECT COUNT(*) INTO v_conflitos FROM agendamento_maquina
   WHERE id_maquina = NEW.id_maquina
     AND status <> 'CANCELADO'
     AND NEW.data_inicio < data_fim
     AND NEW.data_fim > data_inicio;
  IF v_conflitos > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN10: maquina ja reservada neste periodo.';
  END IF;

  
  SELECT COUNT(*) INTO v_pendentes FROM agendamento_maquina
   WHERE id_cooperado = NEW.id_cooperado AND status = 'PENDENTE';
  IF NEW.status = 'PENDENTE' AND v_pendentes >= 3 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN11: cooperado ja possui 3 agendamentos pendentes.';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `analise_qualidade`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `analise_qualidade` (
  `id_analise` int(11) NOT NULL AUTO_INCREMENT,
  `id_recebimento` int(11) NOT NULL,
  `id_funcionario` int(11) NOT NULL,
  `umidade_pct` decimal(4,2) NOT NULL,
  `impureza_pct` decimal(4,2) NOT NULL,
  `classificacao` enum('TIPO 1','TIPO 2','FORA DE PADRAO') NOT NULL,
  PRIMARY KEY (`id_analise`),
  UNIQUE KEY `uq_analise_recebimento` (`id_recebimento`),
  KEY `fk_analise_funcionario` (`id_funcionario`),
  CONSTRAINT `fk_analise_funcionario` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionario` (`id_funcionario`),
  CONSTRAINT `fk_analise_recebimento` FOREIGN KEY (`id_recebimento`) REFERENCES `recebimento` (`id_recebimento`),
  CONSTRAINT `ck_analise_umidade` CHECK (`umidade_pct` between 0 and 40),
  CONSTRAINT `ck_analise_impureza` CHECK (`impureza_pct` between 0 and 20)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `analise_qualidade` WRITE;
/*!40000 ALTER TABLE `analise_qualidade` DISABLE KEYS */;
INSERT INTO `analise_qualidade` VALUES
(1,1,5,12.10,1.01,'TIPO 2'),
(2,2,6,16.16,2.78,'TIPO 2'),
(3,3,5,12.91,2.40,'TIPO 2'),
(4,4,6,16.35,2.19,'TIPO 2'),
(5,5,5,14.37,1.50,'TIPO 2'),
(6,6,6,15.26,1.32,'TIPO 2'),
(7,7,5,24.50,6.80,'FORA DE PADRAO'),
(8,8,6,15.48,0.49,'TIPO 2'),
(9,9,5,12.60,1.77,'TIPO 2'),
(10,10,6,16.00,0.46,'TIPO 2'),
(11,11,5,17.05,0.59,'TIPO 2'),
(12,12,6,12.85,0.41,'TIPO 1'),
(13,13,5,12.18,2.73,'TIPO 2'),
(14,14,6,13.76,2.20,'TIPO 2'),
(15,15,5,17.09,1.68,'TIPO 2'),
(16,16,6,12.97,1.45,'TIPO 2'),
(17,17,5,16.49,1.98,'TIPO 2'),
(18,18,6,17.25,2.04,'TIPO 2'),
(19,19,5,15.81,1.99,'TIPO 2'),
(20,20,6,15.66,2.22,'TIPO 2'),
(21,21,5,15.04,0.77,'TIPO 2'),
(22,22,6,24.50,6.80,'FORA DE PADRAO'),
(23,23,5,16.73,0.90,'TIPO 2'),
(24,24,6,15.07,1.27,'TIPO 2'),
(25,25,5,12.33,0.65,'TIPO 1'),
(26,26,6,16.45,1.87,'TIPO 2'),
(27,27,5,11.93,2.30,'TIPO 2'),
(28,28,6,13.71,1.83,'TIPO 2'),
(29,29,5,17.05,2.32,'TIPO 2'),
(30,30,6,12.10,2.70,'TIPO 2');
/*!40000 ALTER TABLE `analise_qualidade` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `armazem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `armazem` (
  `id_armazem` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(60) NOT NULL,
  `id_municipio` int(11) NOT NULL,
  `capacidade_kg` decimal(14,2) NOT NULL,
  PRIMARY KEY (`id_armazem`),
  UNIQUE KEY `uq_armazem_nome` (`nome`),
  KEY `fk_armazem_municipio` (`id_municipio`),
  CONSTRAINT `fk_armazem_municipio` FOREIGN KEY (`id_municipio`) REFERENCES `municipio` (`id_municipio`),
  CONSTRAINT `ck_armazem_capacidade` CHECK (`capacidade_kg` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `armazem` WRITE;
/*!40000 ALTER TABLE `armazem` DISABLE KEYS */;
INSERT INTO `armazem` VALUES
(1,'Unidade Patos de Minas',1,5000000.00),
(2,'Unidade SÃ£o Gotardo',5,3000000.00),
(3,'Unidade Presidente OlegÃ¡rio',2,1000000.00);
/*!40000 ALTER TABLE `armazem` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `cargo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cargo` (
  `id_cargo` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(60) NOT NULL,
  `salario_base` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_cargo`),
  UNIQUE KEY `uq_cargo_nome` (`nome`),
  CONSTRAINT `ck_cargo_salario` CHECK (`salario_base` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `cargo` WRITE;
/*!40000 ALTER TABLE `cargo` DISABLE KEYS */;
INSERT INTO `cargo` VALUES
(1,'Engenheiro Agronomo',9500.00),
(2,'Tecnico Agricola',4800.00),
(3,'Classificador de Graos',3600.00),
(4,'Atendente de Loja',2400.00),
(5,'Gerente Administrativo',8200.00);
/*!40000 ALTER TABLE `cargo` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `categoria_insumo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `categoria_insumo` (
  `id_categoria` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(50) NOT NULL,
  PRIMARY KEY (`id_categoria`),
  UNIQUE KEY `uq_categoria_nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `categoria_insumo` WRITE;
/*!40000 ALTER TABLE `categoria_insumo` DISABLE KEYS */;
INSERT INTO `categoria_insumo` VALUES
(4,'Corretivo de Solo'),
(3,'Defensivo'),
(1,'Fertilizante'),
(5,'NutriÃ§Ã£o Animal'),
(2,'Semente');
/*!40000 ALTER TABLE `categoria_insumo` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `colheita`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `colheita` (
  `id_colheita` int(11) NOT NULL AUTO_INCREMENT,
  `id_plantio` int(11) NOT NULL,
  `data_colheita` date NOT NULL,
  `quantidade_kg` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id_colheita`),
  KEY `fk_colheita_plantio` (`id_plantio`),
  CONSTRAINT `fk_colheita_plantio` FOREIGN KEY (`id_plantio`) REFERENCES `plantio` (`id_plantio`),
  CONSTRAINT `ck_colheita_qtd` CHECK (`quantidade_kg` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `colheita` WRITE;
/*!40000 ALTER TABLE `colheita` DISABLE KEYS */;
INSERT INTO `colheita` VALUES
(1,1,'2025-04-06',174443.55),
(2,2,'2025-04-07',67706.55),
(3,3,'2026-04-08',82554.98),
(4,4,'2025-04-09',237398.95),
(5,5,'2025-04-10',237196.05),
(6,6,'2026-04-11',316904.38),
(7,7,'2025-04-12',254282.10),
(8,8,'2025-04-13',106317.31),
(9,9,'2026-04-14',133483.60),
(10,10,'2025-04-15',420237.57),
(11,11,'2025-04-16',290293.60),
(12,12,'2026-04-17',484984.29),
(13,13,'2025-04-18',356677.97),
(14,14,'2025-04-19',151362.19),
(15,15,'2026-04-20',140071.60),
(16,16,'2025-04-21',591561.68),
(17,17,'2025-04-22',385323.67),
(18,18,'2026-04-23',573053.66),
(19,19,'2025-04-24',389963.07),
(20,20,'2025-04-05',182391.25),
(21,21,'2026-04-06',182137.01),
(22,22,'2025-04-07',658341.81);
/*!40000 ALTER TABLE `colheita` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_colheita_bi
BEFORE INSERT ON colheita
FOR EACH ROW
BEGIN
  DECLARE v_data_plantio DATE;
  SELECT data_plantio INTO v_data_plantio FROM plantio WHERE id_plantio = NEW.id_plantio;
  IF NEW.data_colheita < v_data_plantio THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN06: data da colheita anterior a data de plantio.';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `cooperado`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cooperado` (
  `id_cooperado` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `cpf` char(14) NOT NULL,
  `email` varchar(100) NOT NULL,
  `data_nascimento` date NOT NULL,
  `data_adesao` date NOT NULL,
  `status` enum('ATIVO','SUSPENSO','DESLIGADO') NOT NULL DEFAULT 'ATIVO',
  `id_municipio` int(11) NOT NULL,
  PRIMARY KEY (`id_cooperado`),
  UNIQUE KEY `uq_cooperado_cpf` (`cpf`),
  UNIQUE KEY `uq_cooperado_email` (`email`),
  KEY `fk_cooperado_municipio` (`id_municipio`),
  KEY `idx_cooperado_status` (`status`),
  CONSTRAINT `fk_cooperado_municipio` FOREIGN KEY (`id_municipio`) REFERENCES `municipio` (`id_municipio`),
  CONSTRAINT `ck_cooperado_adesao` CHECK (`data_adesao` > `data_nascimento`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `cooperado` WRITE;
/*!40000 ALTER TABLE `cooperado` DISABLE KEYS */;
INSERT INTO `cooperado` VALUES
(1,'JosÃ© Carlos Ferreira','057.637.642-30','jose.ferreira@email.com','1960-01-01','2010-01-10','ATIVO',1),
(2,'Maria Aparecida Souza','456.264.527-23','maria.souza@email.com','1962-02-04','2011-06-10','ATIVO',2),
(3,'AntÃ´nio Marcos Oliveira','135.239.898-90','antonio.oliveira@email.com','1964-03-07','2012-11-10','ATIVO',3),
(4,'Ana Paula Rodrigues','174.887.976-62','ana.rodrigues@email.com','1966-04-10','2013-04-10','ATIVO',4),
(5,'JoÃ£o Batista Almeida','764.716.831-33','joao.almeida@email.com','1968-05-13','2014-09-10','ATIVO',5),
(6,'Francisca Lima Costa','814.946.969-43','francisca.costa@email.com','1970-06-16','2015-02-10','ATIVO',6),
(7,'Paulo Henrique Martins','026.669.804-31','paulo.martins@email.com','1972-07-19','2016-07-10','ATIVO',1),
(8,'Luciana Alves Pereira','138.890.514-69','luciana.pereira@email.com','1974-08-22','2017-12-10','ATIVO',1),
(9,'SebastiÃ£o Gomes Ribeiro','596.224.966-49','sebastiao.ribeiro@email.com','1976-09-25','2018-05-10','ATIVO',3),
(10,'Juliana Cristina Barbosa','380.266.985-89','juliana.barbosa@email.com','1978-10-01','2019-10-10','ATIVO',2),
(11,'Geraldo Magela Rocha','568.842.197-93','geraldo.rocha@email.com','1980-11-04','2020-03-10','ATIVO',4),
(12,'PatrÃ­cia Fernandes Dias','657.780.937-17','patricia.dias@email.com','1982-12-07','2021-08-10','ATIVO',5),
(13,'Marcos VinÃ­cius Teixeira','189.912.041-23','marcos.teixeira@email.com','1984-01-10','2022-01-10','ATIVO',6),
(14,'RosÃ¢ngela Mendes Cardoso','415.927.670-77','rosangela.cardoso@email.com','1986-02-13','2023-06-10','SUSPENSO',1),
(15,'Wellington AraÃºjo Nunes','564.515.113-50','wellington.nunes@email.com','1988-03-16','2010-11-10','DESLIGADO',7);
/*!40000 ALTER TABLE `cooperado` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_cooperado_au
AFTER UPDATE ON cooperado
FOR EACH ROW
BEGIN
  IF OLD.status <> NEW.status THEN
    INSERT INTO log_auditoria (tabela, operacao, id_registro, descricao, usuario_bd)
    VALUES ('cooperado', 'UPDATE', NEW.id_cooperado,
            CONCAT('Status alterado de ', OLD.status, ' para ', NEW.status),
            CURRENT_USER());
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `cota_capital`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cota_capital` (
  `id_cota` int(11) NOT NULL AUTO_INCREMENT,
  `id_cooperado` int(11) NOT NULL,
  `data_integralizacao` date NOT NULL,
  `valor` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id_cota`),
  KEY `fk_cota_cooperado` (`id_cooperado`),
  CONSTRAINT `fk_cota_cooperado` FOREIGN KEY (`id_cooperado`) REFERENCES `cooperado` (`id_cooperado`),
  CONSTRAINT `ck_cota_valor` CHECK (`valor` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `cota_capital` WRITE;
/*!40000 ALTER TABLE `cota_capital` DISABLE KEYS */;
INSERT INTO `cota_capital` VALUES
(1,1,'2010-01-10',6500.00),
(2,2,'2011-06-10',8000.00),
(3,3,'2012-11-10',9500.00),
(4,4,'2013-04-10',11000.00),
(5,5,'2014-09-10',5000.00),
(6,6,'2015-02-10',6500.00),
(7,7,'2016-07-10',8000.00),
(8,8,'2017-12-10',9500.00),
(9,9,'2018-05-10',11000.00),
(10,10,'2019-10-10',5000.00),
(11,11,'2020-03-10',6500.00),
(12,12,'2021-08-10',8000.00),
(13,13,'2022-01-10',9500.00),
(14,14,'2023-06-10',11000.00),
(15,15,'2010-11-10',5000.00),
(16,1,'2024-02-15',2000.00),
(17,3,'2024-04-15',2000.00),
(18,5,'2024-06-15',2000.00),
(19,7,'2024-08-15',2000.00),
(20,9,'2024-01-15',2000.00),
(21,11,'2024-03-15',2000.00),
(22,13,'2024-05-15',2000.00);
/*!40000 ALTER TABLE `cota_capital` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `cultura`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cultura` (
  `id_cultura` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(50) NOT NULL,
  `umidade_padrao` decimal(4,2) NOT NULL,
  PRIMARY KEY (`id_cultura`),
  UNIQUE KEY `uq_cultura_nome` (`nome`),
  CONSTRAINT `ck_cultura_umidade` CHECK (`umidade_padrao` between 0 and 30)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `cultura` WRITE;
/*!40000 ALTER TABLE `cultura` DISABLE KEYS */;
INSERT INTO `cultura` VALUES
(1,'Milho',14.00),
(2,'Soja',14.00),
(3,'CafÃ©',12.50),
(4,'FeijÃ£o',14.00),
(5,'Sorgo',13.00),
(6,'Trigo',13.00);
/*!40000 ALTER TABLE `cultura` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `estado`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `estado` (
  `id_estado` int(11) NOT NULL AUTO_INCREMENT,
  `sigla` char(2) NOT NULL,
  `nome` varchar(50) NOT NULL,
  PRIMARY KEY (`id_estado`),
  UNIQUE KEY `uq_estado_sigla` (`sigla`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `estado` WRITE;
/*!40000 ALTER TABLE `estado` DISABLE KEYS */;
INSERT INTO `estado` VALUES
(1,'MG','Minas Gerais'),
(2,'GO','GoiÃ¡s'),
(3,'SP','SÃ£o Paulo');
/*!40000 ALTER TABLE `estado` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `fornecedor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `fornecedor` (
  `id_fornecedor` int(11) NOT NULL AUTO_INCREMENT,
  `razao_social` varchar(120) NOT NULL,
  `cnpj` char(18) NOT NULL,
  `email` varchar(100) NOT NULL,
  `id_municipio` int(11) NOT NULL,
  PRIMARY KEY (`id_fornecedor`),
  UNIQUE KEY `uq_fornecedor_cnpj` (`cnpj`),
  KEY `fk_fornecedor_municipio` (`id_municipio`),
  CONSTRAINT `fk_fornecedor_municipio` FOREIGN KEY (`id_municipio`) REFERENCES `municipio` (`id_municipio`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `fornecedor` WRITE;
/*!40000 ALTER TABLE `fornecedor` DISABLE KEYS */;
INSERT INTO `fornecedor` VALUES
(1,'AgroNutri Fertilizantes Ltda','11.222.333/0001-01','vendas@agronutri.com.br',8),
(2,'Sementes Cerrado S.A.','22.333.444/0001-02','comercial@sementescerrado.com.br',1),
(3,'ProteÃ§Ã£o Verde Defensivos Ltda','33.444.555/0001-03','contato@protecaoverde.com.br',9),
(4,'CalcÃ¡rio Alto ParanaÃ­ba Ltda','44.555.666/0001-04','vendas@calcarioap.com.br',3),
(5,'Nutri Gado RaÃ§Ãµes Ltda','55.666.777/0001-05','pedidos@nutrigado.com.br',10),
(6,'GrÃ£o Forte Insumos AgrÃ­colas','66.777.888/0001-06','sac@graoforte.com.br',7);
/*!40000 ALTER TABLE `fornecedor` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `funcionario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `funcionario` (
  `id_funcionario` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `cpf` char(14) NOT NULL,
  `email` varchar(100) NOT NULL,
  `id_cargo` int(11) NOT NULL,
  `data_admissao` date NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id_funcionario`),
  UNIQUE KEY `uq_funcionario_cpf` (`cpf`),
  UNIQUE KEY `uq_funcionario_email` (`email`),
  KEY `fk_funcionario_cargo` (`id_cargo`),
  CONSTRAINT `fk_funcionario_cargo` FOREIGN KEY (`id_cargo`) REFERENCES `cargo` (`id_cargo`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `funcionario` WRITE;
/*!40000 ALTER TABLE `funcionario` DISABLE KEYS */;
INSERT INTO `funcionario` VALUES
(1,'Ricardo Tavares Lopes','279.570.439-66','ricardo.lopes@agrocoop.coop.br',1,'2015-02-01',1),
(2,'Camila Prado Moreira','086.484.550-00','camila.moreira@agrocoop.coop.br',1,'2019-08-12',1),
(3,'Diego Rezende Silva','299.748.997-54','diego.silva@agrocoop.coop.br',2,'2017-03-20',1),
(4,'Fernanda Couto Reis','305.413.855-30','fernanda.reis@agrocoop.coop.br',2,'2021-06-01',1),
(5,'Leandro Pires Campos','531.878.890-10','leandro.campos@agrocoop.coop.br',3,'2016-01-11',1),
(6,'Aline Batista Furtado','056.226.125-97','aline.furtado@agrocoop.coop.br',3,'2022-09-05',1),
(7,'Rafael Nogueira Melo','903.129.200-86','rafael.melo@agrocoop.coop.br',4,'2020-04-15',1),
(8,'Sandra Vieira Antunes','640.608.128-54','sandra.antunes@agrocoop.coop.br',5,'2012-07-01',1),
(9,'OtÃ¡vio BrandÃ£o Cunha','832.483.859-68','otavio.cunha@agrocoop.coop.br',2,'2014-05-10',0);
/*!40000 ALTER TABLE `funcionario` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `insumo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `insumo` (
  `id_insumo` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `id_categoria` int(11) NOT NULL,
  `id_fornecedor` int(11) NOT NULL,
  `unidade` enum('KG','LITRO','SACO','UNIDADE') NOT NULL,
  `preco_unitario` decimal(10,2) NOT NULL,
  `estoque` decimal(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id_insumo`),
  UNIQUE KEY `uq_insumo` (`nome`,`id_fornecedor`),
  KEY `fk_insumo_categoria` (`id_categoria`),
  KEY `fk_insumo_fornecedor` (`id_fornecedor`),
  CONSTRAINT `fk_insumo_categoria` FOREIGN KEY (`id_categoria`) REFERENCES `categoria_insumo` (`id_categoria`),
  CONSTRAINT `fk_insumo_fornecedor` FOREIGN KEY (`id_fornecedor`) REFERENCES `fornecedor` (`id_fornecedor`),
  CONSTRAINT `ck_insumo_preco` CHECK (`preco_unitario` >= 0),
  CONSTRAINT `ck_insumo_estoque` CHECK (`estoque` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `insumo` WRITE;
/*!40000 ALTER TABLE `insumo` DISABLE KEYS */;
INSERT INTO `insumo` VALUES
(1,'Adubo NPK 04-14-08',1,1,'SACO',189.90,900.00),
(2,'Ureia 45%',1,1,'SACO',165.00,656.00),
(3,'Cloreto de PotÃ¡ssio',1,6,'SACO',158.50,440.00),
(4,'Semente de Milho HÃ­brido AG-8088',2,2,'SACO',780.00,258.00),
(5,'Semente de Soja RR 7739',2,2,'SACO',410.00,275.00),
(6,'Semente de FeijÃ£o Carioca',2,2,'SACO',320.00,101.00),
(7,'Herbicida Glifosato 480',3,3,'LITRO',38.90,1947.00),
(8,'Fungicida Triazol',3,3,'LITRO',112.00,739.00),
(9,'Inseticida Piretroide',3,6,'LITRO',74.50,533.00),
(10,'CalcÃ¡rio DolomÃ­tico',4,4,'KG',0.18,340000.00),
(11,'Gesso AgrÃ­cola',4,4,'KG',0.22,250000.00),
(12,'Sal Mineral Bovino',5,5,'SACO',135.00,290.00),
(13,'RaÃ§Ã£o Vaca Leiteira 22%',5,5,'SACO',98.00,471.00),
(14,'Sulfato de AmÃ´nio',1,6,'SACO',142.00,450.00),
(15,'Ã“leo Mineral Adjuvante',3,3,'LITRO',22.00,983.00);
/*!40000 ALTER TABLE `insumo` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `item_pedido`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `item_pedido` (
  `id_item` int(11) NOT NULL AUTO_INCREMENT,
  `id_pedido` int(11) NOT NULL,
  `id_insumo` int(11) NOT NULL,
  `quantidade` decimal(10,2) NOT NULL,
  `preco_unitario` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_item`),
  UNIQUE KEY `uq_item` (`id_pedido`,`id_insumo`),
  KEY `fk_item_insumo` (`id_insumo`),
  CONSTRAINT `fk_item_insumo` FOREIGN KEY (`id_insumo`) REFERENCES `insumo` (`id_insumo`),
  CONSTRAINT `fk_item_pedido` FOREIGN KEY (`id_pedido`) REFERENCES `pedido_insumo` (`id_pedido`) ON DELETE CASCADE,
  CONSTRAINT `ck_item_qtd` CHECK (`quantidade` > 0),
  CONSTRAINT `ck_item_preco` CHECK (`preco_unitario` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `item_pedido` WRITE;
/*!40000 ALTER TABLE `item_pedido` DISABLE KEYS */;
INSERT INTO `item_pedido` VALUES
(1,1,2,9.00,165.00),
(2,1,15,17.00,22.00),
(3,2,5,34.00,410.00),
(4,2,12,32.00,135.00),
(5,2,10,20000.00,0.18),
(6,3,3,5.00,158.50),
(7,3,4,24.00,780.00),
(8,4,4,13.00,780.00),
(9,4,5,10.00,410.00),
(10,4,8,23.00,112.00),
(11,5,2,15.00,165.00),
(12,5,13,29.00,98.00),
(13,6,6,27.00,320.00),
(14,6,2,12.00,165.00),
(15,6,7,40.00,38.90),
(16,7,12,32.00,135.00),
(17,7,6,6.00,320.00),
(18,8,8,38.00,112.00),
(19,8,9,27.00,74.50),
(20,8,12,16.00,135.00),
(21,9,12,30.00,135.00),
(22,9,3,19.00,158.50),
(23,10,2,8.00,165.00),
(24,10,5,31.00,410.00),
(25,10,9,25.00,74.50),
(26,11,7,13.00,38.90),
(27,11,10,20000.00,0.18),
(28,12,9,15.00,74.50),
(29,12,3,36.00,158.50),
(30,12,10,20000.00,0.18),
(31,13,4,5.00,780.00),
(32,13,6,16.00,320.00);
/*!40000 ALTER TABLE `item_pedido` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_item_pedido_bi
BEFORE INSERT ON item_pedido
FOR EACH ROW
BEGIN
  DECLARE v_estoque DECIMAL(12,2);
  SELECT estoque INTO v_estoque FROM insumo WHERE id_insumo = NEW.id_insumo;
  IF NEW.quantidade > v_estoque THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN08: estoque insuficiente para o insumo solicitado.';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_item_pedido_ai
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
  UPDATE insumo SET estoque = estoque - NEW.quantidade WHERE id_insumo = NEW.id_insumo;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `log_auditoria`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_auditoria` (
  `id_log` int(11) NOT NULL AUTO_INCREMENT,
  `tabela` varchar(50) NOT NULL,
  `operacao` enum('INSERT','UPDATE','DELETE') NOT NULL,
  `id_registro` int(11) NOT NULL,
  `descricao` varchar(255) NOT NULL,
  `usuario_bd` varchar(100) NOT NULL,
  `data_hora` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_log`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `log_auditoria` WRITE;
/*!40000 ALTER TABLE `log_auditoria` DISABLE KEYS */;
INSERT INTO `log_auditoria` VALUES
(1,'recebimento','INSERT',1,'Recebimento de 31334.45 kg do cooperado 1 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(2,'recebimento','INSERT',2,'Recebimento de 24425.70 kg do cooperado 2 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(3,'recebimento','INSERT',3,'Recebimento de 8339.42 kg do cooperado 3 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(4,'recebimento','INSERT',4,'Recebimento de 14754.71 kg do cooperado 4 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(5,'recebimento','INSERT',5,'Recebimento de 21030.50 kg do cooperado 5 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(6,'recebimento','INSERT',6,'Recebimento de 15061.04 kg do cooperado 6 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(7,'recebimento','INSERT',7,'Recebimento de 31096.74 kg do cooperado 7 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(8,'recebimento','INSERT',8,'Recebimento de 11594.39 kg do cooperado 8 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(9,'recebimento','INSERT',9,'Recebimento de 8317.62 kg do cooperado 9 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(10,'recebimento','INSERT',10,'Recebimento de 18583.39 kg do cooperado 10 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(11,'recebimento','INSERT',11,'Recebimento de 25116.70 kg do cooperado 11 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(12,'recebimento','INSERT',12,'Recebimento de 19883.92 kg do cooperado 12 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(13,'recebimento','INSERT',13,'Recebimento de 18764.60 kg do cooperado 13 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(14,'recebimento','INSERT',14,'Recebimento de 24543.76 kg do cooperado 1 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(15,'recebimento','INSERT',15,'Recebimento de 4502.68 kg do cooperado 2 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(16,'recebimento','INSERT',16,'Recebimento de 29608.31 kg do cooperado 3 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(17,'recebimento','INSERT',17,'Recebimento de 11116.76 kg do cooperado 4 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(18,'recebimento','INSERT',18,'Recebimento de 17723.96 kg do cooperado 5 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(19,'recebimento','INSERT',19,'Recebimento de 31746.92 kg do cooperado 6 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(20,'recebimento','INSERT',20,'Recebimento de 25422.57 kg do cooperado 7 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(21,'recebimento','INSERT',21,'Recebimento de 8017.29 kg do cooperado 8 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(22,'recebimento','INSERT',22,'Recebimento de 13659.39 kg do cooperado 9 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(23,'recebimento','INSERT',23,'Recebimento de 19909.44 kg do cooperado 10 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(24,'recebimento','INSERT',24,'Recebimento de 31271.42 kg do cooperado 11 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(25,'recebimento','INSERT',25,'Recebimento de 28617.05 kg do cooperado 12 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(26,'recebimento','INSERT',26,'Recebimento de 23446.73 kg do cooperado 13 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(27,'recebimento','INSERT',27,'Recebimento de 3329.66 kg do cooperado 1 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(28,'recebimento','INSERT',28,'Recebimento de 21014.54 kg do cooperado 2 no armazem 2','root@localhost','2026-11-26 15:50:50'),
(29,'recebimento','INSERT',29,'Recebimento de 37152.09 kg do cooperado 3 no armazem 3','root@localhost','2026-11-26 15:50:50'),
(30,'recebimento','INSERT',30,'Recebimento de 19682.08 kg do cooperado 4 no armazem 1','root@localhost','2026-11-26 15:50:50'),
(31,'cooperado','UPDATE',14,'Status alterado de SUSPENSO para ATIVO','root@localhost','2026-11-26 15:50:50'),
(32,'cooperado','UPDATE',14,'Status alterado de ATIVO para SUSPENSO','root@localhost','2026-11-26 15:50:50');
/*!40000 ALTER TABLE `log_auditoria` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `maquina`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `maquina` (
  `id_maquina` int(11) NOT NULL AUTO_INCREMENT,
  `descricao` varchar(100) NOT NULL,
  `tipo` enum('TRATOR','COLHEITADEIRA','PULVERIZADOR','PLANTADEIRA') NOT NULL,
  `patrimonio` varchar(20) NOT NULL,
  `valor_hora` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_maquina`),
  UNIQUE KEY `uq_maquina_patrimonio` (`patrimonio`),
  CONSTRAINT `ck_maquina_valor` CHECK (`valor_hora` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `maquina` WRITE;
/*!40000 ALTER TABLE `maquina` DISABLE KEYS */;
INSERT INTO `maquina` VALUES
(1,'Trator John Deere 6125J','TRATOR','PAT-0001',250.00),
(2,'Trator Massey Ferguson 4292','TRATOR','PAT-0002',210.00),
(3,'Colheitadeira Case 7150','COLHEITADEIRA','PAT-0003',680.00),
(4,'Pulverizador Jacto Uniport 3030','PULVERIZADOR','PAT-0004',420.00),
(5,'Plantadeira Stara Absoluta 32','PLANTADEIRA','PAT-0005',360.00),
(6,'Colheitadeira New Holland CR5.85','COLHEITADEIRA','PAT-0006',720.00);
/*!40000 ALTER TABLE `maquina` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `municipio`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `municipio` (
  `id_municipio` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(80) NOT NULL,
  `id_estado` int(11) NOT NULL,
  PRIMARY KEY (`id_municipio`),
  UNIQUE KEY `uq_municipio_nome_estado` (`nome`,`id_estado`),
  KEY `fk_municipio_estado` (`id_estado`),
  CONSTRAINT `fk_municipio_estado` FOREIGN KEY (`id_estado`) REFERENCES `estado` (`id_estado`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `municipio` WRITE;
/*!40000 ALTER TABLE `municipio` DISABLE KEYS */;
INSERT INTO `municipio` VALUES
(9,'Campinas',3),
(4,'Carmo do ParanaÃ­ba',1),
(7,'Cristalina',2),
(3,'Lagoa Formosa',1),
(1,'Patos de Minas',1),
(2,'Presidente OlegÃ¡rio',1),
(10,'RibeirÃ£o Preto',3),
(6,'Rio ParanaÃ­ba',1),
(5,'SÃ£o Gotardo',1),
(8,'UberlÃ¢ndia',1);
/*!40000 ALTER TABLE `municipio` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `pagamento`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pagamento` (
  `id_pagamento` int(11) NOT NULL AUTO_INCREMENT,
  `id_recebimento` int(11) NOT NULL,
  `data_pagamento` date NOT NULL,
  `valor` decimal(12,2) NOT NULL,
  `forma` enum('PIX','TED','CREDITO_EM_CONTA') NOT NULL DEFAULT 'PIX',
  PRIMARY KEY (`id_pagamento`),
  UNIQUE KEY `uq_pagamento_recebimento` (`id_recebimento`),
  CONSTRAINT `fk_pagamento_recebimento` FOREIGN KEY (`id_recebimento`) REFERENCES `recebimento` (`id_recebimento`),
  CONSTRAINT `ck_pagamento_valor` CHECK (`valor` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `pagamento` WRITE;
/*!40000 ALTER TABLE `pagamento` DISABLE KEYS */;
INSERT INTO `pagamento` VALUES
(1,1,'2025-04-07',70850.55,'TED'),
(2,2,'2025-05-08',25411.22,'CREDITO_EM_CONTA'),
(3,3,'2025-06-09',209334.22,'PIX'),
(4,4,'2025-03-10',31793.81,'TED'),
(5,5,'2025-04-11',106614.93,'CREDITO_EM_CONTA'),
(6,6,'2025-05-12',16132.28,'PIX'),
(7,8,'2025-03-14',12417.79,'CREDITO_EM_CONTA'),
(8,9,'2025-04-15',211109.46,'PIX'),
(9,10,'2025-05-16',40762.54,'TED'),
(10,11,'2025-06-17',122800.49,'CREDITO_EM_CONTA'),
(11,12,'2025-03-18',21779.52,'PIX'),
(12,13,'2025-04-19',41698.92,'TED'),
(13,14,'2025-05-20',26561.00,'CREDITO_EM_CONTA'),
(14,15,'2025-06-21',106623.67,'PIX'),
(15,16,'2025-03-22',66652.96,'TED'),
(16,17,'2025-04-23',54272.29,'CREDITO_EM_CONTA'),
(17,18,'2025-05-24',18266.30,'PIX'),
(18,19,'2026-06-25',67177.50,'TED'),
(19,20,'2026-03-26',26054.23,'CREDITO_EM_CONTA'),
(20,21,'2026-04-27',191960.33,'PIX'),
(21,23,'2026-06-29',95061.99,'CREDITO_EM_CONTA'),
(22,24,'2026-03-30',32660.82,'PIX'),
(23,25,'2026-05-01',62881.20,'TED'),
(24,26,'2026-06-01',23822.17,'CREDITO_EM_CONTA'),
(25,27,'2026-06-06',81803.34,'PIX'),
(26,28,'2026-03-07',45792.69,'TED');
/*!40000 ALTER TABLE `pagamento` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `pedido_insumo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pedido_insumo` (
  `id_pedido` int(11) NOT NULL AUTO_INCREMENT,
  `id_cooperado` int(11) NOT NULL,
  `data_pedido` date NOT NULL,
  `status` enum('ABERTO','FATURADO','CANCELADO') NOT NULL DEFAULT 'ABERTO',
  PRIMARY KEY (`id_pedido`),
  KEY `fk_pedido_cooperado` (`id_cooperado`),
  CONSTRAINT `fk_pedido_cooperado` FOREIGN KEY (`id_cooperado`) REFERENCES `cooperado` (`id_cooperado`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `pedido_insumo` WRITE;
/*!40000 ALTER TABLE `pedido_insumo` DISABLE KEYS */;
INSERT INTO `pedido_insumo` VALUES
(1,1,'2025-02-03','FATURADO'),
(2,2,'2025-03-05','FATURADO'),
(3,3,'2025-04-07','FATURADO'),
(4,4,'2025-05-09','ABERTO'),
(5,5,'2025-06-11','FATURADO'),
(6,6,'2025-07-13','FATURADO'),
(7,7,'2025-08-15','FATURADO'),
(8,8,'2025-09-17','ABERTO'),
(9,9,'2025-01-19','FATURADO'),
(10,10,'2025-02-21','FATURADO'),
(11,11,'2025-03-23','FATURADO'),
(12,12,'2025-04-25','ABERTO'),
(13,13,'2025-09-10','CANCELADO');
/*!40000 ALTER TABLE `pedido_insumo` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `plantio`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `plantio` (
  `id_plantio` int(11) NOT NULL AUTO_INCREMENT,
  `id_talhao` int(11) NOT NULL,
  `id_cultura` int(11) NOT NULL,
  `id_safra` int(11) NOT NULL,
  `data_plantio` date NOT NULL,
  `data_colheita_prevista` date NOT NULL,
  PRIMARY KEY (`id_plantio`),
  UNIQUE KEY `uq_plantio` (`id_talhao`,`id_safra`,`id_cultura`),
  KEY `fk_plantio_cultura` (`id_cultura`),
  KEY `fk_plantio_safra` (`id_safra`),
  CONSTRAINT `fk_plantio_cultura` FOREIGN KEY (`id_cultura`) REFERENCES `cultura` (`id_cultura`),
  CONSTRAINT `fk_plantio_safra` FOREIGN KEY (`id_safra`) REFERENCES `safra` (`id_safra`),
  CONSTRAINT `fk_plantio_talhao` FOREIGN KEY (`id_talhao`) REFERENCES `talhao` (`id_talhao`),
  CONSTRAINT `ck_plantio_datas` CHECK (`data_colheita_prevista` > `data_plantio`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `plantio` WRITE;
/*!40000 ALTER TABLE `plantio` DISABLE KEYS */;
INSERT INTO `plantio` VALUES
(1,1,2,2,'2024-10-06','2025-03-06'),
(2,2,3,2,'2024-10-07','2025-03-07'),
(3,3,4,3,'2025-10-08','2026-03-08'),
(4,4,1,2,'2024-10-09','2025-03-09'),
(5,5,2,2,'2024-10-10','2025-03-10'),
(6,6,1,3,'2025-10-11','2026-03-11'),
(7,7,2,2,'2024-10-12','2025-03-12'),
(8,8,3,2,'2024-10-13','2025-03-13'),
(9,9,4,3,'2025-10-14','2026-03-14'),
(10,10,1,2,'2024-10-15','2025-03-15'),
(11,11,2,2,'2024-10-16','2025-03-16'),
(12,12,1,3,'2025-10-17','2026-03-17'),
(13,13,2,2,'2024-10-18','2025-03-18'),
(14,14,3,2,'2024-10-19','2025-03-19'),
(15,15,4,3,'2025-10-20','2026-03-20'),
(16,16,1,2,'2024-10-21','2025-03-21'),
(17,17,2,2,'2024-10-22','2025-03-22'),
(18,18,1,3,'2025-10-23','2026-03-23'),
(19,19,2,2,'2024-10-24','2025-03-24'),
(20,20,3,2,'2024-10-05','2025-03-05'),
(21,21,4,3,'2025-10-06','2026-03-06'),
(22,22,1,2,'2024-10-07','2025-03-07'),
(23,23,2,2,'2024-10-08','2025-03-08'),
(24,24,1,3,'2025-10-09','2026-03-09'),
(25,25,2,2,'2024-10-10','2025-03-10'),
(26,26,3,2,'2024-10-11','2025-03-11'),
(27,27,4,3,'2025-10-12','2026-03-12'),
(28,28,1,2,'2024-10-13','2025-03-13'),
(29,29,2,2,'2024-10-14','2025-03-14'),
(30,30,1,3,'2025-10-15','2026-03-15');
/*!40000 ALTER TABLE `plantio` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `preco_cultura`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `preco_cultura` (
  `id_preco` int(11) NOT NULL AUTO_INCREMENT,
  `id_cultura` int(11) NOT NULL,
  `data_vigencia` date NOT NULL,
  `valor_saca` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_preco`),
  UNIQUE KEY `uq_preco` (`id_cultura`,`data_vigencia`),
  KEY `idx_preco_cultura_data` (`id_cultura`,`data_vigencia` DESC),
  CONSTRAINT `fk_preco_cultura` FOREIGN KEY (`id_cultura`) REFERENCES `cultura` (`id_cultura`),
  CONSTRAINT `ck_preco_valor` CHECK (`valor_saca` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `preco_cultura` WRITE;
/*!40000 ALTER TABLE `preco_cultura` DISABLE KEYS */;
INSERT INTO `preco_cultura` VALUES
(1,1,'2024-01-01',62.00),
(2,1,'2025-01-01',65.72),
(3,1,'2025-07-01',63.86),
(4,2,'2024-01-01',128.00),
(5,2,'2025-01-01',135.68),
(6,2,'2025-07-01',131.84),
(7,3,'2024-01-01',1450.00),
(8,3,'2025-01-01',1537.00),
(9,3,'2025-07-01',1493.50),
(10,4,'2024-01-01',290.00),
(11,4,'2025-01-01',307.40),
(12,4,'2025-07-01',298.70),
(13,5,'2024-01-01',55.00),
(14,5,'2025-01-01',58.30),
(15,5,'2025-07-01',56.65),
(16,6,'2024-01-01',85.00),
(17,6,'2025-01-01',90.10),
(18,6,'2025-07-01',87.55);
/*!40000 ALTER TABLE `preco_cultura` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `propriedade`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `propriedade` (
  `id_propriedade` int(11) NOT NULL AUTO_INCREMENT,
  `id_cooperado` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `codigo_car` varchar(30) NOT NULL,
  `area_total_ha` decimal(10,2) NOT NULL,
  `id_municipio` int(11) NOT NULL,
  PRIMARY KEY (`id_propriedade`),
  UNIQUE KEY `uq_propriedade_car` (`codigo_car`),
  KEY `fk_propriedade_cooperado` (`id_cooperado`),
  KEY `fk_propriedade_municipio` (`id_municipio`),
  CONSTRAINT `fk_propriedade_cooperado` FOREIGN KEY (`id_cooperado`) REFERENCES `cooperado` (`id_cooperado`),
  CONSTRAINT `fk_propriedade_municipio` FOREIGN KEY (`id_municipio`) REFERENCES `municipio` (`id_municipio`),
  CONSTRAINT `ck_propriedade_area` CHECK (`area_total_ha` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `propriedade` WRITE;
/*!40000 ALTER TABLE `propriedade` DISABLE KEYS */;
INSERT INTO `propriedade` VALUES
(1,1,'Fazenda Boa Vista','MG-310152763-AB01',100.00,1),
(2,2,'SÃ­tio Santa Luzia','MG-310258872-AB02',120.00,2),
(3,3,'Fazenda Ãgua Limpa','MG-310343789-AB03',140.00,3),
(4,4,'Fazenda SÃ£o JosÃ©','MG-310458669-AB04',160.00,4),
(5,5,'SÃ­tio Recanto Verde','MG-310580754-AB05',180.00,5),
(6,6,'Fazenda TrÃªs Barras','MG-310699046-AB06',200.00,6),
(7,7,'Fazenda Bela Aurora','MG-310767791-AB07',220.00,1),
(8,8,'SÃ­tio CapÃ£o Alto','MG-310851778-AB08',240.00,1),
(9,9,'Fazenda Serra Negra','MG-310922377-AB09',260.00,3),
(10,10,'Fazenda ParaÃ­so','MG-311021267-AB10',280.00,2),
(11,11,'SÃ­tio CÃ³rrego Fundo','MG-311156510-AB11',300.00,4),
(12,12,'Fazenda Santa Rita','MG-311255670-AB12',320.00,5),
(13,13,'Fazenda Mata Seca','MG-311369816-AB13',340.00,6),
(14,14,'SÃ­tio Bom Jardim','MG-311460273-AB14',360.00,1),
(15,15,'Fazenda Vereda Grande','MG-311522190-AB15',380.00,7);
/*!40000 ALTER TABLE `propriedade` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `recebimento`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `recebimento` (
  `id_recebimento` int(11) NOT NULL AUTO_INCREMENT,
  `id_cooperado` int(11) NOT NULL,
  `id_armazem` int(11) NOT NULL,
  `id_cultura` int(11) NOT NULL,
  `id_safra` int(11) NOT NULL,
  `data_hora` datetime NOT NULL,
  `peso_kg` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id_recebimento`),
  KEY `fk_receb_cooperado` (`id_cooperado`),
  KEY `fk_receb_armazem` (`id_armazem`),
  KEY `fk_receb_cultura` (`id_cultura`),
  KEY `fk_receb_safra` (`id_safra`),
  KEY `idx_recebimento_data` (`data_hora`),
  CONSTRAINT `fk_receb_armazem` FOREIGN KEY (`id_armazem`) REFERENCES `armazem` (`id_armazem`),
  CONSTRAINT `fk_receb_cooperado` FOREIGN KEY (`id_cooperado`) REFERENCES `cooperado` (`id_cooperado`),
  CONSTRAINT `fk_receb_cultura` FOREIGN KEY (`id_cultura`) REFERENCES `cultura` (`id_cultura`),
  CONSTRAINT `fk_receb_safra` FOREIGN KEY (`id_safra`) REFERENCES `safra` (`id_safra`),
  CONSTRAINT `ck_receb_peso` CHECK (`peso_kg` > 0 and `peso_kg` <= 60000)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `recebimento` WRITE;
/*!40000 ALTER TABLE `recebimento` DISABLE KEYS */;
INSERT INTO `recebimento` VALUES
(1,1,2,2,2,'2025-04-02 08:07:00',31334.45),
(2,2,3,1,2,'2025-05-03 09:14:00',24425.70),
(3,3,1,3,2,'2025-06-04 10:21:00',8339.42),
(4,4,2,2,2,'2025-03-05 11:28:00',14754.71),
(5,5,3,4,2,'2025-04-06 12:35:00',21030.50),
(6,6,1,1,2,'2025-05-07 13:42:00',15061.04),
(7,7,2,2,2,'2025-06-08 14:49:00',31096.74),
(8,8,3,1,2,'2025-03-09 15:56:00',11594.39),
(9,9,1,3,2,'2025-04-10 16:03:00',8317.62),
(10,10,2,2,2,'2025-05-11 07:10:00',18583.39),
(11,11,3,4,2,'2025-06-12 08:17:00',25116.70),
(12,12,1,1,2,'2025-03-13 09:24:00',19883.92),
(13,13,2,2,2,'2025-04-14 10:31:00',18764.60),
(14,1,3,1,2,'2025-05-15 11:38:00',24543.76),
(15,2,1,3,2,'2025-06-16 12:45:00',4502.68),
(16,3,2,2,2,'2025-03-17 13:52:00',29608.31),
(17,4,3,4,2,'2025-04-18 14:59:00',11116.76),
(18,5,1,1,2,'2025-05-19 15:06:00',17723.96),
(19,6,2,2,3,'2026-06-20 16:13:00',31746.92),
(20,7,3,1,3,'2026-03-21 07:20:00',25422.57),
(21,8,1,3,3,'2026-04-22 08:27:00',8017.29),
(22,9,2,2,3,'2026-05-23 09:34:00',13659.39),
(23,10,3,4,3,'2026-06-24 10:41:00',19909.44),
(24,11,1,1,3,'2026-03-25 11:48:00',31271.42),
(25,12,2,2,3,'2026-04-26 12:55:00',28617.05),
(26,13,3,1,3,'2026-05-27 13:02:00',23446.73),
(27,1,1,3,3,'2026-06-01 14:09:00',3329.66),
(28,2,2,2,3,'2026-03-02 15:16:00',21014.54),
(29,3,3,4,3,'2026-04-03 16:23:00',37152.09),
(30,4,1,1,3,'2026-05-04 07:30:00',19682.08);
/*!40000 ALTER TABLE `recebimento` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_recebimento_bi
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_recebimento_ai
AFTER INSERT ON recebimento
FOR EACH ROW
BEGIN
  INSERT INTO log_auditoria (tabela, operacao, id_registro, descricao, usuario_bd)
  VALUES ('recebimento', 'INSERT', NEW.id_recebimento,
          CONCAT('Recebimento de ', NEW.peso_kg, ' kg do cooperado ', NEW.id_cooperado,
                 ' no armazem ', NEW.id_armazem),
          CURRENT_USER());
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `recomendacao_tecnica`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `recomendacao_tecnica` (
  `id_recomendacao` int(11) NOT NULL AUTO_INCREMENT,
  `id_visita` int(11) NOT NULL,
  `id_insumo` int(11) NOT NULL,
  `dose_por_ha` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_recomendacao`),
  UNIQUE KEY `uq_recomendacao` (`id_visita`,`id_insumo`),
  KEY `fk_recom_insumo` (`id_insumo`),
  CONSTRAINT `fk_recom_insumo` FOREIGN KEY (`id_insumo`) REFERENCES `insumo` (`id_insumo`),
  CONSTRAINT `fk_recom_visita` FOREIGN KEY (`id_visita`) REFERENCES `visita_tecnica` (`id_visita`) ON DELETE CASCADE,
  CONSTRAINT `ck_recom_dose` CHECK (`dose_por_ha` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `recomendacao_tecnica` WRITE;
/*!40000 ALTER TABLE `recomendacao_tecnica` DISABLE KEYS */;
INSERT INTO `recomendacao_tecnica` VALUES
(1,1,9,0.15),
(2,2,10,2000.00),
(3,3,8,0.50),
(4,4,8,0.60),
(5,5,1,400.00),
(6,5,2,150.00),
(7,8,9,0.20),
(8,8,15,0.50),
(9,9,11,1500.00),
(10,12,7,3.00),
(11,7,15,0.30),
(12,3,15,0.50);
/*!40000 ALTER TABLE `recomendacao_tecnica` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `safra`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `safra` (
  `id_safra` int(11) NOT NULL AUTO_INCREMENT,
  `descricao` varchar(20) NOT NULL,
  `ano_inicio` year(4) NOT NULL,
  `ano_fim` year(4) NOT NULL,
  PRIMARY KEY (`id_safra`),
  UNIQUE KEY `uq_safra_descricao` (`descricao`),
  CONSTRAINT `ck_safra_anos` CHECK (`ano_fim` >= `ano_inicio` and `ano_fim` - `ano_inicio` <= 1)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `safra` WRITE;
/*!40000 ALTER TABLE `safra` DISABLE KEYS */;
INSERT INTO `safra` VALUES
(1,'2023/2024',2023,2024),
(2,'2024/2025',2024,2025),
(3,'2025/2026',2025,2026);
/*!40000 ALTER TABLE `safra` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `talhao`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `talhao` (
  `id_talhao` int(11) NOT NULL AUTO_INCREMENT,
  `id_propriedade` int(11) NOT NULL,
  `identificacao` varchar(20) NOT NULL,
  `area_ha` decimal(10,2) NOT NULL,
  `tipo_solo` enum('ARGILOSO','ARENOSO','MISTO','LATOSSOLO') NOT NULL,
  PRIMARY KEY (`id_talhao`),
  UNIQUE KEY `uq_talhao` (`id_propriedade`,`identificacao`),
  CONSTRAINT `fk_talhao_propriedade` FOREIGN KEY (`id_propriedade`) REFERENCES `propriedade` (`id_propriedade`) ON DELETE CASCADE,
  CONSTRAINT `ck_talhao_area` CHECK (`area_ha` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `talhao` WRITE;
/*!40000 ALTER TABLE `talhao` DISABLE KEYS */;
INSERT INTO `talhao` VALUES
(1,1,'T01',45.00,'ARENOSO'),
(2,1,'T02',35.00,'MISTO'),
(3,2,'T01',54.00,'MISTO'),
(4,2,'T02',42.00,'LATOSSOLO'),
(5,3,'T01',63.00,'LATOSSOLO'),
(6,3,'T02',49.00,'ARGILOSO'),
(7,4,'T01',72.00,'ARGILOSO'),
(8,4,'T02',56.00,'ARENOSO'),
(9,5,'T01',81.00,'ARENOSO'),
(10,5,'T02',63.00,'MISTO'),
(11,6,'T01',90.00,'MISTO'),
(12,6,'T02',70.00,'LATOSSOLO'),
(13,7,'T01',99.00,'LATOSSOLO'),
(14,7,'T02',77.00,'ARGILOSO'),
(15,8,'T01',108.00,'ARGILOSO'),
(16,8,'T02',84.00,'ARENOSO'),
(17,9,'T01',117.00,'ARENOSO'),
(18,9,'T02',91.00,'MISTO'),
(19,10,'T01',126.00,'MISTO'),
(20,10,'T02',98.00,'LATOSSOLO'),
(21,11,'T01',135.00,'LATOSSOLO'),
(22,11,'T02',105.00,'ARGILOSO'),
(23,12,'T01',144.00,'ARGILOSO'),
(24,12,'T02',112.00,'ARENOSO'),
(25,13,'T01',153.00,'ARENOSO'),
(26,13,'T02',119.00,'MISTO'),
(27,14,'T01',162.00,'MISTO'),
(28,14,'T02',126.00,'LATOSSOLO'),
(29,15,'T01',171.00,'LATOSSOLO'),
(30,15,'T02',133.00,'ARGILOSO');
/*!40000 ALTER TABLE `talhao` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_talhao_bi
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `telefone_cooperado`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `telefone_cooperado` (
  `id_telefone` int(11) NOT NULL AUTO_INCREMENT,
  `id_cooperado` int(11) NOT NULL,
  `numero` varchar(20) NOT NULL,
  `tipo` enum('CELULAR','FIXO','WHATSAPP') NOT NULL DEFAULT 'CELULAR',
  PRIMARY KEY (`id_telefone`),
  UNIQUE KEY `uq_telefone` (`id_cooperado`,`numero`),
  CONSTRAINT `fk_telefone_cooperado` FOREIGN KEY (`id_cooperado`) REFERENCES `cooperado` (`id_cooperado`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `telefone_cooperado` WRITE;
/*!40000 ALTER TABLE `telefone_cooperado` DISABLE KEYS */;
INSERT INTO `telefone_cooperado` VALUES
(1,1,'(34) 99489-2188','WHATSAPP'),
(2,2,'(34) 99364-5503','WHATSAPP'),
(3,3,'(34) 99187-7820','WHATSAPP'),
(4,3,'(34) 3831-6849','FIXO'),
(5,4,'(34) 98377-9623','WHATSAPP'),
(6,5,'(34) 99125-5991','WHATSAPP'),
(7,6,'(34) 99569-3344','WHATSAPP'),
(8,6,'(34) 3896-6808','FIXO'),
(9,7,'(34) 99953-8751','WHATSAPP'),
(10,8,'(34) 98618-6369','WHATSAPP'),
(11,9,'(34) 99246-1566','WHATSAPP'),
(12,9,'(34) 3889-4917','FIXO'),
(13,10,'(34) 99322-8673','WHATSAPP'),
(14,11,'(34) 98866-5409','WHATSAPP'),
(15,12,'(34) 98684-6586','WHATSAPP'),
(16,12,'(34) 3835-9404','FIXO'),
(17,13,'(34) 99823-5273','WHATSAPP'),
(18,14,'(34) 98108-2293','WHATSAPP'),
(19,15,'(34) 98579-6176','WHATSAPP'),
(20,15,'(34) 3824-4154','FIXO');
/*!40000 ALTER TABLE `telefone_cooperado` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `visita_tecnica`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `visita_tecnica` (
  `id_visita` int(11) NOT NULL AUTO_INCREMENT,
  `id_propriedade` int(11) NOT NULL,
  `id_funcionario` int(11) NOT NULL,
  `data_visita` date NOT NULL,
  `observacoes` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id_visita`),
  KEY `fk_visita_propriedade` (`id_propriedade`),
  KEY `fk_visita_funcionario` (`id_funcionario`),
  CONSTRAINT `fk_visita_funcionario` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionario` (`id_funcionario`),
  CONSTRAINT `fk_visita_propriedade` FOREIGN KEY (`id_propriedade`) REFERENCES `propriedade` (`id_propriedade`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `visita_tecnica` WRITE;
/*!40000 ALTER TABLE `visita_tecnica` DISABLE KEYS */;
INSERT INTO `visita_tecnica` VALUES
(1,1,2,'2025-02-04','AvaliaÃ§Ã£o de lavoura de milho; presenÃ§a de cigarrinha em baixa infestaÃ§Ã£o.'),
(2,2,3,'2025-03-06','AnÃ¡lise de solo indica necessidade de calagem.'),
(3,3,4,'2025-04-08','Soja em estÃ¡dio R3, recomenda-se fungicida preventivo.'),
(4,4,1,'2025-05-10','CafÃ© com sinais de ferrugem; aplicar triazol.'),
(5,5,2,'2025-06-12','Planejamento de adubaÃ§Ã£o para a prÃ³xima safra.'),
(6,6,3,'2025-07-14','FeijÃ£o com bom desenvolvimento, sem pragas relevantes.'),
(7,7,4,'2025-08-16','OrientaÃ§Ã£o sobre regulagem de pulverizador.'),
(8,8,1,'2025-09-18','Monitoramento de lagarta-do-cartucho no milho.'),
(9,9,2,'2025-10-20','RecomendaÃ§Ã£o de gessagem em Ã¡rea de cerrado.'),
(10,10,3,'2025-11-22','AvaliaÃ§Ã£o pÃ³s-colheita e manejo de palhada.'),
(11,11,4,'2025-01-24','Vistoria para financiamento de custeio.'),
(12,12,1,'2025-02-26','Acompanhamento de plantio direto.');
/*!40000 ALTER TABLE `visita_tecnica` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_visita_bi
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_extrato_cooperado` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_extrato_cooperado`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pagar_recebimento` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pagar_recebimento`(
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

  
  SELECT valor_saca INTO v_preco FROM preco_cultura
   WHERE id_cultura = v_cultura AND data_vigencia <= v_data
   ORDER BY data_vigencia DESC LIMIT 1;

  SET v_fator = 1
      - GREATEST(v_umid - v_padrao, 0) * 0.015
      - GREATEST(v_imp - 1, 0) * 0.01;

  INSERT INTO pagamento (id_recebimento, data_pagamento, valor, forma)
  VALUES (p_id_recebimento, DATE_ADD(v_data, INTERVAL 5 DAY),
          ROUND(v_peso / 60 * v_preco * v_fator, 2), p_forma);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

