*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
* domínguez
* Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
*CACTUS
*Lógica de los cactus.
*Se mueven en filas ocupando todo el ancho de la zona del jueg
*Y can cayendose actualizando la coord Y. Cada fila se selecciona
*De un patrón leido e un fichero PATRONES.TXT

*Cada celda puede ser: vacía/cactus/cactus diparable/flor

*FORMATO PATRONES.TXT
*  . = vacio   N = cactus normal  D = cactus disparable
*Cada fila mide 16 caracteres
*También hay patrones por defecto en este fichero
*-----------------------------------------------------------


*EL MÓDULO SE DIVIDE EN DOS BLOQUES DE SUBRUTINAS

*1. SUBRUTINAS DE LEER Y ANALIZAR LOS PATRONES DEL TXT

* El programa ha de leer el ficheroy parsear
*  el ficheroo

* Llama a la subrutina CACTUS_CARGAR_PATRONES, 
* que es la principal,
*Esta llama a CAC_LEER_FICHERO y tras leerlos
* llama a CAC_PARSEAR

*CAC_LEER_FICHERO : Abre PATRONES.txt en modo lectura y usa 
*La subrutina de SYSTEM para abrir el archivo y para leerlo
*Lee hasta CAC_BUF_TAM bytes (16)

*CAC_PARSEAR Convierte lo que ha leido en los datos que tocan


*2. SUBRUTINAS DE LÓGICAS DEL CACTUS

*Contiene toda la lógica del cactus, su inicialización, redibujado, colisión...

*CACTUS_INIT: Pone todas las ranuras de CAC_FILASS en activo
*Pone 0 en CAC_FILAS_REST (Ningún patrón activo ahora mismo)
*carga SPAWN_TIEMPO en CAC_TEMP, esto para que pause antes de enviarlo

*CACTUS_UPDATE: Ejecuta la lógica del cactus, solo llama a suburtinas
*Llama a CAC_MOVER, CAC_GENERAR y CAC_COLISION_JUGADOR

*CAC_MOVER :Desplaza hacia abajo las filas enteras y si llegan al final las libera

*CAC_GENERAR: Baja el temporizador (CAC_TEMP) y cuando es 0 mira si CAC_FILAS_REST es 0
*si lo es, no quedan filas en este parón por lo que busca otro, y llama a CAC_ELEGIR_PATRON
*Llama luego a CAC_CREAR_FILA y crea la fila

;CAC_ELEGIR_PATRON: Elige el patrón al azar de CAC_PAT_TABLA, usando el número aleatorio de
;SYSTEM, también evita que se use el último, y carga CAC_PTR_FILA y CAC_FILAS_REST

*CAC_CREAR_FILA: Crea una fila, busca la primera ranura que tenga 0 en FILA_ACTIVA y si no 
;hay ninguna devuelve 0 en D0.B. Sino fija FILA_Y = CAC_Y_INICIO, pone FILA_ACTIVA en 1 y copia
* Las columnas, luego devuelve 1 en D0.B confirmando que se ha creado.

*CAC_COLISION_JUGADOR: Calcula las colisiones





*-----------------------------------------------------------
CACTUS_CARGAR_PATRONES
*Esta subrutina lee el fichero de patrones
*Pone a 0 el numero de patrones, llama a leer el fichero y 
*Si ha leido llama a la subrutina de parsear. Si no existe copia
*Los patrones por defecto y los parsea
*I: Nada
*O: Nada
*Reg modificados: nda
*-----------------------------------------------------------
    MOVEM.L D0, -(A7)
    CLR.W   CAC_NUM_PATRONES

    BSR     CAC_LEER_FICHERO        ;bytes leidos en D0.L
    TST.L D0
    BEQ .FIN ;no se ha leido nada
    BSR     CAC_PARSEAR

.FIN:
    MOVEM.L (A7)+, D0
    RTS
 
*-----------------------------------------------------------
CAC_LEER_FICHERO:
*Descripcion: Lee el fichero de patrones y lo pone en el buffer
*Abre PATRONES.TXT en modo lectura, lee hasta 16 bytes, cierra
*el archivo y devuelve el número de bytes leídos
*I: nada
*O: D0.L = bytes leidos
*Registros modificados: D0
*-----------------------------------------------------------
    MOVEM.L D1-D2/D4/A0/A2, -(A7)


    LEA     CAC_ARCHIVO_NOMBRE, A0 ;cargamos en A0 el nombre del fichero
    CLR.L   D1 ;0 en D1 = abrir uno que ya existe
    BSR     ABRIR_ARCHIVO
    TST.W   D0 ;ABRIR_ARCHIVO devuelve 0 en D0 si va todo bien
    BNE     .ERROR ;D1.L = ID del archivo

    LEA     CAC_BUFFER, A2          ;A2 = donde va el siguiente byte
    CLR.L   D4                      ;D4 es un contador de bytes leidos
