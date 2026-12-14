*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
* domínguez
* Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
DERROTA
*-----------------------------------------------------------
*COORDS BOTON
BTN_VLV_MENU_X1     EQU     (PANTALLA_ANCHO/2)-80
BTN_VLV_MENU_Y1     EQU     PANTALLA_ALTO-100
BTN_VLV_MENU_X2     EQU     (PANTALLA_ANCHO/2)+80
BTN_VLV_MENU_Y2     EQU     PANTALLA_ALTO-60

*-----------------------------------------------------------
ENTRAR_DERROTA:
*Descripcion: Cambia el estado del juego a derrota y mira si la
*puntuación del jugador se ha registrado, si no se ha registrado, lo hace
*Entrada: (CONTADOR_MINUTOS), (CONTADOR_SEGUNDOS), (JUGADOR_NOMBRE)
*Salida: (ESTADO_JUEGO) = ESTADO_VAL_DERROTA
*Registros modificados: ninguno
*-----------------------------------------------------------
    MOVEM.L D1-D2/A0, -(A7)

    TST.B   DERROTA_REGISTRADO
    BNE     .YA_REGISTRADO

    MOVE.W  CONTADOR_MINUTOS, D1
    MOVE.W  CONTADOR_SEGUNDOS, D2
    LEA     JUGADOR_NOMBRE, A0
    BSR     REGISTRAR_PUNTUACION
    MOVE.B  #1, DERROTA_REGISTRADO

.YA_REGISTRADO:
    CLR.B   DERROTA_DIBUJADA
    BSR     BORRAR_PANTALLA
    MOVE.B  #ESTADO_VAL_DERROTA, ESTADO_JUEGO

    MOVEM.L (A7)+, D1-D2/A0
    RTS

*-----------------------------------------------------------
DIBUJAR_DERROTA:
*Descripcion: Dibuja la pantalla de derrota, por ahora solo
*pone el texto y el botón
*Salida: nada
*Registros modificados: ninguno
*-----------------------------------------------------------
    TST.B   DERROTA_DIBUJADA
    BNE     .FIN

    MOVEM.L D0-D5/A0, -(A7)


    ;Texto de derrota
    LEA     DER_TXT_TITULO, A0
    MOVE.W  #252, D1                ;X
    MOVE.W  #140, D2                ;Y
    BSR     LB_DIBUJAR_CADENA

    ;Boton de volver al menu que pora hora es un rectángulo
    MOVE.W  #BTN_VLV_MENU_X1, D1
    MOVE.W  #BTN_VLV_MENU_Y1, D2
    MOVE.W  #BTN_VLV_MENU_X2, D3
    MOVE.W  #BTN_VLV_MENU_Y2, D4
    MOVE.L  #$00FFFFFF, D5  ;Color
    BSR     DIBUJAR_RECTANGULO_RELLENO

    MOVE.B  #1, DERROTA_DIBUJADA
    MOVEM.L (A7)+, D0-D5/A0

.FIN:
    RTS

*-----------------------------------------------------------
GESTIONAR_DERROTA:
*Descripcion: Comprueba si se pulsa el boton de volver al menu.
*Si se pulsa, limpia flags/pantalla, espera a soltar el clic
*y vuelve al estado de menu.
*Entrada: (MOUSE_X), (MOUSE_Y), (MOUSE_CLICK)
*Salida: nada
*Registros modificados: ninguno
*-----------------------------------------------------------
    MOVEM.L D0-D2, -(A7)

    MOVE.B  MOUSE_CLICK, D0
    BTST    #0, D0
    BEQ     .FIN

    MOVE.W  MOUSE_X, D1
    SUB.W   #BTN_VLV_MENU_X1, D1
    BMI     .FIN

    MOVE.W  #BTN_VLV_MENU_X2, D1
    SUB.W   MOUSE_X, D1
    BMI     .FIN

    MOVE.W  MOUSE_Y, D2
    SUB.W   #BTN_VLV_MENU_Y1, D2
    BMI     .FIN

    MOVE.W  #BTN_VLV_MENU_Y2, D2
    SUB.W   MOUSE_Y, D2
    BMI     .FIN

    CLR.B   DERROTA_DIBUJADA
    CLR.B   DERROTA_REGISTRADO
    CLR.B   MOUSE_CLICK
    BSR     BORRAR_PANTALLA
    MOVE.B  #ESTADO_VAL_MENU, ESTADO_JUEGO

.ESP_SCLK:
    BSR     LEER_RATON
    MOVE.B  MOUSE_CLICK, D0
    BTST    #0, D0
    BNE     .ESP_SCLK

.FIN:
    MOVEM.L (A7)+, D0-D2
    RTS





*DATOS

DER_TXT_TITULO:     DC.B    'HAS PERDIDO',0
                    DS.W    0

DERROTA_DIBUJADA:   DS.B    1
DERROTA_REGISTRADO: DS.B    1
                    DS.W    0







*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
