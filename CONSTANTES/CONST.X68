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



;Constantes del leaderboard

LB_MAX_ENTRADAS EQU 9  ;9 máximo
LB_TAM_ENTRADA  EQU 8   ;8 bytes por entrada, 4 de letra, 2 de min y 2 de seg
LB_TAM_BUFFER   EQU LB_MAX_ENTRADAS*LB_TAM_ENTRADA

LB_POS_X    EQU 120
LB_POS_Y    EQU 80
LB_FIL_ALTO EQU 36

;Coords boton salir menu
BTN_LB_SALIR_X1     EQU     620
BTN_LB_SALIR_Y1     EQU     540
BTN_LB_SALIR_X2     EQU     780
BTN_LB_SALIR_Y2     EQU     575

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
CAC_VEL             EQU 4           ;numero de pixeles que baja cada fila por fotograma

;Coordenadas de zonas
CAC_ZONA_X1         EQU 80
CAC_ZONA_X2         EQU 719
CAC_ZONA_Y1         EQU 105
CAC_ZONA_Y2         EQU 545

CAC_COLS            EQU 16
CAC_X0              EQU CAC_ZONA_X1+((CAC_ZONA_X2-CAC_ZONA_X1+1)-CAC_COLS*CACTUS_ANCHO)/2
CAC_ANCHO_TOTAL     EQU CAC_COLS*CACTUS_ANCHO
CAC_Y_INICIO        EQU CAC_ZONA_Y1-CACTUS_ALTO
CAC_Y_FIN           EQU CAC_ZONA_Y2+1
CAC_ESPACIO_FILAS   EQU 40          ;fotogramas entre filas de un patron
.TO
;Dibujo
CAC_MARGEN          EQU 2           ;margen entre cactus
CAC_FLOR_LADO       EQU 30
CAC_FLOR_DX         EQU (CACTUS_ANCHO-CAC_FLOR_LADO)/2
CAC_FLOR_DY         EQU (CACTUS_ALTO-CAC_FLOR_LADO)/2
CAC_COLOR_DISP      EQU $0060E060   

;Tamanos de tablas
MAX_FILAS           EQU 8           ;filas simultaneas en pantalla
CAC_MAX_PATRONES    EQU 8
CAC_PAT_TAM         EQU 6           ;4 bytes puntero y 2 bytes n filas
CAC_BUF_TAM         EQU 2048        ;bytes maximos que se leen del fichero

FILA_Y              EQU 0           ;.W  Y de la fila (con signo)
FILA_ACTIVA         EQU 4           ;.B  0 = ranura libre
FILA_CELDAS         EQU 6           ;CAC_COLS bytes, uno por celda
FILA_TAM            EQU FILA_CELDAS+CAC_COLS


































*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
