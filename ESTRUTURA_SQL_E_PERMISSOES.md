# USPraia-G1-GestaoClinica — Criação das tabelas e permissões MySQL

**Projeto:** USPraia-G1-GestaoClinica-Final-v1.0.0  
**SGBD:** MySQL 8.0 (referência do projeto: 8.0.45)  
**Objetivo:** reconstruir a estrutura e configurar os privilégios necessários ao funcionamento da aplicação, sem alterar o projeto entregue.

## 1. Preparação e proteção das instâncias

| Porta | Finalidade |
|---|---|
| 3306 | Instância original — não alterar |
| 3307 | Instância principal da clínica |
| 3308 | Instância isolada de recuperação |

Este manual é para **instalação de raiz em instância vazia ou laboratório isolado**. Se os schemas já existirem em 3307 ou 3308, use apenas a secção de verificação; não execute a criação integral. Faça backup verificado antes de qualquer mudança autorizada. Não existem comandos de eliminação das tabelas existentes neste guia.

Abra MySQL Shell em modo SQL, MySQL Workbench ou o cliente clássico. No PowerShell, com o cliente MySQL no PATH, ligue a uma instância de cada vez (não execute simultaneamente os dois exemplos).

```powershell
mysql.exe --protocol=TCP -h 127.0.0.1 -P 3307 -u root -p --ssl-mode=REQUIRED
# Alternativa para recuperação, somente depois de confirmar a instância:
mysql.exe --protocol=TCP -h 127.0.0.1 -P 3308 -u root -p --ssl-mode=REQUIRED
```

Para execução real, use TLS com validação de identidade quando os certificados do projeto estiverem configurados (VERIFY_IDENTITY e CA correspondente). Nunca escreva a senha no comando. Confirme a porta, diretório, conta e schemas antes de prosseguir:

```sql
SELECT @@port AS porta, @@datadir AS diretorio, VERSION() AS versao,
       USER() AS login_mysql, CURRENT_USER() AS conta_efetiva;
SHOW SESSION STATUS LIKE 'Ssl_cipher';
SELECT SCHEMA_NAME FROM information_schema.SCHEMATA
WHERE SCHEMA_NAME IN ('gestao_clinica','clinica_seguranca','clinica_dba');
```

Se a consulta retornar algum dos três schemas, **pare** a criação integral. Os comandos DDL efetuam commits implícitos; não são anuláveis por ROLLBACK. Execute uma secção de cada vez, parando no primeiro erro. Não utilize a opção `--force`. A conta administrativa deve poder criar schemas, tabelas, rotinas, vistas, triggers, utilizadores e roles e atribuir privilégios. O DBA da aplicação não é a conta root.

## 2. Criar os três schemas

A sequência começa pela segurança, pois utilizadores são referenciados nas outras bases.

```sql
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET SESSION foreign_key_checks = 1;

CREATE DATABASE clinica_seguranca DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE gestao_clinica DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE clinica_dba DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
```

## 3. Criar as 22 tabelas (DDL completo)

Definições extraídas de `sql/referencia/estrutura_clinica.sql`. Ordem reorganizada pelas chaves estrangeiras, mantendo colunas, tipos, índices, restrições e motor InnoDB. Os contadores AUTO_INCREMENT de dados anteriores foram retirados para uma instalação vazia; as colunas AUTO_INCREMENT mantêm-se.

| Schema | Tabelas |
|---|---:|
| clinica_seguranca | 7 |
| gestao_clinica | 9 |
| clinica_dba | 6 |
| Total | 22 |

### 3.1. clinica_seguranca

#### 3.1.1. `perfis`

```sql
USE `clinica_seguranca`;

CREATE TABLE `perfis` (
  `perfil_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nome` varchar(50) NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `estado` enum('ATIVO','INATIVO') NOT NULL DEFAULT 'ATIVO',
  PRIMARY KEY (`perfil_id`),
  UNIQUE KEY `uk_perfis_nome` (`nome`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.1.2. `permissoes`

```sql
USE `clinica_seguranca`;

