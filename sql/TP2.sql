-- =============================================================
-- Complementos de Bases de Dados · Trabalho Prático 2
-- Licenciatura em Informática e Multimédia 
--
-- Henrique Matos   – n.º 20221057
-- David Geraldes   – n.º 20250573
-- Eduardo Paulino  – n.º 20231244
-- =============================================================

-- =============================================================
-- 1. Estrutura física
--    Base de dados, filegroups, ficheiros e partição por semestre
-- =============================================================

-- Base de Dados
USE master;
GO

CREATE DATABASE CBD_IM_20221057_2627;
GO

-- Filegroups
ALTER DATABASE CBD_IM_20221057_2627 ADD FILEGROUP FG_F;
ALTER DATABASE CBD_IM_20221057_2627 ADD FILEGROUP FG_G;
ALTER DATABASE CBD_IM_20221057_2627 ADD FILEGROUP FG_H;
ALTER DATABASE CBD_IM_20221057_2627 ADD FILEGROUP FG_I;
GO

-- Ficheiros
ALTER DATABASE CBD_IM_20221057_2627 ADD FILE
( NAME = CBD_IM_20221057_2627_f, FILENAME = 'f:\fgf\CBD_IM_20221057_2627_f.ndf',
  SIZE = 1MB, MAXSIZE = 50MB, FILEGROWTH = 1MB ) TO FILEGROUP FG_F;

ALTER DATABASE CBD_IM_20221057_2627 ADD FILE
( NAME = CBD_IM_20221057_2627_g, FILENAME = 'g:\fgg\CBD_IM_20221057_2627_g.ndf',
  SIZE = 1MB, MAXSIZE = 50MB, FILEGROWTH = 1MB ) TO FILEGROUP FG_G;

ALTER DATABASE CBD_IM_20221057_2627 ADD FILE
( NAME = CBD_IM_20221057_2627_h, FILENAME = 'h:\fgh\CBD_IM_20221057_2627_h.ndf',
  SIZE = 1MB, MAXSIZE = 50MB, FILEGROWTH = 1MB ) TO FILEGROUP FG_H;

ALTER DATABASE CBD_IM_20221057_2627 ADD FILE
( NAME = CBD_IM_20221057_2627_i, FILENAME = 'i:\fgi\CBD_IM_20221057_2627_i.ndf',
  SIZE = 1MB, MAXSIZE = 50MB, FILEGROWTH = 1MB ) TO FILEGROUP FG_I;
GO

-- Partições
USE CBD_IM_20221057_2627;
GO

CREATE PARTITION FUNCTION PF_SEMESTRE_CELEBRACAO (INT)
AS RANGE LEFT FOR VALUES (181);   -- partição 1: <= 181 (até 30/06/2025) · partição 2: > 181
GO

CREATE PARTITION SCHEME PS_SEMESTRE_CELEBRACAO
AS PARTITION PF_SEMESTRE_CELEBRACAO
TO (FG_H, FG_I);
GO

-- =============================================================
-- 2. Tabelas do data warehouse
--    Dimensões, tabela de factos e chaves estrangeiras
-- =============================================================

-- Apagar se existirem
DROP TABLE IF EXISTS FACT_CONTRATO;
DROP TABLE IF EXISTS DIM_TEMPO;
DROP TABLE IF EXISTS DIM_ENTIDADE_ADJUDICANTE;
DROP TABLE IF EXISTS DIM_TIPO_PROCEDIMENTO;
DROP TABLE IF EXISTS DIM_TIPO_CONTRATO;
GO

-- DIM_TEMPO
CREATE TABLE DIM_TEMPO (
    ID_TEMPO                   INT NOT NULL,
    DATA                       DATE NOT NULL,
    ANO                        SMALLINT NOT NULL,
    MES                        TINYINT NOT NULL,
    DIA                        TINYINT NOT NULL,
    DIA_SEMANA                 TINYINT NOT NULL,
    DIA_ANO                    SMALLINT NOT NULL,
    ANO_BISSEXTO               CHAR(1) NOT NULL,
    DIA_UTIL                   CHAR(1) NOT NULL,
    FIM_SEMANA                 CHAR(1) NOT NULL,
    FERIADO                    CHAR(1) NOT NULL,
    PRE_FERIADO                CHAR(1) NOT NULL,
    POS_FERIADO                CHAR(1) NOT NULL,
    NOME_FERIADO               NVARCHAR(250) NULL,
    NOME_DIA_SEMANA            NVARCHAR(15) NOT NULL,
    NOME_DIA_SEMANA_ABREV      NCHAR(3) NOT NULL,
    NOME_MES                   NVARCHAR(15) NOT NULL,
    NOME_MES_ABREV             NCHAR(3) NOT NULL,
    QUINZENA                   TINYINT NOT NULL,
    BIMESTRE                   TINYINT NOT NULL,
    TRIMESTRE                  TINYINT NOT NULL,
    SEMESTRE                   TINYINT NOT NULL,
    NR_SEMANA_MES              TINYINT NOT NULL,
    NR_SEMANA_ANO              TINYINT NOT NULL,
    ESTACAO_ANO                NVARCHAR(15) NOT NULL,
    DATA_POR_EXTENSO           NVARCHAR(80) NOT NULL,
    EVENTO                     NVARCHAR(100) NULL,
    ANO_SEMANA_ISO             SMALLINT NOT NULL,
    ANO_MES                    INT NOT NULL,
    ANO_TRIMESTRE              INT NOT NULL,
    ANO_SEMESTRE               INT NOT NULL,

    CONSTRAINT CK_DIM_TEMPO_MES CHECK (MES BETWEEN 1 AND 12),
    CONSTRAINT CK_DIM_TEMPO_DIA CHECK (DIA BETWEEN 1 AND 31),
    CONSTRAINT CK_DIM_TEMPO_DIA_SEMANA CHECK (DIA_SEMANA BETWEEN 1 AND 7),
    CONSTRAINT CK_DIM_TEMPO_DIA_ANO CHECK (DIA_ANO BETWEEN 1 AND 366),
    CONSTRAINT CK_DIM_TEMPO_QUINZENA CHECK (QUINZENA IN (1, 2)),
    CONSTRAINT CK_DIM_TEMPO_BIMESTRE CHECK (BIMESTRE BETWEEN 1 AND 6),
    CONSTRAINT CK_DIM_TEMPO_TRIMESTRE CHECK (TRIMESTRE BETWEEN 1 AND 4),
    CONSTRAINT CK_DIM_TEMPO_SEMESTRE CHECK (SEMESTRE IN (1, 2)),
    CONSTRAINT CK_DIM_TEMPO_SEMANA_MES CHECK (NR_SEMANA_MES BETWEEN 1 AND 6),
    CONSTRAINT CK_DIM_TEMPO_SEMANA_ANO CHECK (NR_SEMANA_ANO BETWEEN 1 AND 53),
    CONSTRAINT CK_DIM_TEMPO_INDICADORES CHECK (
        ANO_BISSEXTO IN ('S','N') AND DIA_UTIL IN ('S','N')
        AND FIM_SEMANA IN ('S','N') AND FERIADO IN ('S','N')
        AND PRE_FERIADO IN ('S','N') AND POS_FERIADO IN ('S','N')
    )
) ON FG_F;

