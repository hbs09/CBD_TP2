-- -------------------------------------------------------------
-- 1. CRIAR A DB
-- -------------------------------------------------------------

USE master;
GO

CREATE DATABASE CBD_IM_20221057_2627;
GO

-- -------------------------------------------------------------
-- 2. Filegroups: FG_F dimensões · FG_G índices 
--                FG_H factos 1.º semestre · FG_I factos 2.º semestre
-- -------------------------------------------------------------
ALTER DATABASE CBD_IM_20221057_2627 ADD FILEGROUP FG_F;
ALTER DATABASE CBD_IM_20221057_2627 ADD FILEGROUP FG_G;
ALTER DATABASE CBD_IM_20221057_2627 ADD FILEGROUP FG_H;
ALTER DATABASE CBD_IM_20221057_2627 ADD FILEGROUP FG_I;
GO

-- -------------------------------------------------------------
-- 3. Um ficheiro .ndf por filegroup
-- -------------------------------------------------------------

ALTER DATABASE CBD_IM_20221057_2627 ADD FILE
( NAME = CBD_IM_20221057_2627_f, FILENAME = 'f:\fgf\CBD_IM_20221057_2627_f.ndf',
  SIZE = 1MB, MAXSIZE = 50MB, FILEGROWTH = 1MB ) TO FILEGROUP FG_F;

ALTER DATABASE CBD_IM_20221057_2627 ADD FILE
( NAME = CBD_IM_20221057_2627_g, FILENAME = 'g:\fgg\CBD_IM_20221057_2627_g.ndf',
  SIZE = 1MB, MAXSIZE = 50MB, FILEGROWTH = 1MB ) TO FILEGROUP FG_G;

ALTER DATABASE CBD_IM_20221057_2627 ADD FILE
( NAME = CBD_IM_20221057_2627_h, FILENAME = 'h:\fgh\CBD_IM_20221057_2627_h.ndf',
  SIZE = 1MB, MAXSIZE = 50MB, FILEGROWTH = 1MB ) TO FILEGROUP FG_H;

ALTER DATABASE CBD_IM_20221057_2627 ADD FILE
( NAME = CBD_IM_20221057_2627_i, FILENAME = 'i:\fgi\CBD_IM_20221057_2627_i.ndf',
  SIZE = 1MB, MAXSIZE = 50MB, FILEGROWTH = 1MB ) TO FILEGROUP FG_I;
GO

-- -------------------------------------------------------------
-- 4. Partição da tabela de factos por semestre
-- -------------------------------------------------------------

USE CBD_IM_20221057_2627;
GO

-- Coluna de partição: ID_TEMPO_CELEBRACAO (FK para DIM_TEMPO)
--   - o enunciado pede uma partição por semestre de CELEBRAÇÃO de 2025;
--   - a Q1 agrupa precisamente por semestre de celebração;
--   - todos os contratos foram celebrados em 2025.
-- Limite: 181 com RANGE LEFT (o valor-limite fica na partição da esquerda)
--   - a DIM_TEMPO é carregada ao dia a partir de 01/01/2025 = ID 1,
--     logo 30/06/2025 = ID 181 (confirmado: ID 181 = 2025-06-30, ID 182 = 2025-07-01);
--   - partição 1: ID_TEMPO_CELEBRACAO <= 181 (01/01 a 30/06/2025) -> FG_H
--   - partição 2: ID_TEMPO_CELEBRACAO >  181 (01/07/2025 em diante) -> FG_I

CREATE PARTITION FUNCTION PF_SEMESTRE_CELEBRACAO (INT)
AS RANGE LEFT FOR VALUES (181);   -- partição 1: <= 181 (até 30/06/2025) · partição 2: > 181
GO

CREATE PARTITION SCHEME PS_SEMESTRE_CELEBRACAO
AS PARTITION PF_SEMESTRE_CELEBRACAO
TO (FG_H, FG_I);
GO

USE CBD_IM_20221057_2627;
SELECT fg.name AS filegroup, f.name AS ficheiro, f.physical_name, f.size * 8 / 1024 AS tamanho_MB
FROM sys.filegroups fg
JOIN sys.database_files f ON f.data_space_id = fg.data_space_id;