CREATE TABLE `permissoes` (
  `permissao_id` int unsigned NOT NULL AUTO_INCREMENT,
  `codigo` varchar(80) NOT NULL,
  `descricao` varchar(255) NOT NULL,
  `modulo` varchar(60) NOT NULL,
  PRIMARY KEY (`permissao_id`),
  UNIQUE KEY `uk_permissoes_codigo` (`codigo`),
  KEY `idx_permissoes_modulo` (`modulo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.1.3. `usuarios`

```sql
USE `clinica_seguranca`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.1.4. `perfil_permissao`

```sql
USE `clinica_seguranca`;

CREATE TABLE `perfil_permissao` (
  `perfil_id` int unsigned NOT NULL,
  `permissao_id` int unsigned NOT NULL,
  PRIMARY KEY (`perfil_id`,`permissao_id`),
  KEY `fk_pp_permissao` (`permissao_id`),
  CONSTRAINT `fk_pp_perfil` FOREIGN KEY (`perfil_id`) REFERENCES `perfis` (`perfil_id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_pp_permissao` FOREIGN KEY (`permissao_id`) REFERENCES `permissoes` (`permissao_id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.1.5. `registo_acessos`

```sql
USE `clinica_seguranca`;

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
```

#### 3.1.6. `registo_atividades`

```sql
USE `clinica_seguranca`;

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
```

#### 3.1.7. `historico_alteracoes`

```sql
USE `clinica_seguranca`;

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
```

### 3.2. gestao_clinica

#### 3.2.1. `especialidades`

```sql
USE `gestao_clinica`;

CREATE TABLE `especialidades` (
  `especialidade_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `estado` enum('ATIVO','INATIVO') NOT NULL DEFAULT 'ATIVO',
  PRIMARY KEY (`especialidade_id`),
  UNIQUE KEY `uk_especialidade_nome` (`nome`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.2.2. `pacientes`

```sql
USE `gestao_clinica`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.2.3. `medicos`

```sql
USE `gestao_clinica`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.2.4. `tratamentos`

```sql
USE `gestao_clinica`;

CREATE TABLE `tratamentos` (
  `tratamento_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) NOT NULL,
  `descricao` text,
  `preco` decimal(12,2) NOT NULL,
  `estado` enum('ATIVO','INATIVO') NOT NULL DEFAULT 'ATIVO',
  PRIMARY KEY (`tratamento_id`),
  UNIQUE KEY `uk_tratamento_nome` (`nome`),
  CONSTRAINT `chk_tratamento_preco` CHECK ((`preco` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.2.5. `medico_especialidade`

```sql
USE `gestao_clinica`;

CREATE TABLE `medico_especialidade` (
  `medico_id` int unsigned NOT NULL,
  `especialidade_id` int unsigned NOT NULL,
  PRIMARY KEY (`medico_id`,`especialidade_id`),
  KEY `fk_me_especialidade` (`especialidade_id`),
  CONSTRAINT `fk_me_especialidade` FOREIGN KEY (`especialidade_id`) REFERENCES `especialidades` (`especialidade_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_me_medico` FOREIGN KEY (`medico_id`) REFERENCES `medicos` (`medico_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.2.6. `consultas`

```sql
USE `gestao_clinica`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.2.7. `consulta_tratamento`

```sql
USE `gestao_clinica`;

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
```

#### 3.2.8. `faturas`

```sql
USE `gestao_clinica`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.2.9. `pagamentos`

```sql
USE `gestao_clinica`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

### 3.3. clinica_dba

#### 3.3.1. `configuracoes`

```sql
USE `clinica_dba`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.3.2. `incidentes`

```sql
USE `clinica_dba`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.3.3. `manutencoes`

```sql
USE `clinica_dba`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

#### 3.3.4. `monitorizacao`

```sql
USE `clinica_dba`;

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
```

#### 3.3.5. `registo_backups`

```sql
USE `clinica_dba`;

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
```

#### 3.3.6. `registo_restauros`

```sql
USE `clinica_dba`;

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
```

## 4. Criar as vistas (22 VIEWs)

O dump contém 16 vistas finais; o modelo `USPrai_G1_GestaoClinica.mwb` inclui outras seis usadas pela versão final da aplicação. São apresentadas todas, em ordem de dependência. Os comandos mantêm `SQL SECURITY` do projeto. Vistas com INVOKER exigem os privilégios do utilizador sobre as tabelas/vistas subjacentes; vistas com DEFINER permitem expor apenas as colunas/linhas necessárias. As vistas de armazenamento INVOKER refletem os objetos visíveis à conta, podendo apresentar inventário parcial no perfil DBA.

O dump utiliza `root@localhost` como definidor de vistas e procedimentos. Mantém-se por compatibilidade académica. Confirme que a conta existe; em produção recomenda-se um definidor dedicado, limitado e bloqueado para login, após teste dos privilégios.

### gestao_clinica

#### `vw_agenda_recepcao`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY DEFINER
VIEW `vw_agenda_recepcao` AS select `c`.`consulta_id` AS `consulta_id`,`p`.`nome` AS `paciente`,`m`.`nome` AS `medico`,`c`.`data_consulta` AS `data_consulta`,`c`.`estado` AS `estado` from ((`consultas` `c` join `pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) join `medicos` `m` on((`m`.`medico_id` = `c`.`medico_id`)));
```

#### `vw_consultas`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_consultas` AS select `c`.`consulta_id` AS `consulta_id`,`p`.`nome` AS `paciente`,`m`.`nome` AS `medico`,`c`.`data_consulta` AS `data_consulta`,`c`.`valor_consulta` AS `valor_consulta`,`c`.`estado` AS `estado` from ((`consultas` `c` join `pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) join `medicos` `m` on((`m`.`medico_id` = `c`.`medico_id`)));
```

#### `vw_consultas_faturacao`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY DEFINER
VIEW `vw_consultas_faturacao` AS select `c`.`consulta_id` AS `consulta_id`,`p`.`nome` AS `paciente`,`c`.`data_consulta` AS `data_consulta`,`c`.`valor_consulta` AS `valor_consulta` from ((`consultas` `c` join `pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) left join `faturas` `f` on((`f`.`consulta_id` = `c`.`consulta_id`))) where ((`c`.`estado` = 'REALIZADA') and (`f`.`fatura_id` is null));
```

#### `vw_medicos_especialidades`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_medicos_especialidades` AS select `m`.`medico_id` AS `medico_id`,`m`.`nome` AS `medico`,`e`.`nome` AS `especialidade`,`m`.`estado` AS `estado` from ((`medicos` `m` join `medico_especialidade` `me` on((`me`.`medico_id` = `m`.`medico_id`))) join `especialidades` `e` on((`e`.`especialidade_id` = `me`.`especialidade_id`)));
```

#### `vw_minhas_consultas`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY DEFINER
VIEW `vw_minhas_consultas` AS select `c`.`consulta_id` AS `consulta_id`,`c`.`data_consulta` AS `data_consulta`,`p`.`paciente_id` AS `paciente_id`,`p`.`nome` AS `paciente`,`c`.`motivo` AS `motivo`,`c`.`diagnostico` AS `diagnostico`,`c`.`observacoes` AS `observacoes`,`c`.`estado` AS `estado` from ((((`consultas` `c` join `pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) join `medicos` `m` on((`m`.`medico_id` = `c`.`medico_id`))) join `clinica_seguranca`.`usuarios` `u` on((`u`.`usuario_id` = `m`.`usuario_id`))) join `clinica_seguranca`.`perfis` `pf` on((`pf`.`perfil_id` = `u`.`perfil_id`))) where ((`u`.`mysql_username` = substring_index(user(),'@',1)) and (`u`.`estado` = 'ATIVO') and (`pf`.`nome` = 'MEDICO') and (`pf`.`estado` = 'ATIVO') and (`m`.`estado` = 'ATIVO'));
```

#### `vw_meus_pacientes`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY DEFINER
VIEW `vw_meus_pacientes` AS select distinct `p`.`paciente_id` AS `paciente_id`,`p`.`nome` AS `nome`,`p`.`data_nascimento` AS `data_nascimento`,`p`.`sexo` AS `sexo`,`p`.`telefone` AS `telefone` from (`pacientes` `p` join `vw_minhas_consultas` `c` on((`c`.`paciente_id` = `p`.`paciente_id`)));
```

