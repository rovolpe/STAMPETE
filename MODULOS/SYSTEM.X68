*-----------------------------------------------------------
*Estructura de computadores II - STAMPETE - Práctica final
*Ingeniería informática UIB 2026-2027
*Matias Volpe, Arnau K. Deprez Santamaria y Jaume Cladera 
*Domínguez
*Profesor: Antoni Burguera Burguera
*-----------------------------------------------------------

*-----------------------------------------------------------
*SYSTEM

*Este módulo contiene todas las subrutinas de servicio de 
*interrupción para tratar el acceso a periféricos del
*programa

*-----------------------------------------------------------


*TO DO:

*INIT_SYSTEM:
*TODO: Que el tiempo de la periodicidad de la interrupción 
* se pueda cambiar y se calcule basándote en los fps deseados.
* por ahora están puestos en 30.

*Habría que implementar una constante en SYSCONST de fps deseados
*y basándonos en esta, aquí mismo podemos hacer una subrutina que
*calcule con esos fps el cada cuanto tiempo ha de actualizarse
*el programa para permitir eso
* , y poner en el apartado de INIT_SYSTEM
*que la interrupción se actualice cada esas centésimas de segundo.

*DETENER_SONIDO:
*TODO: Algo que pare un sonido dado su ID

*GENERAR_ALEATORIO:
*TODO: Le pregunté a Burguera y quiere que lo hagamos con 
*números más aleatorios generados en python que nuestro programa
* lea de un fichero. Lo que hay aquí hecho lo podemos usar para 
*coger el valor pseudoaleatorio como indice de donde lee el fichero.

*También podemos aprovechar esto para hacer una partida pregrabada
* al principio si al final decidimos hacerla

*CARGAR_SPRITE Y DIBUJAR_SPRITE: REHACER SIN QUE LEA DE UN FICHERO
*-----------------------------------------------------------
*-----------------------------------------------------------
*-----------------------------------------------------------

*-----------------------------------------------------------
INIT_SYSTEM:
*Descripción: Inicializa la parte gráfica, interrupción del
*timer y las variables

*I: Nada
*O: nada
*REGISTROS MODIFICADOS: Nada
*----------------------------------------------------------- 

    MOVEM.L D0-D2, -(A7) ;Guardamos los reg en la pila
    ORI.W #$0700, SR ;Desactivamos todas las interrupciones
    
    
*/////////////////////////////////
*Tratar FPS
* Utilizar una interrupción que 
* active un registro de forma 
* periódica que usaremos como flag
 
* los programas para sincronizarse 
* en el tiempo solo se ejecutarán
* cuando se active este flag y si 
* no lo está esperarán a que se 
* active para ejecutarse
*/////////////////////////////////

    ;configurar el timer
    MOVE.L  #ISR_TIMER, $78 ;Metemos el vector de interrupción
    CLR.B   FLAG_FRAMES ;limpiamos el flag de sincronizar
    
*///////////////////////////////// 
*Cómo funciona el trap #15 inst 32 
  
* D1.B = 06, Set Auto IRQ
* D2.B = 00, disable all Auto IRQs
* or Bit 7 = 0, disable individual IRQ
* Bit 7 = 1, enable individual IRQ
* Bits 6-0, IRQ number 1 through 7
* D3.L, Auto Interval in milliseconds, 
* 1000 = 1 second
*/////////////////////////////////    

    MOVE.L #T_HW_EXC, D0
    MOVE.B  #6, D1              
    MOVE.B  #$86, D2

*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
* TODO: Que el tiempo de la periodicidad de la interrupción se
* pueda cambiar y se calcule basándote en los fps deseados.
* por ahora están puestos en 30.
*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
            
    MOVE.L  #30, D3             
    TRAP    #15
    
    ;Inicializar ventana gráfica
*/////////////////////////////////    
*Cómo funciona el trap #15 instr 33
    
* 1.L High 16 bits = Set width in pixels, min = 640
* Low 16 bits = Set height in pixels, min = 480
*/////////////////////////////////    

    MOVE.L  #PANTALLA_ANCHO<<16|PANTALLA_ALTO,D1
    MOVE.B  #T_GRAF_INIT, D0
    TRAP    #15
    
