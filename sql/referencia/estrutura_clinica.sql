-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: gestao_clinica
-- ------------------------------------------------------
-- Server version	8.0.45

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `gestao_clinica`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `gestao_clinica` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `gestao_clinica`;

--
-- Table structure for table `consulta_tratamento`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `consulta_tratamento` (
  `consulta_id` int unsigned NOT NULL,
  `tratamento_id` int unsigned NOT NULL,
  `quantidade` int unsigned NOT NULL DEFAULT '1',
  `preco_unitario` decimal(12,2) NOT NULL,
  `observacoes` text,
  PRIMARY KEY (`consulta_id`,`tratamento_id`),
  KEY `fk_ct_tratamento` (`tratamento_id`),
  CONSTRAINT `fk_ct_consulta` FOREIGN KEY (`consulta_id`) REFERENCES `consultas` (`consulta_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_ct_tratamento` FOREIGN KEY (`tratamento_id`) REFERENCES `tratamentos` (`tratamento_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_ct_preco` CHECK ((`preco_unitario` >= 0)),
  CONSTRAINT `chk_ct_quantidade` CHECK ((`quantidade` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `consultas`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `consultas` (
  `consulta_id` int unsigned NOT NULL AUTO_INCREMENT,
  `paciente_id` int unsigned NOT NULL,
  `medico_id` int unsigned NOT NULL,
  `data_consulta` datetime NOT NULL,
  `motivo` varchar(255) DEFAULT NULL,
  `diagnostico` text,
  `observacoes` text,
  `valor_consulta` decimal(12,2) NOT NULL DEFAULT '0.00',
  `estado` enum('AGENDADA','CONFIRMADA','REALIZADA','CANCELADA') NOT NULL DEFAULT 'AGENDADA',
  `data_criacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`consulta_id`),
  KEY `idx_consulta_paciente_data` (`paciente_id`,`data_consulta`),
  KEY `idx_consulta_medico_data` (`medico_id`,`data_consulta`),
  KEY `idx_consulta_estado_data` (`estado`,`data_consulta`),
  CONSTRAINT `fk_consulta_medico` FOREIGN KEY (`medico_id`) REFERENCES `medicos` (`medico_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_consulta_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `pacientes` (`paciente_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_consulta_valor` CHECK ((`valor_consulta` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`clinica_audit_definer`@`localhost`*/ /*!50003 TRIGGER `trg_v_consultas_update` AFTER UPDATE ON `consultas` FOR EACH ROW BEGIN

    DECLARE v_usuario_id INT UNSIGNED DEFAULT NULL;

    SELECT MAX(usuario_id)
    INTO v_usuario_id

    FROM clinica_seguranca.usuarios

    WHERE mysql_username =
        SUBSTRING_INDEX(USER(), '@', 1);

    IF NOT (OLD.estado <=> NEW.estado)
       OR NOT (
           OLD.data_consulta <=> NEW.data_consulta
       )
       OR NOT (
           OLD.diagnostico <=> NEW.diagnostico
       )
       OR NOT (
           OLD.observacoes <=> NEW.observacoes
       )
    THEN

        INSERT INTO
            clinica_seguranca.historico_alteracoes
        (
            usuario_id,
            tabela,
            operacao,
            registo_id,
            dados_anteriores,
            dados_novos
        )
        VALUES
        (
            v_usuario_id,
            'gestao_clinica.consultas',
            'UPDATE',
            NEW.consulta_id,

            JSON_OBJECT(
                'estado', OLD.estado,
                'data_consulta', OLD.data_consulta,
                'conta_mysql', USER()
            ),

            JSON_OBJECT(
                'estado', NEW.estado,
                'data_consulta', NEW.data_consulta,
                'diagnostico_alterado',
                    NOT (
                        OLD.diagnostico
                        <=> NEW.diagnostico
                    ),
                'observacoes_alteradas',
                    NOT (
                        OLD.observacoes
                        <=> NEW.observacoes
                    )
            )
        );

    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `especialidades`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `especialidades` (
  `especialidade_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `estado` enum('ATIVO','INATIVO') NOT NULL DEFAULT 'ATIVO',
  PRIMARY KEY (`especialidade_id`),
  UNIQUE KEY `uk_especialidade_nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `faturas`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `faturas` (
  `fatura_id` int unsigned NOT NULL AUTO_INCREMENT,
  `consulta_id` int unsigned NOT NULL,
  `numero_fatura` varchar(40) NOT NULL,
  `data_emissao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `valor_total` decimal(12,2) NOT NULL,
  `estado` enum('EMITIDA','ANULADA') NOT NULL DEFAULT 'EMITIDA',
  PRIMARY KEY (`fatura_id`),
  UNIQUE KEY `uk_fatura_numero` (`numero_fatura`),
  UNIQUE KEY `uk_fatura_consulta` (`consulta_id`),
  KEY `idx_fatura_data` (`data_emissao`),
  CONSTRAINT `fk_fatura_consulta` FOREIGN KEY (`consulta_id`) REFERENCES `consultas` (`consulta_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_fatura_valor` CHECK ((`valor_total` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `medico_especialidade`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `medico_especialidade` (
  `medico_id` int unsigned NOT NULL,
  `especialidade_id` int unsigned NOT NULL,
  PRIMARY KEY (`medico_id`,`especialidade_id`),
  KEY `fk_me_especialidade` (`especialidade_id`),
  CONSTRAINT `fk_me_especialidade` FOREIGN KEY (`especialidade_id`) REFERENCES `especialidades` (`especialidade_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_me_medico` FOREIGN KEY (`medico_id`) REFERENCES `medicos` (`medico_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `medicos`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `medicos` (
  `medico_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) NOT NULL,
  `numero_ordem` varchar(30) NOT NULL,
  `telefone` varchar(25) DEFAULT NULL,
  `email` varchar(150) NOT NULL,
  `estado` enum('ATIVO','INATIVO') NOT NULL DEFAULT 'ATIVO',
  `data_criacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `usuario_id` int unsigned DEFAULT NULL,
  PRIMARY KEY (`medico_id`),
  UNIQUE KEY `uk_medico_ordem` (`numero_ordem`),
  UNIQUE KEY `uk_medico_email` (`email`),
  UNIQUE KEY `uk_medico_usuario` (`usuario_id`),
  KEY `idx_medico_nome` (`nome`),
  CONSTRAINT `fk_medico_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_seguranca`.`usuarios` (`usuario_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pacientes`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pacientes` (
  `paciente_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) NOT NULL,
  `nif` varchar(9) DEFAULT NULL,
  `data_nascimento` date NOT NULL,
  `sexo` enum('M','F','OUTRO','NAO_INFORMADO') NOT NULL DEFAULT 'NAO_INFORMADO',
  `telefone` varchar(25) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `morada` varchar(255) DEFAULT NULL,
  `estado` enum('ATIVO','INATIVO') NOT NULL DEFAULT 'ATIVO',
  `data_criacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`paciente_id`),
  UNIQUE KEY `uk_paciente_nif` (`nif`),
  KEY `idx_paciente_nome` (`nome`),
  KEY `idx_paciente_estado` (`estado`),
  CONSTRAINT `chk_paciente_nif` CHECK (((`nif` is null) or regexp_like(`nif`,_utf8mb4'^[0-9]{9}$')))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pagamentos`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pagamentos` (
  `pagamento_id` int unsigned NOT NULL AUTO_INCREMENT,
  `fatura_id` int unsigned NOT NULL,
  `data_pagamento` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `valor` decimal(12,2) NOT NULL,
  `metodo_pagamento` enum('DINHEIRO','CARTAO','TRANSFERENCIA','OUTRO') NOT NULL,
  `referencia` varchar(100) DEFAULT NULL,
  `estado` enum('CONFIRMADO','PENDENTE','ANULADO') NOT NULL DEFAULT 'CONFIRMADO',
  PRIMARY KEY (`pagamento_id`),
  UNIQUE KEY `uk_pagamento_referencia` (`referencia`),
  KEY `idx_pagamento_fatura` (`fatura_id`),
  KEY `idx_pagamento_data` (`data_pagamento`),
  CONSTRAINT `fk_pagamento_fatura` FOREIGN KEY (`fatura_id`) REFERENCES `faturas` (`fatura_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_pagamento_valor` CHECK ((`valor` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`clinica_audit_definer`@`localhost`*/ /*!50003 TRIGGER `trg_v_pagamentos_insert` AFTER INSERT ON `pagamentos` FOR EACH ROW BEGIN

    DECLARE v_usuario_id INT UNSIGNED DEFAULT NULL;

    SELECT MAX(usuario_id)
    INTO v_usuario_id

    FROM clinica_seguranca.usuarios

    WHERE mysql_username =
        SUBSTRING_INDEX(USER(), '@', 1);

    INSERT INTO
        clinica_seguranca.historico_alteracoes
    (
        usuario_id,
        tabela,
        operacao,
        registo_id,
        dados_anteriores,
        dados_novos
    )
    VALUES
    (
        v_usuario_id,
        'gestao_clinica.pagamentos',
        'INSERT',
        NEW.pagamento_id,
        NULL,

        JSON_OBJECT(
            'pagamento_id', NEW.pagamento_id,
            'fatura_id', NEW.fatura_id,
            'conta_mysql', USER()
        )
    );

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tratamentos`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tratamentos` (
  `tratamento_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) NOT NULL,
  `descricao` text,
  `preco` decimal(12,2) NOT NULL,
  `estado` enum('ATIVO','INATIVO') NOT NULL DEFAULT 'ATIVO',
  PRIMARY KEY (`tratamento_id`),
  UNIQUE KEY `uk_tratamento_nome` (`nome`),
  CONSTRAINT `chk_tratamento_preco` CHECK ((`preco` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `vw_agenda_recepcao`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_agenda_recepcao` AS SELECT 
 1 AS `consulta_id`,
 1 AS `paciente`,
 1 AS `medico`,
 1 AS `data_consulta`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_consultas`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_consultas` AS SELECT 
 1 AS `consulta_id`,
 1 AS `paciente`,
 1 AS `medico`,
 1 AS `data_consulta`,
 1 AS `valor_consulta`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_consultas_faturacao`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_consultas_faturacao` AS SELECT 
 1 AS `consulta_id`,
 1 AS `paciente`,
 1 AS `data_consulta`,
 1 AS `valor_consulta`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_dashboard`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_dashboard` AS SELECT 
 1 AS `total_pacientes`,
 1 AS `total_medicos`,
 1 AS `total_consultas`,
 1 AS `total_faturado`,
 1 AS `total_recebido`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_financeiro_seguro`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_financeiro_seguro` AS SELECT 
 1 AS `fatura_id`,
 1 AS `numero_fatura`,
 1 AS `data_emissao`,
 1 AS `valor_total`,
 1 AS `total_pago`,
 1 AS `saldo`,
 1 AS `situacao`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_medicos_especialidades`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_medicos_especialidades` AS SELECT 
 1 AS `medico_id`,
 1 AS `medico`,
 1 AS `especialidade`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_meus_pacientes`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_meus_pacientes` AS SELECT 
 1 AS `paciente_id`,
 1 AS `nome`,
 1 AS `data_nascimento`,
 1 AS `sexo`,
 1 AS `telefone`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_minhas_consultas`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_minhas_consultas` AS SELECT 
 1 AS `consulta_id`,
 1 AS `data_consulta`,
 1 AS `paciente_id`,
 1 AS `paciente`,
 1 AS `motivo`,
 1 AS `diagnostico`,
 1 AS `observacoes`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_situacao_financeira`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_situacao_financeira` AS SELECT 
 1 AS `fatura_id`,
 1 AS `numero_fatura`,
 1 AS `data_emissao`,
 1 AS `valor_total`,
 1 AS `total_pago`,
 1 AS `saldo`,
 1 AS `situacao`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_tratamentos_consulta`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_tratamentos_consulta` AS SELECT 
 1 AS `consulta_id`,
 1 AS `tratamento`,
 1 AS `quantidade`,
 1 AS `preco_unitario`,
 1 AS `subtotal`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'gestao_clinica'
--

--
-- Dumping routines for database 'gestao_clinica'
--
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_agendar_consulta`(
    IN p_paciente_id INT UNSIGNED,
    IN p_medico_id INT UNSIGNED,
    IN p_data_consulta DATETIME,
    IN p_motivo VARCHAR(255),
    IN p_valor DECIMAL(12,2)
)
BEGIN

    DECLARE v_medico INT UNSIGNED DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM clinica_seguranca.usuarios u
        INNER JOIN clinica_seguranca.perfis p
            ON p.perfil_id = u.perfil_id
        WHERE u.mysql_username =
              SUBSTRING_INDEX(USER(), '@', 1)
        AND u.estado = 'ATIVO'
        AND p.nome = 'RECECIONISTA'
        AND p.estado = 'ATIVO'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Acesso não autorizado';

    END IF;

    IF p_data_consulta IS NULL
       OR p_data_consulta < CURRENT_TIMESTAMP THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Data de consulta inválida';

    END IF;

    IF p_valor IS NULL OR p_valor < 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Valor inválido';

    END IF;

    START TRANSACTION;

    SELECT medico_id
    INTO v_medico
    FROM medicos
    WHERE medico_id = p_medico_id
    AND estado = 'ATIVO'
    FOR UPDATE;

    IF v_medico IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Médico indisponível';

    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pacientes
        WHERE paciente_id = p_paciente_id
        AND estado = 'ATIVO'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Paciente indisponível';

    END IF;

    IF EXISTS (
        SELECT 1
        FROM consultas
        WHERE medico_id = p_medico_id
        AND data_consulta = p_data_consulta
        AND estado <> 'CANCELADA'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Horário ocupado';

    END IF;

    INSERT INTO consultas (
        paciente_id,
        medico_id,
        data_consulta,
        motivo,
        valor_consulta,
        estado
    )
    VALUES (
        p_paciente_id,
        p_medico_id,
        p_data_consulta,
        p_motivo,
        p_valor,
        'AGENDADA'
    );

    COMMIT;

    SELECT LAST_INSERT_ID() AS consulta_id;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_atualizar_diagnostico`(
    IN p_consulta_id INT UNSIGNED,
    IN p_diagnostico TEXT,
    IN p_observacoes TEXT
)
BEGIN

    UPDATE consultas c

    INNER JOIN medicos m
        ON m.medico_id = c.medico_id

    INNER JOIN clinica_seguranca.usuarios u
        ON u.usuario_id = m.usuario_id

    INNER JOIN clinica_seguranca.perfis p
        ON p.perfil_id = u.perfil_id

    SET
        c.diagnostico = p_diagnostico,
        c.observacoes = p_observacoes

    WHERE c.consulta_id = p_consulta_id
    AND u.mysql_username =
        SUBSTRING_INDEX(USER(), '@', 1)
    AND u.estado = 'ATIVO'
    AND p.nome = 'MEDICO'
    AND p.estado = 'ATIVO'
    AND m.estado = 'ATIVO'
    AND c.estado IN ('CONFIRMADA', 'REALIZADA');

    IF ROW_COUNT() = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Consulta não autorizada ou sem alterações';

    END IF;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cadastrar_paciente`(
    IN p_nome VARCHAR(150),
    IN p_nif VARCHAR(9),
    IN p_data_nascimento DATE,
    IN p_sexo VARCHAR(20),
    IN p_telefone VARCHAR(25),
    IN p_email VARCHAR(150),
    IN p_morada VARCHAR(255)
)
BEGIN

    IF p_nome IS NULL OR TRIM(p_nome) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Nome obrigatório';
    END IF;

    IF p_data_nascimento IS NULL
       OR p_data_nascimento > CURRENT_DATE() THEN

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Data de nascimento inválida';
    END IF;

    INSERT INTO pacientes (
        nome,
        nif,
        data_nascimento,
        sexo,
        telefone,
        email,
        morada
    )
    VALUES (
        p_nome,
        NULLIF(TRIM(p_nif), ''),
        p_data_nascimento,
        p_sexo,
        p_telefone,
        p_email,
        p_morada
    );

    SELECT LAST_INSERT_ID() AS paciente_id;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_emitir_fatura`(
    IN p_consulta_id INT UNSIGNED,
    IN p_numero_fatura VARCHAR(40)
)
BEGIN

    DECLARE v_valor_consulta DECIMAL(12,2);
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_estado VARCHAR(20);
    DECLARE v_existe INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_existe
    FROM consultas
    WHERE consulta_id = p_consulta_id;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Consulta inexistente';
    END IF;

    SELECT valor_consulta, estado
    INTO v_valor_consulta, v_estado
    FROM consultas
    WHERE consulta_id = p_consulta_id
    FOR UPDATE;

    IF v_estado <> 'REALIZADA' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Consulta não realizada';
    END IF;

    SELECT
        v_valor_consulta +
        COALESCE(SUM(quantidade * preco_unitario), 0)
    INTO v_total
    FROM consulta_tratamento
    WHERE consulta_id = p_consulta_id;

    INSERT INTO faturas (
        consulta_id,
        numero_fatura,
        valor_total
    )
    VALUES (
        p_consulta_id,
        p_numero_fatura,
        v_total
    );

    COMMIT;

    SELECT
        LAST_INSERT_ID() AS fatura_id,
        v_total AS valor_total;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registar_pagamento`(
    IN p_fatura_id INT UNSIGNED,
    IN p_valor DECIMAL(12,2),
    IN p_metodo VARCHAR(30),
    IN p_referencia VARCHAR(100)
)
BEGIN

    DECLARE v_total DECIMAL(12,2);
    DECLARE v_pago DECIMAL(12,2);
    DECLARE v_estado VARCHAR(20);
    DECLARE v_existe INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_valor IS NULL OR p_valor <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Valor de pagamento inválido';
    END IF;

    SELECT COUNT(*)
    INTO v_existe
    FROM faturas
    WHERE fatura_id = p_fatura_id;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fatura inexistente';
    END IF;

    SELECT valor_total, estado
    INTO v_total, v_estado
    FROM faturas
    WHERE fatura_id = p_fatura_id
    FOR UPDATE;

    IF v_estado = 'ANULADA' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fatura anulada';
    END IF;

    SELECT COALESCE(SUM(valor), 0)
    INTO v_pago
    FROM pagamentos
    WHERE fatura_id = p_fatura_id
    AND estado = 'CONFIRMADO';

    IF p_valor > (v_total - v_pago) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pagamento superior ao saldo';
    END IF;

    INSERT INTO pagamentos (
        fatura_id,
        valor,
        metodo_pagamento,
        referencia,
        estado
    )
    VALUES (
        p_fatura_id,
        p_valor,
        p_metodo,
        NULLIF(TRIM(p_referencia), ''),
        'CONFIRMADO'
    );

    COMMIT;

    SELECT
        LAST_INSERT_ID() AS pagamento_id,
        v_total - v_pago - p_valor AS saldo_restante;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registar_tratamento`(
    IN p_consulta_id INT UNSIGNED,
    IN p_tratamento_id INT UNSIGNED,
    IN p_quantidade INT UNSIGNED,
    IN p_observacoes TEXT
)
BEGIN

    DECLARE v_consulta INT UNSIGNED DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT c.consulta_id
    INTO v_consulta
    FROM consultas c
    INNER JOIN medicos m
        ON m.medico_id = c.medico_id
    INNER JOIN clinica_seguranca.usuarios u
        ON u.usuario_id = m.usuario_id
    INNER JOIN clinica_seguranca.perfis p
        ON p.perfil_id = u.perfil_id
    WHERE c.consulta_id = p_consulta_id
    AND u.mysql_username =
        SUBSTRING_INDEX(USER(), '@', 1)
    AND u.estado = 'ATIVO'
    AND p.nome = 'MEDICO'
    AND p.estado = 'ATIVO'
    AND m.estado = 'ATIVO'
    AND c.estado IN ('CONFIRMADA', 'REALIZADA')
    FOR UPDATE;

    IF v_consulta IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Consulta não autorizada';

    END IF;

    IF EXISTS (
        SELECT 1
        FROM faturas
        WHERE consulta_id = p_consulta_id
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Consulta já faturada';

    END IF;

    INSERT INTO consulta_tratamento (
        consulta_id,
        tratamento_id,
        quantidade,
        preco_unitario,
        observacoes
    )
    SELECT
        p_consulta_id,
        tratamento_id,
        p_quantidade,
        preco,
        p_observacoes
    FROM tratamentos
    WHERE tratamento_id = p_tratamento_id
    AND estado = 'ATIVO';

    IF ROW_COUNT() = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tratamento indisponível';

    END IF;

    COMMIT;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `clinica_seguranca`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `clinica_seguranca` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `clinica_seguranca`;

--
-- Table structure for table `historico_alteracoes`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `historico_alteracoes` (
  `historico_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned DEFAULT NULL,
  `schema_nome` varchar(64) NOT NULL,
  `tabela_nome` varchar(64) NOT NULL,
  `registo_id` varchar(150) NOT NULL,
  `operacao` enum('INSERT','UPDATE','DELETE') NOT NULL,
  `valor_anterior` json DEFAULT NULL,
  `valor_novo` json DEFAULT NULL,
  `data_alteracao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`historico_id`),
  KEY `idx_historico_usuario` (`usuario_id`),
  KEY `idx_historico_data` (`data_alteracao`),
  KEY `idx_historico_tabela` (`schema_nome`,`tabela_nome`,`registo_id`),
  CONSTRAINT `fk_historico_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`usuario_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `perfil_permissao`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `perfil_permissao` (
  `perfil_id` int unsigned NOT NULL,
  `permissao_id` int unsigned NOT NULL,
  PRIMARY KEY (`perfil_id`,`permissao_id`),
  KEY `fk_pp_permissao` (`permissao_id`),
  CONSTRAINT `fk_pp_perfil` FOREIGN KEY (`perfil_id`) REFERENCES `perfis` (`perfil_id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_pp_permissao` FOREIGN KEY (`permissao_id`) REFERENCES `permissoes` (`permissao_id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `perfis`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `perfis` (
  `perfil_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nome` varchar(50) NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `estado` enum('ATIVO','INATIVO') NOT NULL DEFAULT 'ATIVO',
  PRIMARY KEY (`perfil_id`),
  UNIQUE KEY `uk_perfis_nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `permissoes`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissoes` (
  `permissao_id` int unsigned NOT NULL AUTO_INCREMENT,
  `codigo` varchar(80) NOT NULL,
  `descricao` varchar(255) NOT NULL,
  `modulo` varchar(60) NOT NULL,
  PRIMARY KEY (`permissao_id`),
  UNIQUE KEY `uk_permissoes_codigo` (`codigo`),
  KEY `idx_permissoes_modulo` (`modulo`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `registo_acessos`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registo_acessos` (
  `acesso_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned DEFAULT NULL,
  `login_tentado` varchar(60) NOT NULL,
  `endereco_ip` varchar(45) DEFAULT NULL,
  `resultado` enum('SUCESSO','FALHA') NOT NULL,
  `motivo` varchar(255) DEFAULT NULL,
  `data_acesso` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`acesso_id`),
  KEY `idx_acesso_usuario` (`usuario_id`),
  KEY `idx_acesso_data` (`data_acesso`),
  KEY `idx_acesso_resultado` (`resultado`),
  CONSTRAINT `fk_acesso_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`usuario_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `registo_atividades`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registo_atividades` (
  `atividade_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned NOT NULL,
  `modulo` varchar(60) NOT NULL,
  `operacao` varchar(50) NOT NULL,
  `descricao` text,
  `resultado` enum('SUCESSO','FALHA') NOT NULL,
  `data_atividade` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`atividade_id`),
  KEY `idx_atividade_usuario` (`usuario_id`),
  KEY `idx_atividade_data` (`data_atividade`),
  CONSTRAINT `fk_atividade_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`usuario_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `usuarios`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuarios` (
  `usuario_id` int unsigned NOT NULL AUTO_INCREMENT,
  `perfil_id` int unsigned NOT NULL,
  `nome` varchar(150) NOT NULL,
  `username` varchar(60) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `estado` enum('ATIVO','INATIVO','BLOQUEADO') NOT NULL DEFAULT 'INATIVO',
  `ultimo_acesso` datetime DEFAULT NULL,
  `data_criacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `mysql_username` varchar(32) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  PRIMARY KEY (`usuario_id`),
  UNIQUE KEY `uk_usuario_username` (`username`),
  UNIQUE KEY `uk_usuario_email` (`email`),
  UNIQUE KEY `uk_usuario_mysql` (`mysql_username`),
  KEY `idx_usuario_perfil` (`perfil_id`),
  KEY `idx_usuario_estado` (`estado`),
  CONSTRAINT `fk_usuario_perfil` FOREIGN KEY (`perfil_id`) REFERENCES `perfis` (`perfil_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `vw_permissoes_perfil`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_permissoes_perfil` AS SELECT 
 1 AS `perfil`,
 1 AS `codigo`,
 1 AS `descricao`,
 1 AS `modulo`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_usuarios_perfis`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_usuarios_perfis` AS SELECT 
 1 AS `usuario_id`,
 1 AS `nome`,
 1 AS `username`,
 1 AS `email`,
 1 AS `perfil`,
 1 AS `estado`,
 1 AS `ultimo_acesso`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_utilizadores_administracao`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_utilizadores_administracao` AS SELECT 
 1 AS `usuario_id`,
 1 AS `nome`,
 1 AS `username`,
 1 AS `mysql_username`,
 1 AS `email`,
 1 AS `perfil`,
 1 AS `estado`,
 1 AS `ultimo_acesso`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'clinica_seguranca'
--

--
-- Dumping routines for database 'clinica_seguranca'
--
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_minhas_permissoes`()
BEGIN

    SELECT pe.codigo
    FROM usuarios u
    INNER JOIN perfis p
        ON p.perfil_id = u.perfil_id
    INNER JOIN perfil_permissao pp
        ON pp.perfil_id = p.perfil_id
    INNER JOIN permissoes pe
        ON pe.permissao_id = pp.permissao_id
    WHERE u.mysql_username =
          SUBSTRING_INDEX(USER(), '@', 1)
    AND u.estado = 'ATIVO'
    AND p.estado = 'ATIVO';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_obter_autenticacao`()
BEGIN

    SELECT
        u.usuario_id,
        u.nome,
        u.username,
        u.mysql_username,
        u.password_hash,
        u.estado,
        p.nome AS perfil,
        p.estado AS estado_perfil
    FROM usuarios u
    INNER JOIN perfis p
        ON p.perfil_id = u.perfil_id
    WHERE u.mysql_username =
          SUBSTRING_INDEX(USER(), '@', 1);

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registar_acesso`(
    IN p_resultado VARCHAR(10),
    IN p_motivo VARCHAR(255)
)
BEGIN

    DECLARE v_usuario_id INT UNSIGNED;
    DECLARE v_username VARCHAR(60);

    IF p_resultado IS NULL
       OR p_resultado NOT IN ('SUCESSO', 'FALHA') THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Resultado inválido';

    END IF;

    SELECT
        usuario_id,
        username
    INTO
        v_usuario_id,
        v_username
    FROM usuarios
    WHERE mysql_username =
          SUBSTRING_INDEX(USER(), '@', 1);

    IF v_usuario_id IS NOT NULL THEN

        INSERT INTO registo_acessos (
            usuario_id,
            login_tentado,
            resultado,
            motivo
        )
        VALUES (
            v_usuario_id,
            v_username,
            p_resultado,
            p_motivo
        );

        IF p_resultado = 'SUCESSO' THEN

            UPDATE usuarios
            SET ultimo_acesso = CURRENT_TIMESTAMP
            WHERE usuario_id = v_usuario_id
            AND estado = 'ATIVO';

        END IF;

    END IF;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registar_atividade`(
    IN p_modulo VARCHAR(60),
    IN p_operacao VARCHAR(50),
    IN p_descricao TEXT,
    IN p_resultado VARCHAR(10)
)
BEGIN

    DECLARE v_usuario_id INT UNSIGNED;

    SELECT usuario_id
    INTO v_usuario_id
    FROM usuarios
    WHERE mysql_username =
          SUBSTRING_INDEX(USER(), '@', 1)
    AND estado = 'ATIVO';

    IF v_usuario_id IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Utilizador não autorizado';

    END IF;

    INSERT INTO registo_atividades (
        usuario_id,
        modulo,
        operacao,
        descricao,
        resultado
    )
    VALUES (
        v_usuario_id,
        p_modulo,
        p_operacao,
        p_descricao,
        p_resultado
    );

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `clinica_dba`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `clinica_dba` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `clinica_dba`;

--
-- Table structure for table `configuracoes`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `configuracoes` (
  `configuracao_id` int unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned DEFAULT NULL,
  `chave` varchar(100) NOT NULL,
  `valor` varchar(500) NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `data_atualizacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`configuracao_id`),
  UNIQUE KEY `uk_configuracao_chave` (`chave`),
  KEY `fk_configuracao_usuario` (`usuario_id`),
  CONSTRAINT `fk_configuracao_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_seguranca`.`usuarios` (`usuario_id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `incidentes`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `incidentes` (
  `incidente_id` int unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned DEFAULT NULL,
  `titulo` varchar(150) NOT NULL,
  `descricao` text NOT NULL,
  `prioridade` enum('BAIXA','MEDIA','ALTA','CRITICA') NOT NULL DEFAULT 'MEDIA',
  `estado` enum('ABERTO','EM_ANALISE','RESOLVIDO','ENCERRADO') NOT NULL DEFAULT 'ABERTO',
  `data_ocorrencia` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `data_resolucao` datetime DEFAULT NULL,
  `solucao` text,
  PRIMARY KEY (`incidente_id`),
  KEY `idx_incidente_estado` (`estado`),
  KEY `idx_incidente_prioridade` (`prioridade`),
  KEY `fk_incidente_usuario` (`usuario_id`),
  CONSTRAINT `fk_incidente_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_seguranca`.`usuarios` (`usuario_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_incidente_datas` CHECK (((`data_resolucao` is null) or (`data_resolucao` >= `data_ocorrencia`)))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `manutencoes`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `manutencoes` (
  `manutencao_id` int unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned DEFAULT NULL,
  `tipo` varchar(80) NOT NULL,
  `descricao` text NOT NULL,
  `estado` enum('PLANEADA','EM_EXECUCAO','CONCLUIDA','FALHA') NOT NULL DEFAULT 'PLANEADA',
  `data_inicio` datetime NOT NULL,
  `data_fim` datetime DEFAULT NULL,
  PRIMARY KEY (`manutencao_id`),
  KEY `idx_manutencao_estado` (`estado`),
  KEY `idx_manutencao_inicio` (`data_inicio`),
  KEY `fk_manutencao_usuario` (`usuario_id`),
  CONSTRAINT `fk_manutencao_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_seguranca`.`usuarios` (`usuario_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_manutencao_datas` CHECK (((`data_fim` is null) or (`data_fim` >= `data_inicio`)))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `monitorizacao`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `monitorizacao` (
  `monitorizacao_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned DEFAULT NULL,
  `cpu_percentagem` decimal(5,2) DEFAULT NULL,
  `memoria_percentagem` decimal(5,2) DEFAULT NULL,
  `disco_percentagem` decimal(5,2) DEFAULT NULL,
  `conexoes_ativas` int unsigned DEFAULT NULL,
  `estado_servico` enum('ATIVO','INATIVO','ERRO') NOT NULL,
  `data_registo` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`monitorizacao_id`),
  KEY `idx_monitorizacao_data` (`data_registo`),
  KEY `fk_monitorizacao_usuario` (`usuario_id`),
  CONSTRAINT `fk_monitorizacao_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_seguranca`.`usuarios` (`usuario_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_monitorizacao_cpu` CHECK ((`cpu_percentagem` between 0 and 100)),
  CONSTRAINT `chk_monitorizacao_disco` CHECK ((`disco_percentagem` between 0 and 100)),
  CONSTRAINT `chk_monitorizacao_memoria` CHECK ((`memoria_percentagem` between 0 and 100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `registo_backups`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registo_backups` (
  `backup_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned DEFAULT NULL,
  `nome_backup` varchar(200) NOT NULL,
  `tipo_backup` enum('COMPLETO','INCREMENTAL','DIFERENCIAL') NOT NULL,
  `caminho_ficheiro` varchar(500) NOT NULL,
  `tamanho_bytes` bigint unsigned DEFAULT NULL,
  `checksum_sha256` char(64) DEFAULT NULL,
  `estado` enum('SUCESSO','FALHA','EM_EXECUCAO') NOT NULL,
  `data_backup` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`backup_id`),
  KEY `idx_backup_data` (`data_backup`),
  KEY `idx_backup_estado` (`estado`),
  KEY `fk_backup_usuario` (`usuario_id`),
  CONSTRAINT `fk_backup_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_seguranca`.`usuarios` (`usuario_id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_backup_checksum` CHECK (((`checksum_sha256` is null) or regexp_like(`checksum_sha256`,_utf8mb4'^[0-9A-Fa-f]{64}$')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `registo_restauros`
--

/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registo_restauros` (
  `restauro_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `backup_id` bigint unsigned NOT NULL,
  `usuario_id` int unsigned DEFAULT NULL,
  `destino` varchar(255) NOT NULL,
  `estado` enum('SUCESSO','FALHA','EM_EXECUCAO') NOT NULL,
  `observacoes` text,
  `data_restauro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`restauro_id`),
  KEY `idx_restauro_data` (`data_restauro`),
  KEY `fk_restauro_backup` (`backup_id`),
  KEY `fk_restauro_usuario` (`usuario_id`),
  CONSTRAINT `fk_restauro_backup` FOREIGN KEY (`backup_id`) REFERENCES `registo_backups` (`backup_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_restauro_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_seguranca`.`usuarios` (`usuario_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `vw_armazenamento_schemas`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_armazenamento_schemas` AS SELECT 
 1 AS `schema_nome`,
 1 AS `total_tabelas`,
 1 AS `dados_mb`,
 1 AS `indices_mb`,
 1 AS `total_mb`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_armazenamento_tabelas`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_armazenamento_tabelas` AS SELECT 
 1 AS `schema_nome`,
 1 AS `tabela`,
 1 AS `motor`,
 1 AS `registos_estimados`,
 1 AS `dados_mb`,
 1 AS `indices_mb`,
 1 AS `total_mb`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_incidentes_abertos`
--

SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_incidentes_abertos` AS SELECT 
 1 AS `incidente_id`,
 1 AS `titulo`,
 1 AS `prioridade`,
 1 AS `estado`,
 1 AS `data_ocorrencia`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'clinica_dba'
--

--
-- Dumping routines for database 'clinica_dba'
--

--
-- Current Database: `gestao_clinica`
--

USE `gestao_clinica`;

--
-- Final view structure for view `vw_agenda_recepcao`
--

/*!50001 DROP VIEW IF EXISTS `vw_agenda_recepcao`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_agenda_recepcao` AS select `c`.`consulta_id` AS `consulta_id`,`p`.`nome` AS `paciente`,`m`.`nome` AS `medico`,`c`.`data_consulta` AS `data_consulta`,`c`.`estado` AS `estado` from ((`consultas` `c` join `pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) join `medicos` `m` on((`m`.`medico_id` = `c`.`medico_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_consultas`
--

/*!50001 DROP VIEW IF EXISTS `vw_consultas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_consultas` AS select `c`.`consulta_id` AS `consulta_id`,`p`.`nome` AS `paciente`,`m`.`nome` AS `medico`,`c`.`data_consulta` AS `data_consulta`,`c`.`valor_consulta` AS `valor_consulta`,`c`.`estado` AS `estado` from ((`consultas` `c` join `pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) join `medicos` `m` on((`m`.`medico_id` = `c`.`medico_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_consultas_faturacao`
--

/*!50001 DROP VIEW IF EXISTS `vw_consultas_faturacao`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_consultas_faturacao` AS select `c`.`consulta_id` AS `consulta_id`,`p`.`nome` AS `paciente`,`c`.`data_consulta` AS `data_consulta`,`c`.`valor_consulta` AS `valor_consulta` from ((`consultas` `c` join `pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) left join `faturas` `f` on((`f`.`consulta_id` = `c`.`consulta_id`))) where ((`c`.`estado` = 'REALIZADA') and (`f`.`fatura_id` is null)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_dashboard`
--

/*!50001 DROP VIEW IF EXISTS `vw_dashboard`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_dashboard` AS select (select count(0) from `pacientes` where (`pacientes`.`estado` = 'ATIVO')) AS `total_pacientes`,(select count(0) from `medicos` where (`medicos`.`estado` = 'ATIVO')) AS `total_medicos`,(select count(0) from `consultas`) AS `total_consultas`,(select coalesce(sum(`faturas`.`valor_total`),0) from `faturas` where (`faturas`.`estado` = 'EMITIDA')) AS `total_faturado`,(select coalesce(sum(`vw_situacao_financeira`.`total_pago`),0) from `vw_situacao_financeira` where (`vw_situacao_financeira`.`situacao` <> 'ANULADA')) AS `total_recebido` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_financeiro_seguro`
--

/*!50001 DROP VIEW IF EXISTS `vw_financeiro_seguro`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_financeiro_seguro` AS select `f`.`fatura_id` AS `fatura_id`,`f`.`numero_fatura` AS `numero_fatura`,`f`.`data_emissao` AS `data_emissao`,`f`.`valor_total` AS `valor_total`,`f`.`total_pago` AS `total_pago`,`f`.`saldo` AS `saldo`,`f`.`situacao` AS `situacao` from `vw_situacao_financeira` `f` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_medicos_especialidades`
--

/*!50001 DROP VIEW IF EXISTS `vw_medicos_especialidades`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_medicos_especialidades` AS select `m`.`medico_id` AS `medico_id`,`m`.`nome` AS `medico`,`e`.`nome` AS `especialidade`,`m`.`estado` AS `estado` from ((`medicos` `m` join `medico_especialidade` `me` on((`me`.`medico_id` = `m`.`medico_id`))) join `especialidades` `e` on((`e`.`especialidade_id` = `me`.`especialidade_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_meus_pacientes`
--

/*!50001 DROP VIEW IF EXISTS `vw_meus_pacientes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_meus_pacientes` AS select distinct `p`.`paciente_id` AS `paciente_id`,`p`.`nome` AS `nome`,`p`.`data_nascimento` AS `data_nascimento`,`p`.`sexo` AS `sexo`,`p`.`telefone` AS `telefone` from (`pacientes` `p` join `vw_minhas_consultas` `c` on((`c`.`paciente_id` = `p`.`paciente_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_minhas_consultas`
--

/*!50001 DROP VIEW IF EXISTS `vw_minhas_consultas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_minhas_consultas` AS select `c`.`consulta_id` AS `consulta_id`,`c`.`data_consulta` AS `data_consulta`,`p`.`paciente_id` AS `paciente_id`,`p`.`nome` AS `paciente`,`c`.`motivo` AS `motivo`,`c`.`diagnostico` AS `diagnostico`,`c`.`observacoes` AS `observacoes`,`c`.`estado` AS `estado` from ((((`consultas` `c` join `pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) join `medicos` `m` on((`m`.`medico_id` = `c`.`medico_id`))) join `clinica_seguranca`.`usuarios` `u` on((`u`.`usuario_id` = `m`.`usuario_id`))) join `clinica_seguranca`.`perfis` `pf` on((`pf`.`perfil_id` = `u`.`perfil_id`))) where ((`u`.`mysql_username` = substring_index(user(),'@',1)) and (`u`.`estado` = 'ATIVO') and (`pf`.`nome` = 'MEDICO') and (`pf`.`estado` = 'ATIVO') and (`m`.`estado` = 'ATIVO')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_situacao_financeira`
--

/*!50001 DROP VIEW IF EXISTS `vw_situacao_financeira`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_situacao_financeira` AS select `f`.`fatura_id` AS `fatura_id`,`f`.`numero_fatura` AS `numero_fatura`,`f`.`data_emissao` AS `data_emissao`,`f`.`valor_total` AS `valor_total`,coalesce(`pg`.`total_pago`,0) AS `total_pago`,(`f`.`valor_total` - coalesce(`pg`.`total_pago`,0)) AS `saldo`,(case when (`f`.`estado` = 'ANULADA') then 'ANULADA' when (coalesce(`pg`.`total_pago`,0) >= `f`.`valor_total`) then 'PAGA' when (coalesce(`pg`.`total_pago`,0) > 0) then 'PARCIAL' else 'PENDENTE' end) AS `situacao` from (`faturas` `f` left join (select `pagamentos`.`fatura_id` AS `fatura_id`,sum(`pagamentos`.`valor`) AS `total_pago` from `pagamentos` where (`pagamentos`.`estado` = 'CONFIRMADO') group by `pagamentos`.`fatura_id`) `pg` on((`pg`.`fatura_id` = `f`.`fatura_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_tratamentos_consulta`
--

/*!50001 DROP VIEW IF EXISTS `vw_tratamentos_consulta`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_tratamentos_consulta` AS select `ct`.`consulta_id` AS `consulta_id`,`t`.`nome` AS `tratamento`,`ct`.`quantidade` AS `quantidade`,`ct`.`preco_unitario` AS `preco_unitario`,(`ct`.`quantidade` * `ct`.`preco_unitario`) AS `subtotal` from (`consulta_tratamento` `ct` join `tratamentos` `t` on((`t`.`tratamento_id` = `ct`.`tratamento_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Current Database: `clinica_seguranca`
--

USE `clinica_seguranca`;

--
-- Final view structure for view `vw_permissoes_perfil`
--

/*!50001 DROP VIEW IF EXISTS `vw_permissoes_perfil`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_permissoes_perfil` AS select `p`.`nome` AS `perfil`,`pe`.`codigo` AS `codigo`,`pe`.`descricao` AS `descricao`,`pe`.`modulo` AS `modulo` from ((`perfis` `p` join `perfil_permissao` `pp` on((`pp`.`perfil_id` = `p`.`perfil_id`))) join `permissoes` `pe` on((`pe`.`permissao_id` = `pp`.`permissao_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_usuarios_perfis`
--

/*!50001 DROP VIEW IF EXISTS `vw_usuarios_perfis`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_usuarios_perfis` AS select `u`.`usuario_id` AS `usuario_id`,`u`.`nome` AS `nome`,`u`.`username` AS `username`,`u`.`email` AS `email`,`p`.`nome` AS `perfil`,`u`.`estado` AS `estado`,`u`.`ultimo_acesso` AS `ultimo_acesso` from (`usuarios` `u` join `perfis` `p` on((`p`.`perfil_id` = `u`.`perfil_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_utilizadores_administracao`
--

/*!50001 DROP VIEW IF EXISTS `vw_utilizadores_administracao`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_utilizadores_administracao` AS select `u`.`usuario_id` AS `usuario_id`,`u`.`nome` AS `nome`,`u`.`username` AS `username`,`u`.`mysql_username` AS `mysql_username`,`u`.`email` AS `email`,`p`.`nome` AS `perfil`,`u`.`estado` AS `estado`,`u`.`ultimo_acesso` AS `ultimo_acesso` from (`usuarios` `u` join `perfis` `p` on((`p`.`perfil_id` = `u`.`perfil_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Current Database: `clinica_dba`
--

USE `clinica_dba`;

--
-- Final view structure for view `vw_armazenamento_schemas`
--

/*!50001 DROP VIEW IF EXISTS `vw_armazenamento_schemas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_armazenamento_schemas` AS select `information_schema`.`tables`.`TABLE_SCHEMA` AS `schema_nome`,count(0) AS `total_tabelas`,round((sum(`information_schema`.`tables`.`DATA_LENGTH`) / 1048576),2) AS `dados_mb`,round((sum(`information_schema`.`tables`.`INDEX_LENGTH`) / 1048576),2) AS `indices_mb`,round((sum((`information_schema`.`tables`.`DATA_LENGTH` + `information_schema`.`tables`.`INDEX_LENGTH`)) / 1048576),2) AS `total_mb` from `information_schema`.`TABLES` where ((`information_schema`.`tables`.`TABLE_SCHEMA` in ('gestao_clinica','clinica_seguranca','clinica_dba')) and (`information_schema`.`tables`.`TABLE_TYPE` = 'BASE TABLE')) group by `information_schema`.`tables`.`TABLE_SCHEMA` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_armazenamento_tabelas`
--

/*!50001 DROP VIEW IF EXISTS `vw_armazenamento_tabelas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_armazenamento_tabelas` AS select `information_schema`.`tables`.`TABLE_SCHEMA` AS `schema_nome`,`information_schema`.`tables`.`TABLE_NAME` AS `tabela`,`information_schema`.`tables`.`ENGINE` AS `motor`,`information_schema`.`tables`.`TABLE_ROWS` AS `registos_estimados`,round((`information_schema`.`tables`.`DATA_LENGTH` / 1048576),2) AS `dados_mb`,round((`information_schema`.`tables`.`INDEX_LENGTH` / 1048576),2) AS `indices_mb`,round(((`information_schema`.`tables`.`DATA_LENGTH` + `information_schema`.`tables`.`INDEX_LENGTH`) / 1048576),2) AS `total_mb` from `information_schema`.`TABLES` where ((`information_schema`.`tables`.`TABLE_SCHEMA` in ('gestao_clinica','clinica_seguranca','clinica_dba')) and (`information_schema`.`tables`.`TABLE_TYPE` = 'BASE TABLE')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_incidentes_abertos`
--

/*!50001 DROP VIEW IF EXISTS `vw_incidentes_abertos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY INVOKER */
/*!50001 VIEW `vw_incidentes_abertos` AS select `incidentes`.`incidente_id` AS `incidente_id`,`incidentes`.`titulo` AS `titulo`,`incidentes`.`prioridade` AS `prioridade`,`incidentes`.`estado` AS `estado`,`incidentes`.`data_ocorrencia` AS `data_ocorrencia` from `incidentes` where (`incidentes`.`estado` in ('ABERTO','EM_ANALISE')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-04  9:22:25
