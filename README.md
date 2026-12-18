# STAMPETE

> Videojoc per Estructura II.

## Pendent: 

> En ordre de prioritat

- gamemplay
    - habilitat de disparar.
    - al detectar una bala el cactus amb flor es torna flor.
    - en colisió amb la flor, pujar stamina (modificar subrutina de barra de stamina x capar).
- sons (fer subrutina que pari un so i ficar els sons que volem).
- arreglar escriure a leaderboard (falla escriure a fitxer?).
- generar fons procedural (p. ex. herba que cau).
- dibuixar
    - crear mòdul per dibuixar sprites a partir d'array de bits
    - modificar menú amb la imatge i els botons.
    - dibuixar sprites del cowboy enlloc d elipse.
    - marges del marc (afegir sprite i codi per carregar-la).
- macro per calcular delay a partir de target FPSs.
- script per passar d'imatge a bits
- col·locar imatges a coordenades adequades.

- Crear móduls VARS i SISVARS on van les variables dels móduls generals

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
