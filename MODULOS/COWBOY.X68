*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
* domínguez
* Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
*COWBOY
*Es el jugador.
*Se puede mover hacia las cuatro direcciones utilizando WASD
*Puede disparar en la dirección de donde se hace click con el ratón


*-----------------------------------------------------------
COWBOY_INIT:
*Descrippción: Inicializa las coordenadas del cowboy
*I: Nada
*O: Nada
*Registros modificados: Nada
*-----------------------------------------------------------
    ;Pone las cooordenadas iniciales como actuales
    MOVE.W   #COWBOY_INIT_X, COWBOY_POS_X
    MOVE.W   #COWBOY_INIT_Y, COWBOY_POS_Y
    
    
    MOVE.W  #COWBOY_INIT_X, COWBOY_PREV_X
    MOVE.W  #COWBOY_INIT_Y, COWBOY_PREV_Y
    
    MOVE.B  #1, COWBOY_REDIBUJAR
        
    RTS
*-----------------------------------------------------------
COWBOY_ERASE:

*Descripción: Borra el dibujo del cowboy
*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D1-D5, -(A7)

    ;dibuja un rectangulo que borra las coords del cowboy
    MOVE.W  COWBOY_PREV_X, D1

    SUB.W   #8, D1
    MOVE.W  COWBOY_PREV_Y, D2
    SUB.W   #16, D2
    MOVE.W  COWBOY_PREV_X, D3
    ADD.W   #7, D3
    MOVE.W  COWBOY_PREV_Y, D4
    ADD.W   #15, D4
    MOVE.L  #COLOR_NEGRO, D5
    BSR     DIBUJAR_RECTANGULO_RELLENO

    MOVEM.L (A7)+, D1-D5
    RTS    
    
    
    
*-----------------------------------------------------------
COWBOY_ANIMAR:
*Descripción: Trata la animación, avanza fotogramas para ver
* que dibujo usar
*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L  D0-D1, -(A7)
    BSR     GUARDAR_TIEMPO_SISTEMA ;esto deja en d1 el tiempo
    MOVE.L  D1, D0 ;D0 TIEMPO
    SUB.L   COWBOY_ANIM_ULTIMO, D0 
    CMP.L   #COWBOY_ANIM_CS, D0
    BLT     .FIN
    
.AVANZA:
    MOVE.L  D1, COWBOY_ANIM_ULTIMO
    ADDQ.W  #1, COWBOY_ANIM_FRAME
    CMP.W   #3, COWBOY_ANIM_FRAME
    BLT     .CAMBIO
    CLR.W   COWBOY_ANIM_FRAME
.CAMBIO:
    MOVE.B  #1, COWBOY_REDIBUJAR 
.FIN:
    MOVEM.L (A7)+, D0-D1
    RTS
*-----------------------------------------------------------
COWBOY_DRAW:
*Descripción: Dibuja el cowboy en las coordenadas que hay en memoria
*Y las calcula
*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------
    MOVEM.L D0-D4/A0, -(A7)

    MOVE.W  COWBOY_ANIM_FRAME, D0
    BEQ     .FRAME_0
    CMP.W   #1, D0
    BEQ     .FRAME_1
    
.FRAME_2:
    LEA     pete_caballo3, A0
    BRA     .DIBUJAR

.FRAME_1:
    LEA     pete_caballo2, A0
    BRA     .DIBUJAR

.FRAME_0:
    LEA     pete_caballo1, A0
    
.DIBUJAR:
    MOVE.W  COWBOY_POS_X, D1
    SUB.W   #16, D1
    MOVE.W  COWBOY_POS_Y, D2
    SUB.W   #16, D2

    MOVE.W  #2, D3
    MOVE.W  #32, D4
    BSR     DIBUJAR_SPRITE
    
  
    
    MOVEM.L (A7)+, D0-D4/A0
    RTS
*-----------------------------------------------------------
COWBOY_DET_MOV:

*Descripción: Detecta el movimiento del jugador segun WASD 
*y devuelve  en D0 y D1 las coords X e Y de la posicion 
* nueva a la que tendria que moverse
*I: nada
*O: D0 y D1 coords
*Registros modificados: D0 y D1
*-----------------------------------------------------------  

*Recordatorio de como funciona el lector de WASD:
* Tenemos 4 B que detectan la WASD en ese orden.
  
        MOVE.L D2, -(A7)
        
        BSR LEER_TECLADO_JUEGO
        MOVE.B ESTADO_WASD, D2
        
        MOVE.W COWBOY_POS_X, D0
        MOVE.W COWBOY_POS_Y, D1
        ;VERTICAL
        BTST #3, D2 ;MIRAMOS LA W
        BEQ     .CHECK_S
        SUB.W   #COWBOY_VELOCIDAD, D1 
        BRA     .CHECK_HORIZONTAL