#### `vw_situacao_financeira`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_situacao_financeira` AS select `f`.`fatura_id` AS `fatura_id`,`f`.`numero_fatura` AS `numero_fatura`,`f`.`data_emissao` AS `data_emissao`,`f`.`valor_total` AS `valor_total`,coalesce(`pg`.`total_pago`,0) AS `total_pago`,(`f`.`valor_total` - coalesce(`pg`.`total_pago`,0)) AS `saldo`,(case when (`f`.`estado` = 'ANULADA') then 'ANULADA' when (coalesce(`pg`.`total_pago`,0) >= `f`.`valor_total`) then 'PAGA' when (coalesce(`pg`.`total_pago`,0) > 0) then 'PARCIAL' else 'PENDENTE' end) AS `situacao` from (`faturas` `f` left join (select `pagamentos`.`fatura_id` AS `fatura_id`,sum(`pagamentos`.`valor`) AS `total_pago` from `pagamentos` where (`pagamentos`.`estado` = 'CONFIRMADO') group by `pagamentos`.`fatura_id`) `pg` on((`pg`.`fatura_id` = `f`.`fatura_id`)));
```

#### `vw_financeiro_seguro`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY DEFINER
VIEW `vw_financeiro_seguro` AS select `f`.`fatura_id` AS `fatura_id`,`f`.`numero_fatura` AS `numero_fatura`,`f`.`data_emissao` AS `data_emissao`,`f`.`valor_total` AS `valor_total`,`f`.`total_pago` AS `total_pago`,`f`.`saldo` AS `saldo`,`f`.`situacao` AS `situacao` from `vw_situacao_financeira` `f`;
```

#### `vw_dashboard`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_dashboard` AS select (select count(0) from `pacientes` where (`pacientes`.`estado` = 'ATIVO')) AS `total_pacientes`,(select count(0) from `medicos` where (`medicos`.`estado` = 'ATIVO')) AS `total_medicos`,(select count(0) from `consultas`) AS `total_consultas`,(select coalesce(sum(`faturas`.`valor_total`),0) from `faturas` where (`faturas`.`estado` = 'EMITIDA')) AS `total_faturado`,(select coalesce(sum(`vw_situacao_financeira`.`total_pago`),0) from `vw_situacao_financeira` where (`vw_situacao_financeira`.`situacao` <> 'ANULADA')) AS `total_recebido`;
```

#### `vw_tratamentos_consulta`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_tratamentos_consulta` AS select `ct`.`consulta_id` AS `consulta_id`,`t`.`nome` AS `tratamento`,`ct`.`quantidade` AS `quantidade`,`ct`.`preco_unitario` AS `preco_unitario`,(`ct`.`quantidade` * `ct`.`preco_unitario`) AS `subtotal` from (`consulta_tratamento` `ct` join `tratamentos` `t` on((`t`.`tratamento_id` = `ct`.`tratamento_id`)));
```

#### `vw_catalogo_tratamentos`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `gestao_clinica`.`vw_catalogo_tratamentos` AS select `gestao_clinica`.`tratamentos`.`tratamento_id` AS `tratamento_id`,`gestao_clinica`.`tratamentos`.`nome` AS `nome`,`gestao_clinica`.`tratamentos`.`descricao` AS `descricao`,`gestao_clinica`.`tratamentos`.`preco` AS `preco` from `gestao_clinica`.`tratamentos` where (`gestao_clinica`.`tratamentos`.`estado` = 'ATIVO');
```

#### `vw_consultas_disponiveis_tratamento`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `gestao_clinica`.`vw_consultas_disponiveis_tratamento` AS select `c`.`consulta_id` AS `consulta_id`,`c`.`data_consulta` AS `data_consulta`,`c`.`paciente_id` AS `paciente_id`,`c`.`paciente` AS `paciente`,`c`.`motivo` AS `motivo`,`c`.`estado` AS `estado` from `gestao_clinica`.`vw_minhas_consultas` `c` where ((`c`.`estado` = 'REALIZADA') and exists(select 1 from `gestao_clinica`.`faturas` `f` where (`f`.`consulta_id` = `c`.`consulta_id`)) is false);
```

#### `vw_meus_tratamentos`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `gestao_clinica`.`vw_meus_tratamentos` AS select `ct`.`consulta_id` AS `consulta_id`,`t`.`nome` AS `tratamento`,`ct`.`quantidade` AS `quantidade`,`ct`.`preco_unitario` AS `preco_unitario`,(`ct`.`quantidade` * `ct`.`preco_unitario`) AS `subtotal` from ((`gestao_clinica`.`consulta_tratamento` `ct` join `gestao_clinica`.`tratamentos` `t` on((`t`.`tratamento_id` = `ct`.`tratamento_id`))) join `gestao_clinica`.`vw_minhas_consultas` `c` on((`c`.`consulta_id` = `ct`.`consulta_id`)));
```

#### `vw_recepcao_agenda_app`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `gestao_clinica`.`vw_recepcao_agenda_app` AS select `c`.`consulta_id` AS `consulta_id`,`p`.`nome` AS `paciente`,`m`.`nome` AS `medico`,`c`.`data_consulta` AS `data_consulta`,`c`.`estado` AS `estado` from ((`gestao_clinica`.`consultas` `c` join `gestao_clinica`.`pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) join `gestao_clinica`.`medicos` `m` on((`m`.`medico_id` = `c`.`medico_id`)));
```

#### `vw_recepcao_medicos_app`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `gestao_clinica`.`vw_recepcao_medicos_app` AS select `gestao_clinica`.`medicos`.`medico_id` AS `medico_id`,`gestao_clinica`.`medicos`.`nome` AS `nome` from `gestao_clinica`.`medicos` where (`gestao_clinica`.`medicos`.`estado` = 'ATIVO');
```

#### `vw_recepcao_pacientes_app`

```sql
USE `gestao_clinica`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `gestao_clinica`.`vw_recepcao_pacientes_app` AS select `gestao_clinica`.`pacientes`.`paciente_id` AS `paciente_id`,`gestao_clinica`.`pacientes`.`nome` AS `nome`,`gestao_clinica`.`pacientes`.`data_nascimento` AS `data_nascimento`,`gestao_clinica`.`pacientes`.`sexo` AS `sexo`,`gestao_clinica`.`pacientes`.`telefone` AS `telefone`,`gestao_clinica`.`pacientes`.`estado` AS `estado` from `gestao_clinica`.`pacientes`;
```

### clinica_seguranca

#### `vw_permissoes_perfil`

```sql
USE `clinica_seguranca`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_permissoes_perfil` AS select `p`.`nome` AS `perfil`,`pe`.`codigo` AS `codigo`,`pe`.`descricao` AS `descricao`,`pe`.`modulo` AS `modulo` from ((`perfis` `p` join `perfil_permissao` `pp` on((`pp`.`perfil_id` = `p`.`perfil_id`))) join `permissoes` `pe` on((`pe`.`permissao_id` = `pp`.`permissao_id`)));
```

#### `vw_usuarios_perfis`

```sql
USE `clinica_seguranca`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_usuarios_perfis` AS select `u`.`usuario_id` AS `usuario_id`,`u`.`nome` AS `nome`,`u`.`username` AS `username`,`u`.`email` AS `email`,`p`.`nome` AS `perfil`,`u`.`estado` AS `estado`,`u`.`ultimo_acesso` AS `ultimo_acesso` from (`usuarios` `u` join `perfis` `p` on((`p`.`perfil_id` = `u`.`perfil_id`)));
```

