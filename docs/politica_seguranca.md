
# Política de Segurança

## Projeto USPraia-G1-GestaoClinica

## 1. Objetivo

Garantir a confidencialidade, integridade
e disponibilidade dos dados da clínica.

## 2. Infraestrutura

- MySQL Community Server 8.0.45
- Serviço MySQLClinica
- Porta 3307
- Windows
- Ligação TCP/IP local
- Transporte cifrado por TLS

## 3. Autenticação

O sistema utiliza dois mecanismos:

- Autenticação nativa do MySQL;
- Autenticação da aplicação através de bcrypt.

As palavras-passe da aplicação são armazenadas
sob a forma de hash bcrypt.

## 4. Controlo de acessos

É utilizado o modelo RBAC.

Perfis:

- DBA;
- MEDICO;
- RECECIONISTA;
- FINANCEIRO.

## 5. Princípio do menor privilégio

Cada utilizador recebe apenas os privilégios
necessários ao desempenho das suas funções.

Não são atribuídos privilégios administrativos
globais às contas operacionais.

## 6. Proteção dos dados clínicos

Os médicos acedem às consultas e pacientes
que lhes estão associados.

A receção não tem acesso aos diagnósticos.

O financeiro não tem acesso ao histórico clínico.

## 7. Gestão de contas

As contas MySQL são individuais.

As contas podem ser bloqueadas sem eliminar
os respetivos registos históricos.

## 8. Auditoria

São registadas autenticações e atividades
declaradas pela aplicação.

A auditoria automática das operações SQL
será desenvolvida na Parte V.

## 9. Credenciais

Não são permitidas palavras-passe em texto
simples no código-fonte ou no GitHub.

## 10. Limitações

A implementação destina-se à demonstração
académica em ambiente controlado.

A utilização de dados clínicos reais exige
controlos adicionais de segurança, auditoria,
privacidade e conformidade legal.
