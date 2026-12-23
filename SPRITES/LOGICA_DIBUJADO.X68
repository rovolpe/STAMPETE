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
    
    MOVE.L  #-1, ULTIMO_COLOR ;Esto arregla el error
    ;de elegir colores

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

  
*----------------------------------------------------------
DIBUJAR_SPRITE_ESCALA:
*Descripción: Dibuja un sprite igual que el de dibujar_sprite
*pero cada 1 dibuja un bloque de D5.W x D5 pixeles
* 1 = píxel activo, 0 = transparente 
*
*El tamaño de fila tiene que ser siempre multiplo de 16
*I: A0.L = Puntero a datos 
*   D1.W =X superior izquierda D2.W =Y superior izquierda
*   D3.W = Numero de words por fila
*   D4.W = Alto
*   D5.W escala
*O: Nada
*Registros modificados: Nada
*----------------------------------------------------------


*Recorre el sprite fila a fila, si esu n 0 lo salta 
*si es un 1 usa dos bucles para dibujar el bloque a
*Escala
    MOVEM.L D0-D7/A0-A1, -(A7)
    
    TST.W   D3
    BEQ     .FIN
    TST.W   D4
    BEQ     .FIN
    TST.W   D5
    BEQ     .FIN
    

;Guardamos los datos
    MOVE.W  D1, ESC_X0
    MOVE.W  D2, ESC_Y0
    MOVE.W  D3, ESC_WORDS
    MOVE.W  D4, ESC_ALTO
    MOVE.W  D5, ESC_FACTOR
    
    ;Color blanco
    MOVE.L #COLOR_BLANCO, D1
    MOVE.B #T_PEN_COLOR, D0
    TRAP #15
    MOVE.L  #-1, ULTIMO_COLOR ;lo mismo que en la otra
    
    CLR.W D7 ;D7 usado como indice de a fila actual del sprite
    
.FILA:
    MOVE.W ESC_WORDS, D5 ;Words que faltan en esta fila
    CLR.W D6 ;D6 = indice de en que columna estás
    
.WORD:
;Leemos 1W
    MOVE.W (A0)+, D3 ;lEEMOS 1W y avanzamos
    MOVEQ #15, D4  ;D3 = 15
    
.BIT:
    BTST  D4, D3
    BEQ   .SIG_BIT ;no lo está
    
    ;Coordenada en la que dibujar: origen + (indice*escala)
    MOVE.W D6, D1 
    MULU.W ESC_FACTOR, D1
    ADD.W ESC_X0, D1 ;tenemos la coord x en d1
    
    MOVE.W D7, D2
    MULU.W ESC_FACTOR, D2
    ADD.W ESC_Y0, D2 ;D2 coord Y
    
    BSR .PINT_BLQ
    
.SIG_BIT: ;Aqui va cuando ve un 0 o ya dibujó

    ADDQ.W #1, D6 ;Sig col
    DBRA D4, .BIT ;sig bit
    
    SUBQ.W #1, D5 ; miramos si quedan words
    BNE .WORD
    
    ADDQ.W #1, D7 ;miramos la siguiente fila
    SUBQ.W #1, ESC_ALTO ;miramos si quqedan filas
    BNE .FILA
    
.FIN: 
    MOVEM.L (A7)+, D0-D7/A0-A1
    RTS
    
*----------------------------
*.PINTAR_BLOQUE
*Es lo más diferente a la otra
*en vez de pintar solo un pixel
*pinta un cuadrado de ESC_FACTOR
*Le entra D1.W y D2.W con las
*coords X Y iniciales (esquina
*superior izq)

*Funciona con un bucle doble

*----------------------------

.PINT_BLQ:

    MOVEM.L D3-D4, -(A7)
    MOVE.W ESC_FACTOR, D4 ;D4= numero de filas

.BUCLEY:
    MOVE.W ESC_FACTOR, D3 ;D3 = Numero de columnas
    MOVE.W D1, ESC_TMP_X ;Guardamos la X inicial de la fila
    
.BUCLEX: 
    MOVE.B #T_GRAF_PIXEL, D0
    TRAP #15
    
    ADDQ.W #1, D1 ;X++
    SUBQ.W #1, D3
    BNE .BUCLEX
    
    MOVE.W ESC_TMP_X, D1 ;Volvemos a la  inicial
    ADDQ.W #1, D2
    SUBQ.W #1, D4
    BNE .BUCLEY
    MOVEM.L (A7)+, D3-D4
    RTS
    
    
;variables subrutina1 sin escalar

SPR_X0:         DS.W    1
SPR_Y0:         DS.W    1
SPR_WORDS_FILA: DS.W    1
SPR_FILAS_REST: DS.W    1
                DS.W    0                  
;variables subrutina2 escalada

ESC_X0:     DS.W    1
ESC_Y0:     DS.W    1
ESC_WORDS:  DS.W    1
ESC_ALTO:   DS.W    1
ESC_FACTOR: DS.W    1
ESC_WORD:   DS.W    1
ESC_TMP_X:  DS.W    1
            DS.W    0








*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
