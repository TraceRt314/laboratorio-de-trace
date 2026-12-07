# Una llamada perdida bastaba para espiar tu WhatsApp. La usaron contra 1.400 móviles

Documentación técnica del episodio 009 de El Laboratorio de Trace: el ataque por llamada de WhatsApp de 2019 (Pegasus, CVE-2019-3568), el juicio de WhatsApp contra NSO Group hasta diciembre de 2026, el teléfono de juguete del laboratorio y las tres maneras en que hoy se roba o se espía una cuenta de WhatsApp sin gastar un euro.

Fuentes consultadas el 4 de diciembre de 2026.

## El domingo 12 de mayo de 2019

Citizen Lab, el laboratorio de la Universidad de Toronto, cuenta que descubrió el ataque gracias a un abogado de derechos humanos al que contactaban «a horas raras desde un número sueco desconocido». El abogado, que nunca ha dado su nombre, ayudaba a personas atacadas con programas espía de NSO Group a demandar a la empresa [1]. Según el Financial Times, vivía en el Reino Unido y había ayudado a un grupo de periodistas y críticos del Gobierno mexicano y a un disidente saudí; su teléfono volvió a ser atacado el domingo 12 de mayo, mientras los ingenieros de WhatsApp cerraban el fallo, y Citizen Lab observó el intento y confirmó que no acabó en infección [2].

Lo que no consta: el nombre del abogado, cuántas veces lo llamaron ni desde cuándo.

## Cómo funcionaba

- WhatsApp descubrió a principios de mayo de 2019 que se podía instalar software de vigilancia en iPhone y Android llamando al objetivo por la función de llamadas de la aplicación [2].
- La demanda de WhatsApp dice que los atacantes daban a los mensajes de inicio de llamada el aspecto de una llamada legítima y escondían el código en los ajustes de la llamada, y que ese código se inyectaba en la memoria del dispositivo «incluso cuando el usuario no contestaba» [3].
- Que la llamada desapareciera a menudo del registro lo dice un intermediario de programas espía citado por el Financial Times, no WhatsApp [2].
- El aviso oficial (CVE-2019-3568) lo describe como un desbordamiento de búfer en la pila de VoIP de WhatsApp que permitía ejecutar código con una serie de paquetes RTCP enviados a un número de teléfono. Afectaba a WhatsApp para Android anterior a la versión 2.19.134 y para iOS anterior a la 2.19.51, entre otras [4].
- Check Point comparó la versión corregida de Android con la anterior y encontró dos comprobaciones de tamaño nuevas en el módulo de SRTCP [5].
- WhatsApp empezó a desplegar un arreglo en sus servidores el viernes 10 de mayo y publicó la versión nueva de la aplicación el lunes 13 [2].
- Pegasus puede encender el micrófono y la cámara, leer correos y mensajes y recoger la ubicación [2].

## El teléfono de juguete

`herramientas/llamada/telefono.c` [30] es un programa de unas cincuenta líneas que escucha «llamadas» por UDP en 127.0.0.1:5060. Cada paquete trae dos bytes con la longitud del nombre de quien llama y, detrás, el nombre. El teléfono guarda el nombre en 32 bytes y, justo al lado, un puntero a lo que debe hacer cuando deja de sonar (por defecto, «llamada perdida»). Copia tantos bytes como diga el paquete, sin comprobar que quepan.

`llamar.py --trampa` manda un nombre de 40 bytes: 32 de relleno y 8 con la dirección de la función que se ejecuta al pulsar el botón verde. Cuando deja de sonar, el teléfono salta a esa dirección y «contesta» solo. Compilado con `-DPARCHE`, una línea comprueba la longitud y descarta el paquete.

Es el ejemplo clásico de desbordamiento, sobre un programa propio y sin salir del ordenador. El fallo real era mucho más difícil de aprovechar, y este código no sirve contra ningún teléfono ni aplicación de verdad.

```
gcc -O0 -no-pie -fno-pie -fcf-protection=none -o telefono telefono.c
./telefono &
./llamar.py Ana
./llamar.py --trampa
```

## Quién llamaba