ALTER TABLE DIM_TEMPO
ADD CONSTRAINT DIM_TEMPO_PK PRIMARY KEY NONCLUSTERED (ID_TEMPO) ON FG_G;

ALTER TABLE DIM_TEMPO
ADD CONSTRAINT DIM_TEMPO_UK UNIQUE NONCLUSTERED (DATA) ON FG_G;
GO

-- DIM_ENTIDADE_ADJUDICANTE
CREATE TABLE DIM_ENTIDADE_ADJUDICANTE (
    id_entidade_SK        INT            NOT NULL,
    id_entidade_origem    DECIMAL(38,0)  NOT NULL,
    identificador_fiscal  VARCHAR(100)   NULL,
    designacao            VARCHAR(1024)  NOT NULL,
    codigo_pais           VARCHAR(3)     NULL,
    pais                  VARCHAR(150)   NULL,
    codigo_nuts           VARCHAR(10)    NULL,
    nuts                  VARCHAR(250)   NULL
) ON FG_F;

ALTER TABLE DIM_ENTIDADE_ADJUDICANTE
ADD CONSTRAINT DIM_ENTIDADE_ADJUDICANTE_PK PRIMARY KEY NONCLUSTERED (id_entidade_SK) ON FG_G;

ALTER TABLE DIM_ENTIDADE_ADJUDICANTE
ADD CONSTRAINT DIM_ENTIDADE_ADJUDICANTE_UK UNIQUE NONCLUSTERED (id_entidade_origem) ON FG_G;
GO

-- DIM_TIPO_PROCEDIMENTO
CREATE TABLE DIM_TIPO_PROCEDIMENTO (
    id_tipo_procedimento_SK      INT            NOT NULL,
    id_tipo_procedimento_origem  DECIMAL(38,0)  NOT NULL,
    designacao                   VARCHAR(128)   NULL
) ON FG_F;

ALTER TABLE DIM_TIPO_PROCEDIMENTO
ADD CONSTRAINT DIM_TIPO_PROCEDIMENTO_PK PRIMARY KEY NONCLUSTERED (id_tipo_procedimento_SK) ON FG_G;

ALTER TABLE DIM_TIPO_PROCEDIMENTO
ADD CONSTRAINT DIM_TIPO_PROCEDIMENTO_UK UNIQUE NONCLUSTERED (id_tipo_procedimento_origem) ON FG_G;
GO

-- DIM_TIPO_CONTRATO
CREATE TABLE DIM_TIPO_CONTRATO (
    id_tipo_contrato_SK      INT            NOT NULL,
    id_tipo_contrato_origem  DECIMAL(38,0)  NOT NULL,
    designacao               VARCHAR(128)   NULL
) ON FG_F;

ALTER TABLE DIM_TIPO_CONTRATO
ADD CONSTRAINT DIM_TIPO_CONTRATO_PK PRIMARY KEY NONCLUSTERED (id_tipo_contrato_SK) ON FG_G;

ALTER TABLE DIM_TIPO_CONTRATO
ADD CONSTRAINT DIM_TIPO_CONTRATO_UK UNIQUE NONCLUSTERED (id_tipo_contrato_origem) ON FG_G;
GO

-- Tabela de Factos
CREATE TABLE FACT_CONTRATO (
    id_contrato_origem       DECIMAL(38,0)  NOT NULL,  
    ID_TEMPO_CELEBRACAO      INT            NOT NULL,  -- FK DIM_TEMPO 
    ID_TEMPO_FECHO           INT            NOT NULL,  -- FK DIM_TEMPO 
    id_entidade_SK           INT            NOT NULL,  -- FK DIM_ENTIDADE_ADJUDICANTE
    id_tipo_procedimento_SK  INT            NOT NULL,  -- FK DIM_TIPO_PROCEDIMENTO
    id_tipo_contrato_SK      INT            NOT NULL,  -- FK DIM_TIPO_CONTRATO
    preco_contratual         DECIMAL(38,2)  NULL,      -- medida
    prazo_execucao           DECIMAL(38,0)  NULL,      -- medida 
    intervalo_dias           INT            NOT NULL   -- medida
) ON PS_SEMESTRE_CELEBRACAO (ID_TEMPO_CELEBRACAO);

ALTER TABLE FACT_CONTRATO
ADD CONSTRAINT FACT_CONTRATO_PK PRIMARY KEY NONCLUSTERED (id_contrato_origem) ON FG_G;
GO

