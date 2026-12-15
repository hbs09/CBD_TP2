# TP2 · Complementos de Bases de Dados

Data warehouse em SQL Server sobre contratos públicos portugueses celebrados em 2025 (51 046 contratos).
Entrega: **20/dez às 23:59** · prazo interno: **19/dez**.

**Grupo (INF):** Henrique · David · Eduardo — divisão e regras em `CLAUDE.md`, secção 2.

## Estrutura

```
enunciado/      Enunciado, dicionário de dados e slides de apoio (não editar)
sql/
  00_estrutura_fisica.sql   BD, filegroups, função e esquema de partição         (Henrique)
  01_tabelas.sql            Dimensões e factos, PK nonclustered, FK               (Henrique)
  02a_dim_tempo.sql         Gera a dim_tempo de 2025-01-01 a 2026-12-31           (Eduardo)
  02b_carregamento.sql      Carrega as restantes dimensões e os factos            (David)
  03a_referencia_fonte.sql  Contagem, soma e respostas Q1–Q4 calculadas na fonte  (Eduardo)
  03b_validacoes_dw.sql     Unicidade, FK, 51 046, soma, contagem por partição    (David)
  04_q1.sql                 Q1 — valor por tipo de procedimento e semestre        (Henrique)
  04_q2.sql                 Q2 — top 10 entidades adjudicantes                    (David)
  04_q3.sql                 Q3 — médias por tipo de contrato fora de Lisboa       (Henrique)
  04_q4.sql                 Q4 — intervalo médio por mês de celebração            (David)
excel/          TP2_PowerPivot.xlsx — editado por turnos (David → Henrique)
relatorio/      Secções do relatório em Markdown, juntas no fim em PDF
entrega/        ZIP final                                                         (Henrique)
```

## Ordem de execução

`00` → `01` → `02a` → `02b` → `03b` → `04_q1` … `04_q4`. O `03a` é independente (só lê a fonte).
Na entrega, juntam-se todos num único `.sql`.

## Plano

| Dia | Henrique | David | Eduardo |
|---|---|---|---|
| **15/dez** | `00` + `01` (com as colunas confirmadas pelo Eduardo) | — | Exploração da fonte → `03a` referência → `02a` dim_tempo |
| **16/dez** | **Frequência** | **Frequência** | **Frequência** |
| **17/dez** | Relatório do modelo e da estrutura física | `02b` carregamento · `03b` validações · modelo base no Excel | Termina o que faltar das suas 3 tarefas |
| **18/dez** | Q1 + Q3 (SQL, tabelas dinâmicas, interpretação) | Q2 + Q4 (SQL, tabelas dinâmicas, interpretação) · relatório do carregamento e da validação | — |
| **19/dez** | Comparação SQL vs PowerPivot · junção do relatório · revisão do David | Revisão do Henrique | Revisão do relatório final |
| **20/dez** | ZIP e entrega (até às 23:59) | — | — |