.CHECK_S:
        BTST    #1, D2
        BEQ     .CHECK_HORIZONTAL
        ADD.W   #COWBOY_VELOCIDAD, D1

.CHECK_HORIZONTAL:

        BTST    #2, D2  
        BEQ     .CHECK_D
        SUB.W   #COWBOY_VELOCIDAD, D0 
        BRA     .FIN

.CHECK_D:
        BTST    #0, D2  
        BEQ     .FIN

        ADD.W   #COWBOY_VELOCIDAD, D0  
.FIN:
        MOVE.L (A7)+, D2
        RTS
*-----------------------------------------------------------
COWBOY_UPDATE_COORDS:

*Descripción: Te actualiza las coordenadas del cowboy teniendo
*en cuenta las colisiones con los bordes de la pantalla
*I: D0 = X D1 = Y ya calculadas (COORDS NUEVAS)
*O: NADA
*Registros modificados: nada (pero actualiza las posiciones de memoria)
*-----------------------------------------------------------
        
        
        ;Colisiones con los bordes de la pantalla
        
       
    CMP.W   #COWBOY_X_MAX, D0
    BLE     .X_NO_MAX
    MOVE.W  #COWBOY_X_MAX, D0
.X_NO_MAX:
    CMP.W   #COWBOY_X_MIN, D0
    BGE     .GUARDAR_X
    MOVE.W  #COWBOY_X_MIN, D0
.GUARDAR_X:
    MOVE.W  D0, COWBOY_POS_X

    CMP.W   #COWBOY_Y_MAX, D1
    BLE     .Y_NO_MAX
    MOVE.W  #COWBOY_Y_MAX, D1
.Y_NO_MAX:
    CMP.W   #COWBOY_Y_MIN, D1
    BGE     .GUARDAR_Y
    MOVE.W  #COWBOY_Y_MIN, D1
.GUARDAR_Y:
    MOVE.W  D1, COWBOY_POS_Y
    RTS
        
*-----------------------------------------------------------
COWBOY_UPDATE:
*Descripción: Esto detectará si se han cambiado las coordenadas
* Y si se ha hecho lo moverá borrando y redibujando
* En las nuevas teniendo en cuenta las colisiones con los bordes
*-----------------------------------------------------------

    MOVEM.L D0-D3, -(A7)
    
    ;Guardamos la opsicion anterior para borrarla
    MOVE.W  COWBOY_POS_X, COWBOY_PREV_X
    MOVE.W  COWBOY_POS_Y, COWBOY_PREV_Y
    
    
    BSR COWBOY_DET_MOV
    BSR COWBOY_UPDATE_COORDS
    MOVEM.L (A7)+, D0-D3
    RTS
*-----------------------------------------------------------
BULLET_INIT:
;Reinicia el disparo
*-----------------------------------------------------------
    
    CLR.W BULLET_TIMER
    CLR.B BULLET_BORRAR
    CLR.W RELOAD_TIMER
    MOVE.W #6, BULLET_CURRENT
    
    
    MOVE.W #BULLET_MAX_AMOUNT, BULLET_CURRENT

    ;esto hace que si disparas al inicio del juego no cuente
    ;asi no empiezas disparando
    MOVE.B MOUSE_CLICK, BULLET_CLICK_PREV
    ANDI.B #1, BULLET_CLICK_PREV
    RTS


*-----------------------------------------------------------
BULLET_UPDATE:
*Detecta un click nuevo sobre un cactus y lleva mira que efecto
;hace

