#!/usr/bin/env bash
# Prueba qué partes del móvil de pruebas se pueden leer ahora mismo. Con el móvil reiniciado y sin desbloquear,
# lo cifrado con tu PIN sale con nombres sin sentido; lo que el sistema necesita antes de que lo metas, no.
#   ./estado.sh
set -u
export ANDROID_SERIAL=emulator-5554
R=$'\033[1;31m' V=$'\033[32m' G=$'\033[90m' F=$'\033[0m'
W=$(( $(tput cols 2>/dev/null || echo 88) - 40 )); [ "$W" -gt 28 ] && W=28
sh() { adb shell "$@" 2>/dev/null | tr -d '\r' 2>/dev/null; }
case "$(sh dumpsys user | grep -m1 -o 'RUNNING_[A-Z]*')" in
  RUNNING_LOCKED) echo "▸ móvil reiniciado y ${R}sin desbloquear${F}" ;;
  *) echo "▸ móvil ${V}desbloqueado${F} desde que arrancó" ;;
esac
carpeta() { # nombre, ruta, fichero que debería verse
  if sh ls "$2" | grep -qx "$3"; then n=$(sh ls "$2" | wc -l); if [ "$W" -lt 20 ]; then d="$n carpetas"; else d="$3 y $((n - 1)) más"; fi; printf '  %-22s %slegible%s    %s\n' "$1" "$R" "$F" "$d"
  else printf '  %-22s %scifrado%s    %s%s%s\n' "$1" "$V" "$F" "$G" "$(sh ls "$2" | head -1 | cut -c1-$W)…" "$F"; fi
}
carpeta "fotos" /data/media/0 Pictures
carpeta "datos de las apps" /data/data com.android.camera2
carpeta "capturas del sistema" /data/system_ce/0 snapshots
t=$(mktemp -d); adb pull /data/misc/apexdata/com.android.wifi/WifiConfigStore.xml "$t/redes.xml" >/dev/null 2>&1
adb pull /data/user_de/0/com.android.providers.telephony/databases/mmssms.db "$t/sms.db" >/dev/null 2>&1
printf '  %-22s %slegible%s    %s redes, %s con clave\n' "redes guardadas" "$R" "$F" "$(grep -c '<WifiConfiguration>' "$t/redes.xml")" "$(grep -c '<string name="PreSharedKey"' "$t/redes.xml")"
printf '  %-22s %slegible%s    %s\n' "mensajes recibidos" "$R" "$F" "$(sqlite3 "$t/sms.db" "select count(*) || ' con su texto' from raw where message_body is not null")"
rm -rf "$t"
