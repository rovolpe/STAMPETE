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
                        
;BALAS
BULLET_MAX_AMOUNT EQU 6
BULLET_DURATION EQU 10
BULLET_RADIO EQU 12

RELOAD_DURATION EQU 100

;CONSTANTES DEL CACTUS

;Faltan por añadir las del módulo de cactus que he hecho 
;a parte por ahora
MAX_CACTUS           EQU 4
SPAWN_TIEMPO         EQU 120

ESTADO_CACTUS_NORMAL EQU 0
ESTADO_CACTUS_FLOR   EQU 1


CAC_FLOR_LADO EQU 32
CAC_FLOR_DX EQU (CACTUS_ANCHO-CAC_FLOR_LADO)/2
CAC_FLOR_DY EQU (CACTUS_ALTO-CAC_FLOR_LADO)/2
CAC_SPR_DX  EQU (CACTUS_ANCHO-32)/2
CAC_SPR_DY  EQU (CACTUS_ALTO-64)/2

;CONSTANTES DE LA BARRA DE STAMINA

STAMINA_MAX          EQU 300
STAMINA_RITMO        EQU 3
STAMINA_RESTA_CACTUS EQU 20
STAMINA_SUMA_FLOR    EQU 25
STAMINA_X1           EQU 740
STAMINA_Y1           EQU 100
STAMINA_X2           EQU 780
STAMINA_Y2           EQU 550
STAMINA_ALTO_MAX     EQU (STAMINA_Y2-STAMINA_Y1)




;COLORES
COLOR_NEGRO             EQU $00000000
COLOR_BLANCO            EQU $00FFFFFF


 
;uno por audio
*EFECTOS DE SONIDO: IDS
SND_MENUTHEME      EQU 0
SND_GAMETHEME      EQU 1
SND_SHOT           EQU 2
SND_RELOAD         EQU 3
SND_HAMMERED       EQU 4
SND_EATFLOWER      EQU 5
SND_DAMAGE         EQU 6
SND_DEFEAT         EQU 7
SND_READY          EQU 8
     




;Constantes del leaderboard

LB_MAX_ENTRADAS EQU 9  ;9 máximo
LB_TAM_ENTRADA  EQU 8   ;8 bytes por entrada, 4 de letra, 2 de min y 2 de seg
LB_TAM_BUFFER   EQU LB_MAX_ENTRADAS*LB_TAM_ENTRADA

LB_POS_X    EQU 120
LB_POS_Y    EQU 80
LB_FIL_ALTO EQU 36



;DELAYS                         
COWBOY_DELAY_MAX    EQU 1 ;El cooldown para que se mueva el cowboy, lo añadi porque se movia demasiado rapido
STAMINA_DELAY_MAX   EQU 2 ;LO MISMO PARA LA BARRA DE STAMINA



;CONSTANTES DEL MÓDULO DE CACTUS

*CONSTANTES
*tipos de celdas
CELDA_VACIA         EQU 0
CELDA_NORMAL        EQU 1
CELDA_DISP          EQU 2
CELDA_FLOR          EQU 3




;Movimiento y generacion
CAC_VEL             EQU 4 ;numero de pixeles que baja cada fila por fotograma



CAC_COLS            EQU 16
CAC_X0              EQU CAC_ZONA_X1+((CAC_ZONA_X2-CAC_ZONA_X1+1)-CAC_COLS*CACTUS_ANCHO)/2
CAC_ANCHO_TOTAL     EQU CAC_COLS*CACTUS_ANCHO
CAC_Y_INICIO        EQU CAC_ZONA_Y1-CACTUS_ALTO
CAC_Y_FIN           EQU CAC_ZONA_Y2+1
CAC_ESPACIO_FILAS   EQU 40 

;Dibujo
CAC_MARGEN          EQU 2
   

;Tamanos de tablas
MAX_FILAS           EQU 8
CAC_MAX_PATRONES    EQU 8
CAC_PAT_TAM         EQU 6
CAC_BUF_TAM         EQU 2048

FILA_Y              EQU 0
FILA_ACTIVA         EQU 4
FILA_CELDAS         EQU 6
FILA_SKINS          EQU FILA_CELDAS+CAC_COLS
FILA_TAM            EQU FILA_CELDAS+2*CAC_COLS

COWBOY_X_MIN    EQU LINEA_VERTICAL1_MARCO+GROSOR_LINEA_VERTICAL_MARCO+1+16
COWBOY_X_MAX    EQU LINEA_VERTICAL2_MARCO-GROSOR_LINEA_VERTICAL_MARCO-1-15
COWBOY_Y_MIN    EQU 120
COWBOY_Y_MAX    EQU 500





;tiempo de los bufalos
BUFALO_FOTOGRAMAS  EQU 33


;Numero de frames que se ve el tutorial
TUTO_FRAMES EQU 100























































*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
