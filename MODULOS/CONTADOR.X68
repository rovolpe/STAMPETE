*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
* domínguez
* Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
*CONTADOR
*Contador del tiempo que saldrá a la izquierda arriba y se usará
*para poder ordenar el leaderboard y se escribirá ahi.
*-----------------------------------------------------------

PIXEL_TAM              EQU 3     
DIGITO_ESPACIO         EQU 20

*-----------------------------------------------------------
INIT_CONTADOR:
*Descripción: Reinicia el contador

*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------

    MOVEM.L D0-D1, -(A7)    
    ;Pone en 0 los dos contadores
    CLR.W CONTADOR_SEGUNDOS
    CLR.W CONTADOR_MINUTOS
    
    ;Guarda en ULTIMOTIEMPO el tiempo del sistema
    BSR GUARDAR_TIEMPO_SISTEMA
    MOVE.L D1, ULTIMO_TIEMPO
    
    ;Activamos flag de cambio
    MOVE.B  #1, CONTADOR_CAMBIO
    MOVEM.L (A7)+, D0-D1
    
    RTS
    
*-----------------------------------------------------------
INCREMENTAR_SEGUNDO:
*Descripción: Aumenta un srgundo y cuando llega a 60 aumenta
*un minuto

*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------    

    MOVE.L D0, -(A7)
    ;Segundos++
    ADD.W #1, CONTADOR_SEGUNDOS ;+1S
    ;Segundos == 60?
    CMP.W #60, CONTADOR_SEGUNDOS
    BLT .FIN 
    
    ;SÍ? Segundos = 0 Minutos++
    CLR.W CONTADOR_SEGUNDOS
    ADD.W #1, CONTADOR_MINUTOS
    
.FIN
    MOVE.L (A7)+, D0
    RTS



*-----------------------------------------------------------
DIBUJAR_CONTADOR:
*Descripción:Dibuja el contador mostrando los mins, luego : y luego
* los segundos

*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D0-D5, -(A7)
    
    ;Miramos el flag de cambio para saber si dibuja o no
    TST.B CONTADOR_CAMBIO
    BEQ .FIN_DIBUJO
    
    ;Vaciamos el flag si estaba en 1
    CLR.B CONTADOR_CAMBIO
    
    ;dibujamos rectangulo negro para el fondo para que no
    ;se superpongan al redibujar
    
;D1 = POS X D2 = POS Y D3 = POS X + 100 D4 = POS Y +25
    MOVE.W #CONTADOR_POS_X, D1
    MOVE.W #CONTADOR_POS_Y, D2
    
    MOVE.W #CONTADOR_POS_X, D3
    ADD.W #100, D3
    
    MOVE.W #CONTADOR_POS_Y, D4
    ADD.W #25, D4
    
    MOVE.L #COLOR_NEGRO, D5
    BSR DIBUJAR_RECTANGULO_RELLENO
    
    
    
    ;Coordenadas D3 y D4
    MOVE.W #CONTADOR_POS_X, D3 ; X = D3
    MOVE.W #CONTADOR_POS_Y, D4 ; Y = D4 
    MOVE.L #COLOR_BLANCO, D5 ;Elegimos color blanco
    
    
*///////////////////////////////////
;Lógica de dibujado de minutos

;Lo visualizaremos como DECENAS y
;UNIDADES, por lo que lo dividiremos
;entre 10, de esta forma obtenemos
;en la parte baja del registro
;las decenas y en la alta el resto
;siendo el resto las unidades


;Por ello dibujamos el digito de la
;parte alta, hacemos un espacio
;y luego hacemos un SWAP para tener
;la parte baja y dibujamos el otro
;digito
*///////////////////////////////////

;DIBUJAR MINUTOS
    CLR.L D0
    MOVE.W CONTADOR_MINUTOS, D0            
    DIVU.W #10, D0
    
    ;Lo guardamos en la pila
    MOVE.W D0, -(A7)
    BSR DIBUJAR_DIGITO_PIXEL
    ADD.W #DIGITO_ESPACIO, D3
    MOVE.W (A7)+, D0
    
    ;Lo recuperamos de la pila
    SWAP D0 
    BSR DIBUJAR_DIGITO_PIXEL 
    ADD.W #DIGITO_ESPACIO, D3
    
;DIBUJAMOS LOS : DE ENMEDIO (CARACTER 10)

    MOVE.W #10, D0
    BSR DIBUJAR_DIGITO_PIXEL
    ADD.W #DIGITO_ESPACIO, D3
    
*///////////////////////////////////
;Lógica de dibujado de segundos

;Lo visualizaremos como DECENAS y
;UNIDADES, por lo que lo dividiremos
;entre 10, de esta forma obtenemos
;en la parte baja del registro
;las decenas y en la alta el resto
;siendo el resto las unidades


;Por ello dibujamos el digito de la
;parte alta, hacemos un espacio
;y luego hacemos un SWAP para tener
;la parte baja y dibujamos el otro
;digito
*///////////////////////////////////
    
    CLR.L D0
    MOVE.W CONTADOR_SEGUNDOS, D0
    DIVU.W #10, D0
    
    MOVE.W D0, -(A7)
    BSR DIBUJAR_DIGITO_PIXEL
    ADD.W #DIGITO_ESPACIO, D3
    
    MOVE.W (A7)+, D0
    SWAP D0
    BSR DIBUJAR_DIGITO_PIXEL