#### `vw_utilizadores_administracao`

```sql
USE `clinica_seguranca`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY DEFINER
VIEW `vw_utilizadores_administracao` AS select `u`.`usuario_id` AS `usuario_id`,`u`.`nome` AS `nome`,`u`.`username` AS `username`,`u`.`mysql_username` AS `mysql_username`,`u`.`email` AS `email`,`p`.`nome` AS `perfil`,`u`.`estado` AS `estado`,`u`.`ultimo_acesso` AS `ultimo_acesso` from (`usuarios` `u` join `perfis` `p` on((`p`.`perfil_id` = `u`.`perfil_id`)));
```

### clinica_dba

#### `vw_armazenamento_schemas`

```sql
USE `clinica_dba`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_armazenamento_schemas` AS select `information_schema`.`tables`.`TABLE_SCHEMA` AS `schema_nome`,count(0) AS `total_tabelas`,round((sum(`information_schema`.`tables`.`DATA_LENGTH`) / 1048576),2) AS `dados_mb`,round((sum(`information_schema`.`tables`.`INDEX_LENGTH`) / 1048576),2) AS `indices_mb`,round((sum((`information_schema`.`tables`.`DATA_LENGTH` + `information_schema`.`tables`.`INDEX_LENGTH`)) / 1048576),2) AS `total_mb` from `information_schema`.`TABLES` where ((`information_schema`.`tables`.`TABLE_SCHEMA` in ('gestao_clinica','clinica_seguranca','clinica_dba')) and (`information_schema`.`tables`.`TABLE_TYPE` = 'BASE TABLE')) group by `information_schema`.`tables`.`TABLE_SCHEMA`;
```

#### `vw_armazenamento_tabelas`

```sql
USE `clinica_dba`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_armazenamento_tabelas` AS select `information_schema`.`tables`.`TABLE_SCHEMA` AS `schema_nome`,`information_schema`.`tables`.`TABLE_NAME` AS `tabela`,`information_schema`.`tables`.`ENGINE` AS `motor`,`information_schema`.`tables`.`TABLE_ROWS` AS `registos_estimados`,round((`information_schema`.`tables`.`DATA_LENGTH` / 1048576),2) AS `dados_mb`,round((`information_schema`.`tables`.`INDEX_LENGTH` / 1048576),2) AS `indices_mb`,round(((`information_schema`.`tables`.`DATA_LENGTH` + `information_schema`.`tables`.`INDEX_LENGTH`) / 1048576),2) AS `total_mb` from `information_schema`.`TABLES` where ((`information_schema`.`tables`.`TABLE_SCHEMA` in ('gestao_clinica','clinica_seguranca','clinica_dba')) and (`information_schema`.`tables`.`TABLE_TYPE` = 'BASE TABLE'));
```

#### `vw_incidentes_abertos`

```sql
USE `clinica_dba`;
CREATE ALGORITHM=UNDEFINED
DEFINER=`root`@`localhost` SQL SECURITY INVOKER
VIEW `vw_incidentes_abertos` AS select `incidentes`.`incidente_id` AS `incidente_id`,`incidentes`.`titulo` AS `titulo`,`incidentes`.`prioridade` AS `prioridade`,`incidentes`.`estado` AS `estado`,`incidentes`.`data_ocorrencia` AS `data_ocorrencia` from `incidentes` where (`incidentes`.`estado` in ('ABERTO','EM_ANALISE'));
```

## 5. Criar os dez procedimentos armazenados

Código de referência do dump, sem substituição das regras de negócio. Execute usando cliente compatível com `DELIMITER`. Cada procedimento usa os privilégios do definidor por defeito; os utilizadores da aplicação recebem EXECUTE apenas nos procedimentos autorizados. A associação de contas a perfis em `clinica_seguranca` é necessária (secção 8).

### `gestao_clinica.sp_agendar_consulta`

```sql
USE `gestao_clinica`;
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
```

### `gestao_clinica.sp_atualizar_diagnostico`

```sql
USE `gestao_clinica`;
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
```

### `gestao_clinica.sp_cadastrar_paciente`

```sql
USE `gestao_clinica`;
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
```

### `gestao_clinica.sp_emitir_fatura`

```sql
USE `gestao_clinica`;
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
```

### `gestao_clinica.sp_registar_pagamento`

```sql
USE `gestao_clinica`;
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
```

### `gestao_clinica.sp_registar_tratamento`

```sql
USE `gestao_clinica`;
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
```

### `clinica_seguranca.sp_minhas_permissoes`

```sql
USE `clinica_seguranca`;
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
```

### `clinica_seguranca.sp_obter_autenticacao`

```sql
USE `clinica_seguranca`;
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
```

### `clinica_seguranca.sp_registar_acesso`

```sql
USE `clinica_seguranca`;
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
```

### `clinica_seguranca.sp_registar_atividade`

```sql
USE `clinica_seguranca`;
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
```

## 6. Conta definidora e triggers de auditoria

A conta definidora não deve iniciar sessão. O projeto inclui `referencia_parte2/sql/24_conta_definidora.sql`. Para os **dois triggers presentes no dump**, são suficientes os seguintes privilégios (não existe trigger sobre usuarios nesse dump).

```sql
CREATE USER 'clinica_audit_definer'@'localhost'
IDENTIFIED WITH caching_sha2_password BY RANDOM PASSWORD ACCOUNT LOCK;

GRANT INSERT ON clinica_seguranca.historico_alteracoes TO 'clinica_audit_definer'@'localhost';
GRANT SELECT (usuario_id, mysql_username) ON clinica_seguranca.usuarios TO 'clinica_audit_definer'@'localhost';
GRANT TRIGGER, SELECT ON gestao_clinica.consultas TO 'clinica_audit_definer'@'localhost';
GRANT TRIGGER, SELECT ON gestao_clinica.pagamentos TO 'clinica_audit_definer'@'localhost';
SHOW GRANTS FOR 'clinica_audit_definer'@'localhost';
```

