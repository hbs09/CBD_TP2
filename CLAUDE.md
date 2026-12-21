# CLAUDE.md — TP2 CBD (Data Warehouse · Contratos públicos 2025)

> **No início de cada sessão:** lê este ficheiro. Se não souberes com quem estás a trabalhar (Henrique ou David — o Eduardo não está disponível até à entrega), pergunta.
> Responder sempre em **português de Portugal**; comentários no código também em português.

---

## 1. O projeto

- **UC:** Complementos de Bases de Dados (EST · Universidade Politécnica de Castelo Branco) — docente Filipe Fidalgo
- **Trabalho:** TP2 — Sistema de Suporte à Decisão (data warehouse em SQL Server) sobre contratos públicos portugueses celebrados em 2025
- **Enunciado:** `enunciado/TP2_CBD_FREQ.pdf` · **Dicionário de dados:** `enunciado/Dicionario_Dados_Contratos.pdf` · **Teoria:** `CBD_cap_3.pdf` (SSD / DW)
- **Entrega:** ZIP no Moodle até **23/dez às 23:59** (adiada de 20/dez) · ZIP pronto até **23/dez às 20:00**
- **Ferramentas:** SQL Server + SSMS (servidor `bds0.est.ipcb.pt`) · Excel + PowerPivot · GitHub Desktop

## 2. Equipa e responsabilidades

Divisão revista a 20/dez, 21:40. **A entrega é a 23/dez às 23:59.** O **Eduardo não está disponível** até à entrega: as tarefas dele passaram para o Henrique e o David. O `03a` (referência na fonte) foi **retirado**: a comparação fonte vs DW (contagem e soma) fica no `03b`, que é o que o enunciado pede.

**Estado a 20/dez, 21:40**

| Tarefa | Ficheiro | Quem | Estado |
|---|---|---|---|
| Estrutura física: BD, filegroups, partição (limite 181 confirmado) | `sql/00_estrutura_fisica.sql` | Henrique | ✅ |
| Tabelas do DW: dimensões, factos, PK, UK, FK | `sql/01_tabelas.sql` | Henrique | ✅ |
| `DIM_TEMPO` (script do professor, 730 dias) | `sql/02a_dim_tempo.sql` | Henrique | ✅ |
| Carga das dimensões (cursores) e dos factos — 51 046 e soma iguais à fonte | `sql/02b_carregamento.sql` | Henrique | ✅ |
| Q1 — SQL e interpretação | `sql/04_q1.sql` | Henrique | ✅ |
| Q3 — SQL e interpretação | `sql/04_q3.sql` | Henrique | ✅ |
| Excel: modelo PowerPivot (5 tabelas + relações; celebração ativa) | `excel/TP2_PowerPivot.xlsx` | Henrique | ✅ |
| Excel: tabelas dinâmicas Q1 e Q3 (iguais ao SQL) | `excel/TP2_PowerPivot.xlsx` | Henrique | ✅ |
| Diagramas do relatório | `relatorio/imagens/01–03` | Henrique | ✅ |
| Validações escritas: unicidade, FK órfãs, 51 046, **soma fonte = DW**, contratos por partição (29 049 / 21 997) | `sql/03b_validacoes_dw.sql` | David | ⏳ 21/dez |
| Q2 — SQL e interpretação | `sql/04_q2.sql` | David | ⏳ 21/dez |
| Q4 — SQL e interpretação (média com `CAST(intervalo_dias AS DECIMAL)`) | `sql/04_q4.sql` | David | ⏳ 21/dez |
| Excel: tabelas dinâmicas Q2 e Q4 (comparar com o SQL do David) | `excel/TP2_PowerPivot.xlsx` | Henrique | ⏳ 21/dez |
| Capturas do SSMS: filegroups, partição (181), contratos por partição, fonte vs DW, contagens das dimensões, Q1, Q3 → `relatorio/imagens/04…` | `relatorio/imagens/` | Henrique | ⏳ 22/dez |
| Capturas do SSMS: validações do `03b`, Q2, Q4 | `relatorio/imagens/` | David | ⏳ 22/dez |
| Relatório: modelo multidimensional e justificação · estrutura física e partição · Q1 · Q3 · comparação SQL vs PowerPivot | `relatorio/` | Henrique | ⏳ 22/dez |
| Relatório: exploração da fonte (colunas reais, data de fecho, NUTS ND) · carregamento · validação · Q2 · Q4 | `relatorio/` | David | ⏳ 22/dez |
| Revisão cruzada (cada um revê e consegue explicar a parte do outro) | — | Henrique ↔ David | ⏳ 23/dez |
| Junção final: PDF + `.sql` único + Excel → ZIP `TP2_..._IM.zip` (**pronto até 23/dez às 20:00**) | `entrega/` | Henrique | ⏳ 23/dez |

