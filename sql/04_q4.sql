USE CBD_IM_20221057_2627;
GO

-- Q4: Qual o intervalo médio, em dias, entre a celebração e o fecho dos
--     contratos, por mês de celebração? Indique também o número de contratos.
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