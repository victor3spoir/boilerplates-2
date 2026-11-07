#!/bin/sh
set -eu

: "${REPLICATION_PASSWORD:?missing REPLICATION_PASSWORD}"

psql \
  --username "$POSTGRES_USER" \
  --dbname postgres \
  --set ON_ERROR_STOP=1 \
  --set "replication_password=$REPLICATION_PASSWORD" <<'SQL'

-- Create the role if it doesn't exist
SELECT format(
    'CREATE ROLE replicator LOGIN REPLICATION PASSWORD %L',
    :'replication_password'
)
WHERE NOT EXISTS (
    SELECT 1 FROM pg_roles
    WHERE rolname = 'replicator'
)
\gexec

-- Ensure existing role uses the configured password
SELECT format(
    'ALTER ROLE replicator WITH LOGIN REPLICATION PASSWORD %L',
    :'replication_password'
)
\gexec

SQL