**Incompatibilidade encontrada no dump:** os triggers referenciam as colunas `tabela`, `dados_anteriores` e `dados_novos`, mas a tabela de auditoria define `schema_nome`, `tabela_nome`, `valor_anterior` e `valor_novo`. A seguir apresenta-se a variante reconciliada para criação de raiz, mantendo as tabelas originais e a lógica de auditoria. Sem esta correção, operações de diagnóstico ou pagamento podem falhar. A cópia do projeto não foi alterada. Teste uma operação de cada tipo em ambiente isolado.

### `trg_v_consultas_update`

```sql
USE gestao_clinica;
DELIMITER ;;
CREATE DEFINER=`clinica_audit_definer`@`localhost` TRIGGER `trg_v_consultas_update` AFTER UPDATE ON `consultas` FOR EACH ROW BEGIN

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
            schema_nome,
            tabela_nome,
            operacao,
            registo_id,
            valor_anterior,
            valor_novo
        )
        VALUES
        (
            v_usuario_id,
            'gestao_clinica', 'consultas',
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

END;;
DELIMITER ;
```

### `trg_v_pagamentos_insert`

```sql
USE gestao_clinica;
DELIMITER ;;
CREATE DEFINER=`clinica_audit_definer`@`localhost` TRIGGER `trg_v_pagamentos_insert` AFTER INSERT ON `pagamentos` FOR EACH ROW BEGIN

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
        schema_nome,
        tabela_nome,
        operacao,
        registo_id,
        valor_anterior,
        valor_novo
    )
    VALUES
    (
        v_usuario_id,
        'gestao_clinica', 'pagamentos',
        'INSERT',
        NEW.pagamento_id,
        NULL,

        JSON_OBJECT(
            'pagamento_id', NEW.pagamento_id,
            'fatura_id', NEW.fatura_id,
            'conta_mysql', USER()
        )
    );

END;;
DELIMITER ;
```

## 7. Criar roles MySQL e atribuir privilégios

A matriz abaixo segue o código da aplicação e o ficheiro `docs/matriz_privilegios.md`. O script histórico `16_grant_privilegios.sql` contém apenas EXECUTE comum; os grants específicos foram reconstruídos com base nos módulos e formulários atuais. Não representam uma leitura das permissões existentes no servidor.

| Perfil | Role MySQL | Privilégios funcionais |
|---|---|---|
| DBA | role_clinica_dba | Consultar administração e auditoria; registar incidentes, backups, restauros e indicadores |
| MEDICO | role_clinica_medico | Consultar os próprios pacientes/consultas/tratamentos; diagnosticar e registar tratamentos via procedures |
| RECECIONISTA | role_clinica_recepcao | Consultar pacientes e agenda; cadastrar e agendar via procedures |
| FINANCEIRO | role_clinica_financeiro | Consultar faturação/pagamentos; emitir faturas e registar pagamentos via procedures |
| CONSULTA (opcional) | role_clinica_consulta | Apenas leitura de catálogo e especialidades, sem dados pessoais; não é perfil integrado na GUI atual |

### 7.1. Roles e permissões comuns

Os quatro perfis atuais recebem os mesmos quatro procedimentos da segurança. Não conceder SELECT sobre `usuarios` integralmente a utilizadores comuns.

```sql
CREATE ROLE 'role_clinica_dba'@'%',
    'role_clinica_medico'@'%',
    'role_clinica_recepcao'@'%',
    'role_clinica_financeiro'@'%';

GRANT EXECUTE ON PROCEDURE clinica_seguranca.sp_obter_autenticacao TO
    'role_clinica_dba'@'%', 'role_clinica_medico'@'%', 'role_clinica_recepcao'@'%', 'role_clinica_financeiro'@'%';
GRANT EXECUTE ON PROCEDURE clinica_seguranca.sp_minhas_permissoes TO
    'role_clinica_dba'@'%', 'role_clinica_medico'@'%', 'role_clinica_recepcao'@'%', 'role_clinica_financeiro'@'%';
GRANT EXECUTE ON PROCEDURE clinica_seguranca.sp_registar_acesso TO
    'role_clinica_dba'@'%', 'role_clinica_medico'@'%', 'role_clinica_recepcao'@'%', 'role_clinica_financeiro'@'%';
GRANT EXECUTE ON PROCEDURE clinica_seguranca.sp_registar_atividade TO
    'role_clinica_dba'@'%', 'role_clinica_medico'@'%', 'role_clinica_recepcao'@'%', 'role_clinica_financeiro'@'%';
```

### 7.2. DBA

```sql
GRANT SELECT ON clinica_seguranca.vw_utilizadores_administracao TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_seguranca.vw_permissoes_perfil TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_seguranca.perfis TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_seguranca.permissoes TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_seguranca.perfil_permissao TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_seguranca.registo_acessos TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_seguranca.registo_atividades TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_seguranca.historico_alteracoes TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_dba.incidentes TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_dba.registo_backups TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_dba.registo_restauros TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_dba.monitorizacao TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_dba.vw_armazenamento_schemas TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_dba.vw_armazenamento_tabelas TO 'role_clinica_dba'@'%';
GRANT SELECT ON clinica_dba.vw_incidentes_abertos TO 'role_clinica_dba'@'%';
GRANT INSERT ON clinica_dba.incidentes TO 'role_clinica_dba'@'%';
GRANT INSERT ON clinica_dba.registo_backups TO 'role_clinica_dba'@'%';
GRANT INSERT ON clinica_dba.registo_restauros TO 'role_clinica_dba'@'%';
GRANT INSERT ON clinica_dba.monitorizacao TO 'role_clinica_dba'@'%';
GRANT UPDATE (estado, solucao, data_resolucao) ON clinica_dba.incidentes TO 'role_clinica_dba'@'%';
```

### 7.3. MEDICO

```sql
GRANT SELECT ON gestao_clinica.vw_meus_pacientes TO 'role_clinica_medico'@'%';
GRANT SELECT ON gestao_clinica.vw_minhas_consultas TO 'role_clinica_medico'@'%';
GRANT SELECT ON gestao_clinica.vw_meus_tratamentos TO 'role_clinica_medico'@'%';
GRANT SELECT ON gestao_clinica.vw_consultas_disponiveis_tratamento TO 'role_clinica_medico'@'%';
GRANT SELECT ON gestao_clinica.vw_catalogo_tratamentos TO 'role_clinica_medico'@'%';
GRANT EXECUTE ON PROCEDURE gestao_clinica.sp_atualizar_diagnostico TO 'role_clinica_medico'@'%';
GRANT EXECUTE ON PROCEDURE gestao_clinica.sp_registar_tratamento TO 'role_clinica_medico'@'%';
```