.FIN_DIBUJO:    
    MOVEM.L (A7)+, D0-D5
    RTS
    
*-----------------------------------------------------------
ACTUALIZAR_CONTADOR:
* Descripción: Mira el tiempo del sistema y si han pasado 100
* centésimas avanza 1 segundo el reloj
* I: Nada
* O: Nada
* Registros modificados: nada
*-----------------------------------------------------------

    MOVEM.L D0-D2, -(A7)
    
*/////////////////////////////
*Mira el tiempo del sistema
*La subrutina que lo hace lo
*Deja en D1, lo movemos a D2
*Y comparamos con 100, si son
*100 pasó un segundo.

*También se comprueba con la 
*misma lógica que antes los
*contadores de minutos y 
*Segundos

*También hay que activar el
*flag si se ha cambiado
*/////////////////////////////

    BSR GUARDAR_TIEMPO_SISTEMA
    MOVE.L D1, D2
    SUB.L ULTIMO_TIEMPO, D2
    CMP.L #100, D2 
    BLT .FIN
    
    ADD.W #1, CONTADOR_SEGUNDOS
    ADD.L #100, ULTIMO_TIEMPO
    
    CMP.W #60, CONTADOR_SEGUNDOS ;pasaron 60s?
    BLT .MRCR_CMB ; si no va a dibujar
    CLR.W CONTADOR_SEGUNDOS ; si si sec = 0
    ADD.W  #1, CONTADOR_MINUTOS ; min++


.MRCR_CMB: ;MARCAR_CAMBIO pero nombre corto pq era muy largo
    MOVE.B #1, CONTADOR_CAMBIO   
.FIN:
    MOVEM.L (A7)+, D0-D2
    RTS
*-----------------------------------------------------------
DIBUJAR_DIGITO_PIXEL:
*Tenemos los números mapeados del 0-9 y el 10 como un : 
*Lee las matrices y las dibuja

*I: D0.W = Digito a dibujar
*   D3.W = Coordenada x inicial
*   D4.W = Coord y inicial
*   D5.L = Color
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------

*////////////////////////////////////////
*LÓGICA DEL DIBUJO DE LOS NÚMEROS

*Mete la fuente en A0

*Como tenemos 7 bytes por número el
*número a escribir es:
*FONT_DIGITOS + (D0*7)
*D0 contiene el número que queremos poner

*El programa hará un bucle fila por fila 
*y para cada columna mira el bit 4
*si el bit 4 es 0 va a la siguiente
*columna y mueve todo a la izquierdaa

*Luego para dibujar decide si dibujar si es 
*un 1 y mirará donde pintarlo según 
*D1 y D3 como coord X y D2 y D4 como coord Y

*Estass se multiplicarán por el tamaño del
*pixel y se le suma la coordenada X o Y inicial

*Dibujará un bloque 3x3 con la subrutina de
*rectángulo
*//////////////////////////////////////////////

    MOVEM.L D0-D7/A0, -(A7)



    LEA FONT_DIGITOS, A0
    MULU.W #7, D0
    ADDA.L D0, A0

    CLR.W D6 ;usamos D6 como contador de filas

.LOOP_FILAS:
    MOVE.B (A0)+, D1 ;Pone en D1 A0+
    CLR.W D7 ;D7 es el de columnas
    
.LOOP_COL:
    BTST    #4, D1 ;Miramos si es 1
    BEQ     .SIG_COL
    
    MOVEM.L D1-D4, -(A7)
    
    ;Calculo de X1
    ;BASE+COL*PIXEL_TAM
    
    MOVE.W D7, D1
    MULU.W #PIXEL_TAM, D1
    ADD.W D3, D1
    
    ;lo mismo con y
    
    MOVE.W D6, D2
    MULU.W #PIXEL_TAM, D2
    ADD.W D4, D2
    
    ;X2 = x1+pixel_tam
    MOVE.W D1, D3
    ADD.W #PIXEL_TAM, D3
    
    ;Y2 = y1 + pixel:tam
    
    MOVE.W D2, D4
    ADD.W #PIXEL_TAM, D4
    
    BSR DIBUJAR_RECTANGULO_RELLENO
    MOVEM.L (A7)+, D1-D4
 
;Miramos la siguiente columna
;Esto lo hace al dibujar o 
;Si no es un 1 que salta aquí
.SIG_COL:
    ;Movemos 1 bit a la izq
    ;lo que hay en D1
    LSL.B #1, D1
    ;Contador de columnas++
    ADD.W #1, D7
    ;Es 5?
    CMP.W #5, D7
    ;Siguiente columna
    BLT .LOOP_COL
    
    ;Contador de filas++
    ADD.W #1, D6
    ;Es 7?
    CMP.W #7, D6
    ;Siguiente fila
    BLT .LOOP_FILAS
    
    MOVEM.L (A7)+, D0-D7/A0
    RTS



*-----------------------------------------------------------    
*VARIABLES
*-----------------------------------------------------------    

CONTADOR_SEGUNDOS: DS.W 1
CONTADOR_MINUTOS:  DS.W 1
ULTIMO_TIEMPO:     DS.L 1
CONTADOR_CAMBIO:   DS.B 1
                   DS.W 0















*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