**Ficheiros (só o dono edita):**

| Pessoa | Ficheiros |
|---|---|
| **Henrique** | `sql/00` · `sql/01` · `sql/02a` · `sql/02b` · `sql/04_q1` · `sql/04_q3` · `excel/*` · `entrega/*` · `relatorio/relatorio.docx` |
| **David** | `sql/03b_validacoes_dw.sql` · `sql/04_q2.sql` · `sql/04_q4.sql` · `relatorio/David.docx` (as suas secções) |
| **Ambos** | `relatorio/imagens/` (cada um acrescenta as suas capturas, com números diferentes) |

**Regras de trabalho:**
1. **O Excel é só do Henrique.** Ninguém mais o edita (o Git não junta dois `.xlsx`).
2. **Revisão cruzada:** Henrique revê o David e o David revê o Henrique. Quem revê tem de conseguir explicar a parte do outro.
3. **Relatório em partes:** o relatório final é `relatorio/relatorio.docx` e **só o Henrique o edita** (o Git não junta dois `.docx`, tal como o Excel). O David escreve as suas secções num ficheiro à parte, `relatorio/David.docx` (ou `.md`), e o Henrique cola-as no relatório final. As imagens vão para `relatorio/imagens/`, numeradas (`01_…`, `02_…`).
4. **Ordem de execução:** `00` → `01` → `02a` → `02b` → `03b` → `04_q*`.
5. **O DW já está carregado e validado** no servidor: as consultas Q2/Q4 e as validações correm já sobre ele. **Não voltar a correr o `00` nem o `01`** (apagam tudo).

**Regra de ouro:** só alteras os ficheiros da pessoa com quem estás a trabalhar.
Se for preciso mudar algo no ficheiro de outra pessoa (ex. uma coluna numa tabela), **não o edites** — escreve a alteração proposta e uma mensagem curta para a pessoa enviar ao dono do ficheiro.

`README.md` e `CLAUDE.md` são mantidos pelo **Henrique**.

## 3. Regras do professor (enunciado — obrigatórias)

1. Modelo multidimensional definido e **justificado a partir das 4 questões**.
2. **3 a 4 dimensões**, incluindo **Tempo ao dia**, e **pelo menos 2 medidas armazenadas**. Identificar a **granularidade** e distinguir **medidas** de **indicadores calculados**.
3. **4 filegroups:** dimensões → `f:\fgf\...` · índices das PK → `g:\fgg\...` · factos 1.º semestre → `h:\fgh\...` · factos 2.º semestre → `i:\fgi\...` (nomes de ficheiro únicos).
4. **PKs `NONCLUSTERED`** (para os índices ficarem em `FG_G`). Justificar a coluna e o limite de particionamento e **apresentar o n.º de contratos de cada partição**.
5. Dimensão **Tempo de 01/01/2025 a 31/12/2026**, granularidade diária, com o atributo **semestre** (pode adaptar-se o "script geral fornecido", se existir).
6. Carregar **primeiro as dimensões, depois os factos**, com T-SQL. Preservar os **identificadores de origem**.
7. **Validar:** unicidade por contrato · chaves estrangeiras · contagem = **51 046** contratos · **valor total igual** entre a fonte e o DW.
8. Responder às 4 questões **em SQL e em PowerPivot**, comparar os resultados e **interpretar** cada resposta.
9. A fonte (`CBD_tp2_2627.TP2_Fonte.<tabela>`) é **só de leitura** — preservar a fonte comum.
10. BD do grupo: **`CBD_IM_20221057_2627`** (curso **IM** — Multimédia).

