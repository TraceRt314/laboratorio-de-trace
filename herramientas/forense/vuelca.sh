#!/usr/bin/env bash
# Copia del móvil de pruebas (un emulador de Android con root) los ficheros que mira un volcado forense
# de sistema de archivos y los deja en ./volcado. Solo lee. Se niega a tocar nada que no sea el emulador.
#   ./vuelca.sh
set -euo pipefail
export ANDROID_SERIAL=emulator-5554
adb get-state >/dev/null 2>&1 || { echo "el emulador de pruebas no está encendido"; exit 1; }
[ "$(adb shell id -u | tr -d '\r')" = 0 ] || { echo "hace falta root (adb root) y un móvil real no lo da"; exit 1; }
cd "$(dirname "$0")"; rm -rf volcado; mkdir -p volcado/fotos volcado/capturas volcado/tareas
N=$(( $(tput cols 2>/dev/null || echo 88) - 10 ))
linea() { local r="$1"; [ ${#r} -gt "$N" ] && r="…${r: -$((N - 1))}"; printf "  %-${N}s %s\n" "$r" "$2"; }
trae() { adb pull -a "$1" "volcado/$2" >/dev/null 2>&1 && linea "${1%/.}" "$(du -sh "volcado/$2" | cut -f1)"; }
echo "▸ copiando del móvil de pruebas"
trae /data/data/com.android.providers.telephony/databases/mmssms.db mensajes.db
trae /data/user_de/0/com.android.providers.telephony/databases/mmssms.db mensajes-sistema.db
trae /data/data/com.android.providers.contacts/databases/contacts2.db contactos.db
trae /data/misc/apexdata/com.android.wifi/WifiConfigStore.xml redes.xml
trae /data/media/0/Pictures/. fotos
trae /data/system_ce/0/snapshots/. capturas
trae /data/system_ce/0/recent_tasks/. tareas
trae /data/system_ce/0/usagestats/. usagestats
adb shell dumpsys usagestats > volcado/uso.txt
linea "registro de uso de apps (dumpsys usagestats)" "$(du -sh volcado/uso.txt | cut -f1)"
echo "▸ hecho: $(find volcado -type f | wc -l) ficheros en ./volcado"