.LEER_BYTE:
    CMP.L   #CAC_BUF_TAM, D4 ;Si se leyeron los maximos está lleno
    BGE     .CERRAR 
    CLR.B   (A2) ;Dejamos el byte en 0
    MOVEA.L A2, A0 ;Lo pasamos a A0
    MOVE.L  #1, D2  ;D0 = 1 (Para LEER_ARCHIVO que le dice que lee solo 1B)
    BSR     LEER_ARCHIVO            ;D0.W = estado, D2.L = bytes leidos
    CMP.W   #2, D0 ; Si D0 == 2 error
    BGE     .CERRAR ;dejamos de leer
    TST.L   D2 ;Si D2 es 0 no lleg´ningun byte, cerramos
    BEQ     .CERRAR 
    TST.B   (A2) ;IGUAL
    BEQ     .CERRAR 
    ADDQ.L  #1, A2 ;A2++
    ADDQ.L  #1, D4 ;D4++
    BRA     .LEER_BYTE ;Vuelve a leer un byte

.CERRAR:
    ;Cierra el archivo
    BSR     CERRAR_ARCHIVO
    MOVE.L  D4, D0 ;Ponemos el total de bytes leidos en D0
    BRA     .FIN

.ERROR:
    ;Si hay algun error lo cleareamos 
    CLR.L   D0

.FIN:
    MOVEM.L (A7)+, D1-D2/D4/A0/A2
    RTS



*-----------------------------------------------------------
CAC_PARSEAR:
*Descripcion: Analiza el texto y lo convierte en un tipo de celda
*(0 vacio, 1 normal, 2 disparable)
*Entrada: D0.L = bytes de texto en CAC_BUFFER
*Salida: (CAC_NUM_PATRONES), (CAC_PAT_TABLA)
*Registros modificados: nada
*
*-----------------------------------------------------------
    MOVEM.L D0-D5/A0-A4, -(A7)

    LEA     CAC_BUFFER, A1 ;Cargamos el buffer en A1
    MOVEA.L A1, A2 ;Lo pasamos a A2
    ;D0 funciona como indice
    LEA     0(A1,D0.L), A3 ; cargamos en A3 la dirección de A1 +D0
    LEA     CAC_PAT_TABLA, A0 ;Cargamos la tabla de patrones en A0
    
    ;Cleareamos registros para usarlos
    CLR.L   D0 
    CLR.W   D2
    CLR.W   D3
    CLR.W   D4

.LEER:
    ;Siempre que A1 esté por debajo de A3 lee un byte
    CMPA.L  A3, A1 
    BLT     .HAY_CHAR
    
    
    ;Esto para comparar si se ha terminado el texto
    ;D0 debería valer 0 al acabar el fichero pq .LEER
    ;Lo clearea
    
    ;Por eso, si es 2 o más ya se han hecho los dos
    ;cierres
    ;saltamos a fin de texto
    CMP.W   #2, D0
    BGE     .FIN_TEXTO
    ;Si aun no llegó a 2 le suma 1 y salta a FIN_LINEA
    ;Es decir, que hace lo que haría si hubiese leido un 
    ;\n
    ADDQ.W  #1, D0
    BRA     .FIN_LINEA
    
;Leer caracteres
.HAY_CHAR:
    ;Leemos un byte con postincremento de A1 y lo metemos en D1
    MOVE.B  (A1)+, D1
    CMP.B   #10, D1 ;Si es un 10 es un salto de linea
    BEQ     .FIN_LINEA
    
    ;El programa fallaba y por lo visto era por una cosa de windows
    ;que el fichero tenia un carácter llamado CR (Carriage Return) 
    ;con ASCII 13. Con esto se lo salta. Si es eso va a leer directo
    CMP.B   #13, D1
    BEQ     .LEER

    CLR.B   D5 ;En D5 tenemos el valor de la celda
    
    ;Lo comparamos con los valores posibles y saltamos a cada caso
    
    CMP.B   #'N', D1
    BEQ     .ES_N
    CMP.B   #'n', D1
    BEQ     .ES_N
    CMP.B   #'D', D1
    BEQ     .ES_D
    CMP.B   #'d', D1
    BEQ     .ES_D
    BRA     .GUARDAR ;cualquier otro caracter será vacío


;N es una celda normal, pone el valor de CELDA_NORMAL en D5
.ES_N:
    MOVE.B  #CELDA_NORMAL, D5
    BRA     .GUARDAR


;D es una celda con flor las que son disparables
.ES_D:
    MOVE.B  #CELDA_DISP, D5
    
;Guarda en al fila actual y cuenta columnas
.GUARDAR:
    CMP.W   #CAC_COLS, D2 ;Si D2 ya llegó a mirar 16 columnas
    BGE     .SIG_COL    ;no sigue mirando la siguiente
    
    MOVE.B  D5, 0(A2,D2.W) ;Escribe el valor de celda en la posición 0(A2,D2) A2+D2.
    ;(Si ya son 16 esto no lo haría e iría directo a la siguiente columna)
    
.SIG_COL:
    ADDQ.W  #1, D2
    BRA     .LEER
    
;Valida que tipo de linea terminó

;D2 es el numero de columnas
.FIN_LINEA:
    CMP.W   #CAC_COLS, D2 ;Si es de la misma longitud 
                          ;es una fila válida
    BEQ     .FILA_VALIDA
    TST.W   D2 ;Si es 0 está vacía
    BEQ     .LINEA_VACIA
    CLR.W   D2 ;Si no tiene exactamente la longitud que toca
    ;que en principio es 16, salta
    BRA     .LEER

