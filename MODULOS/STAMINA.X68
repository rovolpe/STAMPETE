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
    MOVE.B  #$FF, STAMINA_FILAS
    CLR.B CABALLITO_DIBUJADO
    RTS
    
    
*------------------------------------------------------------
DIBUJAR_STAMINA:
*Descripción: Dibuja la barra de stamina. 

*Es una pastanaga ahora, dibuja la pastanaga y 
*Se salta bloques de la zanahoria para 
*que se vayan borrando segun el % de stamina restante

*Siendo de la siguiente forma:
*<85% borra primeras 10 filas
*<70% borra primeras 20 filas
*<55% borra primeras 28 filas
*<40% borra primeras 36 filas
*<25% borra primeras 43 filas
*<10% borra primeras 53 filas
*<3% borra primeras 63 filas (todas practicamente)
*Solo redibuja al cambiar de tramo para evitar lag

*Tambien dibuja el caballo, lo hace normal y la barra
* de stamina a escala 4
*I: (STAMINA_ACTUAL)
*O:  nada
*Registros modificados: nada
*------------------------------------------------------------

    MOVEM.L D0-D6/A0, -(A7)
   
;Dibujamos el caballito  

    TST.B   CABALLITO_DIBUJADO
    BNE     .YA_DIBUJADO

; 72x64 (padded 80px, 5 DC.W/row) - mode=white
;CABALLO_X           EQU 718
;CABALLO_Y           EQU 380


    LEA     CaballoIcono, A0
    MOVE.W  #CABALLO_X, D1
    MOVE.W  #CABALLO_Y, D2
    MOVE.W  #5, D3 
    MOVE.W  #64, D4
    BSR     DIBUJAR_SPRITE

    MOVE.B  #1, CABALLITO_DIBUJADO

.YA_DIBUJADO:
   
;Calculamos el % de stamina

; D0 es el porcentaje

; STAMINA_ACTUAL *100 / STAMINA_MAX

    MOVE.W STAMINA_ACTUAL, D0
    ANDI.L #$0000FFFF, D0 ;Borramos parte alta 
    MULU.W #100, D0
    DIVU.W  #STAMINA_MAX, D0
    ANDI.L  #$0000FFFF, D0 ;Borramos el resto, solo cociente

    
    LEA STAMINA_TABLA, A0
    
.BUSCAR:
    CMP.B (A0)+, D0 ;D0 < UMBRAL??
    BLO  .ENCONTRADO
    ADDQ.L #1, A0 ;Se salta filas n veces
    BRA .BUSCAR
    
.ENCONTRADO:
    MOVEQ #0, D6
    MOVE.B (A0), D6 ;En d6 tenemos el num de filas a borrar
    
    
    MOVE.B STAMINA_FILAS, D0
    CMP.B D0, D6
    BEQ .FIN
    BHI .BORRAR
    
    ;Aqui la repintaria entera, si es el primer dibujo o si tiene 
    ;menos filas que antes
    
    LEA Pastanaga, A0
    MOVE.W #PASTANAGA_X, D1
    MOVE.W #PASTANAGA_Y, D2
    MOVE.W #1, D3
    MOVE.W #64, D4
    MOVE.W #4, D5
    BSR DIBUJAR_SPRITE_ESCALA
    
.BORRAR:

    MOVE.B D6, STAMINA_FILAS
    TST.B D6
    BEQ .FIN ;Si no hay filas n oborra nada
    
    
    ;Dibujamos rectangulo negro
    
    MOVE.W  #PASTANAGA_X, D1
    MOVE.W  #PASTANAGA_Y, D2
    MOVE.W  #PASTANAGA_X+63, D3
    MOVE.W  D6, D4
    ASL.W   #2, D4  
    ADD.W   #PASTANAGA_Y-1, D4 
    MOVE.L  #COLOR_NEGRO, D5
    BSR     DIBUJAR_RECTANGULO_RELLENO
    
.FIN
    MOVEM.L (A7)+, D0-D6/A0
    
    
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
STAMINA_FILAS:   DS.B 1
                    DS.W 0
                    
STAMINA_TABLA:        DC.B 3,63, 10,53, 25,43, 40,36, 55,28, 70,20, 85,10, 255,0
CABALLITO_DIBUJADO: DS.B 1
                      DS.W 0












*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
