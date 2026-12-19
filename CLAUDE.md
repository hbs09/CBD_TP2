# CLAUDE.md — TP2 CBD (Data Warehouse · Contratos públicos 2025)

> **No início de cada sessão:** lê este ficheiro. Se não souberes com quem estás a trabalhar (Henrique, David ou Eduardo), pergunta.
> Responder sempre em **português de Portugal**; comentários no código também em português.

---

## 1. O projeto

- **UC:** Complementos de Bases de Dados (EST · Universidade Politécnica de Castelo Branco) — docente Filipe Fidalgo
- **Trabalho:** TP2 — Sistema de Suporte à Decisão (data warehouse em SQL Server) sobre contratos públicos portugueses celebrados em 2025
- **Enunciado:** `enunciado/TP2_CBD_FREQ.pdf` · **Dicionário de dados:** `enunciado/Dicionario_Dados_Contratos.pdf` · **Teoria:** `CBD_cap_3.pdf` (SSD / DW)
- **Entrega:** ZIP no Moodle até **20/dez às 23:59** · prazo interno do grupo: **19/dez** (a frequência é a 16/dez)
- **Ferramentas:** SQL Server + SSMS (servidor `bds0.est.ipcb.pt`) · Excel + PowerPivot · GitHub Desktop

## 2. Equipa e responsabilidades

Divisão revista a 15/dez: o Eduardo fica com as tarefas que **não dependem do DW** e começa já; o Henrique e o David ficam com tudo o que precisa do DW criado e carregado.

| | Henrique (organizador) | David | Eduardo |
|---|---|---|---|
| **Motor** | Estrutura física (BD, filegroups, partição) · tabelas, PK, FK | Carregamento das dimensões e dos factos · validações sobre o DW · modelo base do PowerPivot (importação e relações) | Exploração da fonte · valores de referência calculados na fonte · script da dimensão Tempo |
| **Questões** (SQL + tabela dinâmica + interpretação) | Q1 · Q3 | Q2 · Q4 | — |
| **Relatório** | Modelo multidimensional e justificação · estrutura física · comparação SQL vs PowerPivot · junção final do PDF e do ZIP | Carregamento · validação | — |
| **Esforço estimado** | ~13 h | ~13 h | ~5 h |

**Ficheiros (só o dono edita):**

| Pessoa | Ficheiros |
|---|---|
| **Henrique** | `sql/00_estrutura_fisica.sql`, `sql/01_tabelas.sql`, `sql/04_q1.sql`, `sql/04_q3.sql`, `relatorio/01_modelo.md`, `relatorio/02_estrutura_fisica.md`, `relatorio/q1.md`, `relatorio/q3.md`, `relatorio/05_comparacao.md`, `entrega/*` |
| **David** | `sql/02b_carregamento.sql`, `sql/03b_validacoes_dw.sql`, `sql/04_q2.sql`, `sql/04_q4.sql`, `relatorio/03_carregamento.md`, `relatorio/04_validacao.md`, `relatorio/q2.md`, `relatorio/q4.md` |
| **Eduardo** | `sql/02a_dim_tempo.sql`, `sql/03a_referencia_fonte.sql`, `relatorio/00_exploracao_fonte.md` |
| **Por turnos** | `excel/TP2_PowerPivot.xlsx` (ver regra 1 abaixo) |

**Tarefas do Eduardo (não dependem de ninguém — começar já):**
1. **Exploração da fonte:** colunas reais de todas as tabelas (`INFORMATION_SCHEMA`), onde está a data de fecho, confirmar 1 adjudicante e 1 tipo de contrato por contrato, contar adjudicantes com NUTS NULL ou `ND`. Resultado partilhado no grupo e registado em `relatorio/00_exploracao_fonte.md`.
2. **Valores de referência na fonte** (`03a_referencia_fonte.sql`): contagem (51 046), soma do `preco_contratual` e respostas às Q1–Q4 calculadas diretamente na fonte. Servem para validar o DW e para comparar com o PowerPivot.
3. **Dimensão Tempo** (`02a_dim_tempo.sql`): ciclo `WHILE` de 01/01/2025 a 31/12/2026 que insere na `DIM_TEMPO` com as colunas da secção 6.1.

