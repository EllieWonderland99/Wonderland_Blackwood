# Registro de decisiones

Cada decisión con fecha, qué se decidió y por qué. Sirve para no repetir dudas ya resueltas.

## 25 dic 2026

**D-01 · Cámara al estilo Lies of P.** Sustituye a Resident Evil 2 Remake. Sigue siendo tercera persona sobre el hombro, con acercamiento al apuntar y colisión con paredes.

**D-02 · Estilo visual low-poly detallado con texturas pintadas.** Se descarta la fantasía oscura y el realismo. Paleta muy saturada, casi onírica.

**D-03 · Cordura: sin finales neutros.** Al llegar al final, la cordura se aproxima al extremo más cercano: de 31 a 49 pasa a 30 y de 51 a 69 pasa a 70. Así nunca se cierra la partida en la banda neutral. El 50 solo existe al arrancar: la cordura nunca se queda en ese valor.

**D-04 · Final 1.** Al morir Alicia, ella desaparece. Cordura alta: Katherine queda con la tristeza. Cordura baja: la locura la convierte en la siguiente Alicia.

**D-05 · Final 3 confirmado** tal como estaba: depende del vínculo con Alicia y de la cordura, y el combate se evita solo si se cumplen las condiciones.

**D-06 · Rosalind y Seraphina.** Vencer a Rosalind no la mata. Si Katherine la mata, puede seguir, pero al volver al Reino Blanco se enfrenta a Seraphina. Si no la mata, Seraphina entrega la llave sin combate.

**D-07 · Estructura de zona.** Se mantiene la idea de zona segura más zona de combate, unidas por puertas o pasillos.

**D-08 · Repositorio público** llamado `Wonderland_blackwood`, con toda la documentación y el proyecto.

**D-09 · Guardado local.** El proyecto vive en la laptop (Windows 11 Pro) y GitHub es la copia de respaldo; no hace falta depender solo de la nube.

## 26 dic 2026

**D-10 · Instrucciones bilingües.** Cada menú, botón o campo que se nombre en un paso lleva su nombre en español y su equivalente en inglés entre paréntesis, por ejemplo Mapa de entrada (Input Map). Evita perder tiempo buscando la opción con otro nombre.

**D-11 · Código completo, no fragmentos.** Cada vez que se añada algo al código, se entrega el script entero con el cambio ya incorporado, listo para reemplazar el archivo completo. Evita errores de pegado y de sangría, y deja claro cómo queda el archivo.

**D-12 · Costes de resistencia.** El coste de cada golpe depende del arma: 20 con un arma pesada y 10 con un arma ligera. La esquiva gasta 15. Mantener la guardia no gasta resistencia. El resto de valores de combate se mantienen: vida 100, resistencia 100, daño del ataque 25, daño del enemigo 15, ataque de 0.4 s y recuperación de 0.8 s.

**D-13 · Árbol de habilidades, para más adelante.** Habrá un árbol de habilidades al estilo Lies of P, en el que invertir puntos sube la vida y la resistencia máximas entre otras cosas. No se construye en la fase 2 porque depende de cosas que todavía no existen: experiencia o moneda de mejora, una pantalla de menú donde gastar los puntos y el guardado. Lo único que se hace ahora es dejar la vida y la resistencia como variables (`vida_maxima` y `resistencia_maxima`) en lugar de números fijos, para que el árbol pueda subirlas sin reescribir nada. Se construirá como fase propia después de la fase 10 (interfaz y menús), y entonces se añadirá a `docs/fases.md`.

**D-14 · Vida y resistencia: capacidad y techo.** La vida puede llegar hasta 500 y la resistencia hasta 300, pero el jugador empieza con 100 de cada una y el árbol de habilidades es lo que sube esa capacidad. Por eso el código separa dos conceptos: `vida_maxima` y `resistencia_maxima` son la capacidad actual (100 al empezar) y marcan dónde tope la barra y la regeneración; `vida_limite` y `resistencia_limite` son el techo absoluto (500 y 300) que el árbol no puede superar. Así la resistencia se rellena hasta la capacidad del momento y no hasta 300 desde el primer minuto.

**D-15 · Guardia y parry.** El botón `bloquear` levanta la guardia, al estilo Lies of P y Sekiro. Mantener la guardia no gasta resistencia (coherente con D-12) y reduce el daño recibido un 80 %. Si el golpe entra en los primeros 0.25 s de la guardia, es parry perfecto: no hay daño y se le devuelve daño al enemigo que golpea. Con la guardia levantada el personaje se mueve a la mitad de velocidad y no puede atacar. Estos valores son ajustables desde el Inspector (`mitigacion_bloqueo`, `ventana_parry`, `dano_parry`, `velocidad_bloqueando`).

**D-16 · Barra de vida del enemigo sobre la cabeza.** La vida del enemigo se muestra en una barra que flota encima de su cabeza y mira siempre a la cámara, en lugar de teñir el cuerpo. Se construye por código en `enemigo.gd`, con fondo oscuro y relleno rojo que baja pegado a la izquierda. Ajustable desde el Inspector. Se descarta el cambio de color del cuerpo según la vida.

**D-17 · Enemigo que persigue y barra en rojo.** El enemigo de prueba camina detrás del jugador siempre que esté fuera del alcance de golpe, a velocidad 2.5 (menor que la del jugador, 4, para poder escapar), y se detiene a atacar al llegar. La barra de vida sobre su cabeza pasa a rojo puro, con fondo oscuro, para que se identifique de inmediato como vida.

**D-18 · Orientación inicial del jugador.** El giro con el que arranca el personaje lo decide hacia dónde mira la cámara (el `PivoteCamara`), no la zona de golpe. Para que empiece mirando al enemigo se gira el `PivoteCamara` con el juego parado y se guarda la escena. El `Area3D` Ataque se queda en su rotación original (cero). Además, `jugador.gd` coloca la malla mirando a la cámara nada más arrancar, sin giro brusco.

