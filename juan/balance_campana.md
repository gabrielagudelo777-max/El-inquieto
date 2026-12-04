# Aporte de Juan — dirección de campaña y balance

## Fantasía y bucle

El Inquieto defiende una arena futurista contra formaciones que llegan por oleadas. La acción usa una arena 2D isométrica, movimiento libre, disparo automático al enemigo más cercano y dash para esquivar.

Menú → introducción saltável → oleada → intermisión → nueva oleada/jefe → victoria o derrota → resumen y reinicio.

## Balance de la campaña jugable

La primera versión contiene cinco oleadas y un jefe. Las cantidades y los intervalos frenan el salto de dificultad entre la oleada 1 y la 2, mientras suben de forma escalonada hasta la 5.

| Oleada | Tipo de enemigo | Cantidad | Aparición | Rapidez | Intervalo de disparo | Proyectil | Daño del proyectil |
|---|---|---:|---:|---:|---:|---:|---:|
| 1 | Normal únicamente | 12 | 0,65 s | 1,60 | 2,20 s | 400 | 8 |
| 2 | Rango únicamente | 16 | 0,45 s | 2,00 | 1,80 s | 420 | 9 |
| 3 | Área únicamente | 20 | 0,42 s | 2,10 | 1,65 s | 430 | 9 |
| 4 | Normal, rango y área | 24 | 0,40 s | 2,25 | 1,50 s | 450 | 10 |
| 5 | Normal, rango y área | 28 | 0,38 s | 2,40 | 1,40 s | 470 | 11 |
| 6 | Jefe y refuerzos de los tres tipos | Jefe + hasta 4 refuerzos | — | Jefe: 2,60 | Misil de jefe: 3,60 s; refuerzos: 2,20 s | 430 | 10 |

La rapidez es un multiplicador aplicado a la velocidad base del enemigo. En las oleadas 4 y 5 las probabilidades se reparten entre los tipos; no se pueden superar el 100 % combinado. La primera oleada no incluye enemigos de rango o área. El jefe aparece con tres refuerzos (uno de cada tipo) y puede reponerlos cada 9 segundos, con un máximo de cuatro activos.

## Mejora aleatoria de cada enemigo

Al aparecer, cada enemigo normal, de rango, de área o refuerzo recibe una mejora aleatoria independiente. El rótulo y el color del enemigo indican el rasgo:

| Rasgo | Efecto |
|---|---|
| Rapidez | Se mueve 22 % más rápido. |
| Daño | Inflige 35 % más daño con su ataque. |
| Vida | Gana 2 puntos de integridad. |
| Alcance | Amplía su alcance de contacto, disparo o explosión según su tipo. |

El enemigo de área marca el suelo durante 0,95 s, anima el círculo antes de detonar y espera 7,5 s antes de volver a atacar. Su radio base es 150 y el daño base es 14; el rasgo de alcance amplía el radio.

## Jefe final

El Asediador tiene 120 de integridad base y reúne los cuatro rasgos con mejoras moderadas: se mueve 12 % más rápido, aumenta el daño, gana 12 de integridad adicional y amplía el área del misil de bombardeo. Alterna un misil guiado con uno de bombardeo cada 3,6 s. El bombardeo avisa durante 1 s y deja una zona de 185 de radio (212 con el alcance del jefe), dando oportunidad de esquivarlo. El jefe toca por 24 de daño antes de su modificador.

El jefe comienza con enemigos normales, de rango y de área como escolta. Los refuerzos aparecen cada 9 s hasta un máximo de cuatro activos. La vida del jefe, el tiempo de aviso y la cadencia de misiles permiten una batalla exigente que el jugador puede superar usando dash, Q y el súper E.

## Habilidades del jugador

| Control | Habilidad | Efecto |
|---|---|---|
| Q | Estallido rúnico | Daño de área en un radio de 270; recarga de 7 s. |
| E | Furia del Inquieto | Se carga al derrotar enemigos; causa daño de área, otorga invulnerabilidad y potencia velocidad y disparo durante 5 s. |

El HUD muestra la recarga de Q y la carga/tiempo activo de E. Shift corre, Espacio activa el dash y el clic izquierdo dispara.
