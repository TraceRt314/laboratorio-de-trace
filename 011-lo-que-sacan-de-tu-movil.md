# Esto saca la policía de tu móvil (y parte de lo que borraste)

Documentación técnica del episodio 011 de El Laboratorio de Trace, el primero de la serie «Qué saben de ti». Cuenta una prueba de laboratorio: un volcado del sistema de archivos de un móvil de pruebas (un emulador de Android 15 con datos inventados), qué salió de él, qué seguía legible con el móvil reiniciado y sin desbloquear, y qué dicen las fuentes sobre las herramientas que usan los laboratorios policiales.

Fuentes consultadas el 13 y el 14 de diciembre de 2026. La prueba se hizo el 14 de diciembre de 2026.

## Qué es un volcado y quién lo hace

- Privacy International, que probó un Cellebrite UFED, distingue tres niveles de extracción. La lógica equivale a una copia de seguridad. La de sistema de archivos y la física llegan a los datos de las aplicaciones y a las zonas del sistema [4].
- El mismo informe recoge cómo describía Cellebrite lo que da una extracción física: contenido borrado y «contenido que el teléfono recoge sin ninguna acción del usuario (y a veces sin que el usuario lo sepa)», como redes wifi, posiciones GPS, historial web, cabeceras de correo y datos EXIF de las fotos [4]. La cita es de Cellebrite a través del informe.
- La Policía Nacional española adjudicó el 9 de julio de 2025 la «adquisición de software avanzado forense de extracción de datos móviles cellebrite» por 1.773.238,10 euros. Entre los criterios de adjudicación, el «aumento numero de desbloqueos» ponderaba un 15 %. El contrato se financia con fondos de seguridad interior de la Unión Europea [1][2].
- El Ministerio Público Fiscal de la Ciudad de Buenos Aires, al renovar cinco licencias en 2026, dice que su Gabinete de Informática Forense atendió 3.153 intervenciones en 2025, con un promedio de entre cinco y seis elementos cada una (ordenadores, móviles y otros dispositivos) [3].

## El móvil de pruebas

- Emulador de Android 15, imagen `google_apis` x86_64 del SDK oficial, con `adb root`. En un teléfono de serie ese acceso no existe: conseguirlo es lo que hacen las herramientas comerciales aprovechando un fallo.
- Todo lo que hay dentro es inventado para el vídeo: tres contactos, seis SMS (cuatro recibidos y dos enviados), cuatro redes guardadas a mano con nombres inventados y dos fotos hechas con la cámara del emulador con la ubicación fijada en la plaza de Cataluña de Barcelona.
- El volcado es una copia de ficheros: las dos bases de datos `mmssms.db`, `contacts2.db`, `WifiConfigStore.xml`, la carpeta `Pictures`, las carpetas `snapshots` y `recent_tasks` de `/data/system_ce/0` y la salida de `dumpsys usagestats`. Son 21 ficheros y menos de 2 MB.
- Los scripts están en `herramientas/forense`: `vuelca.sh` copia, `mira.py` lee lo copiado con `sqlite3` y `exiv2`, `estado.sh` prueba qué se puede leer en cada momento, y `tabla.sh` y `llega.sh` sirven para la prueba de la limpieza de la tabla `raw`.

## Lo que salió

**El SMS borrado.** Se borró en la app de mensajes a las 11:50 (el aviso dice «Esta acción no se puede deshacer»). En el volcado de las 12:03 ya no estaba en la tabla `sms`, pero seguía entero en la tabla `raw` de la otra base de datos, la de `/data/user_de/0/com.android.providers.telephony/`. Solo estaban ahí los mensajes recibidos, no los enviados.

Por qué: tras entregar un SMS a la app, `InboundSmsHandler` no borra la fila de `raw`, la marca. El comentario del código dice «Only mark deleted, but keep in db for message de-duping» [8]. Borrar el mensaje en la app actúa sobre la tabla `sms` y no toca `raw` [9].

Esa copia no es permanente. `SmsProvider` purga las filas marcadas como entregadas que tienen más de una hora, pero solo cuando algo consulta la tabla `raw` (al llegar otro SMS o al arrancar) [9]. Lo comprobé: a las 12:46 la tabla tenía los cuatro mensajes recibidos, todos de más de una hora, incluido el borrado; al llegar un SMS nuevo, los cuatro desaparecieron y quedó solo el nuevo. Es una ventana de hasta una hora, no un archivo permanente.

