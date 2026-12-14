#!/usr/bin/env bash
# Prueba qué se saca del móvil de pruebas según el acceso que tengas. Sin la parte de pago de las herramientas
# forenses, cualquiera con el móvil desbloqueado y la depuración USB sacaría lo de la izquierda. Lo de la derecha
# pide acceso de administrador (root), que en un móvil real es el fallo que venden Cellebrite y compañía.
#   ./niveles.sh
export ANDROID_SERIAL=emulator-5554
V=$'\033[32m' R=$'\033[1;31m' G=$'\033[90m' F=$'\033[0m'
root=$([ "$(adb shell id -u | tr -d '\r')" = 0 ] && echo si || echo no)
echo "▸ acceso de administrador (root): ${root/si/${R}sí${F}}"; echo
linea() { printf '  %-30s %s\n' "$1" "$2"; }
cuenta() { adb shell "$1" 2>/dev/null | grep -c "$2"; }
echo "Solo con adb, sin root (cualquiera con el móvil desbloqueado):"
linea "mensajes" "${V}$(cuenta 'content query --uri content://sms --projection _id' _id) SMS${F}"
linea "contactos" "${V}$(adb shell content query --uri content://com.android.contacts/data/phones --projection display_name 2>/dev/null | grep -c display_name) contactos${F}"
linea "fotos de la galería" "${V}$(adb shell ls /sdcard/Pictures 2>/dev/null | grep -c jpg) foto(s)${F}"
linea "qué redes (sin la clave)" "${V}$(adb shell cmd wifi list-networks 2>/dev/null | grep -cE 'open$|psk$') redes${F}"
echo
echo "Hace falta acceso de administrador:"
probar() { adb shell "ls $1" >/dev/null 2>&1 && echo "${V}sale${F}" || echo "${R}bloqueado sin root${F}"; }
linea "las claves de las redes" "$(probar /data/misc/apexdata/com.android.wifi/WifiConfigStore.xml)"
linea "el SMS borrado (tabla raw)" "$(probar /data/user_de/0/com.android.providers.telephony)"
linea "las capturas del sistema" "$(probar /data/system_ce/0/snapshots)"
linea "los datos de cada app" "$(probar /data/data/com.google.android.apps.messaging)"