**Regras de trabalho:**
1. **O Excel edita-se por turnos.** O Git não junta dois `.xlsx` editados em paralelo. Ordem: David (modelo base, Q2, Q4) → Henrique (Q1, Q3). Quem pega no ficheiro avisa no grupo e faz commit + push ao largar.
2. **Revisão cruzada:** Henrique revê o David, David revê o Henrique, Eduardo revê o relatório final. Quem revê tem de conseguir explicar a parte do outro.
3. **Relatório em partes:** cada um escreve as suas secções em `relatorio/` (Markdown); o Henrique junta tudo no PDF final.
4. **Ordem das dependências:** `00` → `01` → `02a` → `02b` → `03b` → `04_q*`. O `03a` é independente e pode correr a qualquer momento.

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

CREATE PARTITION FUNCTION pf_... (DATE) AS RANGE LEFT FOR VALUES ('2025-06-30');
CREATE PARTITION SCHEME  ps_... AS PARTITION pf_... TO (FG_H, FG_I);
CREATE TABLE FACT_CONTRATO ( ... ) ON ps_...(data_celebracao);
```

- A dimensão Tempo é gerada **de forma sintética** (ciclo em T-SQL), não a partir da fonte.
- Modelo em **estrela**: qualquer consulta resolve-se com uma única junção entre factos e dimensões.

### 4.1 Matéria dada — o que usar

Fonte: `CBD_cap_3` (SSD / DW e estrutura física em SQL Server) + SQL base das UC anteriores. **Usar só isto, salvo acordo do grupo e justificação em comentário.**

| Parte | Permitido |
|---|---|
| Estrutura física | `CREATE DATABASE` · `ALTER DATABASE ... ADD FILEGROUP` · `ALTER DATABASE ... ADD FILE (...) TO FILEGROUP` · `CREATE TABLE ... ON FG_x` · `ALTER TABLE ... ADD CONSTRAINT ... PRIMARY KEY NONCLUSTERED (...) ON FG_G` · `FOREIGN KEY ... REFERENCES` · `CREATE PARTITION FUNCTION ... AS RANGE LEFT FOR VALUES (...)` · `CREATE PARTITION SCHEME ... TO (FG_H, FG_I)` · `CREATE TABLE ... ON esquema(coluna)` |
| Modelo | Estrela: 1 tabela de factos + 4 dimensões desnormalizadas · dimensões com **SK (`INT`, PK) + id de origem** (como o professor mostrou na aula com a `DIM_TIPO_CONTRATO`) · chave de tempo do tipo `DATE` (como nos slides) · modelo exato na secção 6.1 |
| Carregamento | **Cursor** (`DECLARE ... CURSOR FOR SELECT ...`, `OPEN`, `FETCH NEXT ... INTO`, `WHILE @@FETCH_STATUS = 0`, `CLOSE`, `DEALLOCATE`) com contador `@i` para gerar a SK — **o método mostrado pelo professor na aula** · `INSERT INTO ... SELECT ... FROM CBD_tp2_2627.TP2_Fonte.<tabela>` com `JOIN` · `DECLARE` / `SET` / `WHILE` para gerar a dimensão Tempo · `DATEPART`, `MONTH`, `YEAR`, `DATEADD`, `DATEDIFF`, `CASE` |
| Validações | `COUNT(*)`, `COUNT(DISTINCT ...)`, `SUM`, `GROUP BY ... HAVING COUNT(*) > 1`, `LEFT JOIN ... WHERE ... IS NULL` (órfãos), contagem por partição com `WHERE` sobre as datas de celebração |
| Consultas | `SELECT` com `JOIN` às dimensões · `WHERE` · `GROUP BY` · `ORDER BY` · `TOP (10)` · `SUM`, `AVG`, `COUNT` · `CASE` · `LIKE '%Lisboa%'` · `CAST(... AS DECIMAL(...))` para médias com casas decimais |
| PowerPivot | Importar as tabelas do DW · relações da estrela (factos → dimensões) · medidas simples: `SUM`, `AVERAGE`, `COUNTROWS`, `DISTINCTCOUNT` · colunas calculadas simples · tabelas dinâmicas com filtros e ordenação |

### 4.2 O que evitar (não foi dado ou contraria o enunciado)

- **Ferramentas de ETL** (SSIS, assistente de importação do SSMS): o carregamento tem de ser em **T-SQL**.
- **Alterar a fonte** (`INSERT/UPDATE/DELETE` em `CBD_tp2_2627.TP2_Fonte`): é só leitura e tem de ser preservada.
- **PK `CLUSTERED`** (o default do SQL Server): punha os dados e o índice no mesmo filegroup e contraria o ponto 6 do enunciado. Escrever sempre `NONCLUSTERED ... ON FG_G`.
- **Modelo em floco de neve** (dimensões normalizadas, por ex. NUTS e País em tabelas próprias): os slides defendem a estrela. País e NUTS entram como colunas da dimensão do adjudicante.
- **Medidas que não somam guardadas na tabela de factos** (médias, contagens agregadas): são **indicadores calculados** nas consultas / no PowerPivot.
- **Índices columnstore, compressão, vistas materializadas / indexadas, `MERGE`, SQL dinâmico, triggers e procedimentos no DW** (os **cursores são permitidos**: foram dados na aula): não fazem parte da matéria de DW e não são precisos.
- **Funções de janela** (`RANK() OVER`, `ROW_NUMBER() OVER`) e **CTE** (`WITH ...`): não foram dadas; `TOP (10) ... ORDER BY` chega para a Q2.
- **`$PARTITION` / vistas de sistema (`sys.partitions`)** para contar por partição: não estão nos slides. Contar com `WHERE` sobre as datas. Se o grupo quiser usar `sys.partitions` como prova extra, fica **além** da contagem simples e explicado em comentário.
- **DAX avançado** (`CALCULATE` com filtros complexos, inteligência temporal): resolver com relações + medidas simples + filtros da tabela dinâmica.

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
- `Entidade.codigo_pais` e `codigo_nuts` aceitam NULL. Na Q3, excluir NUTS NULL, código `ND` e designação com «Lisboa» em qualquer posição.
- Q2: agrupar por `id_entidade`, **não** pela designação (há entidades com o mesmo nome).
- **Data de fecho:** não aparece no dicionário de dados, mas existe: `Contrato.data_fecho_contrato` (DATE). Os ids da fonte são `DECIMAL(38,0)`.
- **Nunca inventar colunas.** Em caso de dúvida, pedir ao aluno para correr:
  ```sql
  SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
  FROM CBD_tp2_2627.INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_SCHEMA = 'TP2_Fonte'
  ORDER BY TABLE_NAME, ORDINAL_POSITION;
  ```

### 6.1 Modelo acordado (fechado a 19/dez — não mudar sem avisar o grupo)

Diagrama: canvas "Modelo em estrela TP2" (Henrique). Grão: **1 linha de factos = 1 contrato**.
Dimensões com **SK** (chave substituta, `INT`, gerada no DW pelo contador do cursor) como PK + **id de origem** (o id da fonte, `DECIMAL(38,0)`) para a correspondência na carga dos factos. Tipos iguais aos da fonte.

**`FACT_CONTRATO`** — partida por `data_celebracao` (`RANGE LEFT FOR VALUES ('2025-06-30')` → FG_H / FG_I)

| Coluna | Tipo | Papel / origem |
|---|---|---|
| `id_contrato_origem` | DECIMAL(38,0) NOT NULL | PK · `Contrato.id_contrato` |
| `data_celebracao` | DATE NOT NULL | FK → `DIM_TEMPO.data` · coluna de partição · `Contrato.data_celebracao` |
| `data_fecho` | DATE NOT NULL | FK → `DIM_TEMPO.data` · `Contrato.data_fecho_contrato` (**não está no dicionário, mas existe na fonte**) |
| `id_entidade_SK` | INT NOT NULL | FK → `DIM_ENTIDADE_ADJUDICANTE` (via `Contrato_Entidade` com `papel = 'ADJUDICANTE'`) |
| `id_tipo_procedimento_SK` | INT NOT NULL | FK → `DIM_TIPO_PROCEDIMENTO` (via `Procedimento.id_tipo_procedimento`) |
| `id_tipo_contrato_SK` | INT NOT NULL | FK → `DIM_TIPO_CONTRATO` (via `Contrato_Tipo_Contrato`) |
| `preco_contratual` | DECIMAL(38,2) | medida |
| `prazo_execucao` | DECIMAL(38,0) | medida (manter DECIMAL: `AVG` de `INT` arredonda para inteiro) |
| `intervalo_dias` | INT | medida = `DATEDIFF(DAY, data_celebracao, data_fecho)`, calculada na carga (na média usar `CAST(... AS DECIMAL(10,2))`) |

**`DIM_TEMPO`** (criada no `01_tabelas.sql`, preenchida pelo `02a_dim_tempo.sql`; sem SK, a data é a chave)

| Coluna | Tipo | Exemplo |
|---|---|---|
| `data` (PK) | `DATE` | 2025-03-14 |
| `dia` | `INT` | 14 |
| `mes` | `INT` | 3 |
| `nome_mes` | `VARCHAR(10)` | março |
| `semestre` | `INT` | 1 |
| `ano` | `INT` | 2025 |

**`DIM_ENTIDADE_ADJUDICANTE`** (desnormalizada: país e NUTS vêm para dentro)

| Coluna | Tipo | Origem |
|---|---|---|
| `id_entidade_SK` (PK) | INT NOT NULL | contador do cursor |
| `id_entidade_origem` | DECIMAL(38,0) NOT NULL | `Entidade.id_entidade` |
| `identificador_fiscal` | VARCHAR(100) | `Entidade.identificador_fiscal` |
| `designacao` | VARCHAR(1024) NOT NULL | `Entidade.designacao` |
| `codigo_pais` | VARCHAR(3) | `Entidade.codigo_pais` |
| `pais` | VARCHAR(150) | `Pais.designacao` (LEFT JOIN: aceita NULL) |
| `codigo_nuts` | VARCHAR(10) | `Entidade.codigo_nuts` |
| `nuts` | VARCHAR(250) | `NUTS.designacao` (LEFT JOIN: aceita NULL) |

Só entram entidades que aparecem como `ADJUDICANTE` em `Contrato_Entidade`.

**`DIM_TIPO_PROCEDIMENTO`**: `id_tipo_procedimento_SK` INT (PK) · `id_tipo_procedimento_origem` DECIMAL(38,0) · `designacao` VARCHAR(128)

**`DIM_TIPO_CONTRATO`**: `id_tipo_contrato_SK` INT (PK) · `id_tipo_contrato_origem` DECIMAL(38,0) · `designacao` VARCHAR(128)

**Ficou de fora** (justificação no relatório): locais de execução, CPV e adjudicatários (um contrato pode ter vários → partia o grão; nenhuma questão os usa); atributos do `Procedimento` além do tipo.

## 7. Convenções de código (T-SQL)

**Cabeçalho obrigatório em cada ficheiro:**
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
- **Exceção:** `CLAUDE.md` e `README.md` podem ser alterados pelo Claude, **só a pedido do Henrique** (que os mantém).
- Mesmo que o aluno peça "altera tu o ficheiro", o Claude lembra esta regra e dá o código para ele colar.

### Forma de ajudar

- O aluno tem de **perceber e conseguir explicar** todo o código e todas as escolhas do modelo.
- Dar o código **por partes pequenas** (um bloco de cada vez), cada uma com uma explicação curta, e esperar que o aluno diga que colou / correu antes de passar à seguinte.
- Explicar o porquê de cada passo, sobretudo nas partes físicas (filegroups, partição, PK nonclustered).
- Correr as coisas por fases e confirmar os resultados (contagens, somas) antes de avançar.
