#!/usr/bin/env python3
import os
import sys
import time

from databricks.sdk import WorkspaceClient

ENV_PATH = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), ".env")

WAREHOUSE_ID = "fc1a72f0eac7f487"
MAX_ROWS = 20


def load_env(path):
    env = {}
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, _, value = line.partition("=")
            env[key.strip()] = value.strip()
    return env


def main():
    if len(sys.argv) < 2:
        print("Uso: run_sql.py '<SQL>' | @arquivo.sql", file=sys.stderr)
        sys.exit(1)

    sql = sys.argv[1]
    if sql.startswith("@"):
        with open(sql[1:]) as f:
            sql = f.read()

    cfg = load_env(ENV_PATH)
    w = WorkspaceClient(host=cfg["DATABRICKS_HOST"], token=cfg["DATABRICKS_TOKEN"])

    resp = w.statement_execution.execute_statement(
        warehouse_id=WAREHOUSE_ID,
        statement=sql,
        wait_timeout="50s",
    )

    deadline = time.time() + 300
    while resp.status.state.value in ("PENDING", "RUNNING") and time.time() < deadline:
        time.sleep(10)
        resp = w.statement_execution.get_statement(resp.statement_id)

    status = resp.status.state.value
    print(f"[status: {status}]")
    if status != "SUCCEEDED":
        if hasattr(resp.status, "error"):
            print(resp.status.error.message)
        sys.exit(1)

    if not resp.result:
        print("(sem resultado)")
        return

    if resp.manifest and resp.manifest.schema:
        cols = [c.name for c in resp.manifest.schema.columns]
        print(" | ".join(cols))
        print("-" * 60)

    data = getattr(resp.result, "data_array", None)
    if data is None and resp.result is not None:
        data = getattr(resp.result, "data_typed_rows", None)
    if not data:
        print(f"linhas afetadas: {getattr(resp.result, 'row_count', 0) if resp.result else 0}")
        return

    count = 0
    for row in data:
        print(" | ".join("" if v is None else str(v) for v in row))
        count += 1
        if count >= MAX_ROWS:
            remaining = int(resp.result.row_count or 0) - count
            if remaining > 0:
                print(f"... ({remaining} linhas omitidas, LIMIT de exibição = {MAX_ROWS})")
            break
    print(f"total de linhas: {resp.result.row_count}")


if __name__ == "__main__":
    main()