**La foto borrada.** Al borrarla en Google Fotos sin copia de seguridad, el fichero siguió en la misma carpeta con el nombre `.trashed-1799837677-IMG_20261214_115258.jpg`. El número es la fecha de caducidad (13 de enero de 2027, treinta días después). El fichero conservaba sus datos EXIF, con las coordenadas. Al vaciar la papelera desde la app, el fichero desapareció de la carpeta.

**Las redes guardadas.** `WifiConfigStore.xml` lista cada red guardada con su nombre y, en las que tienen contraseña, la clave en texto (`PreSharedKey`). Al olvidar una red desapareció del fichero.

**Las capturas del sistema.** En `/data/system_ce/0/snapshots` había una imagen JPEG de 864×1920 por cada app abierta recientemente (Mensajes, Cámara y Fotos), con la última pantalla que tenía la app [28].

**El horario.** `dumpsys usagestats` lista qué actividad pasó a primer plano y a qué hora, con segundos.

## Reiniciado y sin desbloquear

Con un PIN puesto y el móvil reiniciado sin desbloquear (`RUNNING_LOCKED`):

- `/data/media/0` (fotos), `/data/data` (datos de las apps) y `/data/system_ce/0` (capturas) se ven con nombres cifrados.
- `WifiConfigStore.xml`, con las claves, y la tabla `raw`, con los SMS recibidos, se leen igual que antes.

Android separa el almacenamiento cifrado por credencial, que solo se abre con el código del usuario, del cifrado por dispositivo, disponible desde el arranque para lo que tiene que funcionar antes del primer desbloqueo [11]. El código de Android dice que la tabla `raw` vive en el almacenamiento cifrado por dispositivo y el resto de tablas de mensajes en el cifrado por credencial [10].

## El botón del pánico

Apagar y borrar no son lo mismo. Apagar o reiniciar deja el móvil cifrado (lo de arriba). Un restablecimiento de fábrica, o un borrado remoto, destruye la clave con la que estaba cifrado todo, y los datos quedan criptográficamente ilegibles: Apple lo documenta como el borrado de una clave «effaceable» [15], y en Android el cifrado basado en ficheros permite borrar las claves de forma segura en los móviles con KeyMint resistente a reversión [16].

No siempre fue así. Un estudio de la Universidad de Cambridge de 2015 probó 21 móviles con Android 2.3 a 4.3 y estimó que hasta 500 millones de teléfonos no saneaban bien su partición de datos; en los que fallaban recuperaron las claves de la cuenta de Google de todos [17]. Era otro cifrado; no vale para un móvil actual, y no hay un estudio independiente equivalente sobre móviles modernos con cifrado por ficheros.

Por eso las guías forenses dicen aislar el móvil (modo avión, bolsa de Faraday) en vez de apagarlo, para evitar un borrado remoto antes del análisis [18]. En Estados Unidos hay condenas por borrar un móvil tras un registro (el Servicio Secreto documenta una por «destroying evidence») [19]; no he encontrado una norma clara española o latinoamericana, así que el vídeo no afirma nada al respecto. Y un borrado del móvil no toca lo que no está en él: la copia en la nube, los datos de la operadora y la copia de los mensajes que tiene la otra persona.

## Quién más puede hacerlo

Sin acceso de administrador, solo con `adb` y el móvil desbloqueado, salen los mensajes, los contactos, las fotos y la lista de redes (sin las claves); las claves wifi, la tabla `raw`, las capturas del sistema y los datos de cada app quedan bloqueados (comprobado con `niveles.sh`). El salto a «todo» es el acceso de administrador, que en un móvil al día y bloqueado se consigue con un exploit: Crowdfense paga en su lista pública hasta 5 M$ por una cadena que abra un Android sin tocarlo y de 5 a 7 M$ por un iPhone [27]. Ese es el coste que un particular no asume.

Estas herramientas se venden solo a cuerpos de seguridad (Magnet dice de GrayKey «not available to the private sector» [25]; Cellebrite añade clientes corporativos). Pero equipos usados han aparecido a la venta: en 2019 un investigador compró una docena de UFED por entre 100 y 1.000 dólares y encontró que todavía contenían datos de los móviles examinados [26].

## Algo instalado al volver de otras manos

