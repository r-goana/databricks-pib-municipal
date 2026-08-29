-- Módulo 1: Delta Lake
-- Conceitos: versões, time travel, MERGE (upsert), DELETE, OPTIMIZE/Z-ORDER, VACUUM

-- 0. História de versões da tabela
DESCRIBE HISTORY workspace.pib.pib_municipios;

-- 1. UPDATE: simulação de erro em produção (multiplicou PIB do RJ por 1000)
UPDATE workspace.pib.pib_municipios
SET valor = valor * 1000
WHERE cod_municipio = 3304557 AND cod_variavel = 37;

-- 2. Time travel: ler a versão anterior ao erro (sem alterar nada)
SELECT * FROM workspace.pib.pib_municipios VERSION AS OF 0
WHERE cod_municipio = 3304557 AND cod_variavel = 37;

-- 3. RESTORE: voltar a tabela ao estado da versão 0
RESTORE TABLE workspace.pib.pib_municipios TO VERSION AS OF 0;

-- 4. MERGE (upsert atômico): UPDATE nos existentes + INSERT nos novos
MERGE INTO workspace.pib.pib_municipios t
USING (
  SELECT 3304557 AS cod_municipio, 'Rio de Janeiro - RJ' AS municipio,
         37 AS cod_variavel, 'Produto Interno Bruto a preços correntes' AS variavel,
         2021 AS ano, 'Mil Reais' AS unidade, 369500000.0 AS valor
  UNION ALL
  SELECT 9999999, 'Município Teste - XX', 37,
         'Produto Interno Bruto a preços correntes', 2021, 'Mil Reais', 1000.0
) s
ON t.cod_municipio = s.cod_municipio AND t.ano = s.ano AND t.cod_variavel = s.cod_variavel
WHEN MATCHED THEN UPDATE SET valor = s.valor
WHEN NOT MATCHED THEN INSERT *;

-- 5. DELETE: remover a linha de teste
DELETE FROM workspace.pib.pib_municipios WHERE cod_municipio = 9999999;

-- 6. OPTIMIZE + Z-ORDER: compacta arquivos e ordena pela coluna mais filtrada
OPTIMIZE workspace.pib.pib_municipios ZORDER BY (cod_municipio);

-- 7. VACUUM: limpa arquivos órfãos (retenção mínima de segurança: 168h)
--    ATENÇÃO: VACUUM RETAIN 0 HOURS é bloqueado por padrão; é irreversível
VACUUM workspace.pib.pib_municipios RETAIN 168 HOURS;
