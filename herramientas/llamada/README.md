# Teléfono de juguete

Código del episodio 009 de El Laboratorio de Trace. `telefono.c` es un programa de unas cincuenta líneas que recibe «llamadas» por UDP en 127.0.0.1:5060 y se fía de la longitud que declara cada paquete. `llamar.py` le manda una llamada normal o una con un nombre más largo de lo que cabe, que pisa el puntero de lo que el teléfono hace cuando deja de sonar. Es el desbordamiento de manual, la misma clase de fallo que el CVE-2019-3568 de WhatsApp, sobre un programa propio.

Todo se queda en 127.0.0.1. Este código no sirve contra ningún teléfono ni aplicación de verdad.

## Uso

Linux x86-64, con gcc, binutils (`nm`) y Python 3.

```bash
gcc -O0 -no-pie -fno-pie -fcf-protection=none -o telefono telefono.c
./telefono &
./llamar.py Ana         # una llamada normal: suena y queda como perdida
./llamar.py --trampa    # el nombre dice medir 40 bytes: el teléfono «contesta» solo
```

Con el parche, el teléfono comprueba la longitud y descarta el paquete:

```bash
gcc -O0 -no-pie -fno-pie -fcf-protection=none -DPARCHE -o telefono-parcheado telefono.c
```

Para probar la trampa contra el binario parcheado, cierra antes el primero, que ocupa el mismo puerto.
