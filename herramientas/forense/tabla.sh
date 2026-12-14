#!/usr/bin/env bash
# Enseña lo que hay ahora mismo en la tabla interna `raw` del móvil de pruebas (los SMS recibidos que el sistema
# guarda para detectar duplicados) y cuánto hace que llegó cada uno.
#   ./tabla.sh
export ANDROID_SERIAL=emulator-5554
t=$(mktemp); adb pull /data/user_de/0/com.android.providers.telephony/databases/mmssms.db "$t" >/dev/null 2>&1
n=$(( $(tput cols 2>/dev/null || echo 88) - 30 ))
echo "▸ tabla raw a las $(date +%H:%M): $(sqlite3 "$t" 'select count(*) from raw') mensajes"
sqlite3 -separator '  ' "$t" "select '  ' || strftime('%H:%M', date/1000, 'unixepoch', 'localtime'), printf('hace %3d min', (strftime('%s','now') - date/1000)/60), substr(message_body, 1, $n) from raw order by date"
rm -f "$t"
