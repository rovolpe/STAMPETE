# STAMPETE

> Videojoc per Estructura II.


```
MODULOS/COWBOY.X68:;TODO: Por ahora borra una elipse pq eres una elipse
MODULOS/COWBOY.X68:    ;TODO: QUE NO DIBUJE UNA ELIPSE QUE DIBUJE EL PERSONAJE
MODULOS/COWBOY.X68:*TODO: TODA LA SUBRUTINA
MODULOS/COWBOY.X68:;TODO: TODA LA SUBRUTINA
MODULOS/DERROTA.X68:*TODO: Crear subrutina para no repetirnos (opcional)
MODULOS/FUENTES.X68:*TODO: Rehacer pq no dibuja la cadena centrada, solo dibuja la
MODULOS/MARCO.X68:*TODO: Cambiar a visualizador
MODULOS/SYSTEM.X68:*TODO: Algo que pare un sonido dado su ID
MODULOS/SYSTEM.X68:* TODO: Algo que pare un sonido dado su ID
```

## Pendent: 

> En ordre de prioritat

- modificar menú amb la imatge i els botons.
- marges del marc (afegir sprite i codi per carregar-la).
- macro per calcular delay a partir de target FPSs.


### Possibles ampliacions

- animació d'inici (cutscene Pete).
- sprite pastanaga com a stamina.
- Crear subrutina per comprovació de click als botons.
- Adaptar funció per centrar text xq realment centri text.



## Script `generador_pseudoaleatori.sh`

```sh
mkdir -p DATA/
./generador_pseudoaleatori.sh > DATA/RANDOM_DATA.X68
```
