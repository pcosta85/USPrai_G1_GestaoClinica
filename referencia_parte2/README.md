# Projeto DBA – USPraia-G1-GestaoClinica

## 1. Identificação

| Elemento | Descrição |
|---|---|
| Instituição | Universidade de Santiago |
| Grupo | USPraia-G1 |
| Tema | Gestão de Clínica |
| Disciplina | Administração de Sistemas e Bases de Dados |
| Ano letivo | 2026/2027 |
| SGBD | MySQL 8.0.45 |
| Versão do projeto | 0.1.0 |

### Elementos do grupo

- [Nome do elemento 1]
- [Nome do elemento 2]
- [Nome do elemento 3]

## 2. Descrição

O projeto USPraia-G1-GestaoClinica consiste no desenvolvimento de uma infraestrutura de bases de dados destinada à gestão de uma clínica.

O sistema permitirá gerir pacientes, médicos, especialidades, consultas, diagnósticos, tratamentos, faturação e pagamentos.

O projeto contempla igualmente a administração do SGBD, incluindo segurança, gestão de utilizadores, controlo de acessos, auditoria, otimização, monitorização, backup e recuperação.

A aplicação será desenvolvida em Python, utilizando CustomTkinter para a interface gráfica e MySQL como sistema de gestão de bases de dados.

## 3. Objetivos

- Garantir a disponibilidade do serviço de bases de dados.
- Assegurar a integridade e consistência da informação.
- Implementar mecanismos de segurança.
- Aplicar o princípio do menor privilégio.
- Implementar autenticação e controlo de acessos.
- Organizar schemas e objetos da base de dados.
- Implementar políticas de backup e recuperação.
- Implementar auditoria e monitorização.
- Organizar os diretórios e ficheiros.
- Desenvolver uma interface de administração funcional.
- Documentar e testar os procedimentos realizados.

## 4. Tecnologias utilizadas

| Tecnologia | Finalidade |
|---|---|
| Windows | Sistema operativo |
| MySQL 8.0.45 | Sistema de gestão de bases de dados |
| MySQL Workbench | Administração do SGBD |
| Python 3.12 | Linguagem de programação |
| CustomTkinter | Interface gráfica |
| MySQL Connector | Ligação ao MySQL |
| bcrypt | Proteção das palavras-passe |
| psutil | Monitorização de recursos |
| pandas | Tratamento de dados |
| openpyxl | Exportação Excel |
| ReportLab | Exportação PDF |
| Matplotlib | Gráficos |
| PowerShell | Automatização de procedimentos |
| Visual Studio Code | Ambiente de desenvolvimento |
| Git e GitHub | Controlo de versões |

## 5. Estrutura do projeto

| Diretório | Finalidade |
|---|---|
| config/ | Configurações |
| database/ | Ligação e acesso aos dados |
| models/ | Entidades do sistema |
| services/ | Serviços e regras de negócio |
| views/ | Interface gráfica |
| sql/ | Scripts SQL |
| scripts/ | Automatização e administração |
| assets/ | Recursos gráficos |
| backups/ | Cópias de segurança |
| logs/ | Registos técnicos |
| exports/ | Ficheiros exportados |
| tests/ | Testes automatizados |
| evidencias/ | Evidências das atividades |
| docs/ | Documentação técnica |

### Schemas previstos

- gestao_clinica
- clinica_seguranca
- clinica_dba

## 6. Instalação e configuração

### Requisitos

- Python 3.12
- MySQL 8.0.45
- MySQL Workbench
- Visual Studio Code
- Git

### Ambiente virtual

Executar no PowerShell:

    py -3.12 -m venv .venv
    .\.venv\Scripts\Activate.ps1

### Instalação das dependências

    python -m pip install -r requirements.txt

### Configuração

Criar o ficheiro .env a partir do ficheiro .env.example:

    Copy-Item .env.example .env

As credenciais deverão ser configuradas localmente e nunca publicadas no repositório.

### Instância MySQL prevista

- Host: 127.0.0.1
- Porta: 3307
- Serviço: MySQLClinica

A instalação da instância independente será documentada na Parte II.

### Instância MySQLClinica

- SGBD: MySQL 8.0.45
- Serviço Windows: MySQLClinica
- Host: 127.0.0.1
- Porta: 3307
- Server ID: 3307
- Diretório: C:\ASBD\MySQLClinica
- Motor: InnoDB
- Codificação: utf8mb4
- Transporte: TLS obrigatório

### Configuração da instância