**Entrega:** `TP2_NomeNumAluno1_NomeNumAluno2_NomeNumAluno3_IM.zip` com:
- **PDF** — modelo multidimensional e justificação, descrição do carregamento e da validação, interpretação das 4 respostas;
- **`.sql`** — criação da base, filegroups e tabelas, carregamento, validações e consultas;
- **Excel** — modelo PowerPivot, tabelas dinâmicas das 4 questões, medidas/colunas calculadas.

## 4. Sintaxe a seguir (`CBD_cap_3`, slides de estrutura física)

Usar as construções dos slides, com os mesmos nomes sempre que possível:

```sql
ALTER DATABASE <bd> ADD FILEGROUP FG_F;   -- e FG_G, FG_H, FG_I
ALTER DATABASE <bd> ADD FILE
  ( NAME = <nome_unico>, FILENAME = 'f:\fgf\<nome_unico>.ndf',
    SIZE = ..., MAXSIZE = ..., FILEGROWTH = ... ) TO FILEGROUP FG_F;

CREATE TABLE DIM_X ( id_x_SK INT NOT NULL, id_x_origem DECIMAL(38,0) NOT NULL, ... ) ON FG_F;
ALTER TABLE DIM_X ADD CONSTRAINT DIM_X_PK PRIMARY KEY NONCLUSTERED (id_x_SK) ON FG_G;

CREATE PARTITION FUNCTION PF_SEMESTRE_CELEBRACAO (INT) AS RANGE LEFT FOR VALUES (181);  -- 181 = ID_TEMPO de 30/06/2025
CREATE PARTITION SCHEME PS_SEMESTRE_CELEBRACAO AS PARTITION PF_SEMESTRE_CELEBRACAO TO (FG_H, FG_I);
CREATE TABLE FACT_CONTRATO ( ... ) ON PS_SEMESTRE_CELEBRACAO (ID_TEMPO_CELEBRACAO);
```

- A dimensão Tempo é gerada **de forma sintética** (ciclo em T-SQL), não a partir da fonte.
- Modelo em **estrela**: qualquer consulta resolve-se com uma única junção entre factos e dimensões.

### 4.1 Matéria dada — o que usar

Fonte: `CBD_cap_3` (SSD / DW e estrutura física em SQL Server) + SQL base das UC anteriores. **Usar só isto, salvo acordo do grupo e justificação em comentário.**

