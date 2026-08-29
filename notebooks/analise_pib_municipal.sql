# Databricks notebook source
%md
# Análise do PIB Municipal Brasileiro (2010–2021)

Dados públicos do **IBGE** (SIDRA, tabelas 5938 e 6579), ingeridos com arquitetura medalhão.

**Camadas:**
- `pib_bronze` / `populacao_bronze` — dados crus
- `pib_silver` / `populacao_silver` — limpos e tipados
- `pib_ouro_municipios` / `pib_per_capita_ouro` — prontos para análise

-- Databricks notebook source
%md
## 1. O que temos no catálogo?

-- Databricks notebook source
SHOW TABLES IN workspace.pib;

-- Databricks notebook source
%md
## 2. PIB do Brasil por ano (soma dos municípios)

Selecione o gráfico de **linha** na aba de visualização abaixo.

-- Databricks notebook source
SELECT ano, ROUND(SUM(pib_total) / 1000000, 1) AS pib_bilhoes_reais
FROM workspace.pib.pib_ouro_municipios
GROUP BY ano
ORDER BY ano;

-- Databricks notebook source
%md
## 3. Top 10 municípios por PIB per capita (2021)

Cidades pequenas com mineração e royalties dominam esse ranking.

-- Databricks notebook source
SELECT municipio, pib_per_capita_reais
FROM workspace.pib.pib_per_capita_ouro
WHERE ano = 2021
ORDER BY pib_per_capita_reais DESC
LIMIT 10;

-- Databricks notebook source
%md
## 4. PIB per capita por Unidade da Federação (2021)

-- Databricks notebook source
SELECT SPLIT_PART(municipio, ' - ', 2) AS uf,
       ROUND(SUM(pib_total) / SUM(populacao) * 1000, 0) AS pib_per_capita_reais
FROM workspace.pib.pib_per_capita_ouro
WHERE ano = 2021
GROUP BY uf
ORDER BY pib_per_capita_reais DESC;

-- Databricks notebook source
%md
## 5. Concentração do PIB: os 10 maiores municípios somam quanto?

-- Databricks notebook source
WITH top10 AS (
  SELECT SUM(pib_total) AS v FROM (
    SELECT pib_total FROM workspace.pib.pib_ouro_municipios
    WHERE ano = 2021 ORDER BY pib_total DESC LIMIT 10
  )
),
total AS (
  SELECT SUM(pib_total) AS v FROM workspace.pib.pib_ouro_municipios
  WHERE ano = 2021
)
SELECT ROUND(top10.v / total.v * 100, 2) AS pct_pib_top10
FROM top10, total;
