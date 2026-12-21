USE CBD_IM_20221057_2627;
GO

-- 1. Contagem e valor total (fonte vs DW)
-- Esperado: 51046 = 51046 e 1878626549.25 = 1878626549.25
SELECT
    (SELECT COUNT(*) FROM CBD_tp2_2627.TP2_Fonte.Contrato)             AS contratos_fonte,
    (SELECT COUNT(*) FROM FACT_CONTRATO)                                AS contratos_dw,
    (SELECT SUM(preco_contratual) FROM CBD_tp2_2627.TP2_Fonte.Contrato) AS valor_fonte,
    (SELECT SUM(preco_contratual) FROM FACT_CONTRATO)                   AS valor_dw;
GO