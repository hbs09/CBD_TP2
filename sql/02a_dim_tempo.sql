-- =============================================================
-- TP2 CBD · 02 — Carregamento
-- Autor: Eduardo
-- Descrição: Gera dim_tempo (01/01/2025 a 31/12/2026, ao dia, com semestre),
--            carrega as restantes dimensões e, por fim, os factos a partir
--            de CBD_tp2_2627.TP2_Fonte (só leitura).
-- Depende de: 01_tabelas.sql
-- =============================================================
USE CBD_INF_<N_ALUNO>_2627;
GO


-- TODO

DELETE FROM dim_tempo
GO

DECLARE @data DATE = '2025-01-01';
DECLARE @fim DATE = '2026-12-31';
DECLARE @mes INT;

WHILE @data <= @fim
BEGIN 
    SET @mes = DATEPART(MONTH, @data);
    
    INSERT INTO dim_tempo(data, dia, mes, nome_mes, semestre, ano)
    VALUES(
        @data,
        DATEPART(DAY, @data),
        @mes,
        CASE @mes
            WHEN 1 THEN 'janeiro' WHEN 2 THEN 'fevereiro'
            WHEN 3 THEN 'março' WHEN 4 THEN 'abril'
            WHEN 5 THEN 'maio' WHEN 6 THEN 'junho'
            WHEN 7 THEN 'julho' WHEN 8 THEN 'agosto'
            WHEN 9 THEN 'setembro' WHEN 10 THEN 'outubro'
            WHEN 11 THEN 'novembro' WHEN 12 THEN 'dezembro'
        END,
        CASE WHEN @mes <= 6 THEN 1 ELSE 2 END,
        DATEPART(YEAR, @data)
    );
    
    SET @data = DATEPART(DAY, 1, @data);
    
END
GO