### 7.4. RECEPCAO

```sql
GRANT SELECT ON gestao_clinica.vw_recepcao_pacientes_app TO 'role_clinica_recepcao'@'%';
GRANT SELECT ON gestao_clinica.vw_recepcao_medicos_app TO 'role_clinica_recepcao'@'%';
GRANT SELECT ON gestao_clinica.vw_recepcao_agenda_app TO 'role_clinica_recepcao'@'%';
GRANT SELECT ON gestao_clinica.vw_agenda_recepcao TO 'role_clinica_recepcao'@'%';
GRANT EXECUTE ON PROCEDURE gestao_clinica.sp_cadastrar_paciente TO 'role_clinica_recepcao'@'%';
GRANT EXECUTE ON PROCEDURE gestao_clinica.sp_agendar_consulta TO 'role_clinica_recepcao'@'%';
```

### 7.5. FINANCEIRO

```sql
GRANT SELECT ON gestao_clinica.vw_consultas_faturacao TO 'role_clinica_financeiro'@'%';
GRANT SELECT ON gestao_clinica.vw_financeiro_seguro TO 'role_clinica_financeiro'@'%';
GRANT EXECUTE ON PROCEDURE gestao_clinica.sp_emitir_fatura TO 'role_clinica_financeiro'@'%';
GRANT EXECUTE ON PROCEDURE gestao_clinica.sp_registar_pagamento TO 'role_clinica_financeiro'@'%';
```

A role DBA da aplicação não possui `DROP`, `ALTER`, `CREATE USER`, `GRANT OPTION`, `SUPER` nem acesso direto às palavras-passe; as tarefas de instalação e restauro efetivo pertencem ao administrador MySQL. As ações DBA de escrita são limitadas a tabelas operacionais. O inventário de armazenamento poderá ser incompleto com vistas INVOKER; consultar o inventário global com a conta administrativa quando necessário.

### 7.6. Criar as quatro contas locais e atribuir as roles

Exemplo de instalação nova, usando os nomes definidos em `17_criar_utilizadores.sql` e `18_default_roles.sql`. As palavras-passe são geradas pelo servidor; guarde-as em local seguro, sem as copiar para o relatório. O host deve corresponder à conta efetivamente usada no ambiente; os exemplos usam TCP 127.0.0.1. Não crie contas duplicadas para outros hosts numa instalação existente. MySQL não precisa de FLUSH PRIVILEGES após GRANT/CREATE USER.

```sql
CREATE USER 'clinica_dba01'@'127.0.0.1'
IDENTIFIED WITH caching_sha2_password BY RANDOM PASSWORD
REQUIRE SSL FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'role_clinica_dba'@'%' TO 'clinica_dba01'@'127.0.0.1';
SET DEFAULT ROLE 'role_clinica_dba'@'%' TO 'clinica_dba01'@'127.0.0.1';
```

```sql
CREATE USER 'clinica_medico01'@'127.0.0.1'
IDENTIFIED WITH caching_sha2_password BY RANDOM PASSWORD
REQUIRE SSL FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'role_clinica_medico'@'%' TO 'clinica_medico01'@'127.0.0.1';
SET DEFAULT ROLE 'role_clinica_medico'@'%' TO 'clinica_medico01'@'127.0.0.1';
```

```sql
CREATE USER 'clinica_recepcao01'@'127.0.0.1'
IDENTIFIED WITH caching_sha2_password BY RANDOM PASSWORD
REQUIRE SSL FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'role_clinica_recepcao'@'%' TO 'clinica_recepcao01'@'127.0.0.1';
SET DEFAULT ROLE 'role_clinica_recepcao'@'%' TO 'clinica_recepcao01'@'127.0.0.1';
```

```sql
CREATE USER 'clinica_financeiro01'@'127.0.0.1'
IDENTIFIED WITH caching_sha2_password BY RANDOM PASSWORD
REQUIRE SSL FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'role_clinica_financeiro'@'%' TO 'clinica_financeiro01'@'127.0.0.1';
SET DEFAULT ROLE 'role_clinica_financeiro'@'%' TO 'clinica_financeiro01'@'127.0.0.1';
```

### 7.7. Perfil CONSULTA (opcional, para o enunciado)

Para demonstração de acesso exclusivamente de leitura. Não atribuir os procedimentos de autenticação/auditoria que escrevem dados. Não conceder acesso aos dados dos pacientes ou financeiros. Este perfil não está reconhecido em `app/auth.py` ou `app/modules.py`, pelo que funciona via cliente SQL, não por login na GUI sem adaptação do código.

```sql
CREATE ROLE 'role_clinica_consulta'@'%';
GRANT SELECT ON gestao_clinica.especialidades TO 'role_clinica_consulta'@'%';
GRANT SELECT ON gestao_clinica.vw_catalogo_tratamentos TO 'role_clinica_consulta'@'%';
CREATE USER 'clinica_consulta01'@'127.0.0.1'
IDENTIFIED WITH caching_sha2_password BY RANDOM PASSWORD REQUIRE SSL;
GRANT 'role_clinica_consulta'@'%' TO 'clinica_consulta01'@'127.0.0.1';
SET DEFAULT ROLE 'role_clinica_consulta'@'%' TO 'clinica_consulta01'@'127.0.0.1';
```

## 8. Permissões lógicas e utilizadores da aplicação

Os privilégios MySQL não substituem as permissões funcionais. A aplicação consulta `perfis`, `permissoes` e `perfil_permissao` através de `sp_minhas_permissoes`. A seguir, dados iniciais propostos para instalação vazia, derivados do código `app/modules.py`; não são exportação dos registos das instâncias existentes.

