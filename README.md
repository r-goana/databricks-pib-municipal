# databricks-pib-municipal

Pipeline de dados públicos brasileiros (IBGE) no **Databricks Free**, cobrindo o
ciclo completo: ingestão, arquitetura medalhão, Delta Lake, análise, automação
e governança. Projeto de aprendizado de ponta a ponta.

## Arquitetura

```
API SIDRA (IBGE) ──> data/*.csv (local)
                       │ databricks fs cp
                       ▼
              Volume: /Volumes/workspace/pib/raw/
                       │ read_files (SQL)
                       ▼
        ┌──────────────┴──────────────┐
        │ BRONZE (cru)                │
        │  pib_bronze                 │
        │  populacao_bronze           │
        └──────────────┬──────────────┘
                       │ limpeza/tipagem (try_cast)
                       ▼
        ┌──────────────┴──────────────┐
        │ SILVER (fonte da verdade)   │
        │  pib_silver                 │
        │  populacao_silver           │
        └──────────────┬──────────────┘
                       │ pivot + join
                       ▼
        ┌──────────────┴──────────────┐
        │ GOLD (análise/BI)           │
        │  pib_ouro_municipios        │
        │  pib_per_capita_ouro        │
        └─────────────────────────────┘
```

**Dados:** PIB municipal e VAB por setor 2010–2021 (SIDRA tabela 5938) e
população residente estimada 2011–2021 (tabela 6579). ~267 mil + ~61 mil linhas.

## O que cada módulo ensina

| Módulo | Tema | Arquivo |
|---|---|---|
| 0 | Setup CLI + ingestão CSV → Delta | `scripts/ingestao.sql` |
| 1 | Delta Lake: `DESCRIBE HISTORY`, time travel, `RESTORE`, `MERGE`, `OPTIMIZE`, `VACUUM` | `scripts/modulo1_delta_lake.sql` |
| 2 | Medalhão bronze/silver/gold | `scripts/modulo2_medallion.sql` |
| 3 | Segunda fonte + join (PIB per capita) | `scripts/modulo3_populacao_join.sql` |
| 4 | Notebook SQL no workspace | `notebooks/analise_pib_municipal.sql` |
| 5 | AI/BI Dashboard (queries salvas) | UI |
| 6 | Documentação do catálogo (ai_* indisponível no Free) | `scripts/modulo6_documentacao.sql` |
| 7 | Governança: tags, GRANT, lineage | `scripts/modulo7_governanca.sql` |
| 8 | Lakeflow Jobs (agendamento) | `scripts/modulo8_lakeflow_jobs.sql` |
| 9 | Genie (chat em linguagem natural) | UI |

## Reprodução

```bash
# 0. Pré-requisitos: conta Databricks Free + PAT; Python 3; Databricks CLI

# 1. Dados (sem chave)
bash scripts/download_dados.sh

# 2. Autenticar e subir para o volume
databricks auth login --host https://SEU-WORKSPACE.cloud.databricks.com
databricks schemas create pib workspace
databricks volumes create workspace pib raw MANAGED
databricks fs cp data/pib_municipios.csv dbfs:/Volumes/workspace/pib/raw/
databricks fs cp data/populacao_municipios.csv dbfs:/Volumes/workspace/pib/raw/

# 3. Ingestão medalhão (SQL)
python3 -m venv .venv && .venv/bin/pip install databricks-sdk
cp .env.example .env   # preencher host e token
.venv/bin/python scripts/run_sql.py @scripts/ingestao.sql
.venv/bin/python scripts/run_sql.py @scripts/modulo3_populacao_join.sql

# 4. Análises
.venv/bin/python scripts/run_sql.py @scripts/analises.sql
```

## Limites do plano Free (aprendizados)

- Sem `ai_query`/`ai_comment_on` (Foundation Model APIs são pagas)
- Sem `information_schema.table_lineage` (lineage só no UI)
- Grupos não sincronizados no metastore (GRANT apenas por usuário)
- Catalog novo via CLI: não suporta Default Storage → usar catalog `workspace`
- CLI v1.14 não executa SQL → Python SDK (`run_sql.py`)
- Jobs: API nova usa `new_settings` no update; schedule fica no nível do job

## Custo

~200 DUs/mês no Free. Este projeto consumiu < 1 DU (12 queries, 36,8s de
execução total). Warehouse 2X-Small com auto-stop de 10 min; sem cartão
vinculado — ao esgotar, o serverless apenas pausa.