;La fila es válida
.FILA_VALIDA:
    TST.W   D3 ;D3 tiene número de filas del patrón actual
    ;Si no es 0 no es la primera
    BNE     .NO_PRIMERA
    MOVEA.L A2, A4 ;Caso que sea la primera
    
.NO_PRIMERA:
    LEA     CAC_COLS(A2), A2 ;Carga las columnas
                            ;Mantiene A4(no es la primera fila)
    ADDQ.W  #1, D3 ;Número de filas del patrón++
    CLR.W   D2
    BRA     .LEER

.LINEA_VACIA: ;Aquí la linea está vacía
    TST.W   D3 ;Si d3 está vacío no hay ningún patrón abierto
    BEQ     .LEER  ;vuelve a leer otro
    CMP.W   #CAC_MAX_PATRONES, D4 ;Miras si D4 ha llegado al limite
    BGE     .PAT_LLENA ;si es asi la descarta
    ;si no lo es, cargamos A4 en A0 con postincremento
    MOVE.L  A4, (A0)+
    ;Cargamos el numero de filas del patron actual en A0 con postincremento               
    MOVE.W  D3, (A0)+            
    ADDQ.W  #1, D4 ;D4++ (Numero de patrones validos guardados)
    
    
.PAT_LLENA:
    CLR.W   D3
    BRA     .LEER
    ;Cierra el parseo
.FIN_TEXTO:
    MOVE.W  D4, CAC_NUM_PATRONES
    MOVEM.L (A7)+, D0-D5/A0-A4
    RTS

*-----------------------------------------------------------
CACTUS_INIT:
*Libera todas las filas y reinicia el generador.

*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D0/A0, -(A7)

    LEA     CAC_FILAS, A0 ;Cargamos en A0 las filas
    MOVE.W  #MAX_FILAS-1, D0 ;Servirá de contador para vaciar todo
.LIMPIAR:
    CLR.B   FILA_ACTIVA(A0) ;Vaciamos la fila activa de A0
    LEA     FILA_TAM(A0), A0
    DBRA    D0, .LIMPIAR

    CLR.W   CAC_FILAS_REST     ;Vacía las filsa  restantes
    MOVE.W  #SPAWN_TIEMPO, CAC_TEMP ;Carga el temporizador inicial
    MOVE.W  #-1, CAC_PAT_ULTIMO ;Reseteo CAC_PAT_ULTIMO

    MOVEM.L (A7)+, D0/A0
    RTS

*-----------------------------------------------------------
CACTUS_UPDATE:
*Descripcion: Llama a las subrutinas para actualizar
*Entrada: nada
*Salida: nada
*Registros modificados: nada
*-----------------------------------------------------------
    BSR     CAC_MOVER
    BSR     CAC_GENERAR
    BSR     CAC_COLISION_JUGADOR
    RTS

*-----------------------------------------------------------
CAC_MOVER:
*Descripcion: Baja un total de CAC_VEL pixeles la fila de
;cactus 
*Entrada: nada
*Salida: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D0/D2/A0, -(A7)
    ;Esto para recorrer todas las filas
    LEA     CAC_FILAS, A0 ;Cargamos las filass en A0
    MOVE.W  #MAX_FILAS-1, D2
    
    ;Este bucle recorre todas las ranuras, si una fila está activa 
    ;suma CAC_VEL a FILA_Y, si está al final (>= CAC_Y_FIN) la 
    ;borra y marca su ranura Como activa
.BUCLE:
    TST.B   FILA_ACTIVA(A0)
    BEQ     .SIG
    MOVE.W  FILA_Y(A0), D0 ;Tenemos en D0 la coord Y de la fila
    ADD.W   #CAC_VEL, D0 ;Le sumamos la velocidad
    CMP.W   #CAC_Y_FIN, D0 ;Si es mayor a la final la borramos
    BLT     .GUARDAR
    BSR     CAC_BORRAR_FILA   ;se borra donde estaba dibujada
    CLR.B   FILA_ACTIVA(A0)
    BRA     .SIG
.GUARDAR:
    MOVE.W  D0, FILA_Y(A0) 
.SIG:
    LEA     FILA_TAM(A0), A0
    DBRA    D2, .BUCLE

    MOVEM.L (A7)+, D0/D2/A0
    RTS

*-----------------------------------------------------------
CAC_GENERAR:
*Gestiona el temporizador, cuando llega a 0 llama a elegir patrón
*e intenta crear una fila, si la crea, avanza CAC_PTR_FILA, 
* le resta 1 a filas restanates
*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D0, -(A7)
    ;Mira la cuenta atrás, si es 0, ya toca, sino, le resta 1
    TST.W   CAC_TEMP
    BEQ     .TOCA
    SUBQ.W  #1, CAC_TEMP ;Temporizador--
    BNE     .FIN ;todavia no toca


