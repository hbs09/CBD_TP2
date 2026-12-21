# TP2 · Complementos de Bases de Dados

Data warehouse em SQL Server sobre contratos públicos portugueses celebrados em 2025 (51 046 contratos).
Entrega: **23/dez às 23:59** (adiada) · ZIP pronto até 23/dez às 20:00.

**Grupo (IM):** Henrique · David (o Eduardo não está disponível até à entrega) — divisão e regras em `CLAUDE.md`, secção 2.
**BD:** `CBD_IM_20221057_2627` em `bds0.est.ipcb.pt` — **já criada, carregada e validada** (não voltar a correr o `00` nem o `01`).

## Estrutura

```
enunciado/      Enunciado, dicionário de dados e slides de apoio (não editar)
sql/
  00_estrutura_fisica.sql   BD, filegroups, função e esquema de partição (181)    (Henrique) ✅
  01_tabelas.sql            Dimensões e factos, PK/UK nonclustered, FK            (Henrique) ✅
  02a_dim_tempo.sql         DIM_TEMPO com o script do professor (730 dias)        (Henrique) ✅
  02b_carregamento.sql      Dimensões (cursores) e factos (INSERT ... SELECT)     (Henrique) ✅
  03b_validacoes_dw.sql     Unicidade, FK, 51 046, soma fonte = DW, partições     (David)    ⏳
  04_q1.sql                 Q1 — valor por tipo de procedimento e semestre        (Henrique) ✅
  04_q2.sql                 Q2 — top 10 entidades adjudicantes                    (David)    ⏳
  04_q3.sql                 Q3 — médias por tipo de contrato fora de Lisboa       (Henrique) ✅
  04_q4.sql                 Q4 — intervalo médio por mês de celebração            (David)    ⏳
excel/          TP2_PowerPivot.xlsx — só o Henrique edita (Q1 e Q3 ✅; Q2 e Q4 ⏳)
relatorio/      relatorio.docx (só o Henrique edita) · David.docx (secções do David)
  imagens/      01–03 diagramas ✅ · 04… capturas do SSMS ⏳
entrega/        ZIP final                                                         (Henrique) ⏳
```

## Ordem de execução

`00` → `01` → `02a` → `02b` → `03b` → `04_q1` … `04_q4`.
Na entrega, juntam-se todos num único `.sql`.

## Estado (20/dez, 21:40)

**Feito:** estrutura física, tabelas, `DIM_TEMPO`, carga (51 046 contratos, valor total igual à fonte: 1 878 626 549,25 €), partições (29 049 / 21 997), Q1 e Q3 em SQL e no Excel, diagramas do relatório.
**Falta:** `03b`, Q2, Q4 (David, 21/dez) · Excel Q2 e Q4 (Henrique, 21/dez) · capturas e relatório (ambos, 22/dez) · revisão cruzada e ZIP (23/dez).
Tabela de tarefas completa: `CLAUDE.md`, secção 2.
