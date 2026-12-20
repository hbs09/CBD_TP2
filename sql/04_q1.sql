USE CBD_IM_20221057_2627;
GO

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