;Aquí toca generar otra fila
.TOCA:
    TST.W   CAC_FILAS_REST ;Mira cuantas filas restantes hay
    BNE     .CREAR ; si no es 0 significa que seguimos con el patron actual
    
    BSR     CAC_ELEGIR_PATRON ; Si es 0 selecciona un patrón nuevo 
    TST.W   CAC_FILAS_REST ;Mira otra vez cuantas filass restantes hay
    BNE     .CREAR ;Si no es 0 significa que seguimos en el patron actual
    
    MOVE.W  #SPAWN_TIEMPO, CAC_TEMP ;Si no hay patrones validos reinicia el 
                                    ;temporizador
    BRA     .FIN


.CREAR:
    
    BSR     CAC_CREAR_FILA ;Va a crear la fila. 
    ; si D0 = 1 habia una ranura libre
    TST.B   D0
    BEQ     .FIN ;No se pudo crear la fila
    
    ADD.L   #CAC_COLS, CAC_PTR_FILA ;Le sumamos las columnas (16)
    SUBQ.W  #1, CAC_FILAS_REST ; Filas restantes--
    BNE     .ENTRE_FILAS ;Si aun quedan filas
    MOVE.W  #SPAWN_TIEMPO, CAC_TEMP ;fin del patron
    BRA     .FIN
    
.ENTRE_FILAS:
    MOVE.W  #CAC_ESPACIO_FILAS, CAC_TEMP ;cargamos CAC_ESPACIO_FILAS en CAC_TEMP

.FIN:
    MOVEM.L (A7)+, D0
    RTS

*-----------------------------------------------------------
CAC_ELEGIR_PATRON:
*Descripcion: Elige un patrón al azar, y elige el patrón, evitando 
*elegir el anterior y cargando los datos del patrón que ha elegido
*I: nada
*O: (CAC_PTR_FILA), (CAC_FILAS_REST)
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D1-D2/A0, -(A7)

    MOVE.W  CAC_NUM_PATRONES, D2 ;Cargamos el número de patrones en D2
    BEQ     .FIN                    ;Si no hay, fin
    MOVE.W  D2, D1          ;Copiamos D2 en D1
    BSR     GENERAR_ALEATORIO       ;Generamos un numero aleatorio

    CMP.W   #1, D2 ;Si solo hay uno, lo usamos
    BLE     .USAR                 
    CMP.W   CAC_PAT_ULTIMO, D1 ;Comparamos con el indice
    BNE     .USAR ;Si es distinto al ultimo patron se queda con ese
    ADDQ.W  #1, D1  ; si es el mismo le suma 1        
    CMP.W   D2, D1 ; si al sumar se pasa del total que hay vuelve 
                    ;al principio con el clr d1
    BLT     .USAR
    CLR.W   D1

.USAR:
    MOVE.W  D1, CAC_PAT_ULTIMO ;Metemos D1 en el último patrón
    MULU.W  #CAC_PAT_TAM, D1 ;Lo multiplicamos por el tamaño
    LEA     CAC_PAT_TABLA, A0 ; A0 ahora apunta a la entrada de cac_pat_tabla
    ADDA.L  D1, A0
    ;Lee los 4 bytes del puntero y los 2 bytes del total de filas (.L Y .W)
    MOVE.L  (A0)+, CAC_PTR_FILA
    MOVE.W  (A0), CAC_FILAS_REST

.FIN:
    MOVEM.L (A7)+, D1-D2/A0
    RTS

*-----------------------------------------------------------
CAC_CREAR_FILA:
*Descripcion: Busca una ranura libre y copia en ella la fila
*apuntada por CAC_PTR_FILA, arriba de la pantalla.
*I: (CAC_PTR_FILA)
*O: D0.B = 1 si se creo, 0 si no habia ranura libre
*Registros modificados: D0
*-----------------------------------------------------------
    MOVEM.L D1-D2/A0-A1, -(A7)

    LEA     CAC_FILAS, A0
    MOVE.W  #MAX_FILAS-1, D1 ;contador para el dbra
.BUSCAR:
    TST.B   FILA_ACTIVA(A0) ;miramos si está activa la fila actual
    BEQ     .LIBRE
    LEA     FILA_TAM(A0), A0 ;si está ocupada avanzamos a la siguiente
    DBRA    D1, .BUSCAR ;dbra segun D1
    CLR.B   D0
    BRA     .FIN

.LIBRE:
    MOVE.W  #CAC_Y_INICIO, FILA_Y(A0) ;Coord y inicial fijada
    MOVE.B  #1, FILA_ACTIVA(A0) ;fila activa
    MOVEA.L CAC_PTR_FILA, A1 ;A1 apunta a la fila de origen
    LEA     FILA_CELDAS(A0), A0 ; a0 apunta al principio de fila_celdas
    MOVE.W  #CAC_COLS-1, D1 ; contador para el dbra
    
    
.COPIAR:
    MOVE.B (A1)+, (A0)+ 
    DBRA D1, .COPIAR
    
    MOVE.W #CAC_COLS-1, D2 ;contador para el dbra
    
.SKINS:
    MOVE.W #5, D1
    BSR GENERAR_ALEATORIO
    MOVE.B D1, (A0)+
    DBRA D2, .SKINS

    MOVE.B #1, D0

