# AgroCoop – Banco de Dados para Gestão de Cooperativa Agrícola

Trabalho Técnico de Banco de Dados – UNIPAM  
**Aluna:** Daiane dos Santos Gondim – RA 26002311  
**Professor:** Fabricio Silva

Sistema de banco de dados relacional (MySQL/MariaDB) com **28 tabelas** normalizadas (3FN/BCNF), **442 registros** de teste, **9 triggers**, **2 stored procedures**, 28 testes de integridade e 8 consultas avançadas.

## Conteúdo
| Arquivo | Descrição |
|---|---|
| `Documentos/Documentacao_AgroCoop.pdf` | Documentação completa em ABNT |
| `Documentos/DER_AgroCoop.png` | Diagrama Entidade-Relacionamento |
| `Scripts/01_criacao_banco_DDL.sql` | Criação do banco, tabelas, restrições, triggers e procedures |
| `Scripts/02_insercao_dados_DML.sql` | Dados de teste |
| `Scripts/03_testes_integridade.sql` | Testes (executar com `--force`) |
| `Scripts/04_consultas_avancadas.sql` | Consultas com JOIN/GROUP BY/ORDER BY |
| `Scripts/05_dump_agrocoop.sql` | Dump completo |

## Como executar
```bash
mysql -u root < Scripts/01_criacao_banco_DDL.sql
mysql -u root < Scripts/02_insercao_dados_DML.sql
mysql -u root --force agrocoop < Scripts/03_testes_integridade.sql
mysql -u root agrocoop < Scripts/04_consultas_avancadas.sql
```
