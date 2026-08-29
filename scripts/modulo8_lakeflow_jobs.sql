-- Módulo 8: Lakeflow Jobs (automação)
-- Job "refresh_pib_gold": recria a camada gold toda segunda às 3h (America/Sao_Paulo)
-- Criado via CLI (API nova usa new_settings para update):
--
--   databricks queries create --json '{"query":{"display_name":"refresh_pib_gold_sql", ...}}'
--   databricks jobs create --json '{"name":"refresh_pib_gold","tasks":[{"task_key":"refresh_gold",
--     "sql_task":{"warehouse_id":"fc1a72f0eac7f487","query":{"query_id":"b471d3b9-..."}}}]}'
--   databricks jobs update --json '{"job_id":738814148801284,"new_settings":{"schedule":{
--     "quartz_cron_expression":"0 0 3 ? * MON","timezone_id":"America/Sao_Paulo","pause_status":"PAUSED"}}}'
--   databricks jobs run-now 738814148801284
--
-- Obs: schedule em PAUSED por padrão para não consumir DUs sem necessidade.
-- SQL executado pelo job (query salva "refresh_pib_gold_sql"):

CREATE OR REPLACE TABLE workspace.pib.pib_ouro_municipios AS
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