```sql
USE clinica_seguranca;
START TRANSACTION;
INSERT INTO perfis (nome,descricao) VALUES
  ('DBA','Perfil DBA'),
  ('MEDICO','Perfil MEDICO'),
  ('RECECIONISTA','Perfil RECECIONISTA'),
  ('FINANCEIRO','Perfil FINANCEIRO');

INSERT INTO permissoes (codigo,descricao,modulo) VALUES
  ('USUARIOS_GERIR','Usuarios gerir','Utilizadores'),
  ('AUDITORIA_CONSULTAR','Auditoria consultar','Auditoria'),
  ('INCIDENTES_GERIR','Incidentes gerir','Incidentes'),
  ('BACKUP_GERIR','Backup gerir','Backups'),
  ('RESTAURO_GERIR','Restauro gerir','Restauros'),
  ('MONITORIZAR','Monitorizar','Monitorização'),
  ('PACIENTES_CONSULTAR','Pacientes consultar','Pacientes'),
  ('CONSULTAS_CONSULTAR','Consultas consultar','Consultas'),
  ('CONSULTAS_DIAGNOSTICAR','Consultas diagnosticar','Consultas'),
  ('TRATAMENTOS_GERIR','Tratamentos gerir','Tratamentos'),
  ('PACIENTES_GERIR','Pacientes gerir','Pacientes'),
  ('CONSULTAS_AGENDAR','Consultas agendar','Consultas'),
  ('FATURAS_GERIR','Faturas gerir','Faturas'),
  ('PAGAMENTOS_GERIR','Pagamentos gerir','Pagamentos');

INSERT INTO perfil_permissao (perfil_id,permissao_id)
SELECT p.perfil_id, pe.permissao_id
FROM perfis p CROSS JOIN permissoes pe
WHERE
(p.nome='DBA' AND pe.codigo IN ('USUARIOS_GERIR', 'AUDITORIA_CONSULTAR', 'INCIDENTES_GERIR', 'BACKUP_GERIR', 'RESTAURO_GERIR', 'MONITORIZAR'))
 OR (p.nome='MEDICO' AND pe.codigo IN ('PACIENTES_CONSULTAR', 'CONSULTAS_CONSULTAR', 'CONSULTAS_DIAGNOSTICAR', 'TRATAMENTOS_GERIR'))
 OR (p.nome='RECECIONISTA' AND pe.codigo IN ('PACIENTES_CONSULTAR', 'CONSULTAS_CONSULTAR', 'PACIENTES_GERIR', 'CONSULTAS_AGENDAR'))
 OR (p.nome='FINANCEIRO' AND pe.codigo IN ('FATURAS_GERIR', 'PAGAMENTOS_GERIR'));
COMMIT;
```

As associações seguintes criam contas lógicas fictícias, inicialmente INATIVAS. O campo provisório não é uma hash válida e não permite autenticação. Para uma nova instalação, substitua nomes e emails conforme autorizado. O username da aplicação aqui é igual ao mysql_username apenas por conveniência; as duas palavras-passe são independentes.

```sql
USE clinica_seguranca;
INSERT INTO usuarios (perfil_id,nome,username,email,password_hash,estado,mysql_username)
SELECT perfil_id,'Utilizador DBA','clinica_dba01','dba01@example.invalid',
       'PENDENTE_CONFIGURACAO','INATIVO','clinica_dba01'
FROM perfis WHERE nome='DBA';

INSERT INTO usuarios (perfil_id,nome,username,email,password_hash,estado,mysql_username)
SELECT perfil_id,'Utilizador MEDICO','clinica_medico01','medico01@example.invalid',
       'PENDENTE_CONFIGURACAO','INATIVO','clinica_medico01'
FROM perfis WHERE nome='MEDICO';

INSERT INTO usuarios (perfil_id,nome,username,email,password_hash,estado,mysql_username)
SELECT perfil_id,'Utilizador RECECIONISTA','clinica_recepcao01','recepcao01@example.invalid',
       'PENDENTE_CONFIGURACAO','INATIVO','clinica_recepcao01'
FROM perfis WHERE nome='RECECIONISTA';

INSERT INTO usuarios (perfil_id,nome,username,email,password_hash,estado,mysql_username)
SELECT perfil_id,'Utilizador FINANCEIRO','clinica_financeiro01','financeiro01@example.invalid',
       'PENDENTE_CONFIGURACAO','INATIVO','clinica_financeiro01'
FROM perfis WHERE nome='FINANCEIRO';
```

Para configurar a palavra-passe da aplicação, execute na raiz do projeto o script existente (que está fixado em 3307). Ele gera bcrypt e ativa a conta correspondente. Execute uma vez para cada username. **Não use o script para 3308 sem adaptar e verificar explicitamente a porta;** se estiver a restaurar um backup, as hashes originais já vêm dos dados restaurados.

```powershell
python -m app.criar_password
```

Para o médico demonstrativo, a associação de `medicos.usuario_id` a `usuarios.usuario_id` é necessária para as vistas de acesso próprio. Exemplo fictício, somente em instalação vazia, depois de criar o utilizador:

```sql
INSERT INTO gestao_clinica.medicos (nome,numero_ordem,email,usuario_id)
SELECT 'Médico Demonstração','ORDEM-DEMO-01','medico.demo@example.invalid',usuario_id
FROM clinica_seguranca.usuarios WHERE mysql_username='clinica_medico01';
```

## 9. Conta técnica de backup (se utilizada)

O script `39_utilizador_backup.sql` atribui privilégios para dumps lógicos. A conta é distinta do DBA da aplicação. O acesso aos backups deve ser igualmente protegido, pois incluem dados clínicos e hashes. O exemplo segue o projeto e usa host localhost; confirme se a ligação TCP do login-path corresponde a essa conta. Os privilégios globais RELOAD e REPLICATION CLIENT destinam-se à operação de logs/binlogs e não são obrigatórios para toda execução de dump. Para a aplicação, utiliza-se `--no-tablespaces` e `--set-gtid-purged=OFF`.

```sql
CREATE USER 'backup_clinica'@'localhost'
IDENTIFIED BY RANDOM PASSWORD REQUIRE SSL;
GRANT SELECT, SHOW VIEW, TRIGGER, EVENT ON gestao_clinica.* TO 'backup_clinica'@'localhost';
GRANT SELECT, SHOW VIEW, TRIGGER, EVENT ON clinica_seguranca.* TO 'backup_clinica'@'localhost';
GRANT SELECT, SHOW VIEW, TRIGGER, EVENT ON clinica_dba.* TO 'backup_clinica'@'localhost';
GRANT SHOW_ROUTINE ON *.* TO 'backup_clinica'@'localhost';
-- Apenas se necessário para o procedimento de binlogs do projeto:
-- GRANT RELOAD, REPLICATION CLIENT ON *.* TO 'backup_clinica'@'localhost';
SHOW GRANTS FOR 'backup_clinica'@'localhost';
```

```powershell
mysql_config_editor.exe set --login-path=clinica_backup --host=127.0.0.1 --port=3307 --user=backup_clinica --password
```

A aplicação usa o login-path acima e valida TLS com o certificado `certs/ca.pem`. Não confundir a configuração da instância de recuperação com a principal.

## 10. Validação (consultas seguras nas instâncias existentes)

