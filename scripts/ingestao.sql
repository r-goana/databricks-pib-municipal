-- Ingestão completa (medalhão): PIB Municipal IBGE 2010-2021
-- Fonte: API SIDRA (IBGE), tabela 5938
-- CSV em /Volumes/workspace/pib/raw/pib_municipios.csv
-- Executar na ordem: bronze → silver → gold

-- 1. BRONZE: dado cru
CREATE TABLE workspace.pib.pib_bronze AS
SELECT * FROM read_files(
  '/Volumes/workspace/pib/raw/pib_municipios.csv',
  format => 'csv', header => true, sep => ';', inferSchema => false
);

-- 2. SILVER: limpa e tipada
CREATE TABLE workspace.pib.pib_silver AS
SELECT
  CAST(D1C AS INT) AS cod_municipio,
  D1N AS municipio,
  CAST(D2C AS INT) AS cod_variavel,
  D2N AS variavel,
  CAST(D3C AS INT) AS ano,
  MN AS unidade,
  CASE WHEN V IN ('', '...') THEN NULL ELSE CAST(V AS DOUBLE) END AS valor
FROM workspace.pib.pib_bronze;

-- 3. GOLD: pivoted para análise
CREATE TABLE workspace.pib.pib_ouro_municipios AS
SELECT
  cod_municipio,
  municipio,
  ano,
  MAX(CASE WHEN cod_variavel = 37  THEN valor END) AS pib_total,
  MAX(CASE WHEN cod_variavel = 513 THEN valor END) AS vab_agropecuaria,
  MAX(CASE WHEN cod_variavel = 517 THEN valor END) AS vab_industria,
  MAX(CASE WHEN cod_variavel = 525 THEN valor END) AS vab_adm_publica
FROM workspace.pib.pib_silver
GROUP BY cod_municipio, municipio, ano;

-- 4. Validação
SELECT
  (SELECT COUNT(*) FROM workspace.pib.pib_bronze) AS bronze,
  (SELECT COUNT(*) FROM workspace.pib.pib_silver) AS silver,
  (SELECT COUNT(*) FROM workspace.pib.pib_ouro_municipios) AS gold;
