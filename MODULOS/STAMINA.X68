*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
*Domínguez
*Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
*STAMINA
*Barra de stamina que funciona como barra de vida.
*Mostrará en pantalla en el juego la barra que irá bajando
*por el tiempo

*------------------------------------------------------------

*------------------------------------------------------------
INIT_STAMINA:
*Descripción: Inicializa el valor de la stamina al maximo
*I: Nada
*O: (STAMINA_ACTUAL) = maximo
*Registros modificados: nada
*------------------------------------------------------------

    MOVEM.L D0, -(A7)
    MOVE.W #STAMINA_MAX, STAMINA_ACTUAL
    MOVEM.L (A7)+, D0
    
    RTS
    
    
*------------------------------------------------------------
DIBUJAR_STAMINA:
*Descripción: Dibuja la barra de stamina. Una barra blanca
* que se encoge con el tiempo
*I: (STAMINA_ACTUAL)
*O:  nada
*Registros modificados: nada
*------------------------------------------------------------

    MOVEM.L D0-D6, -(A7)
    
    
*//////////////////////////////////////////
*Lógica de las coordenadas:

* Calcula la altura actual en D0
* Le resta a esta la STAMINA_Y2 para saber
* donde empieza la zona blanca

*Mete D6 dentro del rango, .MIN y .MAX para
*ver si se pasa del rango

*Dibuja una zona negra arriba como un
*rectángulo con las coordenadas de 
*la barra y Y2 como D6

*Dibuja la zona blanca 
*//////////////////////////////////////////
    CLR.L D0 ;Calculamos la altura actual
    MOVE.W STAMINA_ACTUAL, D0 ;Tenemos en D0 la stamina actual
    MULU.W #STAMINA_ALTO_MAX, D0 ; D0*ALTOMAX
    DIVU.W #STAMINA_MAX, D0 ;D0 / STAMINA_MAX
    ANDI.L #$0000FFFF, D0 ;Nos quedamos el cociente solo
    
    ;Dibujamos la parte de arriba  = stamina_y2 - alto_actual
    
    MOVE.W #STAMINA_Y2, D6
    SUB.W D0, D6
    
    CMP.W #STAMINA_Y1, D6
    BGE .MIN
    MOVE.W #STAMINA_Y1, D6
.MIN:
    CMP.W #STAMINA_Y2, D6
    BLE .MAX
    MOVE.W #STAMINA_Y2, D6
.MAX

    ;Borramos el negro de la zona vacia
    CMP.W #STAMINA_Y1, D6 ;Miramos si hay altura
    BLE .DIBUJAR_BLANCO
    
    
    ;Rectángulo negro
    MOVE.W  #STAMINA_X1, D1
    MOVE.W  #STAMINA_Y1, D2
    MOVE.W  #STAMINA_X2, D3
    MOVE.W  D6, D4
    MOVE.L  #$00000000, D5
    BSR     DIBUJAR_RECTANGULO_RELLENO
    ;Parte blanca
.DIBUJAR_BLANCO:
    CMP.W   #STAMINA_Y2, D6
    BGE     .FIN

    MOVE.W  #STAMINA_X1, D1
    MOVE.W  D6, D2
    MOVE.W  #STAMINA_X2, D3
    MOVE.W  #STAMINA_Y2, D4
    MOVE.L  #$00FFFFFF, D5
    BSR     DIBUJAR_RECTANGULO_RELLENO
.FIN:
    MOVEM.L (A7)+, D0-D6
    
    
    RTS
*------------------------------------------------------------
CONSUMIR_STAMINA:
*Descripción: Va reduciendo la stamina cada x fotogramas (la constante)
*I: nada
*O:  nada
*Registros modificados: nada
*------------------------------------------------------------
    MOVEM.L D0-D1, -(A7)
    ;Vamos a usar un delay para que baje mas lento
    ;Exactamente igual que con el movimiento del cowboy
    MOVE.W STAMINA_CONT_DELAY, D0
    ;Delay++
    ADDQ.W #1, D0
    ;Es igual al maximo? Si lo es lo guarda
    CMP.W #STAMINA_DELAY_MAX, D0
    BLT .GUARDAR_DELAY
    
    ;El delay puesto en 0
    MOVE.W #0, STAMINA_CONT_DELAY
    
    ;ES 0?
    MOVE.W STAMINA_ACTUAL, D0
    CMP.W #0, D0
    BEQ .FIN
    
    ;Le restas 1 y lo pones en la stamina
    SUBQ.W #1, D0
    MOVE.W D0, STAMINA_ACTUAL
    BRA .FIN
    
.GUARDAR_DELAY:
    MOVE.W D0, STAMINA_CONT_DELAY

.FIN:
    MOVEM.L (A7)+, D0-D1
    RTS
*DAR_STAMINA:


*--------------------------------------------------------
*Variables
STAMINA_ACTUAL: DS.W 1
STAMINA_CONT_DELAY:   DS.W 1











*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
