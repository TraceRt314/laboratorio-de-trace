#!/usr/bin/env python3
"""Mira lo que hay en ./volcado (lo que dejó vuelca.sh) con herramientas corrientes: sqlite3, exiv2 y poco más.
Todo lo que sale es de un móvil de pruebas con datos inventados (contactos, mensajes, redes y una foto hecha
con la cámara del emulador en una plaza pública).

  ./mira.py mensajes | fotos | redes | capturas | uso
"""
import re, shutil, sqlite3, subprocess, sys, time
import xml.etree.ElementTree as ET
from pathlib import Path

V = Path(__file__).parent / "volcado"
ANCHO = shutil.get_terminal_size().columns
ROJO, VERDE, GRIS, FIN = "\033[1;31m", "\033[32m", "\033[90m", "\033[0m"
hora = lambda ms: time.strftime("%H:%M", time.localtime(ms / 1000))


def corta(texto, n):
    return texto if len(texto) <= n else texto[: n - 1] + "…"


def mensajes():
    nombres = dict(sqlite3.connect(V / "contactos.db").execute(
        "select d.data1, r.display_name from data d join raw_contacts r on r._id = d.raw_contact_id where d.mimetype_id = (select _id from mimetypes where mimetype like '%phone_v2')"))
    quien = lambda n: nombres.get(n, n)
    app = sqlite3.connect(V / "mensajes.db").execute("select date, address, type, body from sms order by date").fetchall()
    print(f"▸ En la app de mensajes: {len(app)} mensajes")
    for d, a, t, b in app:
        print(f"  {hora(d)}  {'yo → ' + quien(a) if t == 2 else quien(a):<16} {corta(b, ANCHO - 28)}")
    visibles = {b for *_, b in app}
    sis = sqlite3.connect(V / "mensajes-sistema.db").execute("select date, address, message_body from raw order by date").fetchall()
    print(f"\n▸ En la tabla raw del sistema: {len(sis)} recibidos")
    for d, a, b in sis:
        if b in visibles:
            print(f"  {GRIS}{hora(d)}  {quien(a):<16} {corta(b, ANCHO - 28)}{FIN}")
        else:
            print(f"  {hora(d)}  {quien(a):<16} {ROJO}← borrado en la app{FIN}\n  {ROJO}{b}{FIN}")


def gps(f):
    out = subprocess.run(["exiv2", "-g", "GPSInfo", "-Pkv", str(f)], capture_output=True, text=True).stdout
    d = dict(l.split(None, 1) for l in out.splitlines() if " " in l)
    def dec(k):
        g, m, s = (int(a) / int(b) for a, b in (x.split("/") for x in d[f"Exif.GPSInfo.{k}"].split()))
        return (g + m / 60 + s / 3600) * (-1 if d[f"Exif.GPSInfo.{k}Ref"].strip() in "SW" else 1)
    return (dec("GPSLatitude"), dec("GPSLongitude")) if "Exif.GPSInfo.GPSLatitude" in d else None


def fotos():
    print("▸ Carpeta de fotos, con los ficheros ocultos")
    for f in sorted(p for p in (V / "fotos").iterdir() if p.is_file()):
        m = re.match(r"\.trashed-(\d+)-(.*)", f.name)
        print(f"\n  {ROJO if m else ''}{f.name}{FIN}")
        if m:
            print(f"    en la papelera: el sistema la borra el {time.strftime('%d-%m-%Y', time.localtime(int(m.group(1))))}")
        g = gps(f)
        print(f"    hecha en {VERDE}{g[0]:.4f}, {g[1]:.4f}{FIN}" if g else "    sin coordenadas")


def redes():
    print("▸ Redes guardadas en el móvil")
    for n in ET.parse(V / "redes.xml").getroot().iter("WifiConfiguration"):
        campo = lambda k: next((e for e in n if e.get("name") == k), None)
        ssid = campo("SSID").text.strip(chr(34))
        if ssid == "AndroidWifi":  # la red virtual que trae el emulador, no una de mentira que yo pusiera
            print(f"  {ssid:<26} {GRIS}(del propio emulador){FIN}")
            continue
        clave = campo("PreSharedKey")
        clave = f"clave {ROJO}{clave.text.strip(chr(34))}{FIN}" if clave is not None and clave.text else f"{GRIS}abierta{FIN}"
        print(f"  {ssid:<26} {clave}")


def capturas():
    print("▸ Capturas de la última pantalla de cada app")
    for f in sorted((V / "capturas").glob("[0-9]*.jpg")):
        if "_reduced" in f.name:
            continue
        tarea = V / "tareas" / f"{f.stem}_task.xml"
        m = re.search(rb"real_activity..([\w.]+)/", tarea.read_bytes(), re.S) if tarea.exists() else None  # XML binario de Android
        pkg = m.group(1).decode() if m else "?"
        w, h = subprocess.run(["identify", "-format", "%w %h", str(f)], capture_output=True, text=True).stdout.split()
        print(f"  {f.name:<7} {APPS.get(pkg) or pkg:<10} {w}×{h} px  guardada a las {time.strftime('%H:%M', time.localtime(f.stat().st_mtime))}")


APPS = {"com.google.android.apps.messaging": "Mensajes", "com.android.camera2": "Cámara", "com.google.android.apps.photos": "Fotos",
        "com.android.chrome": "Chrome", "com.android.settings": "Ajustes", "com.google.android.apps.nexuslauncher": None, "com.google.android.permissioncontroller": None}


def uso():
    print("▸ Qué app estuvo en pantalla y a qué hora")
    ult = None
    for h, p, c in re.findall(r'time="[\d-]+ ([\d:]+)" type=ACTIVITY_RESUMED package=(\S+) class=(\S+)', (V / "uso.txt").read_text(errors="replace")):
        if "FallbackHome" in c:  # la pantalla de arranque del sistema, no un uso
            continue
        app = APPS.get(p, p)
        if app and app != ult:
            print(f"  {h}  {app}")
        ult = app or ult


if __name__ == "__main__":
    {"mensajes": mensajes, "fotos": fotos, "redes": redes, "capturas": capturas, "uso": uso}.get(sys.argv[1] if len(sys.argv) > 1 else "", lambda: print(__doc__))()
