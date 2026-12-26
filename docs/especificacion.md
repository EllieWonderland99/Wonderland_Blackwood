# WONDERLAND · Especificación

Fuente de verdad del proyecto. Si algo aquí choca con una idea nueva, se avisa antes de cambiarlo.
Última actualización: 26 de diciembre de 2026.

## 1. Resumen

Juego de acción y aventura en 3D. Katherine, la protagonista, recorre una cadena de zonas, combate contra enemigos y jefes, habla con aliados y toma decisiones que cambian su cordura y, con ella, el final. El mundo es una prisión mental y todos sus habitantes son humanos: sin animales ni criaturas.

## 2. Herramientas y equipo

- Godot 4.8 (3D, GDScript).
- Blender, última versión, para modelar, esculpir, texturizar, riggear y animar.
- GitHub Desktop para control de versiones.
- Windows 11 Pro. Intel Core i7 de 9na generación, 96 GB de RAM, tarjeta gráfica NVIDIA de 4 GB.
- Experiencia: básica. Cada concepto nuevo se explica en una o dos frases.

## 3. Cámara y combate

- Cámara en tercera persona sobre el hombro, **estilo Lies of P**: sigue al personaje por detrás, se controla libremente con ratón o stick, se acerca al hombro al apuntar o fijar enemigo, con colisión contra paredes y suavizado. Nada de ángulos fijos ni cámara cenital.
- Parámetros a igualar antes de programar: distancia, altura, desplazamiento lateral, campo de visión, suavizado y sensibilidad.
- Combate cuerpo a cuerpo con tensión, al estilo Lies of P: ataque, esquiva, guardia, vida y resistencia (stamina).
- Coste de resistencia: el golpe cuesta 20 con arma pesada y 10 con arma ligera; la esquiva cuesta 15; mantener la guardia no cuesta resistencia.
- Guardia y parry, al estilo Lies of P y Sekiro: mantener la guardia reduce el daño recibido; un golpe en los primeros instantes de la guardia es parry perfecto, no hace daño y lo devuelve al enemigo. Con la guardia levantada se avanza más despacio y no se ataca.
- Vida y resistencia: la vida puede llegar a 500 y la resistencia a 300 con el árbol de habilidades, pero la partida empieza con 100 de cada una.
- El combate es pausado y de decisiones, no frenético. Cada jefe tiene fases y patrones que se aprenden.
- Alicia aparece en puntos de descanso y escenas fijas; no combate al lado de Katherine.
- Dorian acompaña solo para hablar, sin combatir.

## 4. Zonas seguras y zonas de combate

- La gente solo está en zonas pacíficas. Donde hay enemigos no hay civiles.
- Cada zona se divide en un área tranquila (personajes ambientales, aliados, tiendas, descanso) y un área de combate (enemigos y jefe), conectadas por puertas o pasillos.
- El mapa todavía no está hecho: las zonas se construyen una por una a partir de la fase 9.

## 5. Mapa: 15 zonas en cadena

Bosque del Té · Orilla de las Lágrimas · Reino Blanco · Mansión de la Duquesa (opcional) · Muro de Humpty · Llanura del Tablero · Playa de las Ostras · Parque del Castillo · Ciudad Roja · Tribunal del Corazón · Castillo Rojo · Habitaciones Selladas (opcional, con llave) · Biblioteca · Patio de Piedra · Refugio de Alicia. Tras el Castillo Rojo se vuelve al Reino Blanco.

### Jefes por zona

| # | Zona | Jefe |
|---|---|---|
| 1 | Bosque del Té | Guardián del Sendero (tutorial) |
| 2 | Orilla de las Lágrimas | Mortimer y Griffith |
| 3 | Reino Blanco | Seraphina, solo si mataste a su hermana Rosalind |
| 4 | Mansión de la Duquesa | Constance |
| 5 | Muro de Humpty | Augustus (tres fases: embiste rodando, se rompe en fragmentos, intenta recomponerse) |
| 6 | Llanura del Tablero | Sin jefe. Mini-jefe: la Dama del Tablero |
| 7 | Playa de las Ostras | Mini-jefes: el Carpintero y la Morsa |
| 8 | Parque del Castillo | Edmund (el parque se destruye durante el combate) |
| 9 | Ciudad Roja | Mini-jefe: el Alguacil Mayor |
| 10 | Tribunal del Corazón | Mini-jefe: Barnabás |
| 11 | Castillo Rojo | Rosalind |
| 12 | Habitaciones Selladas | Sota de Corazones |
| 13 | Biblioteca | Erasmus (combate intelectual: esquivar páginas y elegir libros) |
| 14 | Patio de Piedra | Sebastian (muros de luz que reducen la arena) |
| 15 | Refugio de Alicia | Alicia (dos fases: trucos y espejismos; luego lucha con dolor y duda) |

Hay mini-jefes opcionales por zona, pendientes de listar cuando lleguemos a cada una.

### Rosalind y Seraphina (aclarado)

