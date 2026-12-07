# 2. Instalação e configuração do SGBD

## 2.1. Enquadramento

No âmbito do projeto USPraia-G1-GestaoClinica, foi definida uma infraestrutura de bases de dados baseada no MySQL 8.0.45, destinada à gestão e administração da informação de uma clínica.

A solução prevê a utilização de uma instância independente do SGBD, permitindo separar os dados, os serviços e as configurações do projeto relativamente às restantes aplicações existentes no computador.

## 2.2. Justificação da escolha do SGBD

O MySQL foi selecionado devido à sua compatibilidade com a linguagem Python, disponibilidade de ferramentas de administração, suporte a transações, integridade referencial, mecanismos de segurança, controlo de acessos, monitorização e recuperação de dados.

A ferramenta MySQL Workbench será utilizada para executar operações administrativas, consultas SQL, gestão de utilizadores e modelação da base de dados.

## 2.3. Arquitetura da infraestrutura

A infraestrutura prevê duas instâncias MySQL independentes:

- Instância original, utilizando a porta 3306.
- Instância MySQLClinica, utilizando a porta 3307.

A nova instância utiliza os executáveis da instalação MySQL 8.0.45 existente, mas possui diretório de dados, ficheiro de configuração, serviço Windows e logs próprios.

## 2.4. Configuração da instância

| Parâmetro | Configuração prevista |
|---|---|
| SGBD | MySQL 8.0.45 |
| Serviço | MySQLClinica |
| Porta | 3307 |
| Host | 127.0.0.1 |
| Server ID | 3307 |
| Diretório principal | C:\ASBD\MySQLClinica |
| Diretório de dados | C:\ASBD\MySQLClinica\data |
| Configuração | C:\ASBD\MySQLClinica\my.ini |
| Motor de armazenamento | InnoDB |
| Codificação | utf8mb4 |
| Conta do serviço | LocalService |
| Transporte seguro | TLS obrigatório |

## 2.5. Organização dos diretórios

A infraestrutura foi planeada com diretórios independentes para armazenamento dos dados, logs, backups, ficheiros temporários e operações de importação e exportação.

As permissões de acesso são atribuídas de acordo com as necessidades do serviço, evitando a utilização de privilégios administrativos desnecessários.

## 2.6. Inicialização e configuração do serviço

O procedimento de inicialização utiliza a opção segura --initialize do MySQL, responsável pela criação das tabelas internas e geração de uma palavra-passe temporária para a conta administrativa root.

O serviço MySQLClinica deverá ser configurado para iniciar automaticamente com o Windows, utilizando exclusivamente o ficheiro de configuração e o diretório de dados definidos para o projeto.

## 2.7. Organização lógica da base de dados

Foram definidos três schemas:

- gestao_clinica: destinado às entidades e operações clínicas.
- clinica_seguranca: destinado à gestão de utilizadores, perfis, permissões e auditoria.
- clinica_dba: destinado à administração, monitorização, incidentes, backups e recuperação.

A implementação das tabelas e respetivos relacionamentos será realizada na fase seguinte.

## 2.8. Segurança inicial

A configuração inicial contempla:

- Restrição das ligações ao computador local.
- Utilização obrigatória de transporte TLS.
- Conta administrativa independente.
- Conta técnica específica para a aplicação.
- Aplicação inicial do princípio do menor privilégio.
- Desativação do carregamento local de ficheiros.
- Organização das permissões sobre os diretórios.
- Separação das credenciais do código-fonte.

A validação completa da identidade do servidor através de certificados e a implementação das roles serão aprofundadas nas fases de segurança.

## 2.9. Integração com a aplicação

A aplicação desenvolvida em Python e CustomTkinter utiliza o MySQL Connector para estabelecer ligação à instância MySQLClinica.

A configuração da aplicação encontra-se centralizada num ficheiro .env privado.

O código implementa verificações da porta, identificação do servidor, diretório de dados e utilização de TLS, impedindo a ligação acidental à instância original.

## 2.10. Testes e validação

| Teste | Resultado obtido |
|---|---|
| Validação do my.ini | A preencher |
| Inicialização da instância | A preencher |
| Arranque do serviço Windows | A preencher |
| Disponibilidade da porta 3307 | A preencher |
| Ligação MySQL Workbench | A preencher |
| Criação dos três schemas | A preencher |
| Autenticação da conta técnica | A preencher |
| Rejeição de acesso não autorizado | A preencher |
| Ligação da aplicação Python | A preencher |
| Testes automatizados | A preencher |
| Independência das instâncias | A preencher |

## 2.11. Evidências

As evidências da instalação deverão ser disponibilizadas nos diretórios evidencias/01_instalacao, evidencias/02_base_dados, evidencias/04_utilizadores, evidencias/05_seguranca, evidencias/08_interface e evidencias/09_monitorizacao.

## 2.12. Conclusão

A configuração proposta estabelece as bases de uma infraestrutura MySQL independente, organizada e adequada ao desenvolvimento do projeto Gestão de Clínica.

Após a validação prática dos procedimentos, a infraestrutura estará preparada para a implementação do modelo relacional, das tabelas, das restrições de integridade e dos mecanismos de administração previstos no enunciado.
