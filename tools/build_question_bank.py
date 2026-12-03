"""Build the checked-in JSON question database from concise authored records."""
from __future__ import annotations

import json
from pathlib import Path

# category, difficulty, prompt, correct answer, distractor 1, distractor 2, explanation
QUESTIONS: dict[int, list[tuple[str, int, str, str, str, str, str]]] = {
    1: [
        ("electronics",1,"¿Qué componente almacena carga eléctrica temporalmente?","Capacitor","Resistencia","Diodo","El capacitor almacena energía en un campo eléctrico.") ,
        ("electronics",1,"¿Qué magnitud se mide en voltios?","Diferencia de potencial","Resistencia","Potencia mecánica","El voltio es la unidad de diferencia de potencial eléctrico."),
        ("electronics",1,"¿Qué instrumento mide voltaje y continuidad?","Multímetro","Osciloscopio de audio únicamente","Termómetro","Un multímetro permite medir tensión y comprobar continuidad."),
        ("electronics",1,"¿Qué función cumple una resistencia en un circuito?","Limitar la corriente","Almacenar archivos","Convertir corriente alterna en datos","La resistencia limita la corriente según la ley de Ohm."),
        ("electronics",2,"¿Qué componente permite el paso de corriente principalmente en un sentido?","Diodo","Capacitor","Fusible rearmable","El diodo conduce preferentemente en una dirección."),
        ("electronics",2,"¿Qué protección se funde si la corriente supera su valor nominal?","Fusible","LED","Potenciómetro","El elemento del fusible se abre ante una sobrecorriente suficiente."),
        ("electronics",2,"En un circuito en serie, ¿qué magnitud es igual en todos sus componentes?","La corriente","El voltaje","La resistencia","La misma corriente atraviesa cada elemento conectado en serie."),
        ("electronics",2,"¿Qué relación expresa la ley de Ohm?","V = I × R","P = m × g","f = v × t","La tensión es el producto de corriente por resistencia."),
        ("hardware",1,"¿Qué componente ejecuta instrucciones de un programa?","CPU","SSD","Fuente de alimentación","La CPU interpreta y ejecuta instrucciones."),
        ("hardware",1,"¿Qué memoria pierde su contenido al apagar el equipo?","RAM","SSD","ROM","La RAM es memoria volátil y requiere alimentación."),
        ("hardware",1,"¿Qué dispositivo conserva archivos sin energía?","SSD","Memoria caché L1","Registro de CPU","El SSD usa memoria no volátil para conservar datos."),
        ("hardware",1,"¿Qué componente distribuye energía eléctrica a las piezas de una PC?","Fuente de alimentación","Tarjeta de red","Disipador","La fuente convierte la entrada y entrega rieles de alimentación al equipo."),
        ("hardware",2,"¿Para qué sirve un disipador en el procesador?","Transferir calor al aire","Aumentar la memoria RAM","Cifrar el disco","El disipador evacua calor para mantener una temperatura segura."),
        ("hardware",2,"¿Qué interfaz suele conectar una tarjeta gráfica de escritorio?","PCI Express","RJ-11","SATA de datos únicamente","PCI Express es la interfaz de expansión habitual para GPU."),
        ("hardware",2,"¿Qué describe la capacidad de una batería expresada en Wh?","Energía que puede suministrar","Frecuencia de actualización","Velocidad de red","Los watt-hora expresan energía almacenada o entregable."),
        ("operating_systems",1,"¿Qué programa administra procesos, memoria y dispositivos?","Sistema operativo","Compilador únicamente","Navegador web","El sistema operativo coordina recursos y ofrece servicios a las aplicaciones."),
        ("operating_systems",1,"¿Qué es un archivo ejecutable?","Un archivo que contiene instrucciones ejecutables","Una carpeta de respaldo","Una conexión física","Un ejecutable contiene código que el sistema puede iniciar."),
        ("operating_systems",2,"¿Qué función tiene un controlador de dispositivo?","Permitir que el sistema operativo use el hardware","Aumentar la resolución de cualquier imagen","Reemplazar la CPU","El controlador adapta la comunicación entre el sistema y el dispositivo."),
        ("operating_systems",2,"¿Qué representa una cuenta con permisos de administrador?","Una cuenta autorizada para cambiar la configuración del sistema","Una cuenta sin contraseña por definición","Una cuenta que solo puede leer archivos","Los permisos administrativos permiten realizar cambios protegidos."),
        ("operating_systems",3,"¿Por qué conviene instalar actualizaciones de seguridad?","Corrigen vulnerabilidades conocidas","Duplican automáticamente la RAM","Eliminan la necesidad de respaldos","Las actualizaciones corrigen fallos explotables y mejoran la seguridad."),
    ],
    2: [
        ("databases",1,"¿Qué identifica de forma única cada fila de una tabla?","Clave primaria","Clave foránea","Índice visual","La clave primaria distingue de forma única cada registro."),
        ("databases",1,"¿Qué lenguaje se usa comúnmente para consultar bases relacionales?","SQL","HTML","CSS","SQL permite definir, consultar y modificar datos relacionales."),
        ("databases",2,"¿Qué cláusula filtra filas en una consulta SQL?","WHERE","ORDER BY","CREATE","WHERE aplica una condición para seleccionar filas."),
        ("databases",2,"¿Qué relación expresa una clave foránea?","Referencia a una clave de otra tabla","Copia cifrada de toda la base","Orden de almacenamiento físico","La clave foránea enlaza registros relacionados entre tablas."),
        ("databases",2,"¿Qué propiedad ACID asegura que una transacción se completa toda o no se aplica?","Atomicidad","Aislamiento","Durabilidad","Atomicidad evita que una transacción quede aplicada parcialmente."),
        ("databases",3,"¿Qué anomalía ayuda a reducir la normalización?","Duplicación y dependencias inconsistentes","Cifrado del tráfico","Pérdida de paquetes de red","La normalización organiza datos para reducir redundancia y anomalías."),
        ("databases",3,"¿Qué operación combina filas relacionadas de dos tablas?","JOIN","DROP","TRUNCATE","JOIN relaciona filas usando columnas coincidentes."),
        ("programming",1,"¿Qué estructura repite instrucciones mientras una condición sea verdadera?","Bucle","Constante","Comentario","Un bucle ejecuta repetidamente su bloque según una condición."),
        ("programming",1,"¿Qué almacena una variable?","Un valor que un programa puede consultar o cambiar","Un conector de red","Una instrucción de apagado","Una variable nombra un dato usado por el programa."),
        ("programming",2,"¿Qué devuelve una función con la instrucción return?","Un resultado al código que la llamó","Una tabla de base de datos","Una dirección MAC","return entrega el valor de salida de una función."),
        ("programming",2,"¿Qué estructura permite escoger entre alternativas según una condición?","Condicional","Bucle infinito","Importación de recurso","Una estructura condicional ejecuta ramas según una expresión booleana."),
        ("programming",3,"¿Qué característica distingue una lista enlazada de un arreglo contiguo?","Cada nodo almacena enlaces al siguiente elemento","Sus elementos siempre están ordenados","No permite insertar valores","Los nodos de una lista se conectan mediante referencias."),
        ("servers",1,"¿Qué servicio suele ofrecer un servidor web?","Entregar contenido HTTP a clientes","Medir voltaje","Imprimir sin controlador","Un servidor web responde solicitudes HTTP/HTTPS."),
        ("servers",2,"¿Qué dato ayuda a investigar un error de servicio?","Registros de eventos","Color de la carcasa","Resolución del escritorio","Los registros documentan eventos y fallos del servicio."),
        ("servers",2,"¿Qué aporta una fuente redundante en un servidor?","Mantiene alimentación si una fuente falla","Duplica la capacidad del disco","Evita cualquier ataque","La redundancia reduce el riesgo de interrupción por fallo de una fuente."),
        ("servers",3,"¿Por qué se supervisa la temperatura de un rack?","Para evitar sobrecalentamiento y fallas","Para mejorar el DNS","Para comprimir registros","El monitoreo térmico ayuda a evitar daños y apagados por calor."),
        ("cybersecurity",1,"¿Qué caracteriza una contraseña robusta?","Es larga y difícil de adivinar","Usa el nombre público del usuario","Se comparte con el equipo","Una contraseña larga y única reduce ataques de adivinación."),
        ("cybersecurity",2,"¿Qué práctica reduce el impacto de ransomware?","Mantener respaldos aislados y probados","Desactivar todas las actualizaciones","Compartir permisos de administrador","Las copias aisladas permiten recuperar datos tras un cifrado malicioso."),
        ("cybersecurity",2,"¿Qué debes hacer ante un correo que solicita credenciales con urgencia?","Verificar el remitente por un canal confiable","Abrir todos sus adjuntos","Responder enviando la contraseña","La verificación independiente ayuda a detectar phishing."),
        ("cybersecurity",3,"¿Qué principio limita los permisos a lo estrictamente necesario?","Mínimo privilegio","Disponibilidad absoluta","Compresión sin pérdida","El mínimo privilegio reduce el daño potencial de una cuenta comprometida."),
    ],
    3: [
        ("networking",1,"¿Qué dispositivo conecta redes IP distintas y reenvía paquetes?","Router","Switch de capa 2 únicamente","Punto de acceso sin enrutamiento","El router reenvía tráfico entre redes según sus rutas."),
        ("networking",1,"¿Qué equipo conecta dispositivos dentro de una LAN cableada?","Switch","Módem de audio","Impresora de red","El switch reenvía tramas entre puertos de una red local."),
        ("networking",2,"¿Qué servicio traduce nombres de dominio a registros como direcciones IP?","DNS","DHCP","NTP","DNS resuelve nombres y otros registros publicados en la zona."),
        ("networking",2,"¿Qué servicio asigna automáticamente configuración IP a clientes?","DHCP","DNS","SSH","DHCP entrega direcciones y parámetros de red a los clientes."),
        ("ip_addressing",1,"¿Cuál de estas direcciones pertenece al rango privado IPv4?","192.168.1.20","8.8.8.8","203.0.113.10","192.168.0.0/16 está reservado para redes privadas."),
        ("ip_addressing",2,"¿Qué identifica el prefijo /24 en una dirección IPv4?","Los primeros 24 bits corresponden a la red","La dirección tiene 24 octetos","El equipo puede usar 24 routers","/24 indica que 24 bits forman el prefijo de red."),
        ("ip_addressing",2,"¿Qué dirección se utiliza para probar la pila IP local IPv4?","127.0.0.1","255.255.255.255","0.0.0.0 como servidor universal","127.0.0.1 es la dirección loopback de IPv4."),
        ("ip_addressing",3,"¿Qué permite una máscara de subred?","Separar la parte de red y la parte de host","Cifrar cada paquete","Asignar nombres DNS","La máscara determina qué bits identifican la subred."),
        ("network_protocols",1,"¿Qué protocolo entrega páginas web sin cifrado de transporte?","HTTP","HTTPS","SFTP","HTTP no cifra por sí mismo la conexión."),
        ("network_protocols",2,"¿Qué añade TLS al tráfico web HTTPS?","Cifrado e integridad del canal, con autenticación del servidor","Asignación de direcciones IP","Compresión obligatoria de imágenes","TLS protege el canal y permite validar la identidad del servidor."),
        ("network_protocols",2,"¿Qué protocolo se usa para administración remota cifrada de equipos?","SSH","Telnet sin cifrado","TFTP","SSH cifra la sesión y es habitual para administración remota."),
        ("network_protocols",3,"¿Qué protocolo de transporte ofrece entrega ordenada y control de conexión?","TCP","UDP","ARP","TCP mantiene una conexión y controla orden y retransmisiones."),
        ("network_protocols",2,"¿Qué uso es apropiado para UDP?","Transmisión en tiempo real que tolera alguna pérdida","Transferencia bancaria que requiere entrega ordenada","Resolver nombres DNS exclusivamente","UDP evita la conexión y puede ser útil cuando importa reducir latencia."),
        ("telecommunications",1,"¿Qué unidad expresa la frecuencia de una señal?","Hertz","Voltios por metro","Bytes por segundo","El hertz equivale a un ciclo por segundo."),
        ("telecommunications",2,"¿Qué puede provocar interferencia entre redes Wi-Fi cercanas?","Canales superpuestos en la misma banda","Más memoria RAM en un cliente","Una máscara de subred más corta","Canales superpuestos pueden aumentar contención e interferencia."),
        ("telecommunications",2,"¿Qué indica RSSI en un enlace inalámbrico?","Una estimación de la potencia recibida","La velocidad del procesador","La cantidad de dominios DNS","RSSI representa la intensidad de señal recibida, según el dispositivo."),
        ("telecommunications",3,"¿Qué conviene hacer con una antena direccional para enlazar otro punto?","Orientarla hacia el punto remoto y ajustar la polarización","Cubrirla con metal","Desconectar su puesta a tierra","La orientación y polarización influyen en la calidad del enlace."),
        ("networking",2,"¿Qué comando suele mostrar saltos de una ruta IP?","traceroute o tracert","format","chmod","traceroute y tracert muestran los saltos observados hacia un destino."),
        ("networking",3,"¿Qué hace ARP en una LAN IPv4?","Asocia una dirección IPv4 local con una dirección MAC","Cifra solicitudes web","Asigna direcciones públicas","ARP resuelve la dirección de enlace para un vecino IPv4 local."),
        ("networking",3,"¿Qué función cumple una puerta de enlace predeterminada?","Envía tráfico hacia redes que no son locales","Reemplaza el servidor DNS","Asigna el nombre del equipo","El host envía a su gateway el tráfico cuyo destino no está en su subred."),
    ],
    4: [
        ("automation",1,"¿Qué dispositivo detecta una pieza sin tocarla?","Sensor de proximidad","Actuador lineal","Contactor de salida","Un sensor de proximidad detecta objetos dentro de su alcance."),
        ("automation",1,"¿Qué componente ejecuta una acción física en un sistema automatizado?","Actuador","Sensor pasivo","Base de datos","El actuador convierte una señal de control en una acción física."),
        ("automation",2,"¿Qué representa un PLC en una celda industrial?","Controlador lógico programable","Protocolo de correo","Fuente de datos exclusivamente","El PLC ejecuta lógica de control y lee entradas industriales."),
        ("automation",2,"¿Qué hace un paro de emergencia correctamente diseñado?","Lleva la máquina a un estado de riesgo reducido","Aumenta la velocidad del motor","Reinicia el PLC sin revisar","El paro de emergencia reduce el riesgo mediante una función de seguridad."),
        ("automation",2,"¿Qué elemento compara una señal medida con una referencia para corregir el proceso?","Controlador","Filtro de aire","Convertidor de archivo","El controlador calcula la acción a partir del error entre medición y referencia."),
        ("automation",3,"¿Qué significa realimentación en un sistema de control?","Usar la salida medida para ajustar la entrada","Desconectar todos los sensores","Repetir el ciclo sin medir","La realimentación permite corregir el comportamiento según la salida observada."),
        ("algorithms",1,"¿Qué propiedad debe tener un algoritmo para resolver una tarea?","Pasos claros y finitos","Instrucciones contradictorias","Un bucle necesariamente infinito","Un algoritmo define pasos precisos que terminan para entradas válidas."),
        ("algorithms",2,"¿Qué estructura de datos sigue el principio último en entrar, primero en salir?","Pila","Cola FIFO","Árbol binario siempre balanceado","Una pila utiliza el orden LIFO."),
        ("algorithms",2,"¿Qué estructura procesa primero el elemento que llegó antes?","Cola FIFO","Pila LIFO","Grafo no dirigido","Una cola FIFO atiende elementos según su orden de llegada."),
        ("algorithms",3,"¿Qué complejidad describe una búsqueda binaria en una lista ordenada?","O(log n)","O(n²)","O(2ⁿ)","Cada paso descarta aproximadamente la mitad del rango de búsqueda."),
        ("algorithms",3,"¿Qué técnica resuelve un problema dividiéndolo en subproblemas superpuestos y guardando resultados?","Programación dinámica","Búsqueda lineal sin memoria","Cifrado simétrico","La programación dinámica reutiliza resultados de subproblemas."),
        ("software_engineering",1,"¿Qué representa una prueba unitaria?","Verifica una unidad pequeña de código de forma aislada","Mide el FPS del juego","Instala el programa en producción","Una prueba unitaria valida el comportamiento de una función o componente reducido."),
        ("software_engineering",2,"¿Qué busca una revisión de código?","Detectar errores y mejorar claridad antes de integrar cambios","Cambiar el lenguaje del proyecto","Eliminar las pruebas","La revisión permite encontrar defectos y compartir criterios técnicos."),
        ("software_engineering",2,"¿Qué documento registra cambios importantes entre versiones?","Changelog","Archivo de caché","Volcado de memoria","Un changelog resume cambios relevantes por versión."),
        ("software_engineering",3,"¿Qué principio reduce dependencias innecesarias entre módulos?","Acoplamiento bajo","Estado global compartido por todo el programa","Duplicación de lógica","El acoplamiento bajo permite cambiar módulos con menos efectos laterales."),
        ("industrial_safety",1,"¿Qué debe hacerse antes de intervenir un motor eléctrico?","Aislar, bloquear y verificar ausencia de energía","Retirar la guarda con el motor encendido","Puentea el sensor de seguridad","El bloqueo y verificación previenen energización inesperada."),
        ("industrial_safety",2,"¿Qué dato se revisa si un motor se sobrecalienta?","Carga, ventilación y corriente","Color de la pantalla HMI","Nombre del operador únicamente","Carga excesiva o mala ventilación pueden elevar la temperatura."),
        ("industrial_safety",2,"¿Qué acción es correcta ante una fuga en un pasillo?","Aislar y señalizar el área antes de intervenir","Dejar transitar al personal","Ocultar la fuga con una caja","Aislar y señalizar reduce la exposición mientras se corrige la fuga."),
        ("cybersecurity",2,"¿Qué práctica protege una interfaz de control industrial expuesta?","Segmentarla y limitar el acceso con controles autenticados","Publicarla sin contraseña","Compartir una cuenta común","Segmentación y acceso controlado reducen superficie de ataque."),
        ("cybersecurity",3,"¿Qué principio evita que un usuario de mantenimiento tenga permisos innecesarios?","Mínimo privilegio","Contraseña compartida","Acceso anónimo","El mínimo privilegio limita cada cuenta a las tareas requeridas."),
    ],
    5: [
        ("electrical_safety",1,"¿Qué se debe hacer antes de revisar un tablero de cafetería?","Aislar la alimentación y verificar ausencia de tensión","Cambiar el fusible con el tablero energizado","Puentea la protección","Aísla y mide antes de manipular el tablero."),
        ("electrical_safety",1,"¿Qué hace un interruptor termomagnético?","Protege ante sobrecargas y cortocircuitos","Regula el volumen del sistema de audio","Almacena energía de respaldo","Su disparo térmico y magnético interrumpe corrientes peligrosas."),
        ("electrical_safety",2,"¿Qué haces si un interruptor vuelve a dispararse?","Investigar la causa antes de rearmarlo","Sostener la palanca arriba","Instalar uno de mayor corriente sin cálculo","No se debe forzar una protección que sigue actuando."),
        ("emergency_power",1,"¿Qué mantiene iluminada una ruta durante un corte de energía?","Circuito de iluminación de emergencia","Iluminación decorativa del comedor","Pantalla de una caja registradora","La iluminación de emergencia conserva una ruta visible durante el corte."),
        ("emergency_power",2,"¿Qué prueba comprueba si una lámpara autónoma conserva energía?","Prueba funcional y revisión de batería","Cambiar el color del indicador","Desconectar el cargador permanentemente","Una prueba funcional confirma que la unidad responde ante una falla de red."),
        ("food_service_safety",1,"¿Por qué se evita el contacto de cables dañados con superficies húmedas?","El agua y la humedad aumentan el riesgo de choque","El agua mejora el aislamiento eléctrico","La humedad reinicia el servidor","La humedad puede facilitar trayectorias de corriente peligrosas."),
        ("food_service_safety",2,"¿Qué debe hacerse con un equipo de cocina que tiene cable pelado?","Desconectarlo de forma segura y reportarlo para reparación","Cubrirlo con papel y seguir usándolo","Aumentar su voltaje","Un cable dañado debe retirarse de servicio y repararse correctamente."),
        ("diagnostics",1,"¿Qué significa que un fusible esté abierto?","Se interrumpió la continuidad del circuito","La resistencia se volvió cero","El equipo está conectado a tierra","Un fusible abierto impide que la corriente siga por esa rama."),
        ("diagnostics",2,"¿Qué prueba ayuda a encontrar un conductor interrumpido?","Continuidad con el circuito desenergizado","Brillo de la pantalla","Temperatura del refrigerador","La prueba de continuidad detecta un camino eléctrico abierto."),
        ("diagnostics",2,"¿Qué revisas primero si varias luminarias dejan de funcionar?","Protección, alimentación y conexiones comunes","Cambiar todas las lámparas al azar","Subir el voltaje de la fuente","Un punto común de alimentación puede afectar varias luminarias."),
        ("maintenance",1,"¿Para qué se registra una reparación?","Para conservar historial y facilitar diagnósticos futuros","Para reemplazar las protecciones","Para evitar probar el equipo","El registro permite rastrear fallas y tareas anteriores."),
        ("maintenance",2,"¿Qué confirma que el circuito reparado está listo?","Prueba segura y registro del resultado","Que el indicador se ve encendido desde lejos","Que la carcasa está cerrada sin inspección","Se debe comprobar funcionamiento y documentar la prueba."),
        ("maintenance",2,"¿Qué se debe hacer con herramientas antes de reenergizar?","Retirarlas y revisar las conexiones","Dejarlas dentro del tablero","Usarlas para fijar el interruptor","El área debe quedar despejada antes de volver a alimentar el circuito."),
        ("energy",1,"¿Qué unidad mide la potencia eléctrica?","Watt","Ohm","Hertz por metro","El watt expresa potencia, energía transferida por unidad de tiempo."),
        ("energy",2,"¿Qué puede causar una sobrecarga en un circuito?","Conectar cargas cuya corriente total supera su capacidad","Usar una etiqueta de mantenimiento","Medir la continuidad sin tensión","La corriente excesiva puede calentar conductores y disparar protecciones."),
        ("energy",2,"¿Por qué conviene separar equipos de cocina de otros circuitos?","Para dimensionar y proteger las cargas de forma adecuada","Para que compartan siempre un solo fusible","Para evitar identificar los circuitos","La distribución adecuada evita sobrecargas y simplifica mantenimiento."),
        ("cybersecurity",1,"¿Qué práctica protege el panel digital de pedidos?","Usar cuentas individuales y contraseñas únicas","Dejar la sesión administrativa abierta","Pegar la contraseña en el mostrador","Las cuentas individuales permiten controlar el acceso y la actividad."),
        ("cybersecurity",2,"¿Qué debes hacer ante un enlace sospechoso de proveedor?","Verificarlo por un canal conocido antes de abrirlo","Ingresar credenciales para comprobarlo","Reenviarlo a todos los empleados","La verificación por un canal confiable reduce el riesgo de phishing."),
        ("backups",2,"¿Qué ayuda a recuperar el sistema de cobro tras un fallo de disco?","Respaldos recientes cuya restauración se haya probado","Un duplicado de la contraseña","Eliminar los registros","Un respaldo verificado permite recuperar datos y configuración."),
        ("networking",2,"¿Qué servicio asigna automáticamente direcciones a una terminal de caja?","DHCP","DNS exclusivamente","SSH","DHCP puede asignar dirección IP, gateway y DNS al cliente."),
    ],
    6: [
        ("electrical_distribution",1,"¿Qué función cumple un transformador de distribución?","Cambiar niveles de tensión mediante inducción","Almacenar archivos","Medir la humedad ambiental","El transformador transfiere energía y adapta niveles de tensión en corriente alterna."),
        ("electrical_distribution",1,"¿Qué mide un interruptor diferencial?","Desequilibrio entre corriente de ida y retorno","Frecuencia de un servidor","Temperatura de una lámpara","El diferencial detecta fugas comparando las corrientes de los conductores."),
        ("electrical_distribution",2,"¿Qué debe revisarse antes de rearmar una protección que disparó?","La causa del disparo y el estado seguro del circuito","El brillo de la señalización","La resolución del mapa","Antes de rearmar se identifica y corrige la condición que originó el disparo."),
        ("electrical_distribution",2,"¿Qué riesgo reduce una correcta puesta a tierra?","Tensiones peligrosas en partes conductoras expuestas","La latencia de red","El consumo de memoria RAM","La puesta a tierra ofrece un camino de protección ante fallas según el diseño."),
        ("generation",1,"¿Qué representa el factor de carga de un generador?","Relación entre carga aplicada y capacidad nominal","Tamaño físico del gabinete","Frecuencia de actualización del panel","El factor compara la potencia utilizada con la capacidad del equipo."),
        ("generation",2,"¿Qué puede indicar un aumento anormal de temperatura en el transformador?","Sobrecarga, mala ventilación o una falla","Mejor eficiencia garantizada","Una actualización pendiente de DNS","Temperatura elevada requiere revisar carga, refrigeración y condición del equipo."),
        ("generation",2,"¿Qué debe comprobarse antes de conectar un generador a una red?","Sincronización, protecciones y procedimiento autorizado","Que las luces tengan el mismo color","La contraseña del router","La conexión en paralelo requiere sincronización y coordinación de protecciones."),
        ("controls",1,"¿Qué componente conmuta una carga usando una señal de control?","Relé","Resistencia de medición únicamente","Conector de audio","Un relé usa una señal para abrir o cerrar contactos de otra parte del circuito."),
        ("controls",2,"¿Qué se inspecciona si un relé no cambia de estado?","Señal de control, bobina y alimentación","Solo la etiqueta exterior","El número de ventanas cercanas","La señal y la bobina determinan si el relé puede conmutar."),
        ("controls",2,"¿Qué hace un sensor de corriente en un tablero?","Mide o detecta la corriente que circula","Conecta dominios DNS","Almacena energía mecánica","El sensor proporciona una señal relacionada con la corriente del conductor."),
        ("automation",2,"¿Qué condición debería activar un apagado de seguridad?","Una condición peligrosa definida en el análisis de riesgos","Una variación de color del fondo","El cambio de nombre del operador","Las condiciones de seguridad deben derivarse del riesgo y llevar a un estado seguro."),
        ("automation",3,"¿Qué ventaja tiene una secuencia de arranque interbloqueada?","Evita iniciar equipos si faltan condiciones seguras","Elimina la necesidad de mantenimiento","Mantiene todos los motores siempre encendidos","Los interbloqueos impiden una acción hasta cumplir sus condiciones."),
        ("monitoring",1,"¿Qué unidad se usa para medir energía consumida por una instalación?","Kilowatt-hora","Ohm por segundo","Hertz cúbico","El kilowatt-hora cuantifica energía eléctrica utilizada."),
        ("monitoring",2,"¿Qué aporta registrar corriente y tensión a lo largo del tiempo?","Ayuda a detectar tendencias y anomalías","Aumenta físicamente la capacidad del cable","Cifra automáticamente la red","Las mediciones históricas permiten comparar operación y detectar cambios."),
        ("maintenance",2,"¿Qué prueba se realiza después de una reparación eléctrica?","Prueba funcional controlada y verificación de protecciones","Retirar la etiqueta antes de inspeccionar","Conectar todas las cargas a la vez","La prueba confirma la función sin exceder condiciones seguras."),
        ("maintenance",2,"¿Por qué se etiquetan los circuitos intervenidos?","Para identificar el trabajo y evitar una energización inadvertida","Para ocultar el número de circuito","Para reemplazar el bloqueo","El etiquetado comunica la intervención y complementa el aislamiento."),
        ("cybersecurity",2,"¿Qué medida protege un controlador industrial conectado a la red?","Segmentarlo y permitir solo accesos necesarios","Conectarlo directamente a una red pública","Usar una cuenta compartida sin registro","La segmentación y el acceso mínimo limitan exposición y movimiento lateral."),
        ("cybersecurity",3,"¿Qué es un inventario de activos industriales?","Registro de equipos, software y conexiones relevantes","Una lista de contraseñas públicas","Un historial de consumo de agua","El inventario ayuda a gestionar riesgos y planear actualizaciones."),
        ("networking",2,"¿Qué servicio traduce el nombre de un panel a su dirección IP?","DNS","NTP","DHCP exclusivamente","DNS resuelve nombres de host a registros de dirección."),
        ("networking",3,"¿Qué conviene verificar si un panel no alcanza su gateway?","Dirección IP, máscara, enlace y ruta local","El modelo del teclado","El brillo del monitor","La configuración IP y el enlace determinan el acceso a la puerta de enlace."),
    ],
}


def main() -> None:
    entries: list[dict[str, object]] = []
    for level, records in sorted(QUESTIONS.items()):
        if len(records) < 20:
            raise SystemExit(f"Level {level} has fewer than 20 questions")
        for index, (category, difficulty, prompt, correct, wrong_a, wrong_b, explanation) in enumerate(records, 1):
            question_id = f"l{level}_q{index:03d}"
            options = [
                {"id": f"{question_id}_correct", "text": correct},
                {"id": f"{question_id}_wrong_a", "text": wrong_a},
                {"id": f"{question_id}_wrong_b", "text": wrong_b},
            ]
            # Store correct options in varying original positions too; runtime still uses IDs.
            position = (index + level) % 3
            options[0], options[position] = options[position], options[0]
            entries.append({
                "id": question_id,
                "category": category,
                "difficulty": difficulty,
                "prompt": prompt,
                "options": options,
                "correct_option_id": f"{question_id}_correct",
                "explanation": explanation,
                "levels": [level],
                "authorized_character": "any",
            })
    destination = Path(__file__).resolve().parents[1] / "data" / "question_bank.json"
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_text(json.dumps({"version": 1, "questions": entries}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {len(entries)} questions to {destination}")


if __name__ == "__main__":
    main()