- La misión de Seraphina es que Katherine vaya a hablar con su hermana Rosalind.
- Contra Rosalind hay combate, pero ganar no significa matarla: matarla es una decisión posterior.
- Si Katherine mata a Rosalind, puede seguir su camino, pero si vuelve al Reino Blanco se enfrenta a Seraphina.
- Si no la mató, en el Reino Blanco no hay combate: Seraphina le entrega la llave igualmente.

## 6. Sistema de cordura

- Valor de 0 a 100. Empieza en 50.
- Rangos: 0–30 baja, 31–69 neutral, 70–100 alta. La cordura neutral existe durante la partida, pero no se puede llegar a ningún final con ella.
- Al cerrar un final la cordura se aproxima siempre al extremo más cercano, de modo que nunca se cierra la partida en la banda neutral: de **31 a 49 pasa a 30** y de **51 a 69 pasa a 70**.
- El valor 50 solo existe al arrancar la partida: la cordura nunca se queda ahí.
- Sube con decisiones empáticas, perdonar, afrontar recuerdos y completar misiones de aliados.
- Baja con violencia innecesaria, ignorar aliados y apartar la vista de los recuerdos.
- Descansar no la sube.
- Se guarda en un único lugar del proyecto, accesible desde cualquier escena.
- El mundo cambia de forma sutil según la cordura: cada zona tiene tres variantes mínimas (baja, neutral, alta) con tintes de color casi imperceptibles, un objeto distinto o una frase de la gente.

## 7. Memoria entre partidas

Desde la segunda partida, Lucian y Thaddeus recuerdan a Katherine. El Registro de Llegadas, en la entrada de la Biblioteca, muestra una entrada más por cada partida. Exige un archivo de guardado que persista entre partidas nuevas.

## 8. Relaciones

Cada aliado tiene niveles de vínculo, que suben con conversaciones, misiones y momentos cotidianos. El vínculo con Alicia es obligatorio para el final secreto.

## 9. Finales

Regla general: nadie llega a un final con cordura neutral. Al llegar al final la cordura es obligatoriamente baja o alta, y cada final tiene solo dos variantes.

- **Final 1 · Katherine mata a Alicia.** Alicia desaparece.
  - Cordura alta: Katherine se queda con la tristeza.
  - Cordura baja: la locura la convierte en la siguiente Alicia, una asesina.
- **Final 2 · Katherine perdona a Alicia.** Alicia la mata.
  - Cordura alta: despierta en el manicomio con la mirada clara.
  - Cordura baja: queda atrapada en un limbo dentro de su propia mente.
- **Final 3 · secreto.** Depende del vínculo con Alicia y de la cordura. No se trata de mentir: el combate con Alicia se evita solo cuando se cumplen las condiciones.
  - Cordura alta: Katherine se queda con Alicia en Wonderland, en paz.
  - Cordura baja: Alicia se enfrenta a ella. Si Katherine la mata, queda atrapada en Wonderland vagando en busca de una salida, consumida por la locura, sin reconocer a sus amigos y atacando a quien se cruce.

## 10. Personajes y arte

- **Estilo visual:** low-poly detallado con texturas pintadas a mano (**painted textures**). Nada de fantasía oscura ni del estilo victoriano apagado. Mundo humano y creíble, muy colorido y vivo, con paleta saturada y casi onírica.
- Cada zona tiene identidad de color propia: Bosque del Té, Reino Blanco, Reino Rojo, Biblioteca y Refugio de Alicia. Las paletas se proponen y se aprueban antes de producir.
- Katherine tiene diseño canónico. Los demás personajes los diseña la autora del proyecto; el apoyo es de flujo de trabajo en Blender, no de diseño.
- Pendiente: rediseñar a **la Morsa** y a **Augustus**.

### Katherine · aspecto canónico

Piel clara con pecas suaves, mirada seria y cansada, ojos oscuros. Cabello castaño muy oscuro, rizado y algo desordenado, en un recogido suelto con mechones sueltos y un lazo oscuro. Abrigo-vestido largo azul marino de brocado con bordados dorados, mangas abullonadas con puños de encaje crema y falda abierta con enaguas de encaje crema en capas. Debajo, pantalón marrón oscuro y botas altas negras de cordones con detalles de latón. Blusa crema de cuello alto con volantes, un lazo negro y un broche de latón. Arneses de cuero marrón cruzados, cinturón ancho tipo corsé con hebillas y varias bolsas de cuero. Guantes de cuero sin dedos. Paleta base: azul marino, marrón cuero, crema y negro. Lleva oculta bajo el puño de encaje una etiqueta de tela con su nombre bordado.

## 11. Cambios respecto a la guía original

| Tema | Guía original | Decisión vigente |
|---|---|---|
| Cámara | Resident Evil 2 Remake | Lies of P (sigue siendo tercera persona al hombro) |
| Estilo visual | Fantasía oscura, diseño realista | Low-poly detallado con texturas pintadas, muy colorido |
| Repositorio | Privado | Público, por decisión de la autora |
| Cordura neutral | Pendiente de diseñar | 31 pasa a 30 y 69 pasa a 70 |
| Final 1 | Se queda en Wonderland | Alicia desaparece; con cordura baja Katherine se vuelve la siguiente Alicia |
