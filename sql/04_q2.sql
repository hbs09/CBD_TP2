USE CBD_IM_20221057_2627;
GO

-- Q2: Quais são as dez entidades adjudicantes com maior valor total contratado
--     em 2025, qual o respetivo país e NUTS e quantos contratos celebraram?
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