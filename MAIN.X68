*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
*Domínguez
*Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
*MAIN
*Utiliza el módulo game para tratar los estados del juego y
*gestionar las fases del bucle principal del juego.
*-----------------------------------------------------------
    ORG    $1000

*-----------------------------------------------------------
* MÓDULOS DE CONSTANTES
*-----------------------------------------------------------

    INCLUDE "CONSTANTES/SYSCONST.X68"
    INCLUDE "CONSTANTES/VIEWPORT.X68"
    INCLUDE "CONSTANTES/CONST.X68"



START:

*-----------------------------------------------------------
*INICIALIZAMOS EL JUEGO
*-----------------------------------------------------------
    BSR     INIT_SYSTEM
    BSR     GAME_INIT

   
*-----------------------------------------------------------
*BUCLE PRINCIPAL
*-----------------------------------------------------------
MAIN_LOOP:
*-----------------------------------------------------------
*FASE LECTURA E/S
*-----------------------------------------------------------
    BSR     LEER_RATON
    BSR     LEER_TECLADO_JUEGO
    
    
*-----------------------------------------------------------
*FASE ACTUALIZACIÓN DE LA LÓGICA
*-----------------------------------------------------------
    BSR     GAME_UPDATE
    
    
*-----------------------------------------------------------
*FASE DIBUJO
*-----------------------------------------------------------
    BSR     GAME_DRAW
    BSR     REPINTAR_PANTALLA
    
    
*-----------------------------------------------------------
*FASE SINCRONIZACIÓN FPS
*-----------------------------------------------------------
    BSR     ESPERAR_FPS
*-----------------------------------------------------------


    BRA     MAIN_LOOP



*-----------------------------------------------------------
* INCLUIR MÓDULOS CODIGO
*-----------------------------------------------------------

    INCLUDE "MODULOS/SYSTEM.X68"
    
    INCLUDE "MODULOS/GAME.X68"

    INCLUDE "MODULOS/MENU.X68"

    INCLUDE "MODULOS/CACTUS.X68"
    
    INCLUDE "MODULOS/MARCO.X68"

    INCLUDE "MODULOS/LEADERBOARD.X68"

    INCLUDE "MODULOS/STAMINA.X68"

    INCLUDE "MODULOS/CONTADOR.X68"

    INCLUDE "MODULOS/SONIDOS.X68"
    
    INCLUDE "MODULOS/COWBOY.X68"
        
    INCLUDE "MODULOS/DERROTA.X68"
    
    INCLUDE "MODULOS/FUENTES.X68"
                
    INCLUDE "SPRITES/LOGICA_DIBUJADO.X68"
    
    
    ;MODULOS CON LOS SPRITES CARGADOS
    
    INCLUDE "SPRITES/TUTORIAL.X68"
    
    
    INCLUDE "SPRITES/CACTUS_RECTANGULOS.X68"


    INCLUDE "SPRITES/SPRITES_RECTANGULOS.X68"
        
      
    INCLUDE "SPRITES/MIRA.X68"


    INCLUDE "SPRITES/MENUGFX.X68"


    INCLUDE "SPRITES/CACTUSGFX.X68"


    INCLUDE "SPRITES/BOTONES.X68"


    INCLUDE "SPRITES/BORDES.X68"


    INCLUDE "SPRITES/PETE.X68"

    SIMHALT             ; halt simulator



    END    START        ; last line of source





























































*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