| Parte | Permitido |
|---|---|
| Estrutura física | `CREATE DATABASE` · `ALTER DATABASE ... ADD FILEGROUP` · `ALTER DATABASE ... ADD FILE (...) TO FILEGROUP` · `CREATE TABLE ... ON FG_x` · `ALTER TABLE ... ADD CONSTRAINT ... PRIMARY KEY NONCLUSTERED (...) ON FG_G` · `FOREIGN KEY ... REFERENCES` · `CREATE PARTITION FUNCTION ... AS RANGE LEFT FOR VALUES (...)` · `CREATE PARTITION SCHEME ... TO (FG_H, FG_I)` · `CREATE TABLE ... ON esquema(coluna)` |
| Modelo | Estrela: 1 tabela de factos + 4 dimensões desnormalizadas · dimensões com **SK (`INT`, PK) + id de origem** (como o professor mostrou na aula com a `DIM_TIPO_CONTRATO`) · `DIM_TEMPO` do **script do professor** (SK `ID_TEMPO` INT + `DATA` única) · modelo exato na secção 6.1 |
| Carregamento | **Cursor** (`DECLARE ... CURSOR FOR SELECT ...`, `OPEN`, `FETCH NEXT ... INTO`, `WHILE @@FETCH_STATUS = 0`, `CLOSE`, `DEALLOCATE`) com contador `@i` para gerar a SK — **o método mostrado pelo professor na aula** · `INSERT INTO ... SELECT ... FROM CBD_tp2_2627.TP2_Fonte.<tabela>` com `JOIN` · `DECLARE` / `SET` / `WHILE` para gerar a dimensão Tempo · `DATEPART`, `MONTH`, `YEAR`, `DATEADD`, `DATEDIFF`, `CASE` |
| Validações | `COUNT(*)`, `COUNT(DISTINCT ...)`, `SUM`, `GROUP BY ... HAVING COUNT(*) > 1`, `LEFT JOIN ... WHERE ... IS NULL` (órfãos), contagem por partição com `CASE WHEN ID_TEMPO_CELEBRACAO <= 181 ...` |
| Consultas | `SELECT` com `JOIN` às dimensões · `WHERE` · `GROUP BY` · `ORDER BY` · `TOP (10)` · `SUM`, `AVG`, `COUNT` · `CASE` · `LIKE '%Lisboa%'` · `CAST(... AS DECIMAL(...))` para médias com casas decimais |
| PowerPivot | Importar as 5 tabelas do DW · relações da estrela (a do `ID_TEMPO_CELEBRACAO` **ativa**, a do `ID_TEMPO_FECHO` inativa) · **agregações da própria tabela dinâmica** (Definições do Campo de Valor: Soma, Média, Contagem) — o PowerPivot não vem nos PDFs da UC, por isso **não usar DAX** · exclusões da Q3 com **filtros** (`codigo_nuts` sem `ND`; `nuts` sem "Área Metropolitana de Lisboa" e "Grande Lisboa") · uma folha por questão (`Q1`…`Q4`) |

### 4.2 O que evitar (não foi dado ou contraria o enunciado)

- **Ferramentas de ETL** (SSIS, assistente de importação do SSMS): o carregamento tem de ser em **T-SQL**.
- **Alterar a fonte** (`INSERT/UPDATE/DELETE` em `CBD_tp2_2627.TP2_Fonte`): é só leitura e tem de ser preservada.
- **PK `CLUSTERED`** (o default do SQL Server): punha os dados e o índice no mesmo filegroup e contraria o ponto 6 do enunciado. Escrever sempre `NONCLUSTERED ... ON FG_G`.
- **Modelo em floco de neve** (dimensões normalizadas, por ex. NUTS e País em tabelas próprias): os slides defendem a estrela. País e NUTS entram como colunas da dimensão do adjudicante.
- **Medidas que não somam guardadas na tabela de factos** (médias, contagens agregadas): são **indicadores calculados** nas consultas / no PowerPivot.
- **Índices columnstore, compressão, vistas materializadas / indexadas, `MERGE`, SQL dinâmico, triggers e procedimentos no DW** (os **cursores são permitidos**: foram dados na aula): não fazem parte da matéria de DW e não são precisos.
- **Funções de janela** (`RANK() OVER`, `ROW_NUMBER() OVER`) e **CTE** (`WITH ...`): não foram dadas; `TOP (10) ... ORDER BY` chega para a Q2.
- **`$PARTITION` / vistas de sistema (`sys.partitions`)** para contar por partição: não estão nos slides. Contar com `CASE WHEN ID_TEMPO_CELEBRACAO <= 181 ...` (já feito: 29 049 / 21 997). Se o grupo quiser usar `sys.partitions` como prova extra, fica **além** da contagem simples e explicado em comentário.
- **DAX** (medidas e colunas calculadas): não foi dado; resolver com as agregações e os filtros da tabela dinâmica.

> Em caso de dúvida sobre se algo foi dado: **não usar** e perguntar ao grupo. Se faltarem materiais das aulas práticas de SQL Server / PowerPivot, pedir ao Henrique para os pôr em `enunciado/`.

## 5. O que o professor valoriza no relatório

