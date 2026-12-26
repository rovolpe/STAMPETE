# STAMPETE

> Videojoc per Estructura II.

## Pendent: 

> En ordre de prioritat

- gamemplay

- sons (fer subrutina que pari un so i ficar els sons que volem). JAUME
- generar fons procedural (p. ex. herba que cau). ARNAU
- macro per calcular delay a partir de target FPSs. JAUME
- col·locar imatges a coordenades adequades.
    -Balas => Lógica borrado JAUME
        Borra una, otra, cuando son 6 aumenta cooldown para el siguiente 
        disparo, pone audio de recarga y al acabar el cooldown vuelve
        a dibujar las 6
    -Bufalos y animación MATIAS
    -Caballito JAUME
    -Pete => Revisar animación MATIAS
    -Animación derrota MATIAS 
    -Mira JAUME
    -Cactus => Todos los dibujos y modificar hitbox MATIAS

    -Imatge inici tutorial MATIAS (dibuix JAUME)


-Crear patrones custom en el .txt MATIAS
-Optimitzar tota la visualització d'imatges MATIAS 

-Usar lista numeros aleatorios ARNAU


-Lista de quien ha hecho cada cosa
-Memoria

## Script `generador_pseudoaleatori.sh`

```sh
mkdir -p DATA/
./generador_pseudoaleatori.sh > DATA/RANDOM_DATA.X68
```

CARGAR SPRITES COMO RECTANGULOS??

Si en vez de dibujar fila a fila, que por ahora hemos visto que va demasiado lento, dibujasemos
Rectángulos también cuando va por columnas el numero de traps se reduciria muchisimo

Pero los sprites no están cargados de forma que se pueda mirar si son rectángulos facilmente

Por eso, si pusiesemos en cada fila de sprites los ficheros asi:

DC.W X (numero sprites)
DC.W X1, Y1, X2, Y2 (Coordenadas de cada rectángulo)
DC.W X1, Y1, X2, Y2
...
DC.W X1, Y1, X2, Y2

Habría una fila por rectángulo, pero el sprite sería facilisimo de dibujar y gastaría poquisimo
Siendo mucho más simple

Lo dificil sería hacer el script que lo pase a rectángulos, pero creo que
para algo así burguera nos dejaría hacerlo con IA y no nosotros