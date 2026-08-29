-- Módulo 3: Segunda fonte de dados + join
-- População residente estimada (SIDRA tabela 6579, variável 9324)

-- Bronze (crua)
CREATE TABLE workspace.pib.populacao_bronze AS
SELECT * FROM read_files(
  '/Volumes/workspace/pib/raw/populacao_municipios.csv',
  format => 'csv', header => true, sep => ';', inferSchema => false
);

-- Silver (tipada; try_cast devolve NULL em vez de falhar no '...')
CREATE TABLE workspace.pib.populacao_silver AS
SELECT
  CAST(D1C AS INT) AS cod_municipio,
  D1N AS municipio,
  CAST(D3C AS INT) AS ano,
  try_cast(V AS DOUBLE) AS populacao
FROM workspace.pib.populacao_bronze
WHERE D1C RLIKE '^[0-9]+$';

-- Gold: join PIB x População = PIB per capita
CREATE TABLE workspace.pib.pib_per_capita_ouro AS
SELECT
  p.cod_municipio,
  p.municipio,
  p.ano,
  p.pib_total,
  pop.populacao,
  ROUND(p.pib_total * 1000 / pop.populacao, 2) AS pib_per_capita_reais
FROM workspace.pib.pib_ouro_municipios p
JOIN workspace.pib.populacao_silver pop
  ON p.cod_municipio = pop.cod_municipio AND p.ano = pop.ano
WHERE pop.populacao > 0;