O ficheiro de configuração encontra-se em:

config/mysql/my.ini

Os scripts de instalação encontram-se em:

scripts/mysql/

Os scripts SQL de configuração encontram-se em:

sql/01_instalacao/

### Schemas

- gestao_clinica
- clinica_seguranca
- clinica_dba

### Iniciar o serviço

Executar no PowerShell como administrador:

    Start-Service MySQLClinica

### Consultar o serviço

    Get-Service MySQLClinica

### Executar a aplicação

    python main.py

### Executar os testes

    python -m pytest tests -v

## 7. Execução

Para iniciar a aplicação:

    python main.py

Para executar os testes:

    python -m pytest tests -v

Na versão 0.1.0, a aplicação apresenta a janela de preparação do ambiente.

A autenticação definitiva e os módulos operacionais serão implementados progressivamente.

## 8. Utilizadores e permissões

O sistema prevê quatro perfis mínimos:

| Perfil | Responsabilidade |
|---|---|
| Administrador | Administração do sistema e da base de dados |
| Gestor | Gestão dos dados operacionais autorizados |
| Funcionário | Execução das operações autorizadas |
| Consulta | Acesso exclusivamente de leitura aos dados autorizados |

As permissões clínicas específicas serão atribuídas de acordo com as responsabilidades profissionais.

As roles nativas do MySQL e a autenticação definitiva ainda não se encontram implementadas nesta versão.

### Conta técnica da aplicação

A conta clinica_app@127.0.0.1 destina-se à ligação
da aplicação Python à instância MySQLClinica.

Nesta fase, possui apenas os privilégios mínimos
necessários à autenticação e aos testes de ligação.

A conta root encontra-se reservada às operações
administrativas realizadas através do MySQL Workbench.

## 9. Backup e recuperação

O projeto prevê a implementação de:

- Backups completos.
- Política de periodicidade.
- Organização das cópias de segurança.
- Registo do histórico de backups.
- Procedimentos de recuperação.
- Testes de integridade após o restauro.

Estado atual: por implementar.

## 10. Testes realizados

A versão inicial inclui testes automatizados para:

- Validação das configurações.
- Validação da porta MySQL.
- Identificação dos schemas.
- Geração de hashes bcrypt.
- Verificação de palavras-passe.
- Rejeição de palavras-passe inválidas.

Os resultados efetivamente obtidos deverão ser registados na pasta evidencias.

### Estado das atividades

| Atividade | Estado inicial |
|---|---|
| Preparação do projeto | Em desenvolvimento |
| Instalação e configuração do SGBD | Por implementar |
| Implementação da base de dados | Por implementar |
| Administração de diretórios | Iniciada |
| Utilizadores e permissões | Por implementar |
| Segurança e auditoria | Iniciada |
| Otimização do desempenho | Por implementar |
| Backup e recuperação | Por implementar |
| Interface de administração | Protótipo inicial |
| Monitorização e disponibilidade | Por implementar |

## 11. Evidências

As evidências encontram-se organizadas nos seguintes diretórios:

- evidencias/01_instalacao
- evidencias/02_base_dados
- evidencias/03_diretorios
- evidencias/04_utilizadores
- evidencias/05_seguranca
- evidencias/06_desempenho
- evidencias/07_backup
- evidencias/08_interface
- evidencias/09_monitorizacao

Serão utilizados exclusivamente dados fictícios nos testes académicos.

As credenciais, os dados pessoais e os ficheiros privados não deverão ser publicados.

## 12. Autores

Projeto desenvolvido pelos elementos do Grupo USPraia-G1, no âmbito da disciplina de Administração de Sistemas e Bases de Dados da Universidade de Santiago.

Ano letivo 2026/2027.

### Histórico de versões

| Versão | Descrição |
|---|---|
| 0.1.0 | Preparação da estrutura, ambiente Python, configuração, segurança inicial e protótipo da interface |
 0.1.0 | Preparação inicial do projeto |
| 0.2.0 | Instância MySQL independente, configuração, schemas, conta técnica e integração Python |

Projeto académico em desenvolvimento.


## Parte III - Implementação da Base de Dados

A terceira fase do projeto contempla a
conceção e implementação da infraestrutura
relacional da clínica.

### Estrutura prevista

| Schema | Tabelas |
|--------|---------|
| gestao_clinica | 9 |
| clinica_seguranca | 7 |
| clinica_dba | 6 |
| Total | 22 |

### Objetos complementares