- Construir o modelo **"das questões para o modelo"**: para cada questão, que dimensão e que medida exige (como nos slides da loja/cliente/produto).
- Percorrer os **passos de modelação** dos slides: processo → grão → dimensões → medidas → atributos → dimensões que variam no tempo → hierarquias/agregação → histórico → disponibilidade.
- "Ler" uma linha da tabela de factos em português.
- Em cada resposta, **a informação que se retira dos dados**, com atenção às armadilhas do enunciado:
  - Q1: um zero = ausência de contratos nesse semestre;
  - Q2: maior valor total ≠ mais contratos — relacionar valor e n.º de contratos;
  - Q3: comparar médias tendo em conta o n.º de contratos; a NUTS é do adjudicante, não do local de execução;
  - Q4: o intervalo médio é por mês de **celebração** (o fecho pode ser noutro mês/ano) e **não mede atrasos**.

## 6. Modelo de dados — pontos que causam erros

- `Contrato_Entidade.papel` ∈ {`ADJUDICANTE`, `ADJUDICATARIO`} (sem acento). Para o DW interessa **só o adjudicante** (um por contrato, segundo o enunciado). Sem este filtro, os contratos duplicam.
- O valor contratado é `Contrato.preco_contratual`. A soma de `Contrato_CPV.valor` **não** coincide com ele.
- `Entidade.codigo_pais` e `codigo_nuts` aceitam NULL. Na Q3, excluir NUTS NULL, código `ND` e designação com «Lisboa» em qualquer posição. Nos adjudicantes não há `codigo_nuts` NULL (os sem localização estão como `ND`); as NUTS com «Lisboa» são "Área Metropolitana de Lisboa" e "Grande Lisboa". Resultado: 36 138 contratos considerados.
- Q2: agrupar por `id_entidade_SK` (no DW), **não** só pela designação (há entidades com o mesmo nome). Mostrar também o `identificador_fiscal` para as distinguir.
- **Data de fecho:** não aparece no dicionário de dados, mas existe: `Contrato.data_fecho_contrato` (DATE). Os ids da fonte são `DECIMAL(38,0)`.
- **Nunca inventar colunas.** Em caso de dúvida, pedir ao aluno para correr:
  ```sql
  SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
  FROM CBD_tp2_2627.INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_SCHEMA = 'TP2_Fonte'
  ORDER BY TABLE_NAME, ORDINAL_POSITION;
  ```

### 6.1 Modelo implementado (20/dez — está criado e carregado no servidor)

Diagrama atualizado: canvas "Modelo em estrela TP2" (quadros "Modelo em estrela", "Das questões ao modelo" e "Base de dados de origem").
Grão: **1 linha de factos = 1 contrato**. Dimensões com **SK** (`INT`, gerada pelo contador `@i` do cursor) como PK + **id de origem** (`DECIMAL(38,0)`) com `UNIQUE`, para a correspondência na carga dos factos. Todas as PK e UK são `NONCLUSTERED ... ON FG_G`; dados das dimensões em `FG_F`.

**`FACT_CONTRATO`** — `ON PS_SEMESTRE_CELEBRACAO (ID_TEMPO_CELEBRACAO)`; `PF_SEMESTRE_CELEBRACAO (INT) AS RANGE LEFT FOR VALUES (181)` → FG_H (≤ 181 = até 30/06/2025: **29 049** contratos) / FG_I (> 181: **21 997**)

