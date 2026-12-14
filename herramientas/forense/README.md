# Volcado forense de un móvil de pruebas

Código del episodio 011 de El Laboratorio de Trace. Todo se hace sobre un emulador de Android 15 (imagen `google_apis` del SDK oficial) con `adb root` y datos inventados. En un teléfono de serie ese acceso de administrador no existe: conseguirlo es lo que hacen las herramientas comerciales aprovechando un fallo. Nada de esto se ejecuta ni se prueba nunca contra un móvil ajeno.

- `vuelca.sh` copia del móvil las bases de datos de mensajes y contactos, `WifiConfigStore.xml`, la carpeta `Pictures`, las capturas de `/data/system_ce/0` y la salida de `dumpsys usagestats`. Son unos 21 ficheros y menos de 2 MB.
- `mira.py` lee ese volcado con `sqlite3` y `exiv2`: mensajes (incluida la copia de la tabla `raw`), fotos con sus datos EXIF, redes guardadas, capturas y horario de uso.
- `estado.sh` prueba qué se puede leer en cada momento (encendido y desbloqueado, o reiniciado y sin desbloquear).
- `niveles.sh` enseña la diferencia entre lo que sale con `adb` y el móvil desbloqueado y lo que hace falta el acceso de administrador para sacar.
- `tabla.sh` y `llega.sh` son la prueba de la limpieza de la tabla `raw`: `SmsProvider` purga las filas marcadas de más de una hora, pero solo cuando algo consulta la tabla (al llegar otro SMS o al arrancar).
- `purga.py` enseña el antes y el después de esa purga comparando una copia de la tabla `raw` con el estado vivo.
- `deja.sh` instala una app por cable con `adb install` y la desinstala: aparece en los Ajustes pero no en el escritorio.
- `desbloquea.sh` pone un PIN en el emulador para la prueba del móvil reiniciado y sin desbloquear.

Los scripts esperan un emulador propio con `adb root` y un volcado hecho con `vuelca.sh`; no traen datos de nadie.
