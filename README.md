# TP2 · Complementos de Bases de Dados

Data warehouse em SQL Server sobre contratos públicos portugueses celebrados em 2025 (51 046 contratos).
Entrega no Moodle até **28/dez** (prazo adiado de novo).

**Grupo (IM):** Henrique Matos (20221057) · David Geraldes (20250573) · Eduardo Paulino (20231244). As regras de trabalho estão no `CLAUDE.md`.
**BD:** `CBD_IM_20221057_2627` em `bds0.est.ipcb.pt`. Está **criada, carregada e validada**: não voltes a correr o `00` nem o `01`, nem o `.sql` da entrega.

## Estado (25/dez): trabalho concluído ✅

O ZIP de entrega sai da pasta `TP2_HenriqueMatos20221057_DavidGeraldes20250573_EduardoPaulino20231244_IM/`, que tem:

| Ficheiro | Conteúdo |
|---|---|
| `TP2_Relatorio.pdf` | relatório de 15 páginas: modelo e justificação, estrutura física, carregamento, validação, Q1–Q4 (SQL, PowerPivot, comparação e interpretação) e conclusão |
| `TP2.sql` | todos os scripts num só ficheiro, por esta ordem: estrutura física → tabelas → DIM_TEMPO → carregamento → validações → Q1–Q4 |
| `TP2_PowerPivot.xlsx` | modelo PowerPivot (estrela do DW) e uma folha com a tabela dinâmica de cada questão (Q1–Q4) |

## Estrutura do repositório

```
enunciado/      Enunciado, dicionário de dados e slides de apoio (não editar)
sql/            Scripts de trabalho (ordem: 00 → 01 → 02a → 02b → 03b → 04_q1 … 04_q4)
  00_estrutura_fisica.sql   BD, filegroups, função e esquema de partição (181)
  01_tabelas.sql            Dimensões e factos, PK/UK nonclustered, FK
  02a_dim_tempo.sql         DIM_TEMPO com o script do professor (730 dias)
  02b_carregamento.sql      Dimensões (cursores) e factos (INSERT ... SELECT)
  03b_validacoes_dw.sql     Contagem e soma fonte = DW, unicidade, FK, partições
  04_q1.sql … 04_q4.sql     Consultas das quatro questões
excel/          TP2_PowerPivot.xlsx
relatorio/      relatorio.docx (relatório final) · David.docx (secções do David)
  imagens/      01–03 e 21: diagramas · 04–20: capturas do SSMS e do PowerPivot
TP2_..._IM/     Pasta de entrega (PDF, .sql único e Excel), de onde sai o ZIP
```

## Resultados principais

- **Carga:** 51 046 contratos e 1 878 626 549,25 € na fonte e no DW · 0 repetidos · 0 órfãos nas 5 FK.
- **Partições:** FG_H 29 049 contratos (1.º semestre) · FG_I 21 997 (2.º semestre).
- **Q1–Q4:** os resultados em SQL e no PowerPivot são iguais nas quatro questões.
