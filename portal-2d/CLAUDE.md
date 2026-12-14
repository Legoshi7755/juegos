# portal-2d

Prototipo 2D plataformero en Godot 4.7.1 con mecánica de portales estilo Portal, en pixel art.
Solo desplazamiento horizontal y vertical, sin profundidad ni "ver a través" del portal.
Brief original: `Prototipo Portal 2D en Godot — brief para Claude Code.pdf` (carpeta Descargas).

## Godot

- Ejecutable de consola (para ver errores y la salida):
  `C:\Users\User\Desktop\Gotod\Godot_v4.7.1-stable_win64.exe\Godot_v4.7.1-stable_win64_console.exe`
- Desde la raíz del proyecto, con `$g` = ruta anterior:
  - Importar después de agregar o cambiar arte o audio: `& $g --headless --path . --import`
  - Revisar errores de scripts sin abrir ventana: `& $g --headless --path . --quit-after 120`
  - Pruebas de la mecánica: `& $g --headless --path . -s res://pruebas/prueba_teletransporte.gd`
  - Captura del nivel: `& $g --path . -s res://pruebas/captura.gd` (guarda `pruebas/capturas/nivel.png`)
- Viewport 320x180, stretch `viewport`, escala entera, filtro Nearest (pixel art).

## Estructura

- `escenas/`: escenas y sus scripts, junto a cada una.
  - `World.tscn` / `World.gd`: nivel. El mapa está en `MAPA` (`#` piedra, `P` portalable, `S` aparición).
    Coloca los portales (`colocar_portal`).
  - `Player.tscn` / `Player.gd`: jugador (capa de física 2), movimiento y disparo.
  - `Portal.tscn` / `Portal.gd`: portal fijo. Teletransporta cuerpos rotando la velocidad.
  - `PortalProjectile.tscn` / `PortalProjectile.gd`: proyectil que viaja hasta la superficie.
- `scripts/controles.gd`: autoload que registra las acciones de input (teclado y mouse).
- `arte/`: `tiles.png` y `tileset.tres` (capa de física 1), `jugador/`, `portales/`.
- `audio/`, `fuentes/`: assets CC0 de Brackeys (ver créditos abajo).
- `herramientas/generar_arte.py`: regenera el arte de placeholder con PIL.
- `pruebas/`: pruebas headless y captura.

## Mecánica

- Teletransporte: la velocidad conserva su módulo y se rota `angle_out - angle_in + PI`.
  Un flag `just_teleported` (0.1 s) evita el rebote entre portales.
- Superficies portalables: capa `Portalable` (grupo `portalable`), separada de la capa `Suelo`.
- Disparo: clic izquierdo = naranja, clic derecho = azul. Un proyectil viaja hasta la pared;
  si es portalable, coloca el portal. Solo hay un portal de cada color.

## Convenciones

- Nombres del proyecto en español; la API de Godot en inglés.
- Responder en español.

## Créditos de assets

- Sonidos y fuente: Brackeys / Jayvee Enaguas (CC0; ver la licencia del paquete `brackeys_platformer_assets`).
- Arte del jugador y portales: placeholder generado con `herramientas/generar_arte.py`.
