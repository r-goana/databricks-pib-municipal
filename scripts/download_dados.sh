#!/usr/bin/env bash
# Baixa os dados brutos do IBGE (API SIDRA) para a pasta data/
set -euo pipefail
cd "$(dirname "$0")/../data"

echo "==> Baixando PIB municipal 2010-2021 (tabela 5938)..."
for anos in "2010-2011" "2012-2013" "2014-2015" "2016-2017" "2018-2019" "2020-2021"; do
  curl -s --max-time 180 -o "pib_${anos}.csv" \
    "https://apisidra.ibge.gov.br/values/t/5938/n6/all/v/37,513,517,525/p/${anos}?formato=csv"
  sleep 2
done
head -n 1 pib_2010-2011.csv > pib_municipios.csv
for f in pib_201*.csv; do tail -n +3 "$f" >> pib_municipios.csv; done
rm pib_201*.csv

echo "==> Baixando populacao residente estimada 2011-2021 (tabela 6579)..."
for anos in "2010-2015" "2016-2021"; do
  curl -s --max-time 180 -o "pop_${anos}.csv" \
    "https://apisidra.ibge.gov.br/values/t/6579/n6/all/v/9324/p/${anos}?formato=csv"
  sleep 2
done
head -n 1 pop_2010-2015.csv > populacao_municipios.csv
for f in pop_201*.csv; do tail -n +3 "$f" >> populacao_municipios.csv; done
rm pop_201*.csv

echo "==> Concluído: data/pib_municipios.csv e data/populacao_municipios.csv"