Execute na 3307 e 3308 separadamente, como administrador. Não alteram dados nem privilégios.

```sql
SELECT @@port, @@datadir, VERSION(), CURRENT_USER();
SELECT TABLE_SCHEMA, TABLE_TYPE, COUNT(*) AS total
FROM information_schema.TABLES
WHERE TABLE_SCHEMA IN ('gestao_clinica','clinica_seguranca','clinica_dba')
GROUP BY TABLE_SCHEMA,TABLE_TYPE ORDER BY TABLE_SCHEMA,TABLE_TYPE;

SELECT TABLE_SCHEMA,TABLE_NAME FROM information_schema.TABLES
WHERE TABLE_SCHEMA IN ('gestao_clinica','clinica_seguranca','clinica_dba')
ORDER BY TABLE_SCHEMA,TABLE_NAME;

SELECT ROUTINE_SCHEMA, ROUTINE_NAME, SECURITY_TYPE, DEFINER
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA IN ('gestao_clinica','clinica_seguranca','clinica_dba');

SELECT TRIGGER_SCHEMA, TRIGGER_NAME, EVENT_OBJECT_TABLE, DEFINER
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA IN ('gestao_clinica','clinica_seguranca','clinica_dba');

SELECT User,Host,account_locked FROM mysql.user
WHERE User LIKE 'clinica%' OR User LIKE 'role_clinica%' OR User='backup_clinica';

SELECT FROM_USER,FROM_HOST,TO_USER,TO_HOST FROM mysql.role_edges
WHERE TO_USER LIKE 'clinica%';

SELECT USER,HOST,DEFAULT_ROLE_USER,DEFAULT_ROLE_HOST FROM mysql.default_roles
WHERE USER LIKE 'clinica%';

SELECT * FROM clinica_seguranca.vw_permissoes_perfil ORDER BY perfil,codigo;
```

Resultados de referência: 7+9+6 tabelas; 3+16+3 vistas; 4+6 procedimentos; dois triggers. Os ficheiros do projeto não provam que esses sejam os resultados efetivos do servidor.

Para verificar as permissões, adapte os hosts ao resultado de mysql.user; execute apenas para as contas existentes.

```sql
SHOW GRANTS FOR 'role_clinica_dba'@'%';
SHOW GRANTS FOR 'clinica_dba01'@'127.0.0.1' USING 'role_clinica_dba'@'%';
SHOW GRANTS FOR 'role_clinica_medico'@'%';
SHOW GRANTS FOR 'clinica_medico01'@'127.0.0.1' USING 'role_clinica_medico'@'%';
SHOW GRANTS FOR 'role_clinica_recepcao'@'%';
SHOW GRANTS FOR 'clinica_recepcao01'@'127.0.0.1' USING 'role_clinica_recepcao'@'%';
SHOW GRANTS FOR 'role_clinica_financeiro'@'%';
SHOW GRANTS FOR 'clinica_financeiro01'@'127.0.0.1' USING 'role_clinica_financeiro'@'%';
```

### 10.1. Testes por perfil

Abra sessão com cada conta e execute:

```sql
SELECT USER(), CURRENT_USER(), CURRENT_ROLE(), @@port;
SHOW GRANTS;
SHOW SESSION STATUS LIKE 'Ssl_cipher';
```

| Perfil | Consulta permitida | Consulta que deve falhar |
|---|---|---|
| MEDICO | SELECT * FROM gestao_clinica.vw_minhas_consultas; | SELECT * FROM gestao_clinica.consultas; |
| RECECIONISTA | SELECT * FROM gestao_clinica.vw_recepcao_agenda_app; | SELECT * FROM clinica_seguranca.usuarios; |
| FINANCEIRO | SELECT * FROM gestao_clinica.vw_financeiro_seguro; | SELECT * FROM gestao_clinica.pacientes; |
| DBA | SELECT * FROM clinica_dba.incidentes; | SELECT password_hash FROM clinica_seguranca.usuarios; |
| CONSULTA (opcional) | SELECT * FROM gestao_clinica.especialidades; | SELECT * FROM gestao_clinica.pacientes; |

Para cada perfil da GUI, confirme ainda `CALL clinica_seguranca.sp_minhas_permissoes();` após a configuração do utilizador. Não teste DROP, DELETE ou ALTER numa instância existente; verifique a ausência desses privilégios através de SHOW GRANTS. Para validar os triggers, faça testes de diagnóstico/pagamento com dados fictícios apenas no laboratório e confirme as linhas em historico_alteracoes.

### 10.2. Demonstração de GRANT e REVOKE (opcional, laboratório vazio)

Não alterar as roles reais apenas para demonstrar revogação.

```sql
CREATE ROLE 'role_clinica_teste_revoke'@'%';
GRANT SELECT ON gestao_clinica.especialidades TO 'role_clinica_teste_revoke'@'%';
SHOW GRANTS FOR 'role_clinica_teste_revoke'@'%';
REVOKE SELECT ON gestao_clinica.especialidades FROM 'role_clinica_teste_revoke'@'%';
SHOW GRANTS FOR 'role_clinica_teste_revoke'@'%';
```

## 11. Fontes e limites

- `sql/referencia/estrutura_clinica.sql` — DDL de tabelas, 16 vistas, 10 procedimentos e 2 triggers.
- `USPrai_G1_GestaoClinica.mwb` — seis vistas adicionais; normalização da qualificação do alias c na vista de consultas disponíveis.
- `referencia_parte2/sql/16_grant_privilegios.sql`, `17_criar_utilizadores.sql`, `18_default_roles.sql`, `19_revoke_privilegios.sql`, `24_conta_definidora.sql`, `39_utilizador_backup.sql` — base dos privilégios e utilizadores.
- `docs/matriz_privilegios.md`, `app/modules.py`, `app/auth.py`, `app/forms/`, `app/criar_password.py` — permissões funcionais.
- Documentação oficial MySQL 8.0: [Stored Object Access Control](https://dev.mysql.com/doc/refman/8.0/en/stored-objects-security.html), [SET ROLE](https://dev.mysql.com/doc/refman/8.0/en/set-role.html), [Password Management](https://dev.mysql.com/doc/refman/8.0/en/password-management.html).

**Estado:** estrutura e dependências revistas estaticamente a partir dos ficheiros do projeto. Não foram executados comandos nos servidores 3307 ou 3308; os GRANTs propostos e as correções aos triggers devem ser testados antes de qualquer utilização real. Este Markdown não modifica o ZIP nem os modelos originais.
