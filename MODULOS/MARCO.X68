*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
*Domínguez
*Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------


*-----------------------------------------------------------
*DIBUJADO DEL MARCO
*Por ahora es muy simple. Por ahora dibujará 4 rectángulos
* En los 4 lados. Más adelante lo cambiaremos a imagenes 
*cargadas que hagan que se vea como las paredes de piedra

*TODO: Cambiar a visualizador
*-----------------------------------------------------------



;No haremos marco al final, lo dejo comentado por si cambiamos de opinion
;MARCO_GROSOR    EQU 4
;El -1 y +1 para que esté fuera del area en el que puede ir el cowboy
;MARCO_X1            EQU COWBOY_X_MIN-COWBOY_RADIO-1     ;izquierda
;MARCO_X2            EQU COWBOY_X_MAX+COWBOY_RADIO+1     ;derecha
;MARCO_Y1            EQU COWBOY_Y_MIN-COWBOY_RADIO-1     ;arriba
;MARCO_Y2            EQU COWBOY_Y_MAX+COWBOY_RADIO+1     ;abajo


*-----------------------------------------------------------
DIBUJAR_MARCO:
*Descripcion: Dibuja las 4 barras blancas del marco
*I: nada
*O: nada
*Registros modificados: nada
*-----------------------------------------------------------


;Dibujamos dos lineas verticales

;Coords lineas verticales borde = y1 92 y2 708


;Hacemos 2 rectángulos de la coord 0 hasta la 599
;en y1 e y2, pero de grosor 3

* I: D1.W X1 D2.W Y2 D3.W X2 D4.W Y2 D5.L COLOR

    MOVEM.L D0-D5, -(A7)
    MOVE.W #(LINEA_VERTICAL2_MARCO-GROSOR_LINEA_VERTICAL_MARCO), D1
    MOVE.W #0, D2
    MOVE.W #LINEA_VERTICAL2_MARCO, D3
    MOVE.W #599, D4
    MOVE.L #COLOR_BLANCO, D5
    
    BSR DIBUJAR_RECTANGULO_RELLENO
    
    MOVE.W #LINEA_VERTICAL1_MARCO, D1
    MOVE.W #0, D2
    MOVE.W #(LINEA_VERTICAL1_MARCO+GROSOR_LINEA_VERTICAL_MARCO), D3
    MOVE.W #599, D4
    MOVE.L #COLOR_BLANCO, D5
    
    BSR DIBUJAR_RECTANGULO_RELLENO
    MOVEM.L (A7)+, D0-D5
    
    
    TST.B MARCO_DIBUJADO
    BNE .SALIR
    BSR DRAW_BALAS
    
    MOVE.B #1, MARCO_DIBUJADO
    
.SALIR:
    RTS

DRAW_BALAS:
    MOVEM.L D1-D5/A0, -(A7)
    ;DIBUJAMOS LAS BALAS
        LEA     Bala, A0  
        MOVE.W  #Bala1X,D1
        MOVE.W  #Bala1Y,D2
        MOVE.W  #1,D3
        MOVE.W  #16,D4
        MOVE.W  #3, D5
        BSR     DIBUJAR_SPRITE_ESCALA
        
        
        LEA     Bala, A0  
        MOVE.W  #Bala2X,D1
        MOVE.W  #Bala2Y,D2
        MOVE.W  #1,D3
        MOVE.W  #16,D4
        MOVE.W  #3, D5
        BSR     DIBUJAR_SPRITE_ESCALA


        LEA     Bala, A0  
        MOVE.W  #Bala3X,D1
        MOVE.W  #Bala3Y,D2
        MOVE.W  #1,D3
        MOVE.W  #16,D4
        MOVE.W  #3, D5
        BSR     DIBUJAR_SPRITE_ESCALA
        
        LEA     Bala, A0  
        MOVE.W  #Bala4X,D1
        MOVE.W  #Bala4Y,D2
        MOVE.W  #1,D3
        MOVE.W  #16,D4
        MOVE.W  #3, D5
        BSR     DIBUJAR_SPRITE_ESCALA
        
        
        LEA     Bala, A0  
        MOVE.W  #Bala5X,D1
        MOVE.W  #Bala5Y,D2
        MOVE.W  #1,D3
        MOVE.W  #16,D4
        MOVE.W  #3, D5
        BSR     DIBUJAR_SPRITE_ESCALA
        
        LEA     Bala, A0  
        MOVE.W  #Bala6X,D1
        MOVE.W  #Bala6Y,D2
        MOVE.W  #1,D3
        MOVE.W  #16,D4
        MOVE.W  #3, D5
        BSR     DIBUJAR_SPRITE_ESCALA


    MOVEM.L (A7)+, D1-D5/A0

    
    RTS
;DIBUJO DE LOS BUFALOS
ANIMAR_BUFALOS:

    MOVEM.L D0-D5/A0, -(A7)
    
    TST.B BUFALO_DIBUJADO ;Miramos el flag
    BEQ .PINTAR

    BSR GUARDAR_TIEMPO_SISTEMA 
    ;Esta subrutina de system devuelve
    ;el tiempo del sistema en D1
    
    MOVE.L D1, D0
    SUB.L BUFALO_ULTIMO, D0
    CMP.L #BUFALO_FOTOGRAMAS, D0
    BLT .FIN ;Aun no paso el tiempo que toca
    
    ADDQ #1, BUFALO_FRAME
    CMP.W   #3, BUFALO_FRAME
    BLO     .PINTAR
    CLR.W   BUFALO_FRAME
.PINTAR:
    BSR GUARDAR_TIEMPO_SISTEMA
    MOVE.L D1, BUFALO_ULTIMO ;Guardamos el tiempo del ultimo que paso
    MOVE.B #1, BUFALO_DIBUJADO ;Activamos flag
    
    
    ;Dibujamos un rectangulo negro para borrarlo
    MOVE.W  #BUFALOX, D1
    MOVE.W  #BUFALOY, D2
    MOVE.W  #BUFALOX+BUFALO_ANCHO-1, D3
    MOVE.W  #BUFALOY+BUFALO_ALTO-1, D4
    MOVE.L  #COLOR_NEGRO, D5
    BSR     DIBUJAR_RECTANGULO_RELLENO
    
    ;Elegimos el sprite
    MOVE.W BUFALO_FRAME, D0
    LEA Bufalos1_R, A0
    CMP.W #1, D0
    BNE .NO1
    LEA Bufalos2_R, A0
.NO1
    CMP.W #2, D0
    BNE .DIBUJA
    LEA Bufalos3_R, A0
.DIBUJA:
    MOVE.W  #BUFALOX, D1
    MOVE.W  #BUFALOY, D2
    BSR DIBUJAR_SPRITE_RECT
    
    MOVE.B #1, COWBOY_REDIBUJAR
    ;A veces borraba a pete, por lo
    ;que ponemos esto para que si lo 
    ;borra que lo redibuje
.FIN:
    MOVEM.L (A7)+, D0-D5/A0
    RTS


                DS.W    0
MARCO_DIBUJADO: DS.B    1
                 DS.W    0  
                
                
                ;Para los bufalos
BUFALO_ULTIMO:   DS.L 1
BUFALO_FRAME:    DS.W 1
BUFALO_DIBUJADO: DS.B 1
                 DS.W 0



















*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
