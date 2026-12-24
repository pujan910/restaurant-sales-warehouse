#!/usr/bin/env bash
# Build the warehouse and save each query's result. Usage: SA_PASSWORD='...' scripts/run_all.sh
set -euo pipefail
cd "$(dirname "$0")/.."
sql() { docker compose exec -T db /opt/mssql-tools18/bin/sqlcmd -C -b -I -S localhost -U sa -P "$SA_PASSWORD" "$@"; }

docker compose up -d
until sql -Q "SELECT 1" >/dev/null 2>&1; do sleep 2; done
sql -i /schema/01_create_tables.sql
sql -i /schema/02_load_data.sql
mkdir -p results
for q in queries/*.sql; do
    name=$(basename "$q" .sql)
    sql -d RestaurantOLAP -s, -W -i "/queries/$name.sql" | grep -v -e '^-*\(,-*\)*$' -e 'rows affected' > "results/$name.csv"
    echo "saved results/$name.csv"
done