-- FK's
ALTER TABLE FACT_CONTRATO ADD CONSTRAINT FK_FACT_TEMPO_CELEBRACAO
    FOREIGN KEY (ID_TEMPO_CELEBRACAO) REFERENCES DIM_TEMPO (ID_TEMPO);

ALTER TABLE FACT_CONTRATO ADD CONSTRAINT FK_FACT_TEMPO_FECHO
    FOREIGN KEY (ID_TEMPO_FECHO) REFERENCES DIM_TEMPO (ID_TEMPO);

ALTER TABLE FACT_CONTRATO ADD CONSTRAINT FK_FACT_ENTIDADE
    FOREIGN KEY (id_entidade_SK) REFERENCES DIM_ENTIDADE_ADJUDICANTE (id_entidade_SK);

ALTER TABLE FACT_CONTRATO ADD CONSTRAINT FK_FACT_TIPO_PROCEDIMENTO
    FOREIGN KEY (id_tipo_procedimento_SK) REFERENCES DIM_TIPO_PROCEDIMENTO (id_tipo_procedimento_SK);

ALTER TABLE FACT_CONTRATO ADD CONSTRAINT FK_FACT_TIPO_CONTRATO
    FOREIGN KEY (id_tipo_contrato_SK) REFERENCES DIM_TIPO_CONTRATO (id_tipo_contrato_SK);
GO

-- =============================================================
-- 3. Carregamento da DIM_TEMPO
--    Script fornecido pelo docente, de 01/01/2025 a 31/12/2026
--    (cobre a celebração em 2025 e o fecho, até 27/11/2026)
-- =============================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @DataInicial DATE = DATEFROMPARTS(2025, 1, 1),
        @DataFinal DATE = DATEFROMPARTS(2026, 12, 31),
        @AtualizarExistentes BIT = 1;

IF @DataInicial IS NULL OR @DataFinal IS NULL OR @DataFinal < @DataInicial
    THROW 52001, 'O intervalo de datas é inválido. Nenhuma linha foi alterada.', 1;

IF YEAR(@DataInicial) < 2016 OR YEAR(@DataFinal) > 4099
    THROW 52002, 'Esta versão do calendário português suporta os anos 2016 a 4099.', 1;

IF OBJECT_ID(N'dbo.DIM_TEMPO', N'U') IS NULL
    THROW 52003, 'Cria primeiro DIM_TEMPO com a estrutura do script 01.', 1;

IF COLUMNPROPERTY(OBJECT_ID(N'dbo.DIM_TEMPO'), N'ID_TEMPO', 'IsIdentity') <> 0
    THROW 52004, 'Esta versão requer ID_TEMPO sem IDENTITY. Usa a estrutura do script 01 numa base DW nova.', 1;

IF @@TRANCOUNT <> 0
    THROW 52005, 'Termina a transação aberta nesta sessão antes de executar.', 1;

-- Validação dos quatro atributos novos. Não é feita uma migração destrutiva
-- da estrutura original; para uma tabela antiga usar primeiro uma cópia.
IF COL_LENGTH(N'dbo.DIM_TEMPO', N'ANO_SEMANA_ISO') IS NULL
   OR COL_LENGTH(N'dbo.DIM_TEMPO', N'ANO_MES') IS NULL
   OR COL_LENGTH(N'dbo.DIM_TEMPO', N'ANO_TRIMESTRE') IS NULL
   OR COL_LENGTH(N'dbo.DIM_TEMPO', N'ANO_SEMESTRE') IS NULL
    THROW 52006, 'A estrutura de DIM_TEMPO não corresponde à versão revista.', 1;

-- Uma data pode coincidir com mais de um feriado (ex.: 25/04/2038).
DECLARE @Feriados TABLE (
    DATA DATE NOT NULL,
    NOME NVARCHAR(100) NOT NULL,
    PRIMARY KEY (DATA, NOME)
);

DECLARE @AnoFeriados INT = YEAR(@DataInicial),
        @A INT, @B INT, @C INT, @D INT, @E INT, @F INT,
        @G INT, @H INT, @I INT, @K INT, @L INT, @M INT,
        @MesPascoa INT, @DiaPascoa INT, @Pascoa DATE;

WHILE @AnoFeriados <= YEAR(@DataFinal)
BEGIN
    -- Páscoa gregoriana. Todas as divisões são divisões inteiras.
    SET @A = @AnoFeriados % 19;
    SET @B = @AnoFeriados / 100;
    SET @C = @AnoFeriados % 100;
    SET @D = @B / 4;
    SET @E = @B % 4;
    SET @F = (@B + 8) / 25;
    SET @G = (@B - @F + 1) / 3;
    SET @H = (19 * @A + @B - @D - @G + 15) % 30;
    SET @I = @C / 4;
    SET @K = @C % 4;
    SET @L = (32 + 2 * @E + 2 * @I - @H - @K) % 7;
    SET @M = (@A + 11 * @H + 22 * @L) / 451;
    SET @MesPascoa = (@H + @L - 7 * @M + 114) / 31;
    SET @DiaPascoa = ((@H + @L - 7 * @M + 114) % 31) + 1;
    SET @Pascoa = DATEFROMPARTS(@AnoFeriados, @MesPascoa, @DiaPascoa);

    INSERT INTO @Feriados (DATA, NOME) VALUES
        (DATEFROMPARTS(@AnoFeriados, 1, 1), N'Ano Novo'),
        (DATEADD(DAY, -2, @Pascoa), N'Sexta-feira Santa'),
        (@Pascoa, N'Domingo de Páscoa'),
        (DATEFROMPARTS(@AnoFeriados, 4, 25), N'Dia da Liberdade'),
        (DATEFROMPARTS(@AnoFeriados, 5, 1), N'Dia do Trabalhador'),
        (DATEADD(DAY, 60, @Pascoa), N'Corpo de Deus'),
        (DATEFROMPARTS(@AnoFeriados, 6, 10), N'Dia de Portugal'),
        (DATEFROMPARTS(@AnoFeriados, 8, 15), N'Assunção de Nossa Senhora'),
        (DATEFROMPARTS(@AnoFeriados, 10, 5), N'Implantação da República'),
        (DATEFROMPARTS(@AnoFeriados, 11, 1), N'Dia de Todos os Santos'),
        (DATEFROMPARTS(@AnoFeriados, 12, 1), N'Restauração da Independência'),
        (DATEFROMPARTS(@AnoFeriados, 12, 8), N'Imaculada Conceição'),
        (DATEFROMPARTS(@AnoFeriados, 12, 25), N'Natal');

    SET @AnoFeriados = @AnoFeriados + 1;
