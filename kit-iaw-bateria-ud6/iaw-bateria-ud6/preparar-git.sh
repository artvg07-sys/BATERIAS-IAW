#!/usr/bin/env bash
# Ejecutar desde el host tras arrancar. Crea el repositorio local del bloque 5.
set -euo pipefail
cd "$(dirname "$0")"
docker compose exec -T admin sh -eu -c '
cd /srv/servidor
if [ ! -d .git ]; then
    git init
    git config user.name "Alumno IAW"
    git config user.email "alumno@example.invalid"
    git add .gitignore nginx/inventario.conf copia.sh inventario.env.example
    git commit -m "Configuracion inicial del inventario"
    printf "\n# Cambio temporal de practica\n" >> nginx/inventario.conf
    git add nginx/inventario.conf
    git commit -m "Cambio de prueba en Nginx"
    git revert --no-edit HEAD
else
    echo "Ya existe servidor/.git; no se modifica su historial."
fi
'
