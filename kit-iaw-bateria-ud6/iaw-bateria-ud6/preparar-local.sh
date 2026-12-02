#!/usr/bin/env bash
# Genera los archivos privados de la batería, fuera de Git.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
clave=""
if [[ -f servidor/inventario.env ]]; then
    clave=$(sed -n 's/^DB_PASS=//p' servidor/inventario.env | head -n1)
fi
if [[ ! "$clave" =~ ^[a-fA-F0-9]{32,}$ ]]; then
    clave=$(openssl rand -hex 24)
fi
printf 'DB_HOST=db\nDB_NAME=inventario\nDB_USER=inv_web\nDB_PASS=%s\n' "$clave" > servidor/inventario.env
# El PHP del contenedor necesita leer este fichero. Solo entorno de laboratorio.
chmod 644 servidor/inventario.env
sed "s/__DB_PASS__/$clave/g" sql/bloque1.sql.example > sql/bloque1.sql
echo "Configuración local preparada. Ejecuta ./bateria.sh arrancar y ./bateria.sh sql."
