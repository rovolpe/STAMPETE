*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
* domínguez
* Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------


*-----------------------------------------------------------
GAME_INIT:
*Inicializa todo lo necesario para el juego y inicia con el
*estado de menu para mostrar el menu principal del juego
*-----------------------------------------------------------
        BSR INIT_SONIDOS
        BSR INIT_LEADERBOARD
        BSR CACTUS_CARGAR_PATRONES
        BSR CACTUS_INIT
        BSR COWBOY_INIT
        BSR BULLET_INIT
        BSR INIT_CONTADOR
        BSR INIT_STAMINA
        
        CLR.B   MENU_DIBUJADO
        MOVE.B #ESTADO_VAL_MENU, ESTADO_JUEGO
        RTS


*-----------------------------------------------------------
GAME_UPDATE:
*Actualiza la lógica del juego mirando la máquina de estados
*-----------------------------------------------------------


    MOVEM.L D0-D1, -(A7)

    MOVE.B ESTADO_JUEGO, D0 ;Metemos el estado en D0 para
                            ;comparar
    CMP.B #ESTADO_VAL_MENU, D0 ;Si es el del menu lo ejecuta
    BEQ .LG_MN 
    
    CMP.B #ESTADO_VAL_JUEGO, D0 ;Si es el juego lo ejecuta
    BEQ .LG_GM 
    
    CMP.B #ESTADO_VAL_LEADERBOARD, D0 ;Si es leaderboard lo mismo
    BEQ .LG_LB  
    
    CMP.B   #ESTADO_VAL_DERROTA, D0 ;Mira si estás en el estado de derrota
    BEQ     .LG_DER
    
    ;Que vaya a la fase de dibujo sí o sçi
    BRA     .FIN
        


    ;Lógica del menú
.LG_MN:
    ;PROCESAR_MENU hace toda la lógica de este
    BSR PROCESAR_MENU
    ;Va a la fase de dibujo
    BRA .FIN




    ;Lógica del juego
.LG_GM:
    ;Reproducimos el sonido
    MOVE.B  #SND_PRUEBA, D1
    BSR REPRODUCIR_SONIDO
    
    ;Actualizamos el contador
    BSR ACTUALIZAR_CONTADOR
    
    ;Consumimos y redibujamos la stamina
    BSR CONSUMIR_STAMINA
    
    ;Actualizamos las coordenadas del jugador y los cactus
    BSR COWBOY_UPDATE
    BSR BULLET_UPDATE
    BSR CACTUS_UPDATE
    
    
    TST.W   STAMINA_ACTUAL
    BNE     .FIN    
    BSR     ENTRAR_DERROTA
    BRA     .FIN
    
    
    ;Lógica del laderboard
.LG_LB:
    BSR     TST_CLICK_SALIR
    BRA .FIN    
    ;logica de la derrota
.LG_DER:
    BSR     GESTIONAR_DERROTA
    
.FIN     MOVEM.L (A7)+, D0-D1
    RTS




*-----------------------------------------------------------
GAME_DRAW:
;Dibuja todo el juego mirando también la máquina de estados
*-----------------------------------------------------------
    MOVEM.L D0, -(A7)
    
    MOVE.B  ESTADO_JUEGO, D0
    CMP.B   #ESTADO_VAL_MENU, D0
    BEQ     .DRW_MN
    CMP.B   #ESTADO_VAL_JUEGO, D0
    BEQ     .DRW_GM
    CMP.B   #ESTADO_VAL_LEADERBOARD, D0
    BEQ     .DRW_LB
    CMP.B   #ESTADO_VAL_DERROTA, D0
    BEQ     .DRW_DER
    BRA .FIN

.DRW_MN:
    BSR     MOSTRAR_MENU        
    BRA .FIN

.DRW_GM:

    BSR     DIBUJAR_STAMINA
    BSR     DIBUJAR_CONTADOR
    BSR     DIBUJAR_MARCO
    BSR     ANIMAR_BUFALOS
    BSR     DIBUJAR_CACTUS
    BSR     BULLET_DRAW
    
    BSR     COWBOY_ANIMAR
    
    ;Dibuja el cowboy solo si se ha movido o si lo taparon
    MOVE.W  COWBOY_POS_X, D0
    CMP.W   COWBOY_PREV_X, D0
    BNE     .SE_MUEVE
    
    MOVE.W  COWBOY_POS_Y, D0
    CMP.W   COWBOY_PREV_Y, D0
    BNE .SE_MUEVE
    
    TST.B COWBOY_REDIBUJAR
    BEQ .FIN_DIBUJO_CWB ;No habria que hacerlo
    BRA .HACER_CAMBIO
    
.SE_MUEVE:
    BSR COWBOY_ANIMAR
    
.HACER_CAMBIO:
    BSR COWBOY_ERASE
    BSR COWBOY_DRAW
    CLR.B COWBOY_REDIBUJAR
    MOVE.W  COWBOY_POS_X, COWBOY_PREV_X
    MOVE.W  COWBOY_POS_Y, COWBOY_PREV_Y
.FIN_DIBUJO_CWB:
    BRA .FIN    

.DRW_LB:
    BSR     DIBUJAR_LEADERBOARD
    BRA .FIN    
.DRW_DER:
    BSR DIBUJAR_DERROTA
    
.FIN:
    MOVEM.L (A7)+, D0
    RTS
    
    
*-----------------------------------------------------------    
* var de estado
*-----------------------------------------------------------
                 DS.W    0
ESTADO_JUEGO:    DS.B    1
                 DS.W    0











*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