*I: Nada pero coge (MOUSE_X), (MOUSE_Y), (MOUSE_CLICK) de
*los tsts de click
*-----------------------------------------------------------
    MOVEM.L D0-D4, -(A7)
    ;D1 es 1 en el fotograma que se pulsó
    MOVE.B MOUSE_CLICK, D0
    ANDI.B #1, D0
    
    MOVE.B BULLET_CLICK_PREV, D1 ;click anterior en D1
    MOVE.B D0, BULLET_CLICK_PREV ;click actual = click anterior
    ;ver si cambió
    NOT.B D1 
    AND.B D0, D1
     
    TST.W BULLET_TIMER
    BNE .EN_CURSO ;Si el timer no es 0 ya hay un disparo ejecutandose

   
    TST.W RELOAD_TIMER
    BNE .RECARGANDO
    
    TST.B D1
    BEQ .FIN ;no hizo click
    
    ;Dibujamos una circumferencia pero mirando que no se salga del juego
    
    ;X
    MOVE.W MOUSE_X, D1
    MOVE.W #CAC_ZONA_X1+BULLET_RADIO, D2
    MOVE.W #CAC_ZONA_X2-BULLET_RADIO, D3
    BSR BULLET_RECORT
    MOVE.W D1, BULLET_X
    ;y
    MOVE.W  MOUSE_Y, D1
    MOVE.W  #CAC_ZONA_Y1+BULLET_RADIO, D2
    MOVE.W  #CAC_ZONA_Y2-BULLET_RADIO, D3
    BSR     BULLET_RECORT
    MOVE.W  D1, BULLET_Y
    
    MOVE.W #BULLET_DURATION, BULLET_TIMER
    CLR.B BULLET_BORRAR
    
    BSR AMMO_DELETE
    
    BSR BULLET_SOUND
    
    MOVE.W  MOUSE_X, D1
    MOVE.W  MOUSE_Y, D2
    BSR     CAC_BUSCAR_CELDA ; D0 =tipo, D3 =ranura, D4 =col
    TST.B   D0
    BNE     .HAY_CELDA
    MOVE.W  #$FFFF, BULLET_FILA
    BRA     .FIN
    
.HAY_CELDA:

    BSR     CAC_ELIMINAR_CELDA
    MOVE.W  #$FFFF, BULLET_FILA
    BRA     .FIN
    
.EN_CURSO:
    ;Si esta en curos baja el timer
    SUBQ.W #1, BULLET_TIMER
    BNE .FIN
    ;Si se ha acabado ya
    CMP.W #0, BULLET_CURRENT
    BEQ .NEXT
    BSR READY_SOUND
.NEXT
    CMP.W   #$FFFF, BULLET_FILA
    BEQ     .SOLO_BORRAR
    MOVE.W  BULLET_FILA, D3
    MOVE.W  BULLET_COL, D4
    BSR     CAC_ELIMINAR_CELDA  

    
.RECARGANDO
    BSR AMMO_RELOAD ; si el timer no es 0 el arma está recargando
    BRA .FIN
    
.SOLO_BORRAR:
    MOVE.B  #1, BULLET_BORRAR 
    
.FIN:
    MOVEM.L (A7)+, D0-D4
    RTS
    
*-----------------------------------------------------------
BULLET_RECORT:
*Deja D1 entre D2 min y D3 max

*-----------------------------------------------------------
    CMP.W   D2, D1
    BGE     .MAX
    MOVE.W  D2, D1
.MAX:
    CMP.W   D3, D1
    BLE     .FIN
    MOVE.W  D3, D1
.FIN:
    RTS
    
*-----------------------------------------------------------
BULLET_SOUND:
* Reproduce el sonido del disparo

*-----------------------------------------------------------   
    MOVEM.L D1, -(A7)
    
    MOVEQ  #SND_SHOT, D1
    BSR DETENER_SONIDO
    BSR XREPRODUCIR_SONIDO
    
.FIN
    MOVEM.L (A7)+, D1
    RTS

*-----------------------------------------------------------
READY_SOUND:
* Reproduce el sonido del disparo

*-----------------------------------------------------------   
    MOVEM.L D1, -(A7)
    
    MOVEQ  #SND_READY, D1
    BSR DETENER_SONIDO
    BSR XREPRODUCIR_SONIDO
    
.FIN
    MOVEM.L (A7)+, D1
    RTS
    
*-----------------------------------------------------------
AMMO_DELETE:
* Borra una bala al disparar. Si borra la última bala,
* empieza la recarga

*-----------------------------------------------------------   
    MOVEM.L D1, -(A7)
    
    SUBQ.W #1, BULLET_CURRENT
    
    CLR.W D5
    CMP.W #5, BULLET_CURRENT
    BEQ .DEL6
    CMP.W #4, BULLET_CURRENT
    BEQ .DEL5
    CMP.W #3, BULLET_CURRENT
    BEQ .DEL4
    CMP.W #2, BULLET_CURRENT
    BEQ .DEL3
    CMP.W #1, BULLET_CURRENT
    BEQ .DEL2
    BRA .DEL1

.AFDEL ; AFTER_DELETE
    
    CMP.W #0, BULLET_CURRENT
    
    BRA .FIN
    
