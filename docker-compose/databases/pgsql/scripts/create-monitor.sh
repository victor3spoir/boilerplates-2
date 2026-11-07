#!/bin/sh
set -eu

: "${PW_MONITOR_PASSWORD:?PW_MONITOR_PASSWORD is required}"

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  -v monitor_password="$PW_MONITOR_PASSWORD" <<'SQL'

SELECT format(
  'CREATE ROLE pgwatch_monitor WITH LOGIN PASSWORD %L',
  :'monitor_password'
)
WHERE NOT EXISTS (
  SELECT 1 FROM pg_roles WHERE rolname = 'pgwatch_monitor'
)
\gexec

GRANT pg_monitor TO pgwatch_monitor;

SQL