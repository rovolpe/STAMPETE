*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
*Domínguez
*Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
*MENU
*Menu que abrirá o el juego o el leaderboard.
*Pedirá al usuario introducir por teclado su nombre al inicio
*de cada juego para luego escribir en terminar la partida.


*SUBRUTINAS:

*MOSTRAR_MENU
*BORRAR_MENU
*PROCESAR_MENU
*-----------------------------------------------------------
    

    

*-----------------------------------------------------------
MOSTRAR_MENU:
*Muestra el menu

*Muestra la imagen del inicio del juego

*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------

    ;El estado del juego pasa a ser 0 (eldel menu)
    MOVE.B #ESTADO_VAL_MENU, ESTADO_JUEGO
    
    ;Esto para evitar que vaya a un bucle infinito
    TST.B   MENU_DIBUJADO
    BNE     .FIN
    
    MOVEM.L D0-D4, -(A7)
    
    LEA MenuStampete_R, A0
    MOVE.W #MenuX, D1
    MOVE.W #MenuY, D2

    
    BSR DIBUJAR_SPRITE_RECT
    
    MOVE.B  #1, MENU_DIBUJADO
    
    MOVEM.L (A7)+, D0-D4
    .FIN:
    RTS

*-----------------------------------------------------------
PROCESAR_MENU:
*Analiza que se pulsa en el menu y va a realizar cada accion
*en cada caso

*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------

    MOVE.L D0, -(A7)
    
    ;Mira si se ha pulsado CLICK_JUGAR
    BSR TST_CLICK_JUGAR
    TST.B D0
    ;Si no es 0, está pulsado
    BNE .ACCION_JUGAR
    
    ;Mira si se ha pulsado el leaderboard
    BSR TST_CLICK_LEADERBOARD
    ;Si no es 0 está pulsado, va a su acción
    TST.B D0
    BNE .ACCION_LEADERBOARD
    
    
    BRA .FIN
    

*///////////////////////////////////////////////////
*Si pulsas jugar hará lo siguiente:

* 1. Borra toda la pantalla
* 2. Pantalla de pedir el nombre
* 3. TODO (Opcional): Hacemos la animación
* 4. Inicializa todo lo del juego
* 5. Pone el estado de juego    
        *Cuando pone esto ya las subrutinas del
        *Módulo game se encargan de la lógica de
        *Todo lo demás
*///////////////////////////////////////////////////

.ACCION_JUGAR:

    BSR     BORRAR_PANTALLA
    BSR     REPINTAR_PANTALLA
    BSR     PEDIR_NOMBRE
    BSR     MOSTRAR_TUTORIAL
    BSR     INIT_STAMINA
    BSR     INIT_CONTADOR
    BSR     CACTUS_INIT
    BSR     COWBOY_INIT
    BSR     BULLET_INIT
    CLR.B   DERROTA_REGISTRADO
    CLR.B   DERROTA_DIBUJADA
    MOVE.B  #ESTADO_VAL_JUEGO, ESTADO_JUEGO
    BRA     .FIN


*///////////////////////////////////////////////////
*Si pulsas el botón de leaderboard hará lo siguiente:

* 1. Borra toda la pantalla
* 2. Vacía el flag de si está dibujado para que más
* adelante el GAME lo vea sin dibujar y al llamar
* a leaderboard lo redibuje y así lo actualice
* 3. Pone el estado de leaderboar    
        *Cuando pone esto ya las subrutinas del
        *Módulo game se encargan de la lógica de
        *Todo lo demás
*/////////////////////////////////////////////////// 
  
.ACCION_LEADERBOARD:
    BSR BORRAR_PANTALLA
    CLR.B LB_DIBUJADO
    MOVE.B  #ESTADO_VAL_LEADERBOARD , ESTADO_JUEGO
    BRA     .FIN
    
    
.FIN:
    MOVE.L (A7)+, D0
    RTS
*-----------------------------------------------------------
TST_CLICK_JUGAR:
*Analiza si el ratón está dentro del rectangulo de jugar

*I: (MOUSE_X), (MOUSE_Y), (MOUSE_CLICK)
*O: D0.B = 1 si se ha pulsado dentro del boton, sino 0
*Registros modificados: D0
*-----------------------------------------------------------
    MOVEM.L D1-D2, -(A7) ;Guardamos los registros

*////////////////////////////////
*El programa mira el teclado y el 
*ratón en el main en cada bucle

*Por lo que MOUSE_CLICK y las
*coordenadas de MOUSE están  ya
*actualizadas a las que tocan
*////////////////////////////////

    ;Primero miramos si se ha clickado
    MOVE.B MOUSE_CLICK, D0
    BTST #0, D0
    BEQ .NO_PULSADO



