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

    TST.B MARCO_DIBUJADO
    BNE .SALIR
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


    MOVE.B #1, MARCO_DIBUJADO

    MOVEM.L (A7)+, D1-D5/A0
.SALIR:
    RTS



                DS.W    0
MARCO_DIBUJADO: DS.B    1
                DS.W    0  







*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