.DEL6
        MOVE.W  #Bala6X,D1
        MOVE.W  #Bala6Y,D2
        MOVE.W  #Bala6X,D3
        ADD.W   #48, D3
        MOVE.W  #Bala6Y,D4
        ADD.W   #48, D4
        BSR DIBUJAR_RECTANGULO_RELLENO
        
        BRA .AFDEL

.DEL5
        MOVE.W  #Bala5X,D1
        MOVE.W  #Bala5Y,D2
        MOVE.W  #Bala5X,D3
        ADD.W  #48, D3
        MOVE.W  #Bala5Y,D4
        ADD.W  #48, D4
        BSR DIBUJAR_RECTANGULO_RELLENO
        
        BRA .AFDEL

.DEL4
        MOVE.W  #Bala4X,D1
        MOVE.W  #Bala4Y,D2
        MOVE.W  #Bala4X,D3
        ADD.W  #48, D3
        MOVE.W  #Bala4Y,D4
        ADD.W  #48, D4
        BSR DIBUJAR_RECTANGULO_RELLENO
        
        BRA .AFDEL
       
.DEL3
        MOVE.W  #Bala3X,D1
        MOVE.W  #Bala3Y,D2
        MOVE.W  #Bala3X,D3
        ADD.W  #48, D3
        MOVE.W  #Bala3Y,D4
        ADD.W  #48, D4
        BSR DIBUJAR_RECTANGULO_RELLENO
        
        BRA .AFDEL
.DEL2
        MOVE.W  #Bala2X,D1
        MOVE.W  #Bala2Y,D2
        MOVE.W  #Bala2X,D3
        ADD.W  #48, D3
        MOVE.W  #Bala2Y,D4
        ADD.W  #48, D4
        BSR DIBUJAR_RECTANGULO_RELLENO
        
        BRA .AFDEL
.DEL1
        MOVE.W  #Bala1X,D1
        MOVE.W  #Bala1Y,D2
        MOVE.W  #Bala1X,D3
        ADD.W  #48, D3
        MOVE.W  #Bala1Y,D4
        ADD.W  #48, D4
        BSR DIBUJAR_RECTANGULO_RELLENO
        
        MOVE.W #RELOAD_DURATION, RELOAD_TIMER
        
        BRA .AFDEL
    
.FIN
    MOVEM.L (A7)+, D1
    RTS
    
*-----------------------------------------------------------
AMMO_RELOAD:
* Se encarga de toda la lógica de recargar las balas

*-----------------------------------------------------------
    MOVEM.L D1, -(A7)
    
    MOVEQ  #SND_RELOAD, D1
    BSR XREPRODUCIR_SONIDO
    
    SUBQ.W #1, RELOAD_TIMER
    BNE .FIN
    
    ; Logica de recarga
    CLR.W RELOAD_TIMER
    MOVE.W #6, BULLET_CURRENT
    
    BSR DRAW_BALAS
    
    MOVEQ  #SND_RELOAD, D1
    BSR DETENER_SONIDO
    
    MOVEQ  #SND_READY, D1
    BSR DETENER_SONIDO
    BSR XREPRODUCIR_SONIDO
    
.FIN
    MOVEM.L (A7)+, D1
    RTS

*-----------------------------------------------------------
BULLET_DRAW:
*Dibuja la circumferencia mientras dure el temporizador
* cuando sea 0 la borra

*-----------------------------------------------------------
    MOVEM.L D0-D5, -(A7)
    CLR.B   D0 ;Mira D0 para saber si dibuja o borra
    TST.W   BULLET_TIMER
    BNE     .ACTIVA
    TST.B   BULLET_BORRAR
    BEQ     .FIN
    CLR.B   BULLET_BORRAR
    MOVE.B  #1, D0
    BRA     .BORRAR
.ACTIVA:
     MOVE.B  #1, COWBOY_REDIBUJAR
    ; ARO DE FUERA
    MOVE.L  #COLOR_BLANCO, D5
    MOVE.W  #BULLET_RADIO, D0
    BSR     .ELIPSE_RADIO

    ;BORRAR INTERIOR
    MOVE.L  #COLOR_NEGRO, D5
    MOVE.W  #BULLET_RADIO-2, D0
    BSR     .ELIPSE_RADIO

    ; SEGUNDO ARO
    MOVE.L  #COLOR_BLANCO, D5
    MOVE.W  #BULLET_RADIO-5, D0
    BSR     .ELIPSE_RADIO

    ; BORRAR INTERIOR
    MOVE.L  #COLOR_NEGRO, D5
    MOVE.W  #BULLET_RADIO-7, D0
    BSR     .ELIPSE_RADIO

    ; ARO CENTRO
    MOVE.L  #COLOR_BLANCO, D5
    MOVE.W  #BULLET_RADIO-9, D0
    BSR     .ELIPSE_RADIO

    ; CENTRO NEGRO
    MOVE.L  #COLOR_NEGRO, D5
    MOVE.W  #BULLET_RADIO-10, D0
    BSR     .ELIPSE_RADIO

    ;PUNTITO DE EN MEDIO
    MOVE.L  #COLOR_BLANCO, D5
    MOVE.W  #2, D0
    BSR     .ELIPSE_RADIO

    ; CRUZ BLANCA
    MOVE.L  #COLOR_BLANCO, D5
    BSR     .CRUZ
    BRA     .FIN