*////////////////////////////////
*Comprobación de las coordenadas

*Mira las cotas de las 4
*Coordenadas y si está metido en
*cada parte
*////////////////////////////////

    MOVE.W MOUSE_X, D1
    SUB.W #BTN_JUGAR_X1, D1     *MOUSE_X - BTN_JUGAR_X1
    BMI     .NO_PULSADO        *Si es negativo salta
    
        
    MOVE.W #BTN_JUGAR_X2, D1
    SUB.W MOUSE_X, D1  *MOUSE_X - BTN_JUGAR_X2
    BMI     .NO_PULSADO
    
    
    MOVE.W MOUSE_Y, D2
    SUB.W #BTN_JUGAR_Y1, D2     *MOUSE_Y - BTN_JUGAR_Y1
    BMI .NO_PULSADO
        
        
    MOVE.W #BTN_JUGAR_Y2, D2
    SUB.W MOUSE_Y, D2     *MOUSE_Y - BTN_JUGARY2
    BMI .NO_PULSADO
    
    MOVE.B #1, D0
    BRA     .FIN        
    *COMPRUEBAS SI (MOUSE_CLICK) SE HA PRODUCIDO
    *SINO SALTAS
    
.NO_PULSADO:
    CLR.B D0

.FIN:
    MOVEM.L (A7)+, D1-D2
    RTS
    

*-----------------------------------------------------------
TST_CLICK_LEADERBOARD:
*Analiza si el ratón está dentro del rectangulo de jugar

*I: (MOUSE_X), (MOUSE_Y), (MOUSE_CLICK)
*O: D0.B = 1 si se ha pulsado dentro del boton, sino 0
*Registros modificados: D0
*-----------------------------------------------------------
    MOVEM.L D1-D2, -(A7) ;Guardamos los registros
    
*////////////////////////////////
*El programa mira el teclado y el 
*ratón en el main en cada bucle

*Por lo que MOUSE_CLICK y las
*coordenadas de MOUSE están  ya
*actualizadas a las que tocan
*////////////////////////////////    
    
    ;Primero miramos si se ha clickado
    MOVE.B MOUSE_CLICK, D0
    BTST #0, D0
    BEQ .NO_PULSADO
    
*////////////////////////////////
*Comprobación de las coordenadas

*Mira las cotas de las 4
*Coordenadas y si está metido en
*cada parte
*////////////////////////////////



    MOVE.W MOUSE_X, D1
    SUB.W #BTN_LEADERBOARD_X1, D1     *MOUSE_X - BTN_JUGAR_X1
    BMI     .NO_PULSADO        *Si es negativo salta
    
        
    MOVE.W #BTN_LEADERBOARD_X2, D1
    SUB.W MOUSE_X, D1  *MOUSE_X - BTN_JUGAR_X2
    BMI     .NO_PULSADO
    
    
    MOVE.W MOUSE_Y, D2
    SUB.W #BTN_LEADERBOARD_Y1, D2     *MOUSE_Y - BTN_JUGAR_Y1
    BMI .NO_PULSADO
        
        
    MOVE.W #BTN_LEADERBOARD_Y2, D2
    SUB.W MOUSE_Y, D2     *MOUSE_Y - BTN_JUGARY2
    BMI .NO_PULSADO
    
    MOVE.B #1, D0
    
    BRA     .FIN        
    *COMPRUEBAS SI (MOUSE_CLICK) SE HA PRODUCIDO
    *SINO SALTAS
    
.NO_PULSADO:
    CLR.B D0

.FIN:
    MOVEM.L (A7)+, D1-D2
    RTS

    
*-----------------------------------------------------------
PEDIR_NOMBRE:

*I: Nada, lee (MENSAJE_INTRO), (TECLA_ASCII)
*O: Nada, rellena (JUGADOR_NOMBRE) Metiendole 4 bytes en 
*mayúsculas y actualiza (TEXTO_CURSOR_X) e Y y (LETRA_CONT)
*Registros modificados:
*-----------------------------------------------------------
    MOVEM.L D0-D2/A0, -(A7)
    
*/////////////////////////////////////
*Esta subrutina te pide el nombre y lo
*guarda

*1. Muestra el mensaje de la intro 
*centrado con la subrutina que está en
*FUENTES

*2. Coloca el cursor donde toca

*3. Espera a leer la tecla del menú,
*Si le llega un valor ascii distinto 
*de 0

*4. Cuando le llega una letra 
*minúscula la vuelve mayúscula
* (-32 AL VALOR ASCII)

