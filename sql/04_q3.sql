USE CBD_IM_20221057_2627;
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