.FIN:
    MOVEM.L (A7)+, D1-D2/A0-A1
    RTS

*-----------------------------------------------------------
CAC_COLISION_JUGADOR:
*Descripcion: Comprueba las celdas que toca el cowboy. Si toca cactus
*Le resta stamina, le suma si toca flor y el cactus desaparece al tocarse
*I: (COWBOY_POS_X), (COWBOY_POS_Y)
*O: nada
*Registros modificados: nada
*
*-----------------------------------------------------------
    MOVEM.L D0-D7/A0-A1, -(A7)



*///////////////////////////////
*1. Calcula columnas en las
*que cae el cowboy

*Mira que columnas toca

*2 Revisa las filas que se solapan
*En coord Y

*Suma o resta stamina

*Limpia la celda

*Está hecho así para gastar menos,
*Solo comprueba la columna si está
*dentro de la coordenada Y
*De las filas, sino nunca podrá 
*chocarse
*///////////////////////////////
    MOVE.W  COWBOY_POS_X, D1
    SUB.W   #7, D1
    SUB.W   #CAC_X0, D1 ;D1 = borde izquierdo
    MOVE.W  COWBOY_POS_X, D2
    ADD.W   #14, D2
    SUB.W   #CAC_X0, D2 ;D2 = borde derecho
    TST.W   D2
    BMI     .FIN ;izq
    CMP.W   #CAC_ANCHO_TOTAL, D1
    BGE     .FIN ;derecha
    TST.W   D1
    BPL     .IZQ_OK
    CLR.W   D1
.IZQ_OK:
    CMP.W   #CAC_ANCHO_TOTAL-1, D2
    BLE     .DER_OK
    MOVE.W  #CAC_ANCHO_TOTAL-1, D2
.DER_OK:
    ANDI.L  #$0000FFFF, D1
    ANDI.L  #$0000FFFF, D2
    DIVU.W  #CACTUS_ANCHO, D1 ;D1.W = columna izquierda
    DIVU.W  #CACTUS_ANCHO, D2 ;D2.W = columna derecha

    MOVE.W  COWBOY_POS_Y, D3
    SUB.W   #15, D3
    MOVE.W  COWBOY_POS_Y, D4
    ADD.W   #15, D4

    LEA     CAC_FILAS, A0
    MOVE.W  #MAX_FILAS-1, D5
.FILA:
    TST.B   FILA_ACTIVA(A0)
    BEQ     .SIG_FILA
    MOVE.W  FILA_Y(A0), D0
    CMP.W   D0, D4
    BLE     .SIG_FILA ;el cowboy acaba por encima de la fila
    ADD.W   #CACTUS_ALTO, D0
    CMP.W   D0, D3
    BGE     .SIG_FILA ;el cowboy empieza por debajo de la fila

    LEA     FILA_CELDAS(A0), A1
    MOVE.W  D1, D6
.COL:
    MOVE.B  0(A1,D6.W), D7
    BEQ     .SIG_COL ;celda vacia
    CMP.B   #CELDA_FLOR, D7
    BEQ     .FLOR
    
    MOVE.W  #SND_DAMAGE, D1
    BSR     DETENER_SONIDO
    BSR     XREPRODUCIR_SONIDO
    
    MOVE.W  #STAMINA_RESTA_CACTUS, D0
    BSR     RESTAR_STAMINA
    BRA     .CONSUMIR
.FLOR:
    MOVE.W  #SND_EATFLOWER, D1
    BSR     DETENER_SONIDO
    BSR     XREPRODUCIR_SONIDO
    
    MOVE.W  #STAMINA_SUMA_FLOR, D0
    BSR     SUMAR_STAMINA

.CONSUMIR:
    CLR.B   0(A1,D6.W) ;la celda desaparece
    BSR     CAC_BORRAR_CELDA
    MOVE.B #1, COWBOY_REDIBUJAR ;por si se traga al cobwoy
.SIG_COL:
    ADDQ.W  #1, D6
    CMP.W   D2, D6
    BLE     .COL

.SIG_FILA:
    LEA     FILA_TAM(A0), A0
    DBRA    D5, .FILA

.FIN:
    MOVEM.L (A7)+, D0-D7/A0-A1
    RTS
*-----------------------------------------------------------      
DIBUJAR_CACTUS:
*Inicio de dibujo cactus, mira si borra o dibuja
*I; Nada
*O: nada
* reg modificados: nada
*-----------------------------------------------------------
    MOVE.B  #0, CAC_PASADA  ;0 es borrar
    BSR     DIBUJAR_CACTUS_PASADO
    MOVE.B  #1, CAC_PASADA  ;1 es pintar
    BSR     DIBUJAR_CACTUS_PASADO
    RTS

*-----------------------------------------------------------
DIBUJAR_CACTUS_PASADO:
*Descripcion: Dibuja todas las celdas no vacias de las filas
*activas.
*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D0-D7/A0-A1, -(A7)

    LEA     CAC_FILAS, A0 ;A0 apunta al inicio del array de la fila
    MOVE.W  #MAX_FILAS-1, D7 ;Contador para el dbra
