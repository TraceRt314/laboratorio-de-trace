#!/usr/bin/env bash
# Mete el PIN en la pantalla de bloqueo del móvil de pruebas, como haría su dueño.
#   ./desbloquea.sh 2580
export ANDROID_SERIAL=emulator-5554
adb shell input keyevent 82; sleep 1; adb shell input text "$1"; adb shell input keyevent 66
for i in 1 2 3 4 5 6 7 8 9 10; do adb shell dumpsys user | grep -q RUNNING_UNLOCKED && break; sleep 1; done
adb shell dumpsys user | grep -q RUNNING_UNLOCKED && echo "▸ PIN correcto: el móvil ya tiene las claves en memoria" || echo "▸ sigue bloqueado"
