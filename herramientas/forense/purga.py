#!/usr/bin/env python3
"""Enseña que la copia que el sistema guarda de los SMS recibidos no es para siempre. Compara la tabla raw tal
como estaba en el volcado de las 12:35 (cuatro mensajes, con el borrado, ya de más de una hora) con la tabla de
ahora, después de que llegara un SMS nuevo. Android limpia las copias de más de una hora la próxima vez que toca
esa tabla, por ejemplo cuando llega otro mensaje.
  ./purga.py
"""
import sqlite3, subprocess, time
from pathlib import Path

ROJO, VERDE, GRIS, FIN = "\033[1;31m", "\033[32m", "\033[90m", "\033[0m"
AQ = Path(__file__).parent


def pinta(titulo, filas, color):
    print(f"▸ {titulo}: {color}{len(filas)}{FIN} en la tabla raw")
    for d, b in filas:
        print(f"  {time.strftime('%H:%M', time.localtime(d/1000))}  {b[:52]}")


antes = sqlite3.connect(AQ / "raw-antes.db").execute("select date, message_body from raw order by date").fetchall()
pinta("Lo que había en el volcado, con el borrado dentro", antes, ROJO)
print()
import os
os.environ["ANDROID_SERIAL"] = "emulator-5554"
subprocess.run(["bash", "-c", "adb pull /data/user_de/0/com.android.providers.telephony/databases/mmssms.db /tmp/raw-now.db >/dev/null 2>&1"])
ahora = sqlite3.connect("/tmp/raw-now.db").execute("select date, message_body from raw order by date").fetchall()
pinta("Ahora, pasada 1 h y tras un SMS nuevo", ahora, VERDE)