- NSO Group es una empresa israelí que vende Pegasus a gobiernos. La demanda sitúa el ataque entre el 29 de abril y el 10 de mayo de 2019 y cuenta unos 1.400 dispositivos atacados, entre ellos los de abogados, periodistas, activistas de derechos humanos, disidentes y diplomáticos [3]. WhatsApp dijo que al menos cien eran defensores de derechos humanos y periodistas [6].
- Los nombres en clave salen del escrito de WhatsApp para la sentencia sumaria, apoyado en declaraciones de directivos de NSO y en documentos internos: «Heaven» (en pruebas desde 2018, inutilizado por dos actualizaciones de WhatsApp en septiembre y diciembre de 2018), «Eden» (listo en febrero de 2019, responsable de los ataques de mayo) y «Erised» (en uso hasta mayo de 2020, con la demanda ya presentada). La familia se llamaba «Hummingbird». Entre los mensajes internos citados están «Eden will not work», del 12 de mayo de 2019, y un «Eden/ Heaven/ Hummingbird R.I.P. announcement» [7]. Es un escrito de parte, no una conclusión del tribunal.
- La demanda atribuye a un empleado de NSO la frase «You just closed our biggest remote for cellular… It's on the news all over the world» [3].
- El precio: una directiva de Q Cyber, la matriz, declaró que, hasta donde recordaba, el precio de lista para Europa entre 2018 y 2020 era de unos 7 millones de dólares por 15 objetivos simultáneos [8].
- En abril de 2025 se hizo público un anexo del juicio con la ubicación de 1.223 víctimas en 51 países: México 456, India 100, Baréin 82, Marruecos 69, Pakistán 58, Indonesia 54, Israel 51, España 21 [9]. La tabla dice dónde estaba la víctima, no qué cliente la atacó. Ninguna fuente explica la diferencia entre 1.223 y los 1.400 de la demanda.
- En una vista de abril de 2025, el abogado de NSO nombró a México, Arabia Saudí y Uzbekistán entre los gobiernos clientes señalados por la campaña de 2019 [10].
- No hemos encontrado publicado el nombre de ninguna de las 456 personas de México ni de las 21 de España. Los nombres de periodistas mexicanos que circulan corresponden a otras campañas de Pegasus.

## El juicio

| Fecha | Qué pasó | Fuente |
|---|---|---|
| 29-10-2019 | WhatsApp y Facebook demandan a NSO Group y Q Cyber en el Distrito Norte de California | [3] |
| 08-11-2021 | El Noveno Circuito rechaza que NSO tenga inmunidad soberana | [11] |
| 09-01-2023 | El Tribunal Supremo deniega la petición de NSO | [11] |
| 20-12-2024 | La jueza Phyllis Hamilton sanciona a NSO por no entregar el código de Pegasus («ha incumplido repetidamente» sus órdenes) y la declara responsable | [12] |
| 06-05-2025 | Veredicto del jurado: 444.719 $ de daños y 167.254.000 $ de castigo | [14] |
| 17-10-2025 | La jueza reduce el castigo a 4.002.471 $ (nueve veces los daños) y concede una orden permanente | [13] |
| 12-11-2025 | Sentencia final de 4.447.190 $ y texto de la orden permanente | [14][15] |

- El director de I+D de NSO, preguntado en 2024 si seguían dedicando esfuerzos a burlar la seguridad de WhatsApp, respondió «this is our business» [13].
- El consejero delegado declaró en el juicio que no creía que pudieran pagar nada y que les costaba mantenerse a flote. Según su propio testimonio, NSO gastó unos 59 millones de dólares en I+D en 2024, perdió 12 y acabó el año con 5,1 en caja [16].
- La orden prohíbe a NSO desarrollar, usar o vender tecnología que interactúe con WhatsApp o lo emule, crear cuentas y hacer ingeniería inversa, y la obliga a destruir el código que dependa de la plataforma. No alcanza a sus clientes soberanos [15].
- NSO recurrió ante el Noveno Circuito (dato de fuentes secundarias). No hemos encontrado sentencia a 4 de diciembre de 2026.
- En octubre de 2025 NSO confirmó que un grupo inversor estadounidense había tomado el control de la empresa [17].
- En junio de 2026 WhatsApp pidió declarar a NSO en desacato [28]; la jueza lo denegó el 16 de octubre por falta de prueba suficiente, sin pronunciarse sobre si NSO cumple [29].

## Cómo te la quitan a ti

**El código en el buzón de voz.** INCIBE atendió el caso de una mujer que recibió dos llamadas de números de Alemania e Inglaterra que no contestó y, acto seguido, un mensaje en el buzón de voz con un código de verificación de WhatsApp. A un amigo suyo le había pasado lo mismo el día anterior. INCIBE concluye que los delincuentes podrían estar pidiendo el código por llamada y escuchándolo con el acceso remoto al buzón, que «suele estar activado por defecto en todas las compañías» con un PIN que «suele ser 0000 o 1234» [18]. WhatsApp recomienda poner al buzón una contraseña difícil de adivinar [22].