| Coluna | Tipo | Papel / origem |
|---|---|---|
| `id_contrato_origem` | DECIMAL(38,0) NOT NULL | PK · `Contrato.id_contrato` |
| `ID_TEMPO_CELEBRACAO` | INT NOT NULL | FK → `DIM_TEMPO.ID_TEMPO` (via `DATA = Contrato.data_celebracao`) · coluna de partição |
| `ID_TEMPO_FECHO` | INT NOT NULL | FK → `DIM_TEMPO.ID_TEMPO` (via `DATA = Contrato.data_fecho_contrato`) · mesma dimensão, 2.º papel |
| `id_entidade_SK` | INT NOT NULL | FK → `DIM_ENTIDADE_ADJUDICANTE` (via `Contrato_Entidade` com `papel = 'ADJUDICANTE'`) |
| `id_tipo_procedimento_SK` | INT NOT NULL | FK → `DIM_TIPO_PROCEDIMENTO` (via `Procedimento.id_tipo_procedimento`) |
| `id_tipo_contrato_SK` | INT NOT NULL | FK → `DIM_TIPO_CONTRATO` (via `Contrato_Tipo_Contrato`) |
| `preco_contratual` | DECIMAL(38,2) NULL | medida |
| `prazo_execucao` | DECIMAL(38,0) NULL | medida |
| `intervalo_dias` | INT NOT NULL | medida = `DATEDIFF(DAY, data_celebracao, data_fecho_contrato)` · **na média usar `AVG(CAST(intervalo_dias AS DECIMAL(18,2)))`** (AVG de INT corta as casas decimais) |

**`DIM_TEMPO`** — estrutura e carga do **script geral do professor** (`Exemplo_Criacao_e_Populacao_DIM_TEMPO.sql`), 730 dias de 01/01/2025 (ID 1) a 31/12/2026 (ID 730). PK `ID_TEMPO` (INT), UK `DATA` (DATE). Colunas úteis: `ANO`, `MES`, `NOME_MES`, `SEMESTRE`, `TRIMESTRE`, `DIA_SEMANA`, `NOME_DIA_SEMANA`, `FERIADO`, `DIA_UTIL`, `ANO_MES`, `ANO_SEMESTRE`, … (31 colunas no total, nomes em MAIÚSCULAS). Para a Q4: agrupar por `MES`, `NOME_MES` e ordenar por `MES`.

**`DIM_ENTIDADE_ADJUDICANTE`** (desnormalizada; só as **2004** entidades que são `ADJUDICANTE`)

| Coluna | Tipo | Origem |
|---|---|---|
| `id_entidade_SK` (PK) | INT NOT NULL | contador do cursor |
| `id_entidade_origem` (UK) | DECIMAL(38,0) NOT NULL | `Entidade.id_entidade` |
| `identificador_fiscal` | VARCHAR(100) | `Entidade.identificador_fiscal` |
| `designacao` | VARCHAR(1024) NOT NULL | `Entidade.designacao` |
| `codigo_pais` | VARCHAR(3) | `Entidade.codigo_pais` |
| `pais` | VARCHAR(150) | `Pais.designacao` (LEFT JOIN) |
| `codigo_nuts` | VARCHAR(10) | `Entidade.codigo_nuts` |
| `nuts` | VARCHAR(250) | `NUTS.designacao` (LEFT JOIN) |

**`DIM_TIPO_PROCEDIMENTO`** (18 linhas): `id_tipo_procedimento_SK` INT (PK) · `id_tipo_procedimento_origem` DECIMAL(38,0) (UK) · `designacao` VARCHAR(128)

**`DIM_TIPO_CONTRATO`** (8 linhas): `id_tipo_contrato_SK` INT (PK) · `id_tipo_contrato_origem` DECIMAL(38,0) (UK) · `designacao` VARCHAR(128)

**Validado:** 51 046 contratos na fonte e no DW · valor total igual (1 878 626 549,25 €) · limite 181 = 30/06/2025.

**Ficou de fora** (justificação no relatório): locais de execução, CPV e adjudicatários (um contrato pode ter vários → partia o grão; nenhuma questão os usa); atributos do `Procedimento` além do tipo.

**Consulta-tipo** (uma única junção da estrela):
```sql
SELECT t.NOME_MES, COUNT(*) AS n_contratos
FROM FACT_CONTRATO f
JOIN DIM_TEMPO t ON t.ID_TEMPO = f.ID_TEMPO_CELEBRACAO
GROUP BY t.MES, t.NOME_MES
ORDER BY t.MES;
```

### 6.2 Resultados já obtidos (SQL = Excel)

