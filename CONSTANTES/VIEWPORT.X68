*------------------------------------------------------
*CONSTANTES DE COORDENADAS DE CADA IMAGEN DEL JUEGO
*Son las de la esquina superior izquierda
*------------------------------------------------------



*------------------------------------------------------
*-BALAS
Bala1X  EQU 18
Bala1Y  EQU 120

Bala2X  EQU 18
Bala2Y  EQU 186

Bala3X  EQU 18
Bala3Y  EQU 252

Bala4X  EQU 18
Bala4Y  EQU 318

Bala5X  EQU 18
Bala5Y  EQU 384

Bala6X  EQU 18
Bala6Y  EQU 450
*------------------------------------------------------




*------------------------------------------------------
*-MENU


MenuX  EQU 0
MenuY  EQU 0

BTN_JUGAR_X1         EQU 28
BTN_JUGAR_Y1         EQU 182
BTN_JUGAR_X2         EQU 332
BTN_JUGAR_Y2         EQU 286

BTN_LEADERBOARD_X1   EQU 28
BTN_LEADERBOARD_Y1   EQU 294
BTN_LEADERBOARD_X2   EQU 332
BTN_LEADERBOARD_Y2   EQU 397

; 212x72

BTN_LB_SALIR_X1     EQU 570
BTN_LB_SALIR_Y1     EQU 500
BTN_LB_SALIR_X2     EQU 782
BTN_LB_SALIR_Y2     EQU 572

;Coordenadas botón salir de la pantalla de derrota
BTN_VLV_MENU_X1     EQU     (PANTALLA_ANCHO/2)-106
BTN_VLV_MENU_Y1     EQU     (PANTALLA_ALTO/2)+36
BTN_VLV_MENU_X2     EQU     (PANTALLA_ANCHO/2)+106
BTN_VLV_MENU_Y2     EQU     (PANTALLA_ALTO/2)+108

;Coords bufalos

BUFALOX             EQU 81
BUFALOY             EQU 500
BUFALO_ANCHO        EQU 616
BUFALO_ALTO         EQU 100

;Coords pastanaga

PASTANAGA_X         EQU 718
PASTANAGA_Y         EQU 120

;Coords caballito

CABALLO_X           EQU 710
CABALLO_Y           EQU 380

;Coords lineas verticales borde = y1 92 y2 708

LINEA_VERTICAL1_MARCO EQU 77
LINEA_VERTICAL2_MARCO EQU 700

GROSOR_LINEA_VERTICAL_MARCO EQU 3
;CRONÓMETRO
CONTADOR_POS_X       EQU 703
CONTADOR_POS_Y       EQU 10


CACTUS_ANCHO        EQU 38 

CACTUS_ALTO         EQU 70

CAC_ZONA_X1         EQU LINEA_VERTICAL1_MARCO+GROSOR_LINEA_VERTICAL_MARCO+1
CAC_ZONA_X2         EQU LINEA_VERTICAL2_MARCO-GROSOR_LINEA_VERTICAL_MARCO-1
CAC_ZONA_Y1         EQU 0
CAC_ZONA_Y2         EQU 520

COWBOY_ANIM_CS      EQU    33 ;Ajusta velocidad de animacion de pete 
;Cada cuantas centesimas de segundo se anima


;Cosas de la animación de derrota
DER_MUERTE_FRAMES EQU 8 ;Frames de cada fotograma de la animación
DER_PETE_ESC EQU 4 ;Escala de pete
DER_PETE_LADO EQU 32*DER_PETE_ESC ;El largo de pete según su escala
DER_PETE_X EQU (PANTALLA_ANCHO-DER_PETE_LADO)/2
DER_PETE_Y EQU 190 ;Coords más o menos entre el botón y el título


















*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
