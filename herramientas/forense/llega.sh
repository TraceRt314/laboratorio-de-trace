#!/usr/bin/env bash
# Hace que al móvil de pruebas le llegue un SMS nuevo (lo manda la consola del emulador, no sale a ninguna red).
#   ./llega.sh "texto"
export ANDROID_SERIAL=emulator-5554
adb emu sms send 5550102 "$1" >/dev/null && echo "▸ SMS nuevo entregado al móvil de pruebas" && sleep 3
