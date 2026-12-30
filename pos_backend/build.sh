#!/usr/bin/env bash
# Script de compilación para Render: instala dependencias, estáticos y migraciones.
set -euo pipefail

pip install -r requirements/prod.txt
python manage.py collectstatic --no-input
python manage.py migrate --no-input