END;

-- Necessário para classificar 31 de dezembro como véspera de Ano Novo,
-- mesmo quando o calendário solicitado termina precisamente nesse dia.
INSERT INTO @Feriados (DATA, NOME)
VALUES (DATEFROMPARTS(YEAR(@DataFinal) + 1, 1, 1), N'Ano Novo');

DECLARE @Data DATE = @DataInicial,
        @IdMaximo INT,
        @IdExistente INT,
        @Inseridos INT = 0,
        @Atualizados INT = 0,
        @Ano SMALLINT, @Mes TINYINT, @Dia TINYINT,
        @DiaSemana TINYINT, @DiaAno SMALLINT,
        @AnoBissexto CHAR(1), @DiaUtil CHAR(1), @FimSemana CHAR(1),
        @Feriado CHAR(1), @PreFeriado CHAR(1), @PosFeriado CHAR(1),
        @NomeFeriado NVARCHAR(250), @NomeDiaSemana NVARCHAR(15),
        @NomeDiaSemanaAbrev NCHAR(3), @NomeMes NVARCHAR(15),
        @NomeMesAbrev NCHAR(3), @Quinzena TINYINT, @Bimestre TINYINT,
        @Trimestre TINYINT, @Semestre TINYINT,
        @NrSemanaMes TINYINT, @NrSemanaAno TINYINT,
        @EstacaoAno NVARCHAR(15), @DataPorExtenso NVARCHAR(80),
        @AnoSemanaISO SMALLINT, @AnoMes INT,
        @AnoTrimestre INT, @AnoSemestre INT,
        @PrimeiroDiaMes DATE, @DiaSemanaInicioMes TINYINT;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Preservar todas as chaves existentes. O bloqueio evita que duas cargas
    -- concorrentes atribuam o mesmo próximo identificador.
    SELECT @IdMaximo = COALESCE(MAX(ID_TEMPO), 0)
    FROM dbo.DIM_TEMPO WITH (TABLOCKX, HOLDLOCK);

    WHILE @Data <= @DataFinal
    BEGIN
        SET @Ano = YEAR(@Data);
        SET @Mes = MONTH(@Data);
        SET @Dia = DAY(@Data);
        SET @DiaAno = DATEPART(DAYOFYEAR, @Data);

        -- 01/01/1900 foi segunda-feira. Não depende de LANGUAGE/DATEFIRST.
        SET @DiaSemana = ((DATEDIFF(DAY, DATEFROMPARTS(1900,1,1), @Data)
                           % 7 + 7) % 7) + 1;

        SET @NomeDiaSemana = CASE @DiaSemana
            WHEN 1 THEN N'segunda-feira' WHEN 2 THEN N'terça-feira'
            WHEN 3 THEN N'quarta-feira' WHEN 4 THEN N'quinta-feira'
            WHEN 5 THEN N'sexta-feira' WHEN 6 THEN N'sábado'
            WHEN 7 THEN N'domingo' END;

        SET @NomeDiaSemanaAbrev = CASE @DiaSemana
            WHEN 1 THEN N'seg' WHEN 2 THEN N'ter' WHEN 3 THEN N'qua'
            WHEN 4 THEN N'qui' WHEN 5 THEN N'sex' WHEN 6 THEN N'sáb'
            WHEN 7 THEN N'dom' END;

        SET @NomeMes = CASE @Mes
            WHEN 1 THEN N'janeiro' WHEN 2 THEN N'fevereiro'
            WHEN 3 THEN N'março' WHEN 4 THEN N'abril'
            WHEN 5 THEN N'maio' WHEN 6 THEN N'junho'
            WHEN 7 THEN N'julho' WHEN 8 THEN N'agosto'
            WHEN 9 THEN N'setembro' WHEN 10 THEN N'outubro'
            WHEN 11 THEN N'novembro' WHEN 12 THEN N'dezembro' END;

        SET @NomeMesAbrev = CASE @Mes
            WHEN 1 THEN N'jan' WHEN 2 THEN N'fev' WHEN 3 THEN N'mar'
            WHEN 4 THEN N'abr' WHEN 5 THEN N'mai' WHEN 6 THEN N'jun'
            WHEN 7 THEN N'jul' WHEN 8 THEN N'ago' WHEN 9 THEN N'set'
            WHEN 10 THEN N'out' WHEN 11 THEN N'nov' WHEN 12 THEN N'dez' END;

        SET @AnoBissexto = CASE
            WHEN @Ano % 400 = 0 OR (@Ano % 4 = 0 AND @Ano % 100 <> 0)
            THEN 'S' ELSE 'N' END;
        SET @FimSemana = CASE WHEN @DiaSemana IN (6,7) THEN 'S' ELSE 'N' END;

        SET @NomeFeriado = NULL;
        -- Agregar os nomes quando dois feriados coincidem na mesma data.
        SELECT @NomeFeriado = NULLIF(STUFF((
            SELECT N' / ' + f.NOME
            FROM @Feriados f WHERE f.DATA = @Data
            ORDER BY f.NOME
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 3, N''), N'');

        SET @Feriado = CASE WHEN EXISTS (
            SELECT 1 FROM @Feriados WHERE DATA = @Data
        ) THEN 'S' ELSE 'N' END;
        SET @PreFeriado = CASE WHEN EXISTS (
            SELECT 1 FROM @Feriados WHERE DATA = DATEADD(DAY,1,@Data)
        ) THEN 'S' ELSE 'N' END;
        SET @PosFeriado = CASE WHEN EXISTS (
            SELECT 1 FROM @Feriados WHERE DATA = DATEADD(DAY,-1,@Data)
        ) THEN 'S' ELSE 'N' END;
        SET @DiaUtil = CASE WHEN @FimSemana = 'N' AND @Feriado = 'N'
                           THEN 'S' ELSE 'N' END;

        SET @Quinzena = CASE WHEN @Dia <= 15 THEN 1 ELSE 2 END;
        SET @Bimestre = (@Mes - 1) / 2 + 1;
        SET @Trimestre = (@Mes - 1) / 3 + 1;
        SET @Semestre = (@Mes - 1) / 6 + 1;

        SET @PrimeiroDiaMes = DATEFROMPARTS(@Ano, @Mes, 1);
        SET @DiaSemanaInicioMes = ((DATEDIFF(
            DAY, DATEFROMPARTS(1900,1,1), @PrimeiroDiaMes) % 7 + 7) % 7) + 1;
        SET @NrSemanaMes = (@Dia - 1 + @DiaSemanaInicioMes - 1) / 7 + 1;
        SET @NrSemanaAno = DATEPART(ISO_WEEK, @Data);
        SET @AnoSemanaISO = YEAR(DATEADD(DAY, 4 - @DiaSemana, @Data));

        -- Estações meteorológicas do hemisfério norte.
        SET @EstacaoAno = CASE
            WHEN @Mes IN (3,4,5) THEN N'primavera'
            WHEN @Mes IN (6,7,8) THEN N'verão'
            WHEN @Mes IN (9,10,11) THEN N'outono'
            ELSE N'inverno' END;

        SET @DataPorExtenso = @NomeDiaSemana + N', '
            + CONVERT(NVARCHAR(2), @Dia) + N' de ' + @NomeMes
            + N' de ' + CONVERT(NVARCHAR(4), @Ano);

        SET @AnoMes = @Ano * 100 + @Mes;
        SET @AnoTrimestre = @Ano * 10 + @Trimestre;
        SET @AnoSemestre = @Ano * 10 + @Semestre;

        SET @IdExistente = NULL;
        SELECT @IdExistente = ID_TEMPO FROM dbo.DIM_TEMPO WHERE DATA = @Data;

        IF @IdExistente IS NULL
        BEGIN
            IF @IdMaximo = 2147483647
                THROW 52007, 'Foi atingido o limite de ID_TEMPO INT.', 1;

            SET @IdMaximo = @IdMaximo + 1;
            INSERT INTO dbo.DIM_TEMPO (
                ID_TEMPO, DATA, ANO, MES,
                DIA, DIA_SEMANA, DIA_ANO, ANO_BISSEXTO,
                DIA_UTIL, FIM_SEMANA, FERIADO, PRE_FERIADO,
                POS_FERIADO, NOME_FERIADO, NOME_DIA_SEMANA, NOME_DIA_SEMANA_ABREV,
                NOME_MES, NOME_MES_ABREV, QUINZENA, BIMESTRE,
                TRIMESTRE, SEMESTRE, NR_SEMANA_MES, NR_SEMANA_ANO,
                ESTACAO_ANO, DATA_POR_EXTENSO, EVENTO, ANO_SEMANA_ISO,
                ANO_MES, ANO_TRIMESTRE, ANO_SEMESTRE
            )
            VALUES (
                @IdMaximo, @Data, @Ano, @Mes,
                @Dia, @DiaSemana, @DiaAno, @AnoBissexto,
                @DiaUtil, @FimSemana, @Feriado, @PreFeriado,
                @PosFeriado, @NomeFeriado, @NomeDiaSemana, @NomeDiaSemanaAbrev,
                @NomeMes, @NomeMesAbrev, @Quinzena, @Bimestre,
                @Trimestre, @Semestre, @NrSemanaMes, @NrSemanaAno,
                @EstacaoAno, @DataPorExtenso, NULL, @AnoSemanaISO,
                @AnoMes, @AnoTrimestre, @AnoSemestre
            );
            SET @Inseridos = @Inseridos + 1;
        END;
        ELSE IF @AtualizarExistentes = 1
        BEGIN
            UPDATE dbo.DIM_TEMPO
            SET
                ANO = @Ano,
                MES = @Mes,
                DIA = @Dia,
                DIA_SEMANA = @DiaSemana,
                DIA_ANO = @DiaAno,
                ANO_BISSEXTO = @AnoBissexto,
                DIA_UTIL = @DiaUtil,
                FIM_SEMANA = @FimSemana,
                FERIADO = @Feriado,
                PRE_FERIADO = @PreFeriado,
                POS_FERIADO = @PosFeriado,
                NOME_FERIADO = @NomeFeriado,
                NOME_DIA_SEMANA = @NomeDiaSemana,
                NOME_DIA_SEMANA_ABREV = @NomeDiaSemanaAbrev,
                NOME_MES = @NomeMes,
                NOME_MES_ABREV = @NomeMesAbrev,
                QUINZENA = @Quinzena,
                BIMESTRE = @Bimestre,
                TRIMESTRE = @Trimestre,
                SEMESTRE = @Semestre,
                NR_SEMANA_MES = @NrSemanaMes,
                NR_SEMANA_ANO = @NrSemanaAno,
                ESTACAO_ANO = @EstacaoAno,
                DATA_POR_EXTENSO = @DataPorExtenso,
                ANO_SEMANA_ISO = @AnoSemanaISO,
                ANO_MES = @AnoMes,
                ANO_TRIMESTRE = @AnoTrimestre,
                ANO_SEMESTRE = @AnoSemestre
            WHERE ID_TEMPO = @IdExistente;
            SET @Atualizados = @Atualizados + 1;
        END;

        SET @Data = DATEADD(DAY, 1, @Data);
    END;

    -- Garantir uma linha por dia no intervalo solicitado.
    IF (SELECT COUNT(*) FROM dbo.DIM_TEMPO
        WHERE DATA BETWEEN @DataInicial AND @DataFinal)
       <> DATEDIFF(DAY, @DataInicial, @DataFinal) + 1
        THROW 52008, 'O calendário não contém exatamente uma linha por dia.', 1;

    COMMIT TRANSACTION;

    SELECT @DataInicial AS data_inicial, @DataFinal AS data_final,
           @Inseridos AS dias_inseridos, @Atualizados AS dias_atualizados,
           DATEDIFF(DAY, @DataInicial, @DataFinal) + 1 AS dias_esperados;

    SELECT ANO, SEMESTRE, COUNT(*) AS total_dias
    FROM dbo.DIM_TEMPO
    WHERE DATA BETWEEN @DataInicial AND @DataFinal
    GROUP BY ANO, SEMESTRE ORDER BY ANO, SEMESTRE;

    SELECT DATA, NOME_DIA_SEMANA, NOME_FERIADO
    FROM dbo.DIM_TEMPO
    WHERE DATA BETWEEN @DataInicial AND @DataFinal AND FERIADO = 'S'
    ORDER BY DATA;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- =============================================================
-- 4. Carregamento das dimensões e da tabela de factos
-- =============================================================

-- Apagar se existirem
DELETE FROM FACT_CONTRATO;
DELETE FROM DIM_ENTIDADE_ADJUDICANTE;
DELETE FROM DIM_TIPO_PROCEDIMENTO;
DELETE FROM DIM_TIPO_CONTRATO;
GO

-- DIM_TIPO_CONTRATO 
DECLARE c_tipo_contrato CURSOR FOR
    SELECT id_tipo_contrato, designacao
    FROM CBD_tp2_2627.TP2_Fonte.Tipo_Contrato
    ORDER BY id_tipo_contrato;

DECLARE @id_origem DECIMAL(38,0);
DECLARE @designacao VARCHAR(128);
DECLARE @i INT = 1;

OPEN c_tipo_contrato;
FETCH NEXT FROM c_tipo_contrato INTO @id_origem, @designacao;

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO DIM_TIPO_CONTRATO (id_tipo_contrato_SK, id_tipo_contrato_origem, designacao)
    VALUES (@i, @id_origem, @designacao);

    SET @i = @i + 1;
    FETCH NEXT FROM c_tipo_contrato INTO @id_origem, @designacao;
END;

CLOSE c_tipo_contrato;
DEALLOCATE c_tipo_contrato;
GO

-- DIM_TIPO_PROCEDIMENTO 
DECLARE c_tipo_procedimento CURSOR FOR
    SELECT id_tipo_procedimento, designacao
    FROM CBD_tp2_2627.TP2_Fonte.Tipo_Procedimento
    ORDER BY id_tipo_procedimento;

DECLARE @id_origem DECIMAL(38,0);
DECLARE @designacao VARCHAR(128);
DECLARE @i INT = 1;

OPEN c_tipo_procedimento;
FETCH NEXT FROM c_tipo_procedimento INTO @id_origem, @designacao;

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO DIM_TIPO_PROCEDIMENTO (id_tipo_procedimento_SK, id_tipo_procedimento_origem, designacao)
    VALUES (@i, @id_origem, @designacao);

    SET @i = @i + 1;
    FETCH NEXT FROM c_tipo_procedimento INTO @id_origem, @designacao;
END;

CLOSE c_tipo_procedimento;
DEALLOCATE c_tipo_procedimento;
GO

-- DIM_ENTIDADE_ADJUDICANTE 
DECLARE c_entidade CURSOR FOR
    SELECT e.id_entidade, e.identificador_fiscal, e.designacao,
           e.codigo_pais, p.designacao, e.codigo_nuts, n.designacao
    FROM CBD_tp2_2627.TP2_Fonte.Entidade e
    LEFT JOIN CBD_tp2_2627.TP2_Fonte.Pais p ON p.codigo_pais = e.codigo_pais
    LEFT JOIN CBD_tp2_2627.TP2_Fonte.NUTS n ON n.codigo_nuts = e.codigo_nuts
    WHERE e.id_entidade IN (SELECT ce.id_entidade
                            FROM CBD_tp2_2627.TP2_Fonte.Contrato_Entidade ce
                            WHERE ce.papel = 'ADJUDICANTE')
    ORDER BY e.id_entidade;

DECLARE @id_origem DECIMAL(38,0);
DECLARE @nif VARCHAR(100);
DECLARE @designacao VARCHAR(1024);
DECLARE @codigo_pais VARCHAR(3);
DECLARE @pais VARCHAR(150);
DECLARE @codigo_nuts VARCHAR(10);
DECLARE @nuts VARCHAR(250);
DECLARE @i INT = 1;

OPEN c_entidade;
FETCH NEXT FROM c_entidade
INTO @id_origem, @nif, @designacao, @codigo_pais, @pais, @codigo_nuts, @nuts;

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO DIM_ENTIDADE_ADJUDICANTE
        (id_entidade_SK, id_entidade_origem, identificador_fiscal, designacao,
         codigo_pais, pais, codigo_nuts, nuts)
    VALUES (@i, @id_origem, @nif, @designacao, @codigo_pais, @pais, @codigo_nuts, @nuts);

    SET @i = @i + 1;
    FETCH NEXT FROM c_entidade
    INTO @id_origem, @nif, @designacao, @codigo_pais, @pais, @codigo_nuts, @nuts;
END;

CLOSE c_entidade;
DEALLOCATE c_entidade;
GO

-- FACT_CONTRATO
    --   c    -> CBD_tp2_2627.TP2_Fonte.Contrato                (contrato)
    --   tc   -> DIM_TEMPO                                      (data de celebração)
    --   tf   -> DIM_TEMPO                                      (data de fecho)
    --   ce   -> CBD_tp2_2627.TP2_Fonte.Contrato_Entidade       (entidade de cada contrato)
    --   de   -> DIM_ENTIDADE_ADJUDICANTE                       (DIM entidade adjudicante)
    --   p    -> CBD_tp2_2627.TP2_Fonte.Procedimento            (procedimento)
    --   dp   -> DIM_TIPO_PROCEDIMENTO                          (DIM tipo de procedimento)
    --   ctc  -> CBD_tp2_2627.TP2_Fonte.Contrato_Tipo_Contrato  (tipo de cada contrato)
    --   dtc  -> DIM_TIPO_CONTRATO                              (DIM tipo de contrato)
INSERT INTO FACT_CONTRATO
    (id_contrato_origem, ID_TEMPO_CELEBRACAO, ID_TEMPO_FECHO,
     id_entidade_SK, id_tipo_procedimento_SK, id_tipo_contrato_SK,
     preco_contratual, prazo_execucao, intervalo_dias)
SELECT
    c.id_contrato,
    tc.ID_TEMPO,                                               
    tf.ID_TEMPO,                                               
    de.id_entidade_SK,                                        
    dp.id_tipo_procedimento_SK,                               
    dtc.id_tipo_contrato_SK,                                   
    c.preco_contratual,
    c.prazo_execucao,
    DATEDIFF(DAY, c.data_celebracao, c.data_fecho_contrato)  -- intervalo_dias
FROM CBD_tp2_2627.TP2_Fonte.Contrato c
-- TEMPO
JOIN DIM_TEMPO tc ON tc.DATA = c.data_celebracao
JOIN DIM_TEMPO tf ON tf.DATA = c.data_fecho_contrato
-- ENTIDADE
JOIN CBD_tp2_2627.TP2_Fonte.Contrato_Entidade ce
     ON ce.id_contrato = c.id_contrato AND ce.papel = 'ADJUDICANTE'
JOIN DIM_ENTIDADE_ADJUDICANTE de ON de.id_entidade_origem = ce.id_entidade
-- TIPO PROCEDIMENTO
JOIN CBD_tp2_2627.TP2_Fonte.Procedimento p ON p.id_procedimento = c.id_procedimento
JOIN DIM_TIPO_PROCEDIMENTO dp ON dp.id_tipo_procedimento_origem = p.id_tipo_procedimento
-- TIPO CONTRATO
JOIN CBD_tp2_2627.TP2_Fonte.Contrato_Tipo_Contrato ctc ON ctc.id_contrato = c.id_contrato
JOIN DIM_TIPO_CONTRATO dtc ON dtc.id_tipo_contrato_origem = ctc.id_tipo_contrato;
GO

-- =============================================================
-- 5. Validação do carregamento
--    Contagem, valor total, unicidade, chaves estrangeiras e partições
-- =============================================================

-- Contagem e valor total (fonte vs DW)
-- Esperado: 51046 contratos e 1878626549.25 nos dois
SELECT
    (SELECT COUNT(*) FROM CBD_tp2_2627.TP2_Fonte.Contrato)             AS contratos_fonte,
    (SELECT COUNT(*) FROM FACT_CONTRATO)                                AS contratos_dw,
    (SELECT SUM(preco_contratual) FROM CBD_tp2_2627.TP2_Fonte.Contrato) AS valor_fonte,
    (SELECT SUM(preco_contratual) FROM FACT_CONTRATO)                   AS valor_dw;
GO

-- Unicidade por contrato
-- Esperado: 0 linhas
SELECT id_contrato_origem, COUNT(*) AS n
FROM FACT_CONTRATO
GROUP BY id_contrato_origem
HAVING COUNT(*) > 1;
GO

-- FK's (contratos sem dimensão)
-- Esperado: 0 em todas
SELECT
    (SELECT COUNT(*) FROM FACT_CONTRATO f
     LEFT JOIN DIM_TEMPO t ON t.ID_TEMPO = f.ID_TEMPO_CELEBRACAO
     WHERE t.ID_TEMPO IS NULL) AS orfaos_celebracao,
    (SELECT COUNT(*) FROM FACT_CONTRATO f
     LEFT JOIN DIM_TEMPO t ON t.ID_TEMPO = f.ID_TEMPO_FECHO
     WHERE t.ID_TEMPO IS NULL) AS orfaos_fecho,
    (SELECT COUNT(*) FROM FACT_CONTRATO f
     LEFT JOIN DIM_ENTIDADE_ADJUDICANTE de ON de.id_entidade_SK = f.id_entidade_SK
     WHERE de.id_entidade_SK IS NULL) AS orfaos_entidade,
    (SELECT COUNT(*) FROM FACT_CONTRATO f
     LEFT JOIN DIM_TIPO_PROCEDIMENTO dp ON dp.id_tipo_procedimento_SK = f.id_tipo_procedimento_SK
     WHERE dp.id_tipo_procedimento_SK IS NULL) AS orfaos_procedimento,
    (SELECT COUNT(*) FROM FACT_CONTRATO f
     LEFT JOIN DIM_TIPO_CONTRATO dtc ON dtc.id_tipo_contrato_SK = f.id_tipo_contrato_SK
     WHERE dtc.id_tipo_contrato_SK IS NULL) AS orfaos_tipo_contrato;
GO

-- Contratos por partição
-- Esperado: FG_H 29049 e FG_I 21997
SELECT
    CASE WHEN ID_TEMPO_CELEBRACAO <= 181 THEN 'FG_H (1.º semestre)'
         ELSE 'FG_I (2.º semestre)' END AS particao,
    COUNT(*)              AS n_contratos,
    SUM(preco_contratual) AS valor_total
FROM FACT_CONTRATO
GROUP BY CASE WHEN ID_TEMPO_CELEBRACAO <= 181 THEN 'FG_H (1.º semestre)'
              ELSE 'FG_I (2.º semestre)' END
ORDER BY particao;
GO

-- =============================================================
-- 6. Respostas às questões Q1 a Q4
-- =============================================================

-- Q1: Qual o valor total contratado por tipo de procedimento, em cada semestre de 2025?
--     Semestre pela data de celebração 
--   f   -> FACT_CONTRATO          (contratos)
--   t   -> DIM_TEMPO              (data de celebração: SEMESTRE, ANO)
--   dp  -> DIM_TIPO_PROCEDIMENTO  (tipo de procedimento)
SELECT
    dp.designacao AS [Tipo de Procedimento],
    SUM(CASE WHEN t.SEMESTRE = 1 THEN f.preco_contratual ELSE 0 END) AS [1.º semestre (€)],
    SUM(CASE WHEN t.SEMESTRE = 2 THEN f.preco_contratual ELSE 0 END) AS [2.º semestre (€)],
    SUM(f.preco_contratual) AS [Total 2025 (€)]
FROM FACT_CONTRATO f
JOIN DIM_TEMPO t ON t.ID_TEMPO = f.ID_TEMPO_CELEBRACAO
JOIN DIM_TIPO_PROCEDIMENTO dp ON dp.id_tipo_procedimento_SK = f.id_tipo_procedimento_SK
WHERE t.ANO = 2025
GROUP BY dp.id_tipo_procedimento_SK, dp.designacao
ORDER BY [Total 2025 (€)] DESC;
GO

-- Q2: Quais são as dez entidades adjudicantes com maior valor total contratado
--     em 2025, qual o respetivo país e NUTS e quantos contratos celebraram?
--   f   -> FACT_CONTRATO             (contratos)
--   t   -> DIM_TEMPO                 (ANO)
--   de  -> DIM_ENTIDADE_ADJUDICANTE  (entidade, NIF, país, NUTS)
SELECT TOP (10)
    de.designacao           AS [Entidade],
    de.identificador_fiscal AS [NIF],
    de.pais                 AS [País],
    de.nuts                 AS [NUTS],
    COUNT(*)                AS [N.º contratos],
    SUM(f.preco_contratual) AS [Valor total (€)]
FROM FACT_CONTRATO f
JOIN DIM_TEMPO t ON t.ID_TEMPO = f.ID_TEMPO_CELEBRACAO
JOIN DIM_ENTIDADE_ADJUDICANTE de ON de.id_entidade_SK = f.id_entidade_SK
WHERE t.ANO = 2025
GROUP BY de.id_entidade_SK, de.designacao, de.identificador_fiscal, de.pais, de.nuts
ORDER BY [Valor total (€)] DESC;
GO

-- Q3: Excluindo as entidades adjudicantes cuja designação NUTS contém «Lisboa»
--     e aquelas sem localização informada, qual o valor médio contratual e o
--     prazo médio previsto de execução, por tipo de contrato, para os contratos
--     celebrados em 2025? Indique também o número de contratos considerado.
--   f    -> FACT_CONTRATO             (contratos)
--   t    -> DIM_TEMPO                 (ANO)
--   dtc  -> DIM_TIPO_CONTRATO         (tipo de contrato)
--   de   -> DIM_ENTIDADE_ADJUDICANTE  (NUTS)

SELECT
    dtc.designacao AS [Tipo de contrato],
    COUNT(*) AS [N.º contratos],
    CAST(AVG(f.preco_contratual) AS DECIMAL(18,2)) AS [Valor médio (€)],
    CAST(AVG(f.prazo_execucao)   AS DECIMAL(18,2)) AS [Prazo médio (dias)]
FROM FACT_CONTRATO f
JOIN DIM_TEMPO t ON t.ID_TEMPO = f.ID_TEMPO_CELEBRACAO
JOIN DIM_TIPO_CONTRATO dtc ON dtc.id_tipo_contrato_SK = f.id_tipo_contrato_SK
JOIN DIM_ENTIDADE_ADJUDICANTE de ON de.id_entidade_SK = f.id_entidade_SK
WHERE t.ANO = 2025
    AND de.codigo_nuts IS NOT NULL          
    AND de.codigo_nuts <> 'ND'              
    AND de.nuts NOT LIKE '%Lisboa%'         
GROUP BY dtc.id_tipo_contrato_SK, dtc.designacao
ORDER BY [N.º contratos] DESC;
GO

-- Q4: Qual o intervalo médio, em dias, entre a celebração e o fecho dos
--     contratos, por mês de celebração? Indique também o número de contratos.
--   f   -> FACT_CONTRATO  (contratos, intervalo_dias)
--   t   -> DIM_TEMPO      (data de celebração: MES, NOME_MES, ANO)
SELECT
    t.NOME_MES AS [Mês de celebração],
    COUNT(*)   AS [N.º contratos],
    CAST(AVG(CAST(f.intervalo_dias AS DECIMAL(18,2))) AS DECIMAL(18,2)) AS [Intervalo médio (dias)]
FROM FACT_CONTRATO f
JOIN DIM_TEMPO t ON t.ID_TEMPO = f.ID_TEMPO_CELEBRACAO
WHERE t.ANO = 2025
GROUP BY t.MES, t.NOME_MES
ORDER BY t.MES;
GO