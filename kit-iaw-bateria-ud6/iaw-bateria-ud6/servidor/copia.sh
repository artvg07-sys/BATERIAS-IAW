#!/bin/sh
# UD6 bloque 4: copia coherente, con fecha, y retención.
set -eu
. /srv/servidor/inventario.env
FECHA=$(date +%Y%m%d-%H%M%S)
DESTINO="/copias/inventario-$FECHA.sql"
TEMP="$DESTINO.tmp"
umask 077
trap 'rm -f "$TEMP"' EXIT HUP INT TERM
mysqldump --single-transaction --no-tablespaces -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" > "$TEMP"
mv "$TEMP" "$DESTINO"
find /copias -type f -name 'inventario-*.sql' -mtime +7 -delete
echo "Copia hecha: $DESTINO"
