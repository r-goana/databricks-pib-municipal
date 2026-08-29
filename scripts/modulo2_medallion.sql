-- Módulo 2: Arquitetura Medalhão (bronze → silver → gold)

-- BRONZE: dado cru, sem transformação (tudo string)
CREATE TABLE workspace.pib.pib_bronze AS
SELECT * FROM read_files(
  '/Volumes/workspace/pib/raw/pib_municipios.csv',
  format => 'csv', header => true, sep => ';', inferSchema => false
);

-- SILVER: limpa, tipada e padronizada (fonte da verdade)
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

-- GOLD: pronta para negócio/BI (variáveis pivotadas em colunas)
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
