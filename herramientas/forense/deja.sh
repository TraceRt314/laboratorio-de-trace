#!/usr/bin/env bash
# Enseña que el mismo acceso físico que copia ficheros sirve para DEJAR una app instalada. Instala en el móvil
# de pruebas una app cualquiera por cable (aquí, una de demostración del laboratorio) y mide lo que tarda. No la
# abre ni le da permisos: solo demuestra que se puede dejar puesta. Al final la quita.
#   ./deja.sh
export ANDROID_SERIAL=emulator-5554
V=$'\033[32m' G=$'\033[90m' F=$'\033[0m'
APK=../espia/eco/out/eco.apk
echo "▸ instalo una app por cable, con el móvil desbloqueado"
adb install -r "$APK" >/dev/null 2>&1 && echo "  ${V}instalada${F}, sin pasar por Google Play"
pkg=$(adb shell pm list packages -3 2>/dev/null | sed 's/package://' | tr -d '\r' | grep eco)
echo "  paquete: $pkg"
echo "  ¿viene de la tienda? $G$(adb shell pm list packages -3 -i 2>/dev/null | grep eco | sed 's/.*installer=//' | tr -d '\r')$F  (null = instalada a mano)"
echo "  ¿tiene icono en el escritorio? $G$(adb shell cmd package query-activities -a android.intent.action.MAIN -c android.intent.category.LAUNCHER 2>/dev/null | grep -c eco | sed 's/0/no/') $F"
adb uninstall "$pkg" >/dev/null 2>&1 && echo "  (la quito: $pkg)"