.FILA:
    TST.B   FILA_ACTIVA(A0) ;Si la fila está activa
    BEQ     .SIG_FILA ;si no salta a la sig
    LEA     FILA_CELDAS(A0), A1 ;A1 apunta al vector actual
    CLR.W   D6
.COL:
    MOVE.B  0(A1,D6.W), D0 ;Tipo de celda = D6
    BEQ     .SIG_COL
    BSR     CAC_DIBUJAR_CELDA  ;Entradas de la subrutina:
                               ;A0 = fila, D6.W = columna, D0.B = tipo
.SIG_COL:
    ADDQ.W  #1, D6 ;D6++ (SIG COL)
    CMP.W   #CAC_COLS, D6 ;Si están todas para sino sigue
    BLT     .COL
.SIG_FILA:
    LEA     FILA_TAM(A0), A0 
    DBRA    D7, .FILA

    MOVEM.L (A7)+, D0-D7/A0-A1
    RTS

*-----------------------------------------------------------
CAC_DIBUJAR_CELDA:
*Descripcion: Dibuja una celda en su posicion actual.
*Entrada: A0 = fila, D6.W = columna, D0.B = tipo de celda
*Salida: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D0-D7/A1, -(A7)

    MOVE.W  D6, D3 ;Ponemos la columna en D3
    MULU.W  #CACTUS_ANCHO, D6
    ADD.W   #CAC_X0, D6  
    MOVE.W  FILA_Y(A0), D7 
    ;Tenemos X1 Y1 en D6 Y D7

    TST.B   CAC_PASADA
    BNE     .PINTAR

.BORRAR:
    ;Dibujamos rectangulo negro
    MOVE.W  D6, D1
    MOVE.W  D7, D2
    SUB.W   #CAC_VEL, D2
    MOVE.W  D6, D3
    ADD.W   #CACTUS_ANCHO-1, D3
    MOVE.W  D7, D4
    ADD.W   #CACTUS_ALTO-1, D4
    MOVE.L  #COLOR_NEGRO, D5
    BSR     CAC_RECT
    BRA     .FIN
    ;Usamos la tabla que tenemos para elegir
    ;Que skin usar

.PINTAR:
    LEA     FILA_SKINS(A0), A1
    MOVEQ   #0, D1
    MOVE.B  0(A1,D3.W), D1 ;En D1 tenemo la skin
    
    
    ;Si la celda es de flor dibuja la flor
    CMP.B   #CELDA_FLOR, D0
    BEQ     .ES_FLOR


    MULU.W  #12, D1
    CMP.B   #CELDA_DISP, D0
    BNE     .PTR_CAC
    ADDQ.W  #4, D1 ;con flor
    ;Cargamos el cactus
.PTR_CAC:
    LEA     CACTUS_TABLA_R, A1
    MOVEA.L 0(A1,D1.W), A1
    MOVE.W  D6, D1
    ADD.W   #CAC_SPR_DX, D1
    MOVE.W  D7, D2
    ADD.W   #CAC_SPR_DY, D2
    BSR     CAC_DIBUJAR_RECTS
    BRA     .FIN
    ;si es flor dibujamos la flor
.ES_FLOR:
    LSL.W   #2, D1
    LEA     FLOR_TABLA_R, A1
    MOVEA.L 0(A1,D1.W), A1
    MOVE.W  D6, D1
    ADD.W   #CAC_FLOR_DX, D1
    MOVE.W  D7, D2
    ADD.W   #CAC_FLOR_DY, D2
    BSR     CAC_DIBUJAR_RECTS

.FIN:
    MOVEM.L (A7)+, D0-D7/A1
    RTS

*-----------------------------------------------------------
CAC_DIBUJAR_RECTS:
*Descripcion: Dibuja los cactuss a escala 2
* usando la subrutina de dibujar rectangulos. siempre en blanco
*I: A0 = tabla, D1. = X1 D2.W = Y1
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------


*Funciona igual que la otra pero calcula
*X como base +2*x + 1
    MOVEM.L D0-D7/A1, -(A7)
    MOVE.W  D1, D6
    MOVE.W  D2, D7
    MOVE.L  #COLOR_BLANCO, D5
    MOVE.W  (A1)+, D0
    BEQ     .FIN
    SUBQ.W  #1, D0
.LOOP:
    MOVE.W  (A1)+, D1
    ADD.W   D1, D1
    ADD.W   D6, D1 ;X1
    MOVE.W  (A1)+, D2
    ADD.W   D2, D2
    ADD.W   D7, D2 ;Y1
    MOVE.W  (A1)+, D3
    ADD.W   D3, D3
    ADDQ.W  #1, D3
    ADD.W   D6, D3 ;X2
    MOVE.W  (A1)+, D4
    ADD.W   D4, D4
    ADDQ.W  #1, D4
    ADD.W   D7, D4 ;Y2
    BSR     CAC_RECT
    DBRA    D0, .LOOP
.FIN:
    MOVEM.L (A7)+, D0-D7/A1
    RTS

