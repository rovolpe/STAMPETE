#!/usr/bin/env bash

# usage: ./generador_pseudoaleatori.sh
# redirigir dins un .X68 per guardar-ho.
# en el nostre cas:
#
# mkdir -p DATA/
# ./generador_pseudoaleatori.sh > DATA/RANDOM_DATA.X68


# script per generar $QTAT nombre de valors aleatoris com a words de l'easy68k
MAX=1000 # entre 0 i 65536 (tenim un word -> 16 bits)
QTAT=1000

i=1
echo "ALEATORI: DC.W #" $((1 + $RANDOM % $MAX))
while [ $i -lt $QTAT ]
do
    ((i++))
    echo "          DC.W #$((1 + $RANDOM % $MAX))"
done
