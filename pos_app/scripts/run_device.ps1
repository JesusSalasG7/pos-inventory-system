# Ejecuta la app en un teléfono Android físico (Windows).
#
#   scripts\run_device.ps1                USB: redirige el puerto con adb reverse
#   scripts\run_device.ps1 wifi           Wi-Fi: detecta la IP del PC en la red del teléfono
#   scripts\run_device.ps1 192.168.1.50   Wi-Fi: usa la IP indicada
#
# Los argumentos a partir del segundo se pasan tal cual a `flutter run`.
param(
    [string]$LanIp = "",
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$FlutterArgs
)

$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
$Port = if ($env:API_PORT) { $env:API_PORT } else { "8000" }

if ($LanIp -eq "wifi") {
    # Se deduce de la ruta hacia el teléfono y no de la ruta por defecto, que con una VPN
    # apunta a otra interfaz.
    $PhoneAddr = adb shell ip -4 -o addr show wlan0
    if (-not ("$PhoneAddr" -match 'inet (\d+\.\d+\.\d+\.\d+)')) {
        throw "No se pudo leer la IP Wi-Fi del teléfono. ¿Está conectado por adb y con el Wi-Fi activo?"
    }
    $PhoneIp = $Matches[1]
    $Route = Find-NetRoute -RemoteIPAddress $PhoneIp
    $NextHop = ($Route | Where-Object { $_.NextHop } | Select-Object -First 1).NextHop
    if ($NextHop -and $NextHop -ne "0.0.0.0") {
        throw "El teléfono (${PhoneIp}) no está en la misma red que el PC."
    }
    $LanIp = ($Route | Where-Object { $_.IPAddress } | Select-Object -First 1).IPAddress
    if (-not $LanIp) { throw "No se pudo detectar la IP del PC. Indícala a mano." }
    Write-Host "IP del PC detectada: ${LanIp}"
}

if ($LanIp) {
    $ApiBaseUrl = "http://${LanIp}:${Port}"
    Write-Host "Modo Wi-Fi: el backend debe correr con 'runserver 0.0.0.0:${Port}'"
} else {
    adb reverse "tcp:${Port}" "tcp:${Port}"
    if ($LASTEXITCODE -ne 0) { throw "adb reverse falló. ¿Está el teléfono conectado y autorizado?" }
    $ApiBaseUrl = "http://localhost:${Port}"
    Write-Host "Modo USB: adb reverse activo en el puerto ${Port}"
}

Write-Host "API_BASE_URL=${ApiBaseUrl}"
flutter run "--dart-define=API_BASE_URL=${ApiBaseUrl}" @FlutterArgs
