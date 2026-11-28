# Zuma-Switch

Port nativo de **Zuma Deluxe** (PopCap, 2003) para **Nintendo Switch** (homebrew), con
**música** y **soporte de mando**, para jugar tanto en modo portátil como en la TV.

> **No incluye el juego.** Necesitas los archivos de datos de tu propia copia de
> Zuma Deluxe para PC (por ejemplo, la de [Steam](https://store.steampowered.com/app/3330/Zuma_Deluxe/)).

## Qué tiene de nuevo respecto a otros ports

- 🎵 **Música funcionando**: incluye [libopenmpt](https://lib.openmpt.org/) compilada para
  Switch, necesaria para reproducir la música original en formato MO3 (en otros ports
  estaba desactivada).
- 🎮 **Mando y modo dock**: se puede jugar con Joy-Con o Pro Controller en la TV.
- 👆 **Pantalla táctil** en modo portátil.
- 🖥️ **Pantalla 16:9 sin bandas negras**: el juego (4:3) se muestra centrado y los lados se
  rellenan con una versión difuminada de la propia imagen.

## Controles

| Control | Acción |
|---|---|
| Stick izquierdo | Apuntar |
| **A** | Disparar / aceptar |
| **B** | Cambiar bola |
| Cruceta | Moverse por los menús / girar |
| **+** | Opciones |
| Pantalla táctil | Tocar para disparar, tocar la rana para cambiar bola |

## Instalación

Requiere una Switch con firmware personalizado (Atmosphère) y el Homebrew Menu.

1. Crea la carpeta `switch/zumaportable/` en la tarjeta SD.
2. Copia ahí, desde tu instalación de Zuma Deluxe para PC, las carpetas
   `fonts/`, `images/`, `levels/`, `music/`, `properties/` y `sounds/`.
3. Copia `zuma-switch.nro` en esa misma carpeta.
4. Abre **Zuma Deluxe** desde el Homebrew Menu (mejor en modo aplicación:
   mantén **R** al abrir un juego).

```
sdmc:/switch/zumaportable/
├── zuma-switch.nro
├── fonts/  images/  levels/  music/  properties/  sounds/
└── (userdata/, registry.regemu y log.txt se crean solos)
```

Si algo falla, el juego escribe `log.txt` en esa carpeta.

## Compilar

Solo necesitas **Docker**; todo lo demás (devkitPro, SDL2, libopenmpt) se resuelve dentro
del contenedor oficial `devkitpro/devkita64`.

```sh
./scripts/build.sh
```

El resultado queda en `build/zuma-switch.nro`. La primera vez también descarga y compila
libopenmpt en `deps/` (unos minutos); las siguientes compilaciones lo reutilizan.

Opciones de CMake útiles: `APP_TITLE`, `APP_AUTHOR`, `APP_VERSION` (lo que muestra el
Homebrew Menu).

## Estructura

| Carpeta | Contenido |
|---|---|
| `src/CircleShoot/` | Lógica del juego (decompilación de Zuma Deluxe) |
| `src/SexyAppFramework/` | Motor de PopCap reimplementado con SDL2/OpenGL ES |
| `src/SexyAppFramework/platform/switch/` | Ventana y entrada específicas de Switch |
| `src/SexyAppFramework/sound/SDL-Mixer-X/` | Biblioteca de audio (incluida) |
| `scripts/` | Compilación con Docker y de libopenmpt |
| `licenses/` | Licencias de los componentes |


This product includes portions of the PopCap Games Framework, © 2005-2009 PopCap Games, Inc.
All rights reserved. (http://popcapframework.sourceforge.net/)

## Licencia y aviso legal

- El motor (`src/SexyAppFramework/`) se distribuye bajo **LGPL-3.0-or-later** junto con la
  **PopCap Games Framework License**; ver `licenses/` y los encabezados de cada archivo.
- El código del juego (`src/CircleShoot/`) es una decompilación que se ofrece tal cual;
  las modificaciones están bajo licencia MIT, como en el proyecto original.
- Este repositorio **no contiene recursos del juego** (gráficos, sonidos, música ni niveles).
  Zuma es una marca de sus respectivos propietarios; este proyecto no está afiliado a
  PopCap ni a Electronic Arts. No se apoya la piratería: usa una copia legítima.