- **Q1:** total 1 878 626 549,25 € (1.º sem. 1 060 672 270,03 € = 56,5%; 2.º sem. 817 954 279,22 €). Concurso público 675,4 M€ (36%), ajuste direto regime geral 460,8 M€, consulta prévia 297,6 M€ (top 3 = 76%). 12 dos 18 tipos têm contratos; zeros = ausência de contratos no semestre.
- **Q3:** 36 138 contratos (14 908 excluídos). Bens móveis 18 028 · 35 135,74 € · 290,96 dias; serviços 15 315 · 23 711,06 € · 149,16 dias; empreitadas 2 198 · 114 600,58 € · 87,06 dias; concessões e "Outros" com 20 contratos (médias pouco representativas). Média geral 35 070,54 € / 215,72 dias.
- **Partições:** FG_H 29 049 contratos (1 060 672 270,03 €) · FG_I 21 997 (817 954 279,22 €) — iguais aos semestres da Q1.

## 7. Convenções de código (T-SQL)

**Cabeçalho (opcional — decisão do grupo a 20/dez):**
```sql
-- =============================================================
-- TP2 CBD · <parte>
-- Autor: <nome>
-- Descrição: <uma ou duas linhas>
-- Depende de: <ficheiros/objetos anteriores>
-- =============================================================
USE CBD_IM_20221057_2627;
GO
```

- **Obrigatório em todos os ficheiros:** `USE CBD_IM_20221057_2627;` + `GO` na 1.ª linha (exceto o `00`, que começa em `USE master`).
- Palavras-chave em maiúsculas; tabelas do DW em maiúsculas com prefixo `DIM_` / `FACT_` (como na aula).
- Separar lotes com `GO`.
- Scripts repetíveis: `DROP ... IF EXISTS` antes de cada `CREATE` (ordem inversa das dependências: factos → esquema → função → dimensões).
- Comentar as decisões não óbvias (filtros, tratamento de NULL, escolha do limite da partição).
- Cada consulta Q1–Q4 com um comentário `-- Q<n>: <pergunta>` e o resultado esperado depois de corrido.

## 8. Git e commits

- **Antes de começar:** Fetch / Pull no GitHub Desktop. **Push no fim de cada sessão.**
- Commits pequenos, formato `[parte] tipo: descrição curta no presente`
  (tipos: `feat`, `fix`, `test`, `refactor`, `docs`). Exemplos:
  - `[fisica] feat: cria filegroups e esquema de particao`
  - `[carga] feat: gera DIM_TEMPO 2025-2026`
  - `[validacao] test: compara soma do valor fonte vs DW`
  - `[q3] fix: exclui NUTS ND e NULL`
- Nunca fazer commit de passwords nem de ficheiros de ligação.
- Depois de cada alteração, **sugerir ao aluno a mensagem de commit**.

## 9. Como o Claude deve ajudar

### Regra principal: o Claude não altera ficheiros do trabalho

- O Claude **não cria, não edita e não apaga** ficheiros do trabalho (`sql/`, `relatorio/`, `excel/`, `entrega/`, `enunciado/`), nem corre código no servidor.
- O Claude **dá o código ou o texto na conversa**, explica-o, e diz **em que ficheiro e em que sítio** o aluno o deve colar.
- É o **aluno que copia, altera, corre e faz commit**.
- **Exceção:** `CLAUDE.md` e `README.md` podem ser alterados pelo Claude, **só a pedido do Henrique** (que os mantém). As imagens dos diagramas em `relatorio/imagens/01–03` também foram geradas pelo Claude a pedido do Henrique.
- Mesmo que o aluno peça "altera tu o ficheiro", o Claude lembra esta regra e dá o código para ele colar.

### Forma de ajudar

- O aluno tem de **perceber e conseguir explicar** todo o código e todas as escolhas do modelo.
- Dar o código **por partes pequenas** (um bloco de cada vez), cada uma com uma explicação curta, e esperar que o aluno diga que colou / correu antes de passar à seguinte.
- Explicar o porquê de cada passo, sobretudo nas partes físicas (filegroups, partição, PK nonclustered).
- Correr as coisas por fases e confirmar os resultados (contagens, somas) antes de avançar.
