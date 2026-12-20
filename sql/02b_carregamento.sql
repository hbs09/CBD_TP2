USE CBD_IM_20221057_2627;
GO

-- -------------------------------------------------------------
-- 0. Factos primeiro (têm FK para as dimensões). 
-- -------------------------------------------------------------

DELETE FROM FACT_CONTRATO;
DELETE FROM DIM_ENTIDADE_ADJUDICANTE;
DELETE FROM DIM_TIPO_PROCEDIMENTO;
DELETE FROM DIM_TIPO_CONTRATO;
GO

-- -------------------------------------------------------------
-- 1. DIM_TIPO_CONTRATO (CURSOR) 
-- -------------------------------------------------------------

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

-- -------------------------------------------------------------
-- 2. DIM_TIPO_PROCEDIMENTO
-- -------------------------------------------------------------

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

-- -------------------------------------------------------------
-- 3. DIM_ENTIDADE_ADJUDICANTE
-- -------------------------------------------------------------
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


-- -------------------------------------------------------------
-- 4. FACT_CONTRATO (Contrato)
-- -------------------------------------------------------------

--   c    -> CBD_tp2_2627.TP2_Fonte.Contrato                (contratos)
--   tc   -> DIM_TEMPO                                      (data de celebração)
--   tf   -> DIM_TEMPO                                      (data de fecho)
--   ce   -> CBD_tp2_2627.TP2_Fonte.Contrato_Entidade       (entidades de cada contrato)
--   de   -> DIM_ENTIDADE_ADJUDICANTE                       (DIM entidade adjudicante)
--   p    -> CBD_tp2_2627.TP2_Fonte.Procedimento            (procedimentos)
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
