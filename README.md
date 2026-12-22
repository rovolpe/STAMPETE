# STAMPETE

> Videojoc per Estructura II.

## Pendent: 

> En ordre de prioritat

- gamemplay

- sons (fer subrutina que pari un so i ficar els sons que volem).
- generar fons procedural (p. ex. herba que cau).
- dibuixar
    - crear mòdul per dibuixar sprites a partir d'array de bits
    - modificar menú amb la imatge i els botons.
    - crear subrutines de dibuix 3x3 i 4x4
- macro per calcular delay a partir de target FPSs.
- col·locar imatges a coordenades adequades.

- Crear móduls VARS i SISVARS on van les variables dels móduls generals
-Crear modul viewport amb constants de coordenades de sprites

-Logica de recarga (simple)

### Possibles ampliacions

- animació d'inici (cutscene Pete).
- sprite pastanaga com a stamina.
- Crear subrutina per comprovació de click als botons.
- Adaptar funció per centrar text xq realment centri text.
- fer que els sons es parin per ID enlloc d'aturar-los a tots.
- música?


## Script `generador_pseudoaleatori.sh`

```sh
mkdir -p DATA/
./generador_pseudoaleatori.sh > DATA/RANDOM_DATA.X68
```
