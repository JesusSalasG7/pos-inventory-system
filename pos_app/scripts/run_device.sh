#!/usr/bin/env bash
# Ejecuta la app en un teléfono Android físico.
#
#   scripts/run_device.sh              USB: redirige el puerto con adb reverse
#   scripts/run_device.sh wifi         Wi-Fi: detecta la IP del PC en la red del teléfono
#   scripts/run_device.sh 192.168.1.50 Wi-Fi: usa la IP indicada
#
# Los argumentos a partir del segundo se pasan tal cual a `flutter run`.
set -euo pipefail

cd "$(dirname "$0")/.."
PORT="${API_PORT:-8000}"
LAN_IP="${1:-}"

# IP del PC en la red Wi-Fi del teléfono. Se deduce de la ruta hacia el teléfono y no de la
# ruta por defecto, que con una VPN o con Docker apunta a otra interfaz.
detect_lan_ip() {
  local phone_ip route lan_ip
  phone_ip="$(adb shell ip -4 -o addr show wlan0 2>/dev/null | tr -d '\r' |
    awk '{print $4}' | cut -d/ -f1 | head -n1)" || true
  if [[ -z "$phone_ip" ]]; then
    echo "No se pudo leer la IP Wi-Fi del teléfono. ¿Está conectado por adb y con el Wi-Fi activo?" >&2
    return 1
  fi

  if command -v ip >/dev/null 2>&1; then
    route="$(ip -4 route get "$phone_ip")"
    if [[ "$route" == *" via "* ]]; then
      echo "El teléfono (${phone_ip}) no está en la misma red que el PC." >&2
      return 1
    fi
    lan_ip="$(sed -n 's/.* src \([0-9.]*\).*/\1/p' <<<"$route" | head -n1)"
  else
    # macOS: no tiene `ip`.
    lan_ip="$(ipconfig getifaddr "$(route -n get "$phone_ip" | awk '/interface:/ {print $2}')")"
  fi

  if [[ -z "$lan_ip" ]]; then
    echo "No se pudo detectar la IP del PC. Indícala a mano: scripts/run_device.sh <ip>" >&2
    return 1
  fi
  echo "$lan_ip"
}

if [[ "$LAN_IP" == "wifi" ]]; then
  LAN_IP="$(detect_lan_ip)"
  echo "IP del PC detectada: ${LAN_IP}"
fi

if [[ -n "$LAN_IP" ]]; then
  shift
  API_BASE_URL="http://${LAN_IP}:${PORT}"
  echo "Modo Wi-Fi: el backend debe correr con 'runserver 0.0.0.0:${PORT}'"
else
  adb reverse "tcp:${PORT}" "tcp:${PORT}"
  API_BASE_URL="http://localhost:${PORT}"
  echo "Modo USB: adb reverse activo en el puerto ${PORT}"
fi

echo "API_BASE_URL=${API_BASE_URL}"
exec flutter run --dart-define="API_BASE_URL=${API_BASE_URL}" "$@"