**El código que te pide un contacto.** Otro caso de INCIBE: un hombre mayor recibe un mensaje de su hijo diciendo que le va a llegar un código por SMS y que se lo mande rápido. Lo manda y pierde la cuenta; al llamar a su hijo descubre que a él le había pasado lo mismo. Al día siguiente, un contacto recibe desde su cuenta una petición de dinero [19]. Quien se hace con la cuenta suele activar la verificación en dos pasos para que el dueño no pueda volver [19].

- En Valladolid, una mujer hizo un Bizum de 390 euros a quien creía su cuñada; una amiga pagó otros 390. La Policía Nacional detuvo a una persona [21].
- En junio de 2024 la Policía detuvo en Rumanía a un hombre de origen murciano con 33 requisitorias judiciales, líder de un grupo dedicado al secuestro de cuentas de WhatsApp: más de 300 denuncias, más de 55 identidades usurpadas con cientos de cuentas bancarias y movimientos de más de 10 millones de euros, y una impresora industrial de documentos de identidad [20].

**El dispositivo vinculado (GhostPairing).** Gen Digital documentó en diciembre de 2025 una campaña en la que un contacto manda un enlace («he encontrado tu foto»); la página pide el número de teléfono, lo pasa a la función legítima de vincular un dispositivo y enseña el código de emparejamiento para que la víctima lo escriba en WhatsApp. El atacante queda vinculado como un navegador más y recibe el historial sincronizado y los mensajes nuevos, mientras el móvil sigue funcionando [23]. WhatsApp explica que un dispositivo vinculado recibe una copia del historial reciente y que la sesión se cierra a los 14 días sin usar el móvil principal [24].

## Lo que habría parado esto

| Qué | Dónde | Fuente |
|---|---|---|
| Verificación en dos pasos (ahora admite contraseña en lugar de PIN) | Ajustes › Cuenta › Verificación en dos pasos | [25] |
| Correo en la cuenta | Ajustes › Cuenta › Dirección de correo electrónico | [25] |
| PIN nuevo en el buzón de voz, o desactivarlo | Con tu compañía | [18][22] |
| Revisar los dispositivos vinculados | Android: menú › Dispositivos vinculados. iPhone: Ajustes › Dispositivos vinculados | [22] |
| Silenciar llamadas de desconocidos | Ajustes › Privacidad › Llamadas | [26] |
| No pasar a nadie un código, ni escribir en WhatsApp uno que te dé una web | | [22] |
| Tener WhatsApp actualizado | | [4] |

**Si ya te la han quitado.** Volver a registrar el número con el código que llega por SMS cierra la sesión de quien la tenga. Si esa persona activó la verificación en dos pasos, hay que esperar siete días para entrar sin ella. Quien registra tu número en otro móvil no puede leer tus conversaciones anteriores, que se guardan en tu dispositivo [27]. En España, el 017 de INCIBE atiende estos casos [18].

## Fuentes