**D-19 · Orientación inicial automática hacia el enemigo.** Al arrancar, el jugador busca al enemigo por el grupo `enemigo` y coloca la malla y la cámara mirándolo, para no tener que girarlo a mano cada vez. El giro se hace una sola vez en el primer fotograma (`orientar_inicio`). Si no hay enemigo, la malla se alinea con la cámara. El círculo verde del editor es solo el anillo del eje Y del gizmo de rotación, no un objeto ni la zona de ataque.

**D-20 · Cierre de la fase 2.** Se da por terminada la fase 2 (combate básico) con ataque, esquiva, guardia/parry, vida, resistencia y enemigo de prueba con barra de vida y persecución. Se abre la fase 3 (IA de enemigos) y se crea su PROMPT en `docs/prompts/prompt-fase-03.md`.

**D-21 · El PROMPT de una fase se usa en la misma conversación.** Cuando se crea el PROMPT de una fase nueva, no se abre una conversación aparte: se sigue trabajando en la misma conversación, aplicando ese PROMPT. Sustituye la costumbre anterior de abrir una conversación nueva por fase.

**D-22 · Visión con paredes, búsqueda y regreso.** El enemigo solo detecta al jugador si está dentro de `rango_deteccion` y con visión directa; una pared en medio lo bloquea (se comprueba con un rayo). Al perder de vista al jugador pasa a BUSCAR: va al último sitio donde lo vio y mira alrededor durante `tiempo_busqueda` (3 s). Si no lo vuelve a ver, pasa a REGRESO: vuelve a su posición inicial y reanuda la patrulla. Ajustable desde el Inspector.

## 27 dic 2026

**D-23 · Cómo se piden los cambios de código.** Si el arreglo es una sola línea, se indica dónde está, cómo es hoy y por cuál se cambia, sin reenviar el archivo entero. Si son varias líneas sueltas repartidas por el archivo, o el cambio es largo, se entrega el script completo ya corregido, listo para reemplazar el archivo entero. Matiza a D-11: el código completo sigue siendo la norma para los cambios grandes, pero para una sola línea no se reenvía nada.

## Pendientes

- Listado de mini-jefes opcionales por zona.
- Rediseño de la Morsa y de Augustus.
- Paletas de color por zona, para aprobar.
- Construcción del mapa de las 15 zonas.

**D-24 · La barra de vida se veía negra porque el fondo tapaba el relleno.** El fondo de la barra se dibuja semitransparente (alfa 0.85) y estaba 1 mm por delante del relleno rojo (`z = 0.001`, mientras el relleno está en `z = 0`), así que lo cubría casi por completo: la barra se veía negra y parecía que la vida no bajaba nunca. Ahora el fondo va 1 mm por detrás del relleno (`fondo.position = Vector3(0, 0, -0.001)`), de modo que el rojo queda delante y la parte oscura solo se ve en el hueco que deja la vida al bajar.

## 31 dic 2026

**D-25 · Aviso antes del golpe del enemigo.** El enemigo ya no golpea de golpe: al llegar a su alcance se queda quieto, mirando al jugador, y su cuerpo pasa de marrón rojizo a naranja vivo durante `tiempo_aviso` (0.6 s por defecto). Al terminar el aviso sale el golpe. Si el jugador se sale del alcance o el enemigo lo pierde de vista durante el aviso, el aviso se cancela, el cuerpo vuelve a su color y no hay daño: ese es el hueco para esquivar o hacer parry. Ajustable desde el Inspector con `tiempo_aviso`, `color_aviso` y `color_cuerpo`. La espera `tiempo_entre_ataques` (1.5 s) empieza a contar después del golpe, así que entre golpe y golpe pasan 2.1 s.

**D-26 · Agacharse de rodillas con C.** Al mantener la acción `agacharse` (tecla C en el Mapa de entrada) el personaje se pone de rodillas, como en Resident Evil 7: el cuerpo baja y la cámara lo acompaña hasta `altura_camara_agachado` (0.9). Mientras está agachado se mueve más lento (`velocidad_agachado`, 1.6 frente a 4) y no puede atacar, esquivar ni saltar: primero tiene que levantarse, y mantenerse agachado tampoco gasta resistencia. La transición es suave y ajustable con `velocidad_agacharse` (8). Como Katherine todavía no tiene modelo ni animación, el cuerpo se achata en vertical (`factor_altura_agachado`, 0.55) y su centro baja a la mitad para no hundirse en el suelo; cuando llegue la animación real de la fase 8, ese achatado se sustituye por la pose de rodillas de verdad. La cápsula de colisión no cambia de tamaño todavía, así que agacharse aún no sirve para pasar por huecos bajos.

**D-27 · GitHub es solo almacén; las instrucciones se dan para hacerlas a mano.** El repositorio no se usa para probar el juego: sirve para guardar la información y poder leerla más adelante. Por eso nunca se le pide a la autora hacer Pull ni ejecutar nada desde GitHub para comprobar un cambio. Cada cambio se entrega para aplicarlo a mano en Godot: si es de una línea, se dice dónde está, cómo es hoy y por cuál se cambia, con el motivo; si son varias líneas repartidas o el cambio es largo, se entrega el script completo con todo lo anterior ya incorporado.

**D-28 · Comprobar el código con el motor antes de entregarlo.** Antes de entregar un script completo se comprueba que Godot lo puede leer sin errores de sintaxis, con una comprobación de solo lectura del propio motor. Así no se entrega un archivo que falla al pegarlo. Sirve además para explicar el error exacto con su línea.
