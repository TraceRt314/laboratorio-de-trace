#!/usr/bin/env python3
"""Llama al teléfono de juguete (telefono.c). Todo se queda en 127.0.0.1.

  ./llamar.py Ana         una llamada normal
  ./llamar.py --trampa    el nombre dice medir 40 bytes: 32 de relleno y, detrás, la dirección de `contestar`
"""
import socket, struct, subprocess, sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent


def direccion(funcion, binario):
    for linea in subprocess.run(["nm", str(AQUI / binario)], capture_output=True, text=True, check=True).stdout.splitlines():
        if linea.endswith(f" T {funcion}"):
            return int(linea.split()[0], 16)
    sys.exit(f"no encuentro {funcion} en {binario}")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    if sys.argv[1] == "--trampa":
        nombre = b"A" * 32 + struct.pack("<Q", direccion("contestar", "telefono"))
        print(f"enviada · el nombre dice medir {len(nombre)} bytes, caben 31", flush=True)
    else:
        nombre = sys.argv[1].encode() + b"\0"
        print(f"enviada · el nombre mide {len(nombre) - 1} bytes", flush=True)
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(6)
    s.sendto(struct.pack("<H", len(nombre)) + nombre, ("127.0.0.1", 5060))
    try:
        s.recvfrom(16)  # el teléfono avisa cuando deja de sonar
    except socket.timeout:
        print("el teléfono no responde")


if __name__ == "__main__":
    main()
