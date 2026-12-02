#!/usr/bin/env bash
# Ejecutar antes de arrancar la batería. Conserva una clave válida existente.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
if [[ -f config/polideportivo.env ]] && grep -Eq '^SECRET_KEY=[A-Za-z0-9_-]{32,}$' config/polideportivo.env; then
    sed -i 's/^FLASK_DEBUG=.*/FLASK_DEBUG=0/' config/polideportivo.env
else
    printf 'SECRET_KEY=%s\nFLASK_DEBUG=0\n' "$(openssl rand -hex 32)" > config/polideportivo.env
fi
echo "Configuración local preparada."
