*----------------------------------------------------------
DIBUJAR_SPRITE:
*Descripción: Dibuja un sprite bit a bit 
* 1 = píxel activo, 0 = transparente para cualquier tamaño.
*
*El tamaño de fila tiene que ser siempre multiplo de 16
*I: A0.L = Puntero a datos 
*   D1.W =X superior izquierda D2.W =Y superior izquierda
*   D3.W = Numero de words por fila
*   D4.W = Alto
*O: Nada
*Registros modificados: Nada
*----------------------------------------------------------

    MOVEM.L D0-D7/A0-A1, -(A7)

  
    ;Si no hay filas ni columnas saltamos

    TST.W   D3
    BEQ     .FIN
    TST.W   D4
    BEQ     .FIN
    

    MOVE.W  D1, SPR_X0
    MOVE.W  D2, SPR_Y0
    MOVE.W  D3, SPR_WORDS_FILA
    MOVE.W  D4, SPR_FILAS_REST
    
    
    ;Llamamos a seleccionar color blanco
    MOVE.L  #COLOR_BLANCO, D1
    MOVE.B  #T_PEN_COLOR, D0
    TRAP    #15
    
    CLR.L D7 ;usamos D7 como indice de la coord Y
    
.FILA:
    MOVE.W  SPR_WORDS_FILA, D5
    CLR.L   D6 ;usamos D6 como indice de la  coord x
    
.WORD_LOOP:
    MOVE.W  (A0)+, D3  ; Lee 1 word del sprite
    MOVEQ   #15, D4    ; Bit 15 -> bit 0

.BIT_LOOP:
    BTST    D4, D3 ;si es un 1 dibuja, sino se lo salta
    BEQ     .SIG_BIT

    MOVE.W  SPR_X0, D1
    ADD.W   D6, D1
    MOVE.W  SPR_Y0, D2
    ADD.W   D7, D2


    
    ;DIBUJAMOS PIXEL

    MOVE.B  #T_GRAF_PIXEL, D0
    TRAP    #15

.SIG_BIT:
    ADDQ.W  #1, D6 ;X++
    DBRA    D4, .BIT_LOOP

    SUBQ.W  #1, D5
    BNE     .WORD_LOOP

    ADDQ.W  #1, D7 ;Y++
    SUBQ.W  #1, SPR_FILAS_REST
    BNE     .FILA
    
    
.FIN:
    MOVEM.L (A7)+, D0-D7/A0-A1
    RTS
    
    
    
;variables

SPR_X0:         DS.W    1
SPR_Y0:         DS.W    1
SPR_WORDS_FILA: DS.W    1
SPR_FILAS_REST: DS.W    1
                DS.W    0
*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