- 8 views;
- 3 procedimentos armazenados;
- Chaves primárias e estrangeiras;
- Restrições CHECK e UNIQUE;
- Índices;
- Dados fictícios;
- Testes CRUD;
- Testes de integridade.

### Ordem de execução

1. sql/00_verificar_instancia.sql
2. sql/01_criar_schemas.sql
3. sql/02_clinica_seguranca.sql
4. sql/03_gestao_clinica.sql
5. sql/04_clinica_dba.sql
6. sql/05_dados_teste.sql
7. sql/06_views.sql
8. sql/07_procedures.sql
9. sql/08_testes_crud.sql
10. sql/09_testes_integridade.sql
11. sql/10_validacao_final.sql

Os testes negativos devem ser executados
individualmente.

### Documentação

A documentação técnica encontra-se em docs/.

As evidências encontram-se em
evidencias/parte_III/.

### Segurança

A implementação deverá ser realizada
exclusivamente na instância MySQLClinica,
porta 3307.

A instância MySQL existente na porta 3306
deverá ser preservada.

Os dados utilizados são fictícios.

As contas de teste permanecem inativas
até à configuração segura das palavras-passe.


## Parte IV - Administração de Utilizadores

A Parte IV implementa os mecanismos de
autenticação, autorização e controlo de acessos
da infraestrutura de bases de dados.

### Funcionalidades

- Quatro perfis de utilizadores;
- Quatro roles nativas MySQL;
- CREATE USER;
- CREATE ROLE;
- GRANT;
- REVOKE;
- SET DEFAULT ROLE;
- Autenticação bcrypt;
- Associação entre médicos e utilizadores;
- Views de segurança;
- Procedures com controlo de acessos;
- Interface de autenticação CustomTkinter;
- Menu dinâmico por perfil;
- Registo de acessos e atividades.

### Perfis

- DBA;
- MEDICO;
- RECECIONISTA;
- FINANCEIRO.

### Execução dos scripts

1. sql/11_verificar_seguranca.sql
2. sql/12_associar_medicos.sql
3. sql/13_criar_roles.sql
4. sql/14_views_seguranca.sql
5. sql/15_procedures_seguranca.sql
6. sql/16_grant_privilegios.sql
7. sql/17_criar_utilizadores.sql
8. sql/18_default_roles.sql
9. sql/19_revoke_privilegios.sql
10. sql/20_testes_seguranca.sql
11. sql/21_validacao_seguranca.sql

### Configuração Python

Instalar as dependências:

    python -m pip install -r requirements.txt

Configurar as palavras-passe bcrypt:

    python app/criar_password.py

Executar a aplicação:

    python app/main.py

### Segurança

A aplicação utiliza contas MySQL individuais.

As credenciais não são armazenadas no
código-fonte.

As operações são limitadas pelo princípio
do menor privilégio.

A instância utilizada é MySQLClinica,
porta 3307.

### Evidências

As evidências encontram-se em:

evidencias/parte_IV/


## Parte VI - Gestão de Armazenamento

Esta fase implementa a administração
dos diretórios, ficheiros e recursos
de armazenamento da instância MySQLClinica.

### Funcionalidades

- Inventário dos ficheiros MySQL;
- Consulta de tablespaces InnoDB;
- Gestão de permissões NTFS;
- Monitorização do espaço em disco;
- Alertas de armazenamento;
- Tamanho dos schemas e tabelas;
- Rotação controlada de logs;
- Inventário de backups com SHA-256;
- Automatização PowerShell;
- Painel administrativo CustomTkinter.

### Views administrativas

- clinica_dba.vw_armazenamento_schemas
- clinica_dba.vw_armazenamento_tabelas

### Scripts SQL

- 31_inventario_ficheiros.sql
- 32_tablespaces.sql
- 33_tamanho_schemas.sql
- 34_tamanho_tabelas.sql
- 35_configurar_armazenamento.sql
- 36_permissoes_armazenamento.sql
- 37_validacao_armazenamento.sql

### Scripts PowerShell

- criar_diretorios.ps1
- verificar_ntfs.ps1
- analisar_armazenamento.ps1
- rotacao_logs.ps1
- organizar_backups.ps1
- verificar_parte_VI.ps1

### Testes

    python -m unittest discover -s tests -v

### Documentação

- docs/gestao_armazenamento.md
- docs/politica_retencao.md
- docs/estrutura_fisica.md

### Evidências

    evidencias/parte_VI/

### Preservação

São preservados os três schemas,
as 22 tabelas e as quatro roles.

A instância original na porta 3306
não é alterada.
