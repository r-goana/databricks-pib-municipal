-- Análises exploratórias sobre a camada GOLD (workspace.pib.pib_ouro_municipios)

-- 1. PIB total do Brasil por ano
SELECT ano, ROUND(SUM(pib_total) / 1000000, 1) AS pib_bilhoes_reais
FROM workspace.pib.pib_ouro_municipios
GROUP BY ano ORDER BY ano;

-- 2. Top 10 municípios por PIB em 2021
SELECT municipio, ROUND(pib_total / 1000000, 1) AS pib_bilhoes_reais
FROM workspace.pib.pib_ouro_municipios
WHERE ano = 2021
ORDER BY pib_total DESC LIMIT 10;

-- 3. Municípios que mais cresceram entre 2010 e 2021
SELECT b.municipio, ROUND((b.pib_total / a.pib_total - 1) * 100, 1) AS crescimento_pct
FROM workspace.pib.pib_ouro_municipios a
JOIN workspace.pib.pib_ouro_municipios b
  ON a.cod_municipio = b.cod_municipio AND b.ano = 2021
WHERE a.ano = 2010 AND a.pib_total > 10000 AND b.pib_total IS NOT NULL
ORDER BY crescimento_pct DESC LIMIT 10;

-- 4. Concentração: % do PIB nacional dos 10 maiores municípios
WITH top10 AS (
  SELECT SUM(pib_total) AS v FROM (
    SELECT pib_total FROM workspace.pib.pib_ouro_municipios
    WHERE ano = 2021 ORDER BY pib_total DESC LIMIT 10
  )
),
total AS (
  SELECT SUM(pib_total) AS v FROM workspace.pib.pib_ouro_municipios WHERE ano = 2021
)
SELECT ROUND(top10.v / total.v * 100, 2) AS pct_pib_top10
FROM top10, total;

-- 5. Setores agregados em anos selecionados
SELECT
  ano,
  ROUND(SUM(vab_agropecuaria) / 1000000, 0) AS agro_bilhoes,
  ROUND(SUM(vab_industria) / 1000000, 0) AS industria_bilhoes,
  ROUND(SUM(vab_adm_publica) / 1000000, 0) AS adm_publica_bilhoes
FROM workspace.pib.pib_ouro_municipios
WHERE ano IN (2010, 2015, 2021)
GROUP BY ano ORDER BY ano;