*/////////////////////////////////    
*Cómo funciona el trap #15 instr 33
    
* Clear Screen : Set D1.W to $FF00.
*/////////////////////////////////     
    ;limpiamos la pantalla
    BSR BORRAR_PANTALLA
    
    ;Esto para desactivar el eco del teclado

*/////////////////////////////////    
* Al escribir en el teclado el 68k
* escribía en la esquina de arriba
* a la derecha, esta instrucción
* específica desactiva esto 
* si D1.B vale 0 o lo activa
* si vale otra cosa
*/////////////////////////////////    
   
    MOVE.B #T_ECO_TECLADO, D0
    MOVE.B #0, D1
    TRAP #15
    
    
    ;reiniciamos variables
    CLR.B   TECLA_ASCII
    CLR.B   ESTADO_WASD 
    CLR.B   EDGE_WASD
    CLR.W   MOUSE_X
    CLR.W   MOUSE_Y
    CLR.B   MOUSE_CLICK
    
*/////////////////////////////////    
* Esto pone el bit de SR de
* interrupciones activo
*/////////////////////////////////    

    ANDI.W #$F8FF, SR ;reactivamos interrupciones
    MOVEM.L (A7)+, D0-D2
    RTS




*-----------------------------------------------------------     
ESPERAR_FPS:
*Descripción: Espera hasta que la interrupción se active

*I: Nada
*O: nada
*REGISTROS MODIFICADOS: Nada
*----------------------------------------------------------- 
    MOVEM.L D0, -(A7)

*/////////////////////////////////    
* Sondeo periodico del flag
* Lo desactiva si está en 1
*/////////////////////////////////
      
.ESPERAR:
    TST.B   FLAG_FRAMES     
    BEQ     .ESPERAR              
    CLR.B   FLAG_FRAMES         

    MOVEM.L (A7)+, D0
    RTS




*-----------------------------------------------------------  
ISR_TIMER:
*Activa el flag FLAG_FLAMES
*I: Nada
*O: nada
*REGISTROS MODIFICADOS: nada
*-----------------------------------------------------------  
    MOVE.B #1, FLAG_FRAMES
    RTE




*-----------------------------------------------------------
LEER_TECLADO_JUEGO:
* Hemos implementado 2 tipos de formas de leer el teclado
* Esta es la de 4 teclas a la vez. Mira la WASD para el
* movimiento de PETE.

* Actualiza las variables ESTADO_WASD según si se pulsaron

*I: Nada
*O: (ESTADO_WASD) y (EDGE_WASD)
*REGISTROS MODIFICADOS: Nada 
*-----------------------------------------------------------  
        MOVEM.L D0-D3, -(A7) ;Guardamos los registros
        
*/////////////////////////////////  
* Cómo funciona el trap #15 19
          
* Pre: D1.L = four 1-byte key codes
* Post: D1.L contains four 1-byte Booleans
*/////////////////////////////////    

        MOVE.B #T_LEER4_TECLADO, D0
        ;Metemos en D1 en cada byte el valor de las 4 letras
        MOVE.L #'W'<<24+'A'<<16+'S'<<8+'D', D1 ; W A S D
        TRAP #15
        
        ;Lo metemos en D2
        CLR.B D2
        BSR .PACK_BITS ;
        
        ;Metemos en D0 lo que hay de estado, lo pulsado en el
        ;anterior fotograma
        MOVE.B (ESTADO_WASD), D0
        ;Lo invertimos, tenemos en D0 las teclas no pulsadas
        NOT.B D0
        ;AND con D2 y las teclas pulsadas antes
        AND.B D2, D0
        
        MOVE.B D2,(ESTADO_WASD) ;Lo guardamos
        MOVE.B D0,(EDGE_WASD) ;Lo guardamos
        
        MOVEM.L (A7)+, D0-D3 ;restauramos los registros
        RTS
        
;Esto es para meterlo en D2. D3 vale 3 para hacer un 
;DBRA con bucle que recorra 4 veces        
.PACK_BITS  MOVE.W #3, D3
;lo va colocando donde toca en los 4 bytes del L
.LOOP       LSL.L #8, D1 
            ROXL.B #1, D2 ;Mete el bit de estado en D2
            DBRA.W D3, .LOOP
            RTS
  


      

