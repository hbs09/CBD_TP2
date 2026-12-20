USE CBD_IM_20221057_2627;
GO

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