El mismo acceso físico que copia ficheros puede dejar una app instalada: con el móvil desbloqueado, `adb install` la pone en un instante, sin que venga de la tienda y sin icono en el escritorio (comprobado con `deja.sh`; `adb` exige la depuración USB y aceptar una clave en pantalla [24]). No es teoría. Amnistía Internacional documentó en Serbia (2024) que a un periodista que dejó su móvil en la recepción de una comisaría se lo devolvieron con rastros de un desbloqueo con Cellebrite y con el programa espía NoviSpy instalado, sin que él diera su clave; Cellebrite respondió que su producto no instala programas espía y que suspendió a los clientes implicados [20][21]. Citizen Lab documentó un caso ruso de un móvil devuelto con un espía y concluyó que un dispositivo así «can no longer be trusted without detailed, expert analysis» [22].

Comprobarlo no es fácil: la herramienta de Amnistía (MVT) «is not intended for end-user self-assessment» y un resultado limpio no demuestra que no haya nada [23]. La regla práctica es que un móvil que estuvo en otras manos y vuelve raro no es de fiar sin un análisis experto.

## Lo que esta prueba no demuestra

- El emulador da el acceso de administrador de serie. En un teléfono real bloqueado hace falta un fallo de ese modelo y de esa versión. Según MacRumors, la tabla de compatibilidad de Cellebrite de abril de 2024 daba como «en investigación» los iPhone con iOS 17.4 o posterior, y en noviembre de 2024 el mismo medio escribía que Cellebrite ya accedía a iOS 17.5.1 [6][7].
- No se probaron WhatsApp, Telegram ni Signal (hacen falta cuentas reales), ni un iPhone, ni el navegador.
- En iOS cada fichero se cifra con su propia clave. Privacy International recoge que Cellebrite explicó en 2018 que, al borrar un fichero, esa clave se descarta [4]. Magnet describe que lo que sí se recupera a veces son restos de mensajes en el registro de escritura de las bases de datos SQLite [5].
- En el juicio del caso Asunta (2015), el guardia civil que analizó los volcados declaró que los WhatsApp borrados de los móviles de los padres no se pudieron recuperar y que del teléfono de la menor sí se recuperaron mensajes borrados [14].

## Quién puede hacerlo

En España, la incautación de un dispositivo «no legitima el acceso a su contenido», que debe autorizar un juez (art. 588 sexies a de la Ley de Enjuiciamiento Criminal). La orden de facilitar las claves a quien las conozca «no será aplicable al investigado o encausado» (art. 588 sexies c.5) [12]. Sobre la huella y el rostro la ley no dice nada y no hay doctrina cerrada [13]. Cada país tiene su norma.

## Lo que cambia lo que sale

1. Vaciar la papelera de la galería cuando se borra algo que se quiere fuera de verdad.
2. Decidir si la cámara guarda la ubicación en cada foto.
3. Olvidar las redes que ya no se usan.
4. No recibir por SMS lo delicado: queda una copia aparte y se lee sin el PIN.
5. Apagar o reiniciar el móvil si se va a perder de vista: casi todo queda cifrado.
6. Un código de seis cifras o más.
7. El sistema actualizado.

## Fuentes

