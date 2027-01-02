*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
* domínguez
* Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
;DERROTA
;Módulo que contendrá todo lo que se ha de mostrar dentro
;del menú de derrota, y manejará su estado
*-----------------------------------------------------------




*-----------------------------------------------------------
ENTRAR_DERROTA:
*Descripcion: Cambia el estado del juego a derrota y mira si la
*puntuación del jugador se ha registrado, si no se ha registrado, lo hace
*I: (CONTADOR_MINUTOS), (CONTADOR_SEGUNDOS), (JUGADOR_NOMBRE)
*O: (ESTADO_JUEGO) = ESTADO_VAL_DERROTA
*Registros modificados: ninguno
*-----------------------------------------------------------


    MOVEM.L D1-D2/A0, -(A7)

    TST.B   DERROTA_REGISTRADO ;Miramos si se ha registrado
    BNE     .YA_REGISTRADO
    
    CLR.L D1
    MOVE.W  CONTADOR_MINUTOS, D1 ;Ponemos en D1 el contador de min
    
    CLR.L D2
    MOVE.W  CONTADOR_SEGUNDOS, D2 ;En D2 el de sec
    LEA     JUGADOR_NOMBRE, A0 ;En A0 el nombre del jugador
    BSR     REGISTRAR_PUNTUACION ;Registramos la puntuación
    MOVE.B  #1, DERROTA_REGISTRADO ;Activamos flag
 
.YA_REGISTRADO: ;Si ya está registrado se salta el apartado de registrar
    CLR.B   DERROTA_DIBUJADA
    BSR     BORRAR_PANTALLA ;Pone estado de derrota en el juego
    
    BSR     SONIDO_DERROTA
    
    MOVE.B  #ESTADO_VAL_DERROTA, ESTADO_JUEGO
    BSR ANIMACION_DERROTA

    MOVEM.L (A7)+, D1-D2/A0
    RTS
*-----------------------------------------------------------
SONIDO_DERROTA:
*Descripcion: Detiene todos los sonidos del juego y reproduce
*el de deroota
*I: nada
*O: nada
*Registros modificados: ninguno
*-----------------------------------------------------------
    MOVEM.L D1, -(A7)
    
    
    MOVEQ  #SND_GAMETHEME, D1
    BSR DETENER_SONIDO
    
    MOVEQ #SND_DEFEAT, D1
    BSR DETENER_SONIDO
    BSR XREPRODUCIR_SONIDO
.FIN
    MOVEM.L (A7)+, D1
    RTS
    
*-----------------------------------------------------------
DIBUJAR_DERROTA:
*Descripcion: Dibuja la pantalla de derrota, por ahora solo
*pone el texto y el botón pero más adelante cargará una imagen
* y ya
*I: nada
*O: nada
*Registros modificados: ninguno
*-----------------------------------------------------------

    ;Si está dibujada se lo salta
    TST.B   DERROTA_DIBUJADA
    BNE     .FIN

    MOVEM.L D0-D5/A0, -(A7)


    ;Texto de derrota
    LEA     DER_TXT_TITULO, A0
    ;Ponemos las coordenadas y dibujamos la caden
    MOVE.W  #252, D1                ;X
    MOVE.W  #140, D2                ;Y
    BSR     LB_DIBUJAR_CADENA

    ;Boton de volver al menu
    
    MOVEM.L  D1-D4/A0, -(A7) 
    LEA BotonVolver, A0
    MOVE.W #BTN_VLV_MENU_X1, D1
    MOVE.W #BTN_VLV_MENU_Y1, D2
    MOVE.W #14, D3
    MOVE.W #72, D4
    BSR DIBUJAR_SPRITE
    MOVEM.L  (A7)+, D1-D4/A0

    MOVE.B  #1, DERROTA_DIBUJADA
    MOVEM.L (A7)+, D0-D5/A0

.FIN:
    RTS

*-----------------------------------------------------------
GESTIONAR_DERROTA:
*Descripcion: Comprueba si se pulsa el boton de volver al menu.
*Si se pulsa, limpia flags/pantalla, espera a soltar el clic
*y vuelve al estado de menu.

*Escribe en ficheros el leaderboard

*Funciona igual que los del menú. 
*TODO: Crear subrutina para no repetirnos (opcional)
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


*-----------------------------------------------------------
ANIMACION_DERROTA:
*Dibuja la animación de la derrota
;La idea es que parpadee la pantalla y luego dibuje a pete
;con su aninmación

;i = nada
;o = nada
;reg modificados = nada
*-----------------------------------------------------------
    MOVEM.L D0-D7/A0-A1, -(A7)
    
    ;PETE MURIENDO
    LEA DER_TABLA_MUERTE, A1
    MOVE.W #4, D6 ;DBRA
.MUERTE:
    MOVE.W  #DER_PETE_X, D1
    MOVE.W  #DER_PETE_Y, D2
    MOVE.W  #DER_PETE_X+DER_PETE_LADO-1, D3
    MOVE.W  #DER_PETE_Y+DER_PETE_LADO-1, D4
    MOVE.L  #COLOR_NEGRO, D5
    BSR     DIBUJAR_RECTANGULO_RELLENO
    
    MOVEA.L (A1)+, A0
    MOVE.W  #DER_PETE_X, D1
    MOVE.W  #DER_PETE_Y, D2
    MOVE.W  #2, D3                  ;2 words por fila
    MOVE.W  #32, D4                 ;32 filas
    MOVE.W  #DER_PETE_ESC, D5
    BSR     DIBUJAR_SPRITE_ESCALA
    
    BSR     REPINTAR_PANTALLA
    MOVE.W  #DER_MUERTE_FRAMES, D0
    BSR     DER_ESPERAR
    DBRA    D6, .MUERTE

    MOVEM.L (A7)+, D0-D7/A0-A1
    RTS
    
    
*-----------------------------------------------------------
DER_ESPERAR:
*Espera D0.W frames

;i = D0.W
;o = nada
;reg modificados = D0
*-----------------------------------------------------------    
.LOOP:
    BSR     ESPERAR_FPS
    SUBQ.W  #1, D0
    BNE     .LOOP
    RTS

*DATOS

DER_TXT_TITULO:     DC.B    'HAS PERDIDO',0
                    DS.W    0
                    
DER_TABLA_MUERTE:   DC.L    PeteDeath1, PeteDeath2, PeteDeath3
                    DC.L    PeteDeath4, PeteDeath5

DERROTA_DIBUJADA:   DS.B    1
DERROTA_REGISTRADO: DS.B    1
                    DS.W    0




















*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
