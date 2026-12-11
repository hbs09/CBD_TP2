# TP2 · Complementos de Bases de Dados

Data warehouse em SQL Server sobre contratos públicos portugueses celebrados em 2025 (51 046 contratos).
Entrega: **20/dez às 23:59** · prazo interno: **18/dez**.

**Grupo (INF):** Henrique · David · Eduardo — divisão e regras em `CLAUDE.md`, secção 2.

## Estrutura

```
enunciado/      Enunciado, dicionário de dados e slides de apoio (não editar)
sql/
  00_estrutura_fisica.sql   BD, filegroups, função e esquema de partição        (Henrique)
  01_tabelas.sql            Dimensões e factos, PK nonclustered, FK              (Henrique)
  02_carregamento.sql       dim_tempo + dimensões + factos                       (David)
  03_validacoes.sql         Unicidade, FK, contagem, soma, partições, referência (Eduardo)
  04_q1.sql                 Q1 — valor por tipo de procedimento e semestre       (Henrique)
  04_q2.sql                 Q2 — top 10 entidades adjudicantes                   (David)
  04_q3.sql                 Q3 — médias por tipo de contrato fora de Lisboa      (Eduardo)
  04_q4.sql                 Q4 — intervalo médio por mês de celebração           (David)
excel/          TP2_PowerPivot.xlsx — editado por turnos                         (todos)
relatorio/      Secções do relatório em Markdown, juntas no fim em PDF           (todos)
entrega/        ZIP final                                                        (Henrique)
```

## Ordem de execução

`00` → `01` → `02` → `03` → `04_q1` … `04_q4`. Na entrega, juntam-se todos num único `.sql`.

## Plano

| Até | Henrique | David | Eduardo |
|---|---|---|---|
| 12/dez | `00` + `01` | Script da dimensão Tempo | Contagem, soma e respostas de referência calculadas na fonte |
| 14/dez | Começa o relatório do modelo | Carregamento das dimensões e dos factos | Corre as validações sobre o DW |
| 15/dez | SQL da Q1 | SQL da Q2 e da Q4 | SQL da Q3 · modelo base no Excel |
| 16/dez | **Frequência** | **Frequência** | **Frequência** |
| 17/dez | Tabela dinâmica e interpretação da Q1 | Tabelas dinâmicas e interpretações da Q2 e da Q4 | Tabela dinâmica e interpretação da Q3 · comparação SQL vs PowerPivot |
| 18/dez | Revisão cruzada · junção do relatório · ZIP | Revisão cruzada | Revisão cruzada |
