*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
*Domínguez
*Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
*CONST
*Contiene las constantes (coordenadas, colores...)
*-----------------------------------------------------------
;CONSTANTES DEL COWBOY
COWBOY_INIT_X        EQU 384 
COWBOY_INIT_Y        EQU 436
 
COWBOY_VELOCIDAD     EQU 15
COWBOY_RADIO         EQU 15 ;Como por ahora es un círculo lo
                        ;trataremos así, más adelante borrar

;CONSTANTES DEL CACTUS

;Faltan por añadir las del módulo de cactus que he hecho 
;a parte por ahora
MAX_CACTUS           EQU 4
CACTUS_ANCHO         EQU 40
CACTUS_ALTO          EQU 70
SPAWN_TIEMPO         EQU 120

ESTADO_CACTUS_NORMAL EQU 0
ESTADO_CACTUS_FLOR   EQU 1

;CONSTANTES DE LA BARRA DE STAMINA

STAMINA_MAX          EQU 1000
STAMINA_RITMO        EQU 3
STAMINA_RESTA_CACTUS EQU 20
STAMINA_SUMA_FLOR    EQU 25
STAMINA_X1           EQU 740
STAMINA_Y1           EQU 100
STAMINA_X2           EQU 780
STAMINA_Y2           EQU 550
STAMINA_ALTO_MAX     EQU (STAMINA_Y2-STAMINA_Y1)

;CRONÓMETRO
CONTADOR_POS_X       EQU 20
CONTADOR_POS_Y       EQU 50

;MENU
BTN_JUGAR_X1         EQU 100
BTN_JUGAR_Y1         EQU 120
BTN_JUGAR_X2         EQU 200
BTN_JUGAR_Y2         EQU 180

BTN_LEADERBOARD_X1   EQU 100
BTN_LEADERBOARD_Y1   EQU 320
BTN_LEADERBOARD_X2   EQU 200
BTN_LEADERBOARD_Y2   EQU 380


;COLORES
COLOR_NEGRO             EQU $00000000
COLOR_BLANCO            EQU $00FFFFFF


 
;uno por audio
*EFECTOS DE SONIDO: IDS
SND_PRUEBA      EQU 0 
     
;Coordenadas hitbox cowboy                         
COWBOY_X_MIN    EQU 95
COWBOY_X_MAX    EQU 705
COWBOY_Y_MIN    EQU 120
COWBOY_Y_MAX    EQU 530




;DELAYS                         
COWBOY_DELAY_MAX    EQU 1 ;El cooldown para que se mueva el cowboy, lo añadi porque se movia demasiado rapido
STAMINA_DELAY_MAX   EQU 2 ;LO MISMO PARA LA BARRA DE STAMINA




































*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