*-----------------------------------------------------------
CAC_BORRAR_CELDA:
*Descripcion: Borra la caja de una celda
*La pinta de negro
*I: A0 = fila, D6.W = columna
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D1-D5, -(A7)

    MOVE.W  D6, D1
    MULU.W  #CACTUS_ANCHO, D1
    ADD.W   #CAC_X0, D1 ;X1
    MOVE.W  D1, D3
    ADD.W   #CACTUS_ANCHO-1, D3 ;X2
    MOVE.W  FILA_Y(A0), D2
    SUB.W   #CAC_VEL, D2 ;Y1
    MOVE.W  FILA_Y(A0), D4
    ADD.W   #CACTUS_ALTO-1, D4 ;Y2
    MOVE.L  #COLOR_NEGRO, D5
    BSR     CAC_RECT

    MOVEM.L (A7)+, D1-D5
    RTS

*-----------------------------------------------------------
CAC_BORRAR_FILA:
*Descripcion: Borra todas las celdas no vacias de una fiLA
*I: A0 = fila
*O: Nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D6/A1, -(A7)
    ;Cargamos la fila en A1
    LEA     FILA_CELDAS(A0), A1
    CLR.W   D6
.COL:
    TST.B   0(A1,D6.W)
    ;Si está vacía vamos a la siguiente
    BEQ     .SIG
    ;Borramos la celda
    BSR     CAC_BORRAR_CELDA
.SIG:
    ADDQ.W  #1, D6
    CMP.W   #CAC_COLS, D6
    BLT     .COL

    MOVEM.L (A7)+, D6/A1
    RTS
    
*-----------------------------------------------------------
CAC_RECT:
*Recorta un rectángulo a la zona permitida del cactus
* y lo dibuja solo si está ahi dentro


*I: D1.W = X1 D2.W = Y1 D3.W = X2 D4.W = Y2 D5.L = COLOR
*O: nada
*Reg modifiicados : nada
*-----------------------------------------------------------
    CMP.W   #CAC_ZONA_Y1, D4 ;Si Y2 está encima de la zona
    BLT     .FIN ;no dibuja             
    CMP.W   #CAC_ZONA_Y2, D2 ; Si Y1 está debajo
    BGT     .FIN            
    CMP.W   #CAC_ZONA_X1, D3 ;...
    BLT     .FIN 
    CMP.W   #CAC_ZONA_X2, D1
    BGT     .FIN           
    MOVEM.L D1-D4, -(A7) ;guardamos las coords en la pila
    CMP.W   #CAC_ZONA_X1, D1
    BGE     .X1_OK ;si X1 >= la zona es válido
    MOVE.W  #CAC_ZONA_X1, D1
.X1_OK: ;comprueba X2
    CMP.W   #CAC_ZONA_X2, D3
    BLE     .X2_OK
    MOVE.W  #CAC_ZONA_X2, D3
.X2_OK: ;comprueba Y1
    CMP.W   #CAC_ZONA_Y1, D2
    BGE     .Y1_OK
    MOVE.W  #CAC_ZONA_Y1, D2
.Y1_OK: ;COMPRUEBA Y2
    CMP.W   #CAC_ZONA_Y2, D4
    BLE     .Y2_OK
    MOVE.W  #CAC_ZONA_Y2, D4
.Y2_OK: ;Si están todos bien dibuja el rectángulo
    BSR     DIBUJAR_RECTANGULO_RELLENO
    MOVEM.L (A7)+, D1-D4
.FIN:
    RTS 


*-----------------------------------------------------------
CAC_BUSCAR_CELDA:
*Mira si en el punto de la pantalla donde el jugador tiene el
*raton tiene un cactus y si es disparable o no

*I: D1.W = X D2.W = Y
*O: D0.B = tipo de celda 
*   D3.W = ranura de la fila
*   D4.W = COLUMNA
*Reg modificados: D0, D3, D4
*-----------------------------------------------------------

    MOVEM.L D1-D2/D5/A0-A1, -(A7)
    
    ;Comparamos las coordenadas de la zona del cactus
    ;Si está fuera de la rejilla ya lo saltamos
    ;directamente porque no está en ningun cactus
    CLR.B D0
    CMP.W #CAC_ZONA_Y1, D2
    BLT .FIN
    
    CMP.W #CAC_ZONA_Y2, D2
    BGT .FIN
    
    SUB.W #CAC_X0, D1
    BMI .FIN ;IZQ
    
    CMP.W #CAC_ANCHO_TOTAL, D1
    BGE .FIN ;;DERECHA
    
    ;buscamos la columna en la que está
    ;Columna = cactus_ancho
    
    ANDI.L #$0000FFFF, D1 ;Nos quedamos con la parte baja
    DIVU.W #CACTUS_ANCHO, D1
    MOVE.W D1, D4 ;Columna = D4
    
    LEA CAC_FILAS, A0 ;A0 = CAC_FILAS
    MOVE.W #MAX_FILAS-1, D5 ;Contador para el DBRA en d5
    