1. BOE, formalización del contrato de software forense Cellebrite para la Policía Nacional (19-8-2025). https://www.boe.es/diario_boe/txt.php?id=BOE-B-2025-29867
2. BOE, licitación del mismo contrato (29-4-2025). https://boe.es/boe/dias/2025/04/29/pdfs/BOE-B-2025-15624.pdf
3. Ministerio Público Fiscal de la Ciudad de Buenos Aires, Proveído OAF 341/2026 (licencias UFED y 3.153 intervenciones en 2025). https://mpfciudad.gob.ar/storage/archivos/c742c99502286279d9d35b3165e777bf.pdf
4. Privacy International, A technical look at Phone Extraction (2019). https://privacyinternational.org/sites/default/files/2019-10/A%20technical%20look%20at%20Phone%20Extraction%20FINAL.pdf
5. Magnet Forensics, restos de mensajes borrados en una extracción completa. https://www.magnetforensics.com/blog/maximizing-the-partnership-between-graykey-and-magnet-axiom/
6. MacRumors, la tabla de Cellebrite de abril de 2024 e iOS 17.4 (18-7-2024). https://www.macrumors.com/2024/07/18/cellebrite-unable-to-unlock-iphones-on-ios-17-4/
7. MacRumors, documentos de GrayKey e iOS 18 (19-11-2024). https://www.macrumors.com/2024/11/19/graykey-ios-18-partial-unlock/
8. Android (AOSP), InboundSmsHandler.java: la copia del SMS se marca, no se borra. https://android.googlesource.com/platform/frameworks/opt/telephony/+/refs/heads/android15-release/src/java/com/android/internal/telephony/InboundSmsHandler.java
9. Android (AOSP), SmsProvider.java: limpieza de la tabla raw pasada una hora. https://android.googlesource.com/platform/packages/providers/TelephonyProvider/+/refs/heads/android15-release/src/com/android/providers/telephony/SmsProvider.java
10. Android (AOSP), MmsSmsDatabaseHelper.java: la tabla raw vive en el almacenamiento cifrado por dispositivo. https://android.googlesource.com/platform/packages/providers/TelephonyProvider/+/refs/heads/android15-release/src/com/android/providers/telephony/MmsSmsDatabaseHelper.java
11. Android Developers, Direct Boot (almacenamiento cifrado por dispositivo y por credencial). https://developer.android.com/privacy-and-security/direct-boot
12. Ley de Enjuiciamiento Criminal, arts. 588 sexies a-c (BOE). https://www.boe.es/buscar/act.php?id=BOE-A-1882-6036#a588sexiesa
13. LegalToday, la huella y el rostro frente a la contraseña (opinión, 30-7-2018). https://www.legaltoday.com/opinion/articulos-de-opinion/por-que-las-huellas-digitales-o-patrones-faciales-no-deben-entenderse-como-contrasenas-2018-07-30/
14. Público, juicio del caso Asunta: los mensajes borrados (6-10-2015). https://www.publico.es/sociedad/padres-asunta-borraron-whatsapps-dia-muerte.html
15. Apple Platform Security, cómo el borrado destruye las claves de cifrado. https://support.apple.com/guide/security/sece8608431d/web
16. AOSP, cifrado basado en ficheros (borrado seguro de claves). https://source.android.com/docs/security/features/encryption/file-based
17. Simon y Anderson, Security Analysis of Android Factory Resets (Cambridge, 2015). https://www.cl.cam.ac.uk/~rja14/Papers/fr_most15.pdf
18. Departamento de Ciencia Forense de Virginia, cómo se empaqueta un móvil incautado. https://dfs.virginia.gov/question__answer/how-should-mobile-devices-be-packaged-to-prevent-loss-of-evidence-data/
19. Servicio Secreto de EE. UU., condena por borrar un iPhone tras un registro (12-8-2022). https://www.secretservice.gov/newsroom/releases/2022/08/st-augustine-man-pleads-guilty-remotely-deleting-contents-his-iphone
20. Amnistía Internacional, A Digital Prison (Serbia, NoviSpy y Cellebrite, 16-12-2024). https://securitylab.amnesty.org/latest/2024/12/a-digital-prison-surveillance-and-the-suppression-of-civil-society-in-serbia/
21. Amnistía Internacional, Cellebrite suspende su uso en Serbia (25-2-2025). https://www.amnesty.org/en/latest/news/2025/02/cellebrite-halts-product-use-in-serbia-following-amnesty-surveillance-report/
22. Citizen Lab, móvil devuelto por las autoridades rusas con un espía (5-12-2024). https://citizenlab.ca/research/device-confiscated-by-russian-authorities-returned-with-monokle-type-spyware-installed/
23. MVT (Mobile Verification Toolkit), no es para autoevaluación del usuario. https://raw.githubusercontent.com/mvt-project/mvt/main/README.md
24. Android Developers, adb: depuración USB y clave RSA. https://developer.android.com/tools/adb
25. Magnet Forensics, GrayKey solo para agencias públicas (2019). https://magnetforensics.com/blog/how-to-get-graykey-from-magnet-forensics
26. TechSpot, equipos de Cellebrite usados a la venta con datos dentro (Forbes, 2019). https://www.techspot.com/news/78968-cellebrite-phone-hacking-tools-going-cheaply-ebay-many.html
27. Crowdfense, programa de compra de exploits (lista pública). https://www.crowdfense.com/exploit-acquisition-program/
28. Android, task snapshots (capturas de la vista de apps recientes). https://source.android.com/docs/core/perf/task-snapshots
29. Mapa: © OpenStreetMap contributors · OpenMapTiles · OpenFreeMap. https://www.openstreetmap.org/copyright

El metraje de ambiente del vídeo es de Pexels (licencia Pexels). El mapa es de OpenStreetMap (© OpenStreetMap contributors, OpenMapTiles, OpenFreeMap).
