#!/bin/sh
set -eu
: "${PGDATA:?missing PGDATA}"
: "${REPLICATION_PASSWORD:?missing REPLICATION_PASSWORD}"
: "${REPLICA_NAME:?missing REPLICA_NAME}"

# This file is in the replica's own persistent volume, outside PGDATA.
PASSFILE=/var/lib/postgresql/.pgpass
umask 077
printf 'postgres-01:5432:replication:replicator:%s\n' "$REPLICATION_PASSWORD" > "$PASSFILE"
chmod 600 "$PASSFILE"

if [ ! -s "$PGDATA/PG_VERSION" ]; then
  mkdir -p "$PGDATA"
  # Never overwrite a partially initialized or unrelated data directory.
  if [ -n "$(ls -A "$PGDATA")" ]; then
    echo "ERROR: PGDATA is not empty but lacks PG_VERSION; inspect the replica volume." >&2
    exit 1
  fi
  echo "[$REPLICA_NAME] Copying primary with pg_basebackup..."
  pg_basebackup \
    -d "host=postgres-01 port=5432 user=replicator application_name=$REPLICA_NAME passfile=$PASSFILE" \
    -D "$PGDATA" -Fp -Xs -P -R
fi

echo "[$REPLICA_NAME] Starting PostgreSQL standby"
exec postgres -D "$PGDATA" \
  -c config_file=/etc/postgresql/postgresql.conf \
  -c hba_file=/etc/postgresql/pg_hba.conf