.FILA: 
    TST.B FILA_ACTIVA(A0) ;Mira si está activa
    BEQ .SIG
    MOVE.W FILA_Y(A0), D1
    CMP.W D1, D2
    BLT .SIG ;Significaría que el ratón
    ;está por encima de la fila
    
    ADD.W #CACTUS_ALTO, D1
    CMP.W D1, D2
    BGE .SIG ;aquí estaría por debajo
    
    
    LEA FILA_CELDAS(A0), A1
    MOVE.B 0(A1, D4.W), D1
    CMP.B #CELDA_NORMAL, D1
    BEQ .HAY
    CMP.B #CELDA_DISP, D1
    BNE .SIG ;seria vacia o con flor
    
.HAY:
    MOVE.B D1, D0 ;tipo de celda
    MOVE.W #MAX_FILAS-1, D3
    SUB.W D5, D3 ;tenemos en D3 el numero de ranura
    BRA .FIN
    
.SIG:
    LEA FILA_TAM(A0), A0
    DBRA D5, .FILA
.FIN:
    MOVEM.L (A7)+, D1-D2/D5/A0-A1
    RTS
    
    
    
    
*-----------------------------------------------------------
CAC_ELIMINAR_CELDA:
*Quita un cactus, mira si es disparable y deja una flor
*I: D3.W = ranura de la fila D4.W = Col
*O: nada
*-----------------------------------------------------------
    MOVEM.L D0-D3/D6/A0-A1, -(A7)
    MOVE.W D3, D1
    MULU.W #FILA_TAM, D1 ;d1 tiene el indice de cada cactus
    LEA CAC_FILAS, A0
    
    CMP.W   #MAX_FILAS, D3
    BHS     .FIN
    CMP.W   #CAC_COLS, D4
    BHS     .FIN
    
    ADDA.L D1, A0 ;CAC_FILA Con indice D1
    
    TST.B FILA_ACTIVA(A0)
    BEQ .FIN ;Ya no está activa, se fue por abajo de la pantalla
    
    MOVE.W D4, D6
    LEA FILA_CELDAS(A0), A1
    MOVE.B 0(A1, D6.W), D0
    BEQ .FIN ;Si es 0 la celda no existe (se borró pq pete la 
    ;tocó)
    
    CMP.B #CELDA_FLOR, D0
    BEQ .FIN
    CLR.B 0(A1, D6.W) ;El cactus se borra
    
    BSR CAC_BORRAR_CELDA
    CMP.B #CELDA_DISP, D0
    BNE .REDIBUJAR ;por si se come a pete 
    MOVE.B #CELDA_FLOR, 0(A1, D6.W) ;dejauna flor
    
.REDIBUJAR:
    MOVE.B #1, COWBOY_REDIBUJAR
    
.FIN:
    MOVEM.L (A7)+, D0-D3/D6/A0-A1
    RTS
   
*-----------------------------------------------------------
RESTAR_STAMINA:
*resta la stamina pero sin pasarse de 0
*I: D0.W = Cuanto resta
*O: (STAMINA_ACTUAL)
*-----------------------------------------------------------
    MOVE.L  D1, -(A7)
    MOVE.W  STAMINA_ACTUAL, D1
    SUB.W   D0, D1
    BGE     .GUARDAR
    CLR.W   D1
.GUARDAR:
    MOVE.W  D1, STAMINA_ACTUAL
    MOVE.L  (A7)+, D1
    RTS
*-----------------------------------------------------------
SUMAR_STAMINA:
*Suma la stamina pero no se pasa de la máxima
*I: D0.W = Cuanto suma
*O: (STAMINA_ACTUAL)
*-----------------------------------------------------------
    MOVE.L  D1, -(A7)

    MOVE.W  STAMINA_ACTUAL, D1 ;D1 = STAMINA_ACTUAL
    ADD.W   D0, D1 ;STAMINA_ACTUAL + CANTIDAD A SUMAR
    CMP.W   #STAMINA_MAX, D1 ;SI ES MENOS QUE LA MÁXIMA
                             ;LA MANDA A GUARDAR
    BLE     .GUARDAR
    ;SI NO LO ES PONE LA MÁXIMA
    MOVE.W  #STAMINA_MAX, D1
    ;LA GUARDA
.GUARDAR:
    MOVE.W  D1, STAMINA_ACTUAL
    MOVE.L  (A7)+, D1
    RTS

*-----------------------------------------------------------
*DATOS
*-----------------------------------------------------------
CAC_ARCHIVO_NOMBRE: DC.B    'PATRONES.TXT',0 ;Nombre del archivo con aptrones
                    DS.W    0
                    
CAC_FILAS:          DS.B    MAX_FILAS*FILA_TAM
CAC_BUFFER:         DS.B    CAC_BUF_TAM
CAC_PAT_TABLA:      DS.B    CAC_MAX_PATRONES*CAC_PAT_TAM
                    DS.W    0
CAC_PTR_FILA:       DS.L    1 ;siguiente fila a crear del patron actual
CAC_NUM_PATRONES:   DS.W    1
CAC_TEMP:           DS.W    1 ;cuenta atras hasta la siguiente fila
CAC_FILAS_REST:     DS.W    1  
CAC_PAT_ULTIMO:     DS.W    1 

CAC_PASADA:         DS.B    1
                    DS.W    0










































































*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
