# WONDERLAND · Blackwood

Repositorio de producción del juego **WONDERLAND**: acción y aventura en 3D, cámara al hombro estilo *Lies of P*, combate cuerpo a cuerpo con vida y resistencia, y un sistema de cordura que decide el final.

Motor: **Godot 4.8** · Modelado y animación: **Blender** · Control de versiones: **GitHub Desktop**

## Qué hay aquí

| Carpeta / archivo | Para qué sirve |
|---|---|
| `docs/especificacion.md` | La especificación del juego, actualizada con las últimas decisiones. Es la fuente de verdad. |
| `docs/decisiones.md` | Registro de decisiones, con fecha y motivo. |
| `docs/fases.md` | Las 15 fases de desarrollo y en cuál vamos. |
| `docs/prompts/` | El PROMPT listo para copiar que abre cada fase nueva. |
| `docs/conversaciones/` | Registro de lo hablado cada día, con las decisiones que salieron. |
| `escenas/` | Escenas de Godot: jugador, enemigos, jefes, zonas, interfaz. |
| `scripts/` | Código GDScript del proyecto. |
| `assets/` | Modelos, texturas, animaciones, sonido y música ya exportados para Godot. |
| `datos/` | Diálogos, objetos y valores de cordura en archivos de datos. |
| `blender/` | Archivos fuente `.blend`. No se importan en Godot. |
| `exportaciones/` | Lo que sale de Blender en glTF y entra a Godot. |

## Reglas de trabajo

1. Un paso a la vez, con algo comprobable en pantalla antes de seguir.
2. Commit al terminar cada fase, con nombre claro.
3. Avisar antes de cualquier acción que pueda perder trabajo.
4. No cambiar la estructura de carpetas sin avisar.
5. El PROMPT de cada fase se usa en la misma conversación, sin abrir una nueva.
6. Un cambio de una sola línea se explica en su sitio (dónde está y por cuál se cambia). Si son varias líneas o el cambio es largo, se entrega el script completo ya corregido.
7. GitHub es solo el almacén: allí se guarda la información para consultarla más adelante. Lo que haya que hacer en el proyecto se entrega para hacerlo a mano en Godot, nunca como "haz Pull y pruébalo".

## Estado

Fase actual: **3 · IA de enemigos** (en curso). Completadas: **0 · Preparación**, **1 · Personaje jugable y cámara** y **2 · Combate básico**.
