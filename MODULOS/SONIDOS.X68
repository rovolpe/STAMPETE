*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
*Domínguez
*Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
;SONIDOS
*-----------------------------------------------------------
*REPRODUCE EL SONIDO DEL DISPARO
*DE RECIBIR DAÑO
*DE COMER UNA FLOR
*DE PERDER

*MUSICA DE FONDO

*CARGAR SONIDO DE PRUEBA

SND_GAMETHEME_RUTA:       DC.B    'SND\music.wav',0
                          DS.W    0
SND_SHOT_RUTA:            DC.B    'SND\shot2.wav',0
                          DS.W    0
SND_RELOAD_RUTA:          DC.B    'SND\reload.wav',0
                          DS.W    0
SND_EATFLOWER_RUTA:       DC.B    'SND\eatflower.wav',0
                          DS.W    0
SND_DAMAGE_RUTA:          DC.B    'SND\damage.wav',0
                          DS.W    0   
SND_DEFEAT_RUTA:          DC.B    'SND\defeat.wav',0
                          DS.W    0                                                 
SND_READY_RUTA:          DC.B    'SND\click.wav',0
                          DS.W    0            
*-----------------------------------------------------------
;CARGA DE SONIDOS

* Con esto cargamos en memoria todos los sonidos
*-----------------------------------------------------------

INIT_SONIDOS:
    MOVEM.L D1/A1, -(A7)
    
    CLR.W   SONIDOS_ACTIVOS ; Para asegurarse de que está todo a 0
    
    LEA     SND_GAMETHEME_RUTA, A1     ;pONEMOS LA RUTA EN A1
    MOVE.B  #SND_GAMETHEME, D1         ;ID de como lo vamos a llamar
    BSR     CARGAR_SONIDO
    
    LEA     SND_SHOT_RUTA, A1     ;pONEMOS LA RUTA EN A1
    MOVE.B  #SND_SHOT, D1         ;ID de como lo vamos a llamar
    BSR     CARGAR_SONIDO

    LEA     SND_RELOAD_RUTA, A1     ;pONEMOS LA RUTA EN A1
    MOVE.B  #SND_RELOAD, D1         ;ID de como lo vamos a llamar
    BSR     CARGAR_SONIDO

    LEA     SND_EATFLOWER_RUTA, A1     ;pONEMOS LA RUTA EN A1
    MOVE.B  #SND_EATFLOWER, D1         ;ID de como lo vamos a llamar
    BSR     CARGAR_SONIDO

    LEA     SND_DAMAGE_RUTA, A1     ;pONEMOS LA RUTA EN A1
    MOVE.B  #SND_DAMAGE, D1         ;ID de como lo vamos a llamar
    BSR     CARGAR_SONIDO

    LEA     SND_DEFEAT_RUTA, A1     ;pONEMOS LA RUTA EN A1
    MOVE.B  #SND_DEFEAT, D1         ;ID de como lo vamos a llamar
    BSR     CARGAR_SONIDO
    
    LEA     SND_READY_RUTA, A1     ;pONEMOS LA RUTA EN A1
    MOVE.B  #SND_READY, D1         ;ID de como lo vamos a llamar
    BSR     CARGAR_SONIDO
    
    
    MOVEM.L (A7)+, D1/A1
    RTS
    











*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