1. Citizen Lab, «WhatsApp rushes to fix security flaw exposed in hacking of lawyer's phone», 13-05-2019. https://citizenlab.ca/whatsapp-voice-calls-used-to-inject-nso-group-spyware-in-phones/
2. Financial Times, «WhatsApp voice calls used to inject Israeli spyware on phones», 13-05-2019. https://www.ft.com/content/4da1117e-756c-11e9-be7d-6d846537acab
3. Demanda, WhatsApp Inc. y Facebook, Inc. contra NSO Group Technologies Ltd. y Q Cyber Technologies Ltd., N.D. Cal., 29-10-2019. https://storage.courtlistener.com/recap/gov.uscourts.cand.350613/gov.uscourts.cand.350613.1.0.pdf
4. Aviso de seguridad CVE-2019-3568. https://www.facebook.com/security/advisories/cve-2019-3568
5. Check Point Research, «The NSO WhatsApp vulnerability: this is how it happened», 14-05-2019. https://research.checkpoint.com/2019/the-nso-whatsapp-vulnerability-this-is-how-it-happened/
6. Amnistía Internacional, 29-10-2019. https://www.amnesty.org/en/latest/news/2019/10/whatsapp-scores-of-activists-targeted-with-spyware/
7. Escrito de WhatsApp para la sentencia sumaria (Dkt. 465), 14-11-2024. https://storage.courtlistener.com/recap/gov.uscourts.cand.350613/gov.uscourts.cand.350613.465.0.pdf
8. Declaración de Sarit Bizinsky Gil, 06-09-2024. https://about.fb.com/wp-content/uploads/2025/05/WhatsApp-v-NSO-Gil-Transcrips_Case-4-19-cv-07123-PJH.pdf
9. TechCrunch, «Court document reveals locations of WhatsApp victims targeted by NSO spyware», 09-04-2025. https://techcrunch.com/2025/04/09/court-document-reveals-locations-of-whatsapp-victims-targeted-by-nso-spyware
10. TechCrunch, «NSO lawyer names Mexico, Saudi Arabia and Uzbekistan as spyware customers behind 2019 WhatsApp hacks», 16-04-2025. https://techcrunch.com/2025/04/16/nso-lawyer-names-mexico-saudi-arabia-and-uzbekistan-as-spyware-customers-behind-2019-whatsapp-hacks
11. Tribunal Supremo de EE. UU., expediente 21-1338. https://www.supremecourt.gov/search.aspx?filename=/docket/docketfiles/html/public/21-1338.html
12. Orden de 20-12-2024 (Dkt. 494). https://epic.org/wp-content/uploads/2024/12/WhatsApp-v-NSO-Group-.pdf
13. Orden de 17-10-2025 (Dkt. 802). https://www.courthousenews.com/wp-content/uploads/2025/10/WhatsApp-order-2025.pdf
14. Sentencia final (Dkt. 810), 12-11-2025. https://storage.courtlistener.com/recap/gov.uscourts.cand.350613/gov.uscourts.cand.350613.810.0.pdf
15. Orden permanente (Dkt. 809), 12-11-2025. https://storage.courtlistener.com/recap/gov.uscourts.cand.350613/gov.uscourts.cand.350613.809.0.pdf
16. TechCrunch, «Seven things we learned from WhatsApp vs. NSO Group spyware lawsuit», 13-05-2025. https://techcrunch.com/2025/05/13/seven-things-we-learned-from-whatsapp-vs-nso-group-spyware-lawsuit
17. TechCrunch, «Spyware maker NSO Group confirms acquisition by US investors», 10-10-2025. https://techcrunch.com/2025/10/10/spyware-maker-nso-group-confirms-acquisition-by-us-investors/
18. INCIBE, «Nuevo método de robo de cuentas de WhatsApp a través del buzón de voz», 25-02-2025. https://www.incibe.es/linea-de-ayuda-en-ciberseguridad/casos-reales/nuevo-metodo-de-robo-de-cuentas-de-whatsapp-traves-del-buzon-de-voz
19. INCIBE, «Sénior pierde el acceso a su WhatsApp debido a un robo de cuentas en cadena», 26-03-2024. https://www.incibe.es/linea-de-ayuda-en-ciberseguridad/casos-reales/senior-pierde-el-acceso-su-whatsapp-debido-un-robo-de-cuentas-en-cadena
20. elDiario.es (con el comunicado de la Policía), 04-06-2024. https://www.eldiario.es/tecnologia/detenido-secuestrador-cuentas-whatsapp-ciberdelincuentes-buscados-espana_1_11420470.html
21. Valladolid Plural (nota de la Policía Nacional). https://valladolidplural.com/hackean-una-cuenta-de-whatsapp-de-una-usuaria-de-valladolid-y-estafan-780-euros-a-su-cunada-y-una-amiga/
22. WhatsApp, «Consejos de seguridad para proteger tu cuenta». https://faq.whatsapp.com/1095301557782068/?locale=es_ES
23. Gen Digital, «GhostPairing Attack», 15-12-2025. https://www.gendigital.com/blog/insights/research/ghostpairing-whatsapp-attack
24. WhatsApp, «Acerca de los dispositivos vinculados». https://faq.whatsapp.com/378279804439436/?locale=es_ES
25. WhatsApp, «Cómo administrar la verificación en dos pasos». https://faq.whatsapp.com/1920866721452534/?locale=es_ES
26. WhatsApp, «Silenciar las llamadas de números desconocidos». https://faq.whatsapp.com/1238612517047244/?locale=es_ES
27. WhatsApp, «Cómo recuperar una cuenta comprometida». https://faq.whatsapp.com/1131652977717250/?locale=es_ES
28. Meta, «Fighting spyware: an update from WhatsApp», 08-06-2026. https://about.fb.com/news/2026/06/fighting-spyware-an-update-from-whatsapp/
29. Auto de 16-10-2026 (Dkt. 884). https://storage.courtlistener.com/recap/gov.uscourts.cand.350613/gov.uscourts.cand.350613.884.0.pdf
30. Laboratorio de Trace, herramientas/llamada (código del teléfono de juguete). https://github.com/TraceRt314/laboratorio-de-trace/tree/main/herramientas/llamada

El metraje del vídeo es de Pexels (licencia Pexels) y no muestra a las personas de los casos.
