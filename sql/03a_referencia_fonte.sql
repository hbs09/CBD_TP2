-- =============================================================
-- TP2 CBD · 03 — Validações
-- Autor: Eduardo
-- Descrição: Unicidade por contrato, chaves estrangeiras, contagem
--            (esperado: 51 046), soma do valor fonte = DW, n.º de
--            contratos em cada partição e respostas de referência
--            às Q1–Q4 calculadas diretamente na fonte.
-- Depende de: 02_carregamento.sql (a parte "referência na fonte" não
--             depende de nada e pode ser feita logo)
-- =============================================================
USE CBD_INF_<N_ALUNO>_2627;
GO

-- TODO
SELECT COUNT(*) AS total_contratos
FROM CBD_tp2_2627.TP2_Fonte.Contrato;
GO

SELECT SUM(preco_contratual) AS soma_preco_contratual
FROM CBD_tp2_2627.TP2_Fonte.Contrato;
GO


SELECT 
    tp.designacao AS tipo_prodecimento,
    SUM(CASE WHEN MONTH(c.data_celebracao) <= 6
             THEN c.preco_contratual ELSE 0 END) AS semestre_1,
    SUM(CASE WHEN MONTH(c.data_celebracao) >= 7
             THEN c.preco_contratual ELSE 0 END) AS semestre_2
FROM CBD_tp2_2627.TP2_Fonte_Contrato c
JOIN CBD_tp2_2627.TP2_Fonte_Procedimento p
    ON p.id_procedimento = c.id_procedimento
JOIN CBD_tp2_2627.TP2_Fonte.Tipo_Procedimento tp
    ON tp.id_tipo_procedimento = p.id_tipo_procedimento
WHERE YEAR (c.data_celebracao) = 2025
GROUP BY tp.id_tipo_prodecimento, tp.designacao
ORDER BY tp.designacao
GO