*5. Guarda y dibuja la letra
    *La almaccena en JUGADOR_NOMBRE
    *Con indice LETRA_CONT y usa
    *DIBUJAR_LETRA para dibujarla 
    *luego incrementa el contador
    *Comprueba si hay 4 letras 

* 6. Espera a que se suelte la tecla
*antes de esperar a la siguiente, 
*Esto lo añadí pq antes pulsabas
*una tecla y se ponia 4 veces

* 7, Cuando le llegan las 4 letras
* espera 1 segundo usando una 
*subrutina creada específicamente
*para eso llamada ESPERAR_1S en 
*system

* 8. Pone el estado del juego
    
    LEA MENSAJE_INTRO, A0
    MOVE.W #180, D0 ;Ponemos la coord y como 180
    BSR MOSTRAR_TEXTO_CENTRADO
     BSR REPINTAR_PANTALLA ;Repintamos
    
    MOVE.W #300, TEXTO_CURSOR_X
    MOVE.W #240, TEXTO_CURSOR_Y
    
    MOVE.W #0, LETRA_CONT
.ESPERAR_TECLA:
    ;Leemos la tecla
    BSR LEER_TECLADO_MENU
    ;Metemos el valor ascii en D0
    MOVE.B TECLA_ASCII, D0
    ;Si es 0 vuelve al bucle
    CMP.B #0, D0
    BEQ .ESPERAR_TECLA
    
    ;Nos quedamos solo con la parte baja
    AND.W #$00FF, D0
    
    ;Si es minusculas lo ponemos en mayusculas
    CMP.W   #97, D0             
    BLT     .FILTRO_MAYUSCULAS  
    CMP.W   #122, D0            
    BGT     .FILTRO_MAYUSCULAS
    SUB.W   #32, D0
    ;Esto comprueba que sea un valor válido
.FILTRO_MAYUSCULAS:
    CMP.W   #65, D0             
    BLT     .ESPERAR_LIBERACION 
    CMP.W   #90, D0             
    BGT     .ESPERAR_LIBERACION
    
    ;La guardamos en la posición que toca
    MOVE.W LETRA_CONT, D1
    LEA JUGADOR_NOMBRE, A0
    MOVE.B D0, 0(A0, D1.W) ;la posicion D1 de jugador_nombre será 
                           ;el varor D1 ascii.
                                 
    BSR DIBUJAR_LETRA
     BSR REPINTAR_PANTALLA 
    
    ADDQ.W #1, LETRA_CONT ; LETRA_CONT++
    CMP.W #4, LETRA_CONT ;Si es el cuarto ya termina (va a la parte
    *(en la que espera un segundo)
    BGE .FIN_PEDIR_NOMBRE 
    
.ESPERAR_LIBERACION:
    ;Esperamos a que se suelte la tecla para que no ponga muchas veces
    ;la misma tecla por pulsarla
    BSR LEER_TECLADO_MENU
    TST.B TECLA_ASCII
    BNE .ESPERAR_LIBERACION
    
    BRA .ESPERAR_TECLA
    
.FIN_PEDIR_NOMBRE:
.ESP_LIB_FIN:
    BSR     LEER_TECLADO_MENU
    TST.B   TECLA_ASCII
    BNE     .ESP_LIB_FIN
    BSR     ESPERAR_1S
    BSR BORRAR_PANTALLA
    MOVE.B #ESTADO_VAL_JUEGO, ESTADO_JUEGO
    
    MOVEM.L (A7)+, D0-D2/A0
    RTS
    

*-----------------------------------------------------------
MOSTRAR_TUTORIAL:
*Descripción: Borra la pantalla, dibuja la foto de tutorial,
;espera un tiempo y borra la pantalla.
;i nada
;o: nada
;reg modificados: nada
*-----------------------------------------------------------

    MOVEM.L D0-D2/A0, -(A7)

    BSR     BORRAR_PANTALLA
    LEA     TutoScreen_R, A0
    ;En las coords 0-0

    CLR.W   D1
    CLR.W   D2
    BSR     DIBUJAR_SPRITE_RECT
    BSR     REPINTAR_PANTALLA

    ;Espera el numero de frames TUTO_FRAMES

    MOVE.W  #TUTO_FRAMES, D0
    BSR     DER_ESPERAR

    BSR     BORRAR_PANTALLA
    BSR     REPINTAR_PANTALLA

    MOVEM.L (A7)+, D0-D2/A0
    RTS
*VARIABLES
JUGADOR_NOMBRE: DS.B 4 ;4 LETRAS DE NOMBRE ASI RETRO
LETRA_CONT:     DS.W 1 ;CONTADOR DE LETRAS INTRODUCIDAS


MENU_DIBUJADO:  DS.B    1
                DS.W    0









































*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
