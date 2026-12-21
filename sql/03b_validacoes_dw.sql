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

-- 2. Unicidade por contrato
-- Esperado: 0 linhas
SELECT id_contrato_origem, COUNT(*) AS n
FROM FACT_CONTRATO
GROUP BY id_contrato_origem
HAVING COUNT(*) > 1;
GO

-- 3. Chaves estrangeiras (factos sem correspondência na dimensão)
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

-- 4. Contratos por partição (limite 181 = 30/06/2025)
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