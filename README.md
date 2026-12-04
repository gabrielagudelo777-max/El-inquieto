# El Inquieto: Asalto

Videojuego arcade para PC desarrollado con Godot 4.7.2. La partida activa es una arena 2D con presentación isométrica, movimiento libre y combate automático contra enemigos por oleadas. El menú usa un fondo 3D, pero la arena jugable actual es 2D.

## Abrir el proyecto

1. Abre el proyecto seleccionando `project.godot` en Godot 4.7.2.
2. Ejecuta con F5 para iniciar desde el menú.
3. El botón **Jugar** abre `res://main.tscn` y la arena isométrica.

## Diseño y controles previstos

- Cámara que sigue al personaje en una arena 2D isométrica.
- Movimiento: WASD o flechas; Shift corre.
- Disparar: clic izquierdo.
- Ataque de área: Q (recarga de 7 segundos).
- Súper: E (se carga al derrotar enemigos; estalla alrededor del jugador y lo potencia durante 5 segundos).
- Dash: Espacio.
- Pausa: Esc.

El flujo jugable actual usa seis oleadas en una misma arena. El vertical slice planificado migrará a cuatro salas y tres elecciones de mejora antes del jefe final; esa migración todavía no está implementada.

Las cinco primeras oleadas presentan enemigos normales (12), de rango (16), de área (20) y luego combinaciones de los tres (24 y 28). Desde que aparece, cada enemigo recibe una mejora aleatoria visible en su rótulo: rapidez, daño, vida o alcance. El jefe final reúne esos cuatro rasgos y alterna misiles guiados y bombardeos avisados; también llega con escoltas cercanas, de rango y de área. Las oleadas 2 a 5 suben gradualmente en cantidad, ritmo de aparición y velocidad de ataque.

La escena inicial configurada es `escenas/main_menu.tscn`; `main.tscn` instancia `juan/arena_isometrica.tscn`. `juan/escenario_plaza.tscn` es un prototipo 3D separado y no se carga en la partida activa.
