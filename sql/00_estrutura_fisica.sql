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

CREATE PARTITION FUNCTION PF_SEMESTRE_CELEBRACAO (DATE)
AS RANGE LEFT FOR VALUES ('2025-06-30');  -- partição 1: <= 2025-06-30 (FG_H) · partição 2: > 2025-06-30 (FG_I)
GO

CREATE PARTITION SCHEME PS_SEMESTRE_CELEBRACAO
AS PARTITION PF_SEMESTRE_CELEBRACAO
TO (FG_H, FG_I);
GO