*-----------------------------------------------------------
LEER_TECLADO_MENU:
*Descripción: Lee las teclas del teclado que se usan para
*introducir tu nombre

*I: Nada
*O: Nada (Pero (TECLA_ASCII) se modifica con el valor
*ascii
*REGISTROS MODIFICADOS: Nada 
*----------------------------------------------------------- 

*/////////////////////////////////  
* ESTO USA 2 LLAMADAS AL TRAP #15

* 7: Check for keyboard input. 
* Set D1.B to 1 if keyboard input 
* is pending, otherwise set to 0.

* 5: Read single ASCII character
* from the keyboard into D1.B.
*/////////////////////////////////  

    MOVEM.L D0-D1, -(A7)    ;guardamos los registros   
    MOVE.B #T_LEER_TECLADO, D0 ; Leemos tecla
    TRAP #15
    TST.B D1 ;si no hay nada va a limpiar la variable
    BEQ .NO_ASCII
    
    MOVE.B #T_LEER_CARACTER, D0 ;leemos el caracter
    TRAP #15
    MOVE.B D1, TECLA_ASCII ;lo guardamos en D1
    BRA .NOM_PUESTO
    
.NO_ASCII:
    CLR.B   TECLA_ASCII ;la limpia
    
.NOM_PUESTO:
    MOVEM.L (A7)+, D0-D1
    RTS
    
    
   
 
*-----------------------------------------------------------
LEER_RATON:
*Descripción: Actualiza las coordenadas y el estado de botones
*del ratón

*I: Nada
*O: Nada (pero modifica (MOUSE_X)(MOUSE_Y), (MOUSE_CLICK))
*REGISTROS MODIFICADOS: Nada
*-----------------------------------------------------------

*/////////////////////////////////  
* Instrucción 61 del trap #15

* Pre: D1.B = 00 to read current state of mouse
* = 01 to read mouse up state
* = 02 to read mouse down state
* Post: The mouse data is contained in the following registers:
* D0 as bits = Ctrl, Alt, Shift, Double, Middle, Right, Left
* Left is Bit0, Right is Bit 1 etc. 1 = true, 0 = false
* Shift, Alt, Ctrl represent the state of the corresponding keys.
* D1.L = 16 bits Y, 16 bits X in pixel coordinates. (0,0 is top left)
*/////////////////////////////////  

    MOVEM.L D0-D1, -(A7) ;Guardamos los registros en la pila 
    MOVE.B #T_LEER_RATON, D0
    TRAP #15
    ;EN D1 ESTÁN LAS COORDS
    MOVE.W D1, MOUSE_X
    SWAP    D1  ;Intercambiamos partea lta y baja
    MOVE.W D1, MOUSE_Y
    MOVE.B D0, MOUSE_CLICK
    
    MOVEM.L (A7)+, D0-D1 ;Restauramos los registros
    RTS
    



*-----------------------------------------------------------
DIBUJAR_RECTANGULO_RELLENO:
*Descripción: Dibuja un rectángulo relleno

* I: D1.W X1 D2.W Y2 D3.W X2 D4.W Y2 D5.L COLOR
* Recordatorio formato color = $00BBGGRR
* El color del pen no se modifica porque lo haremos todo
* blanco
* O: Nada
*REGISTROS MODIFICADOS: Nada
*-----------------------------------------------------------
    MOVEM.L D0-D5, -(A7) ;Guardamos los registros
    
    *Esto está por si los bits altos de D1-D4 tienen basura
    ANDI.L #$0000FFFF, D1
    ANDI.L #$0000FFFF, D2
    ANDI.L #$0000FFFF, D3
    ANDI.L #$0000FFFF, D4

    ;Definimos el color de relleno, para ello primero
    ;Guardamos d1 en la pila
    MOVE.L D1, -(A7) 
    MOVE.L D5, D1 ;Color boli blanco
    MOVE.B #T_PEN_COLOR, D0
    TRAP #15
    
    MOVE.L D5, D1 ;Lo mismo pero con color de relleno
    MOVE.B #T_FILL_COLOR, D0
    TRAP #15
    
    MOVE.L (A7)+, D1
    MOVE.L D5, D5
    MOVE.B #T_GRAF_RECT, D0 ;Lo dibujamos con esos colores
    TRAP #15
    
    
    ;Por si acaso, ponemos que los colores se reestablezcan
    ;a blanco para el futuro

    MOVE.L  #$00FFFFFF,D1
    MOVE.B  #T_PEN_COLOR,D0
    TRAP    #15


    MOVE.L  #$00FFFFFF,D1 
    MOVE.B  #T_FILL_COLOR,D0
    TRAP    #15
    
    MOVEM.L (A7)+, D0-D5 ;Los restauramos
    RTS
    
    
    
    
*-----------------------------------------------------------
DIBUJAR_ELIPSE:
*Descripción: Dibuja una elipse

*I: D1.W X1 D2.W Y2 D3.W X2 D4.W Y2 D5.L COLOR
*Recordatorio formato color = $00BBGGRR
*O: Nada
*REGISTROS MODIFICADOS: Nada 
*-----------------------------------------------------------

    MOVEM.L D0-D5, -(A7) ;Guardamos los registros
    MOVE.L D1, -(A7) ;Metemos en la pila D1 ya que primero hay
                     ;que definir el color del relleno
    MOVE.L D5, D1 ;Color del pen D5, que pasamos a D1 para el trap
    MOVE.B #T_PEN_COLOR, D0
    TRAP #15
    
    MOVE.L D5, D1 ;Lo mismo pero con color de relleno
    MOVE.B #T_FILL_COLOR, D0
    TRAP #15
    
    MOVE.L (A7)+, D1
    MOVE.B #T_GRAF_ELIPSE, D0 ;Lo dibujamos con esos colores
    TRAP #15
    
    ;Por si acaso, ponemos que los colores se reestablezcan
    ;a blanco para el futuro

    MOVE.L  #$0000FFFFFF,D1
    MOVE.B  #T_PEN_COLOR,D0
    TRAP    #15

    MOVE.L  #$00FFFFFF,D1 
    MOVE.B  #T_FILL_COLOR,D0
    TRAP    #15
    
    MOVEM.L (A7)+, D0-D5 ;Los restauramos
    RTS
    
    
    

*-----------------------------------------------------------
CARGAR_SPRITE:
*Descripción: Carga un sprite de un fichero .bin

*I: A0.L = Nombre del fichero 
*         A1.L = buffer del destino
*         D3.W = Ancho pixeles
*         D4.W = Alto
*  
*O: D0.W = Si está bien 0 si no error
*REGISTROS MODIFICADOS: D0
*-----------------------------------------------------------

*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
* NO LO HAREMOS ASÍ: NO USAR TODO: HACERLO PERO SIN LEER FICHEROS
*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

    MOVEM.L D1-D2/A0-A1, -(A7)
    
    CLR.L D1 ;ABRIMOS EL ARCHIVO
    BSR ABRIR_ARCHIVO
    TST.W D0 ;SI D0 NO ES 0 ERROR
    BNE .FIN
    ;Aquí ponemos en D2 el tamaño del buffer del destino
    MOVE.W D3, D2 ;metemos el valor de D3 (ANCHO)
    MULU.W D4, D2 ;por D4 (ALTO)
    
    MOVEA.L A1, A0 ; Ponemos en A0 el buffer pq nuestro LEER_ARCHIVO
    ;lo necesita ahi
    
    MOVE.L D1, -(A7) ;Ponemos D1, el ID, en la pila, para guardarlo
    BSR LEER_ARCHIVO ;Leemos el archivo
    MOVE.L (A7)+, D1 ;lo recuperamos
    MOVE.W D0, -(A7) ;D0 tiene el estado de la lectura, lo metemos en la 
    ;pila para poder más adelante usarlo para ver si se ha usado bien
    
    BSR CERRAR_ARCHIVO ;LO CERRAMOS
    
    MOVE.W (A7)+, D0 ; POP de d0 para poder usarlo para comparar si hubo error
    
    CMP.W #2, D0 ;Si es 2 es error de lectura
    BGE .FIN
    CLR.W D0
    
.FIN
    MOVEM.L (A7)+, D1-D2/A0-A1
    RTS
    
    
*-----------------------------------------------------------
DIBUJAR_SPRITE:
*Descripción: Dado un sprite cargado lo dibuja. Nuestro juego es
*Blanco y negro con ficheros .bin de valores binarios.
*Por ello, simplemente lee el fichero y si es un 1 dibuja y si es un 
*0 no dibuja.

*I: A0.L = Sprite en memoria
*         D1.W y D2.W = Coords X e Y iniciales
*         D3.W = Ancho D4.W = Alto
*         D5.L = Color (En principio solo lo usaremos en blanco pero bueno)
*  
*O: Nada
*REGISTROS MODIFICADOS: Nada
*-----------------------------------------------------------

*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
* NO LO HAREMOS ASÍ: NO USAR TODO: HACERLO PERO SIN LEER FICHEROS
*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

    MOVEM.L D0-D7/A0, -(A7)

    TST.W D3 ;Si el ancho o el alto es 0 ya no dibuja mas
    BEQ .FIN

    TST.W D4
    BEQ .FIN

    ;Ponemos en .L D1 y D2
    EXT.L D1
    EXT.L D2

    MOVE.L D1, D6 ;Ponemos en D6 la coord X inicial
    MOVE.L D2, D7 ;Ponemos en D7 la coord Y inicial
    MOVE.L D5, D1 ;Color del lapiz

    MOVE.B #T_PEN_COLOR, D0
    TRAP #15
    SUBQ.W #1, D4 ;Le restamos 1 a la fila

.FILA:
    CLR.L D5 ;D5 es la columna actual
    
.CARGAR_BYTE:
    CMP.W D3, D5
    BGE .SIG_FILA
    
    CLR.L D0
    MOVE.B (A0)+, D0 ;byte
    MOVEQ #7, D2 ;7 de contador de bits
    
.BIT_LOOP:
    CMP.W D3, D5 ;Si el ancho no es multiplo de 8
    BGE .SIG_FILA
    
    BTST D2,D0 
    BEQ .SIG_BIT
    
    
    MOVEM.W D0/D2, -(A7)
    MOVE.L D6, D1
    ADD.L D5, D1
    MOVE.L D7, D2
    MOVE.B #T_GRAF_PIXEL, D0
    TRAP #15
    MOVEM.W (A7)+, D0/D2
    
.SIG_BIT:
    ADDQ.W #1, D5
    SUBQ.W #1, D2
    BGE .BIT_LOOP
    
    BRA .CARGAR_BYTE
    
.SIG_FILA:
    ADDQ.L #1, D7
    DBRA D4, .FILA
    
    MOVE.L #$00FFFFFF, D1
    MOVE.B #T_PEN_COLOR, D0
    TRAP #15
    
.FIN:
    MOVEM.L (A7)+, D0-D7/A0
    RTS


*-----------------------------------------------------------
CARGAR_SONIDO:
*Descripción: Carga archivo .wav en la memoria y le da un ID

*I: A1.L = Puntero a la ruta del archivo
*          D1.B = ID asignado al sonido
*O: nada
*REGISTROS MODIFICADOS: nada
*-----------------------------------------------------------

        MOVEM.L D0-D1/A1,-(A7)  ;Guaramos en la pila
        MOVE.B #T_CARGAR_SO, D0
        TRAP #15
        
        MOVEM.L (A7)+, D0-D1/A1 ;Restauramos los registros
        RTS
*-----------------------------------------------------------
REPRODUCIR_SONIDO:
*Descripción: Reproduce un sonido cargado dado el ID

*I: D1.B (ID del sonido a reproducir (Es .B, max 255 
* sonidos distintos)
*O: nada
*REGISTROS MODIFICADOS: nada 
*-----------------------------------------------------------
        MOVEM.L D0-D1, -(A7)
        
        MOVE.B #T_REPRO_SO, D0
        TRAP #15
        
        MOVEM.L (A7)+, D0-D1
        RTS
*-----------------------------------------------------------
DETENER_SONIDO:
*Descripción: Para cualquier sonido activo

*I: nada
*O: nada
*REGISTROS MODIFICADOS: nada
*-----------------------------------------------------------

*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
* TODO: Algo que pare un sonido dado su ID
*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

        MOVEM.L D0-D2, -(A7)
        
        MOVE.L #3, D2
        MOVE.B #T_CTRL_SO, D0
        TRAP #15
        
        MOVEM.L (A7)+, D0-D2
        RTS
*-----------------------------------------------------------
ABRIR_ARCHIVO:
*Descripción: abre un archivo del disco o crea uno

*I: A0.L = Puntero del nombre del archivo
*         D1.B = Como se abre, 0 si existe 1 si lo ha de
*         crear o sobrescribir 
*O:  D1.L = ID archivo
*         D0.W = Estado de lo que se hizo (BIEN = 0, MAL OTRA COSA)
*REGISTROS MODIFICADOS: D0 y D1
*-----------------------------------------------------------



*/////////////////////////////////  
* Funciona con 2 traps distintos
* El 51 que lo abre y el 52 que lo crea

* Según lo que le demos nosotros hará
* una cosa u otra, si en D1 le metes un 0
* lo abre y si le metes un 1 lo crea
*/////////////////////////////////  

        MOVEM.L A1, -(A7) ;GUARDAMOS EL REGISTRO
        MOVEA.L A0, A1 ;Lo copiamos en a1
        
        TST.B D1 ;Miramos el modo
        BNE .MODO_CREAR 
        
        MOVE.B #T_ABRIR_ARCHIVO, D0
        BRA .TRAP
        
.MODO_CREAR:
        MOVE.B #T_CREAR_ARCHIVO, D0
    
.TRAP:
        TRAP #15
        MOVEM.L (A7)+, A1 ;Restauramos el registro A1
        RTS
        
        
*-----------------------------------------------------------
LEER_ARCHIVO:
*Descripción: lee un bloque d bytes desde un archivo abierto
*y lo mete en un buffer

*I: D1.L = ID archivo A0.L = Puntero al buffer al que va
*         D2.L = número de bytes a leer
*O: D2.L = número de bytes leídos D0.W = Estado
* Estados: 0 = bien, 1 = todo el archivo leido 2 = error
*REGISTROS MODIFICADOS: D0 y D2
*-----------------------------------------------------------

*/////////////////////////////////  
* Usa el trap #15 num 53

* pre: File-ID in D1.L as returned
* from 51 or 52,
* (A1) buffer address,
* D2.L number of bytes to read.
* Post: D2.L holds number of bytes
* actually read,
* EOF may cause a shortened read
*/////////////////////////////////  

        MOVEM.L A1, -(A7) 
        MOVEA.L A0, A1
        MOVE.B #T_LEER_ARCHIVO, D0
        TRAP #15
        MOVEM.L (A7)+, A1
        RTS    
        
        
*-----------------------------------------------------------
ESCRIBIR_ARCHIVO:
*Descripción: Escribe un bloque de bytes desde un archivo
*abierto

*I: D1.L = ID
*         A0.L = Puntero al buffer
*         D2.L = Numero de bytes a leer
*O: D0.W = Código de estado, éxito si es un 0
*REGISTROS MODIFICADOS: D0
*-----------------------------------------------------------

*/////////////////////////////////  
* Usa el trap #15 num 54 
* IGUAL QUE EL 53

* pre: File-ID in D1.L as returned
* from 51 or 52,
* (A1) buffer address,
* D2.L number of bytes to write.
* Post: D2.L holds number of bytes
* actually written,

*/////////////////////////////////
  
        MOVEM.L D1-D2/A1, -(A7) 
        MOVEA.L A0, A1
        MOVE.B #T_ESCRIBIR_ARCHIVO, D0
        TRAP #15
        MOVEM.L (A7)+, D1-D2/A1
        RTS    
      
   
         
*-----------------------------------------------------------
CERRAR_ARCHIVO:
*Descripción: Cierra un archivo abiert

*I: D1.L = ID 
*O: D0.W = Código de estado (0 = exito)
*REGISTROS MODIFICADOS: D0
*-----------------------------------------------------------

*/////////////////////////////////
* Trap #15 56

* le metes en D1 el ID 
*/////////////////////////////////

        MOVEM.L D1, -(A7) 
        
        MOVE.B #T_CERRAR_ARCHIVO, D0
        TRAP #15
        
        MOVEM.L (A7)+, D1
        RTS



*-----------------------------------------------------------
GENERAR_ALEATORIO:
*Descripción: Genera un numero "aleatorio" (no es aleatorio)
* entre 0 y D1
*Esta subrutina utilizará la tarea 8 que devuelve en D1
* la hora del dia en centesimas de segundo

*aprovechamos esto y le hacemos algunos cambios para que sea
*un numero impredecible que simula uno aleatorio
*I: D1.W el limite superior
*O: D1.W el numero generado
*REGISTROS MODIFICADOS:  D1, devuelve el numero aleatorio
*-----------------------------------------------------------


*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
*TODO: Le pregunté a Burguera y quiere que lo hagamos con
*números más aleatorios generados en python que nuestro
*programa lea de un fichero. Lo que hay aquí hecho
*lo podemos usar para coger el valor pseudoaleatorio como
*indice de donde lee el fichero. 

*También podemos aprovechar esto para hacer una partida
*pregrabada al principio si al final decidimos hacerla

*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
        MOVEM.L D0/D2-D3, -(A7)
        MOVE.W D1, D3 ; En D3 tenemos el limite superior
        BEQ .FIN ; Si es 0 acaba para evitar problemas de dividir
        
        MOVE.B #T_TIEMPO_SISTEMA, D0
        TRAP #15 ;Con esto tenemos en D1.L las centesimas de segundo
                 ;del instante
        
        
        ;Coger el tiempo y usarlo ya de por si puede dar siempre
        ;los mismos numeros, por eso uso ese numero como seed y le
        ;hago algunos cambios para que sea mas aleatorio aun
        
        ;Esta manera funciona pero no se si podríamos crear otra si
        ;se nos ocurre alguna mejor
        ADD.W (SEED_ALEATORIA), D1
        ROL.W #3, D1 ;Rotas bit
        ADD.W #13849, D1 ;Le sumamos cosas
        MOVE.W D1, (SEED_ALEATORIA)
        
        ANDI.L #$0000FFFF, D1 ;Lo limpiamos para quedarnos solo con 
                              ;las centesimas
        DIVU D3, D1 
        SWAP D1

.FIN:
        MOVEM.L (A7)+, D0/D2-D3
        RTS
        
        
        
        
*-----------------------------------------------------------
BORRAR_PANTALLA:
*Descripción: Borra la pantalla y la pone en negro

*I: nada
*O: nada
*REGISTROS MODIFICADOS:  nada
*-----------------------------------------------------------

    MOVEM.L D0-D1, -(A7)
    MOVE.B #T_GRAF_LIMPIAR, D0
    MOVE.W #$FF00, D1
    TRAP #15
    MOVEM.L (A7)+, D0-D1
    RTS
*-----------------------------------------------------------



*-----------------------------------------------------------
GUARDAR_TIEMPO_SISTEMA:
*Descripción: Te guarda el tiempo del sistema, limitado a 
*centesimas de segundo

*I: nada
*O: D1 el tiempo del sistema
*REGISTROS MODIFICADOS:  D1
*-----------------------------------------------------------
    MOVE.L D0, -(A7)
    MOVE.B #T_TIEMPO_SISTEMA, D0
    TRAP #15
    MOVE.L (A7)+, D0
    RTS
*-----------------------------------------------------------



*-----------------------------------------------------------
ESPERAR_1S:
*Descripción: Espera un segundo, usado para el contador

*I: nada
*O: nada
*REGISTROS MODIFICADOS:  nada
*-----------------------------------------------------------

    MOVEM.L D0-D1, -(A7)
    
    MOVE.B #T_ESPERAR, D0
    MOVE.B #100, D1
    TRAP #15
    
    MOVEM.L (A7)+, D0-D1
    RTS
    
    
    
    
*VARIABLES
FLAG_FRAMES: DS.B    1
TECLA_ASCII: DS.B    1
ESTADO_WASD: DS.B    1
EDGE_WASD:   DS.B    1
MOUSE_X:     DS.W    1
MOUSE_Y:     DS.W    1
SEED_ALEATORIA: DS.W 1
MOUSE_CLICK: DS.B    1
             DS.W    0
































*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