.BORRAR:
    MOVE.B  #1, COWBOY_REDIBUJAR
    ; Borra todo
    MOVE.L  #COLOR_NEGRO, D5
    MOVE.W  #BULLET_RADIO+4, D0
    BSR     .ELIPSE_RADIO
    BSR     .CRUZ

.FIN:
    MOVEM.L (A7)+, D0-D5
    RTS


; I: D0.W = radio, D5.L = color
.ELIPSE_RADIO:
    MOVE.W  BULLET_X, D1
    SUB.W   D0, D1
    MOVE.W  BULLET_Y, D2
    SUB.W   D0, D2
    MOVE.W  BULLET_X, D3
    ADD.W   D0, D3
    MOVE.W  BULLET_Y, D4
    ADD.W   D0, D4
    BSR     DIBUJAR_ELIPSE
    RTS

; I: D5.L = color
.CRUZ:
    ;IZQ
    MOVE.W  BULLET_X, D1
    SUB.W   #BULLET_RADIO+2, D1
    MOVE.W  BULLET_Y, D2
    SUBQ.W  #1, D2
    MOVE.W  BULLET_X, D3
    SUBQ.W  #5, D3
    MOVE.W  BULLET_Y, D4
    ADDQ.W  #1, D4
    BSR     DIBUJAR_RECTANGULO_RELLENO

    ;DER
    MOVE.W  BULLET_X, D1
    ADDQ.W  #5, D1
    MOVE.W  BULLET_Y, D2
    SUBQ.W  #1, D2
    MOVE.W  BULLET_X, D3
    ADD.W   #BULLET_RADIO+2, D3
    MOVE.W  BULLET_Y, D4
    ADDQ.W  #1, D4
    BSR     DIBUJAR_RECTANGULO_RELLENO

    ;ARRIBA
    MOVE.W  BULLET_X, D1
    SUBQ.W  #1, D1
    MOVE.W  BULLET_Y, D2
    SUB.W   #BULLET_RADIO+2, D2
    MOVE.W  BULLET_X, D3
    ADDQ.W  #1, D3
    MOVE.W  BULLET_Y, D4
    SUBQ.W  #5, D4
    BSR     DIBUJAR_RECTANGULO_RELLENO

    ;ABAJO
    MOVE.W  BULLET_X, D1
    SUBQ.W  #1, D1
    MOVE.W  BULLET_Y, D2
    ADDQ.W  #5, D2
    MOVE.W  BULLET_X, D3
    ADDQ.W  #1, D3
    MOVE.W  BULLET_Y, D4
    ADD.W   #BULLET_RADIO+2, D4
    BSR     DIBUJAR_RECTANGULO_RELLENO
    RTS

*-----------------------------------------------------------
*VARIABLES
*-----------------------------------------------------------
*COORDENADAS
COWBOY_POS_X: DS.W 1
COWBOY_POS_Y: DS.W 1

COWBOY_PREV_X: DS.W 1
COWBOY_PREV_Y: DS.W 1
*coord de las balas

RELOAD_TIMER        DS.W    1
BULLET_CURRENT      DS.W    1
BULLET_TIMER:       DS.W    1
BULLET_X:           DS.W    1
BULLET_Y:           DS.W    1
BULLET_FILA:        DS.W    1
BULLET_COL:         DS.W    1
BULLET_BORRAR:      DS.B    1 
BULLET_CLICK_PREV:  DS.B    1
                    DS.W    0


*PARA LA ANIMACION DEL CABALLO


COWBOY_ANIM_ULTIMO: DS.L    1
COWBOY_ANIM_FRAME:  DS.W    1

COWBOY_REDIBUJAR:   DS.B    1 ;FLAG DE REDIBUJADO
                    DS.W    0





*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
