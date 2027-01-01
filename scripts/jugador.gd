extends CharacterBody3D
## Movimiento, cámara, recursos, ataque, guardia, parry y agacharse del jugador. Fase 2 de WONDERLAND.
## Se coloca en el nodo raíz Jugador.

@export var velocidad: float = 4.0
@export var gravedad: float = 20.0
@export var sensibilidad_raton: float = 0.0025
## Salto. Con gravedad 20, un valor de 6 da un salto de unos 0.9 metros.
@export var fuerza_salto: float = 6.0
## Esquiva: velocidad del impulso y cuánto dura el desplazamiento.
@export var impulso_esquiva: float = 9.0
@export var duracion_esquiva: float = 0.25
## Tiempo que hay que esperar después de esquivar antes de poder repetir.
@export var espera_esquiva: float = 0.6
## Rapidez con la que el personaje gira para mirar hacia donde apunta la cámara.
@export var velocidad_giro: float = 12.0

## Agacharse: al mantener "agacharse" el personaje se pone de rodillas, como en Resident Evil 7.
## Agachado se mueve más lento y no puede atacar, esquivar ni saltar: primero hay que levantarse.
@export var velocidad_agachado: float = 1.6
## Cuánto baja el cuerpo al agacharse: 1 es de pie y 0.55 es de rodillas.
@export var factor_altura_agachado: float = 0.55
## Altura a la que baja la cámara al agacharse. La altura de pie se toma de la escena.
@export var altura_camara_agachado: float = 0.9
## Rapidez de la transición entre de pie y de rodillas.
@export var velocidad_agacharse: float = 8.0

## Capacidad actual de vida y resistencia: con cuánto se juega ahora mismo.
## Empieza en 100 y el árbol de habilidades la irá subiendo.
@export var vida_maxima: float = 100.0
@export var resistencia_maxima: float = 100.0
## Techo absoluto al que puede llegar cada una con el árbol de habilidades.
## No se usa todavía, está aquí para que el diseño quede escrito en el código.
@export var vida_limite: float = 500.0
@export var resistencia_limite: float = 300.0
## Lo que cuesta cada esquiva, y lo rápido que vuelve la resistencia.
@export var coste_resistencia_esquiva: float = 15.0
@export var regeneracion_resistencia: float = 20.0
## Segundos sin gastar resistencia antes de que empiece a rellenarse.
@export var retraso_regeneracion: float = 0.8

## Ataque: daño de cada golpe y cuánto tarda el golpe en salir.
@export var dano_ataque: float = 25.0
## Coste de resistencia por golpe: 20 con arma pesada, 10 con arma ligera.
## Todavía no hay armas en el juego, así que de momento se usa el valor de arma pesada.
@export var coste_resistencia_ataque: float = 20.0
@export var duracion_ataque: float = 0.4

## Guardia y parry, al estilo Lies of P y Sekiro.
## Mantener "bloquear" sube la guardia: no cuesta resistencia (D-12) y reduce el daño recibido.
@export var mitigacion_bloqueo: float = 0.8
## Segundos al inicio de la guardia en los que un golpe cuenta como parry perfecto.
@export var ventana_parry: float = 0.25
## Daño que devuelve el parry perfecto al enemigo que golpea.
@export var dano_parry: float = 15.0
## Multiplicador de velocidad al moverse con la guardia levantada (0.5 = mitad de rápido).
@export var velocidad_bloqueando: float = 0.5

@onready var pivote_camara: Node3D = $PivoteCamara
@onready var camara: Camera3D = $PivoteCamara/BrazoResorte/Camara
@onready var malla: MeshInstance3D = $MeshInstance3D
@onready var ataque: Area3D = $MeshInstance3D/Ataque
@onready var barra_vida: ProgressBar = $InterfazJugador/BarraVida
@onready var barra_resistencia: ProgressBar = $InterfazJugador/BarraResistencia

## Tiempo que le queda a la esquiva en curso.
var tiempo_esquiva: float = 0.0
## Tiempo que falta para poder volver a esquivar.
var tiempo_espera: float = 0.0
## Dirección que lleva la esquiva en curso.
var direccion_esquiva: Vector3 = Vector3.ZERO
## Valores actuales: empiezan al máximo y bajan con el daño y el esfuerzo.
var vida: float = 0.0
var resistencia: float = 0.0
## Segundos que lleva sin gastar resistencia.
var tiempo_sin_gastar: float = 0.0
## Tiempo que le queda al golpe en curso.
var tiempo_ataque: float = 0.0
## Enemigos ya golpeados en este golpe, para no dañarlos varias veces seguidas.
var ya_golpeados: Array[Node] = []
## Guardia: si el botón "bloquear" está mantenido ahora mismo.
var bloqueando: bool = false
## Segundos que lleva la guardia actual levantada, para medir la ventana de parry.
var tiempo_guardia: float = 0.0
## Bandera para orientar al jugador hacia el enemigo una sola vez, al arrancar.
var orientado_inicio: bool = false
## Si está agachado ahora mismo.
var agachado: bool = false
## Postura actual: 1 es de pie y factor_altura_agachado es de rodillas. Se interpola sola.
var postura: float = 1.0
## Altura de la cámara, y posición y escala de la malla al arrancar, para volver a ellas.
var altura_camara_base: float = 0.0
var posicion_malla_base: Vector3 = Vector3.ZERO
var escala_malla_base: Vector3 = Vector3.ONE

func _ready() -> void:
	# Captura el ratón para girar la cámara. Escape lo libera.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Se apunta al grupo para que los enemigos puedan encontrar al jugador y atacarlo.
	add_to_group("jugador")

	# Guarda cómo está la cámara y la malla de pie, para poder volver a esa postura.
	altura_camara_base = pivote_camara.position.y
	posicion_malla_base = malla.position
	escala_malla_base = malla.scale

	# Arranca con la vida y la resistencia llenas, y ajusta las barras a esos máximos.
	vida = vida_maxima
	resistencia = resistencia_maxima
	barra_vida.max_value = vida_maxima
	barra_resistencia.max_value = resistencia_maxima

	actualizar_barras()

func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		# Gira el pivote en horizontal según el movimiento del ratón.
		pivote_camara.rotate_y(-evento.relative.x * sensibilidad_raton)

	# Escape libera o vuelve a capturar el ratón, útil al probar en el editor.
	if evento.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	# Al arrancar, coloca al jugador y la cámara mirando al enemigo (una sola vez).
	if not orientado_inicio:
		orientar_inicio()
		orientado_inicio = true

	# Gravedad mientras el cuerpo está en el aire.
	if not is_on_floor():
		velocity.y -= gravedad * delta

	# Cuenta atrás de la espera de la esquiva.
	tiempo_espera = max(tiempo_espera - delta, 0.0)

	# La resistencia se rellena sola tras unos segundos sin gastarla.
	tiempo_sin_gastar += delta
	if tiempo_sin_gastar >= retraso_regeneracion and resistencia < resistencia_maxima:
		resistencia = min(resistencia + regeneracion_resistencia * delta, resistencia_maxima)

	# Guardia: se levanta mientras el botón "bloquear" esté mantenido.
	# Al soltarlo, el contador vuelve a cero, así una nueva pulsación abre otra ventana de parry.
	bloqueando = Input.is_action_pressed("bloquear")
	if bloqueando:
		tiempo_guardia += delta
	else:
		tiempo_guardia = 0.0

	# Agacharse: mientras se mantiene "agacharse" el personaje se pone de rodillas.
	# Si la acción todavía no existe en el Mapa de entrada (Input Map), se ignora sin errores.
	agachado = InputMap.has_action("agacharse") and Input.is_action_pressed("agacharse")

	# Lectura de las cuatro direcciones del teclado.
	var entrada := Input.get_vector("izquierda", "derecha", "adelante", "atras")

	# Direcciones sacadas de la cámara real, sin suponer hacia dónde apunta el brazo.
	# base.z es el eje Z de la cámara; como la cámara mira hacia su -Z, el adelante es -base.z.
	var base := camara.global_transform.basis
	var adelante := -base.z
	adelante.y = 0.0
	adelante = adelante.normalized()

	# El personaje gira para mirar hacia donde apunta la cámara, como en Lies of P.
	# Solo gira la malla: así la cápsula y la cámara no se ven afectadas.
	# En Godot el frente de un nodo es su -Z, de ahí los signos negativos.
	var giro_objetivo := atan2(-adelante.x, -adelante.z)
	malla.rotation.y = lerp_angle(malla.rotation.y, giro_objetivo, min(velocidad_giro * delta, 1.0))

	var derecha := base.x
	derecha.y = 0.0
	derecha = derecha.normalized()

	# entrada.y vale -1 al pulsar adelante, así que se invierte para sumar hacia delante.
	var direccion := derecha * entrada.x + adelante * -entrada.y
	if direccion.length() > 1.0:
		direccion = direccion.normalized()

	# Salto: solo si está tocando el suelo y no está de rodillas.
	if Input.is_action_just_pressed("saltar") and not agachado and is_on_floor():
		velocity.y = fuerza_salto

	# Esquiva: impulso corto en la dirección en la que se mueve o mira la cámara.
	# Hace falta resistencia suficiente; si no queda, la esquiva no sale.
	if Input.is_action_just_pressed("esquivar") and not agachado and tiempo_espera == 0.0 and resistencia >= coste_resistencia_esquiva:
		if direccion.length() > 0.1:
			direccion_esquiva = direccion
		else:
			direccion_esquiva = adelante
		tiempo_esquiva = duracion_esquiva
		tiempo_espera = duracion_esquiva + espera_esquiva
		resistencia -= coste_resistencia_esquiva
		tiempo_sin_gastar = 0.0

	# Ataque: empieza el golpe, gasta resistencia y deja el área activa un momento.
	# No se ataca con la guardia levantada: primero hay que soltar "bloquear".
	if Input.is_action_just_pressed("atacar") and not bloqueando and not agachado and tiempo_ataque <= 0.0 and resistencia >= coste_resistencia_ataque:
		tiempo_ataque = duracion_ataque
		ya_golpeados.clear()
		resistencia -= coste_resistencia_ataque
		tiempo_sin_gastar = 0.0

	# Mientras el golpe está en marcha, se daña a quien esté dentro del área.
	# ya_golpeados evita quitar vida al mismo enemigo en cada fotograma del golpe.
	# Se excluye a uno mismo (cuerpo != self): el área es hija del jugador y lo detectaría a él.
	if tiempo_ataque > 0.0:
		for cuerpo in ataque.get_overlapping_bodies():
			if cuerpo != self and cuerpo.has_method("recibir_dano") and not ya_golpeados.has(cuerpo):
				cuerpo.recibir_dano(dano_ataque)
				ya_golpeados.append(cuerpo)
		tiempo_ataque -= delta
		if tiempo_ataque <= 0.0:
			ya_golpeados.clear()

	if tiempo_esquiva > 0.0:
		# Durante la esquiva se ignora el teclado y manda el impulso.
		tiempo_esquiva -= delta
		velocity.x = direccion_esquiva.x * impulso_esquiva
		velocity.z = direccion_esquiva.z * impulso_esquiva
	else:
		# Con la guardia levantada el personaje se mueve más despacio, y agachado va aún más lento.
		var velocidad_actual := velocidad
		if bloqueando:
			velocidad_actual *= velocidad_bloqueando
		if agachado:
			velocidad_actual = min(velocidad_actual, velocidad_agachado)
		velocity.x = direccion.x * velocidad_actual
		velocity.z = direccion.z * velocidad_actual

	move_and_slide()

	# Ajusta la altura del cuerpo y de la cámara según esté de pie o de rodillas.
	actualizar_postura(delta)

	# Refresca las barras con los valores actuales.
	actualizar_barras()

## Lleva la postura hacia donde toca (de pie o de rodillas) y la aplica a la malla y a la cámara.
## La malla se achata en vertical y su centro baja a la mitad, así los pies no se hunden en el
## suelo mientras no exista la animación real de Katherine.
func actualizar_postura(delta: float) -> void:
	var objetivo := factor_altura_agachado if agachado else 1.0
	postura = lerp(postura, objetivo, min(velocidad_agacharse * delta, 1.0))
	malla.scale = Vector3(escala_malla_base.x, escala_malla_base.y * postura, escala_malla_base.z)
	malla.position = Vector3(posicion_malla_base.x, posicion_malla_base.y * postura, posicion_malla_base.z)
	var altura_objetivo := altura_camara_agachado if agachado else altura_camara_base
	pivote_camara.position.y = lerp(pivote_camara.position.y, altura_objetivo, min(velocidad_agacharse * delta, 1.0))

## Un enemigo llama a esta función cuando su golpe alcanza al jugador.
## Si el golpe entra dentro de la ventana de parry, es parry perfecto: no hay daño
## y se le devuelve daño al atacante. Si solo se mantiene la guardia, el daño se reduce.
func recibir_dano(cantidad: float, atacante: Node = null) -> void:
	# Parry perfecto: golpe justo al levantar la guardia.
	if bloqueando and tiempo_guardia <= ventana_parry:
		if atacante != null and atacante.has_method("recibir_dano"):
			atacante.recibir_dano(dano_parry)
		return

	# Guardia normal: se bloquea una parte del daño.
	if bloqueando:
		cantidad *= 1.0 - mitigacion_bloqueo

	vida = max(vida - cantidad, 0.0)
	tiempo_sin_gastar = 0.0
	actualizar_barras()

	# Muerte: de momento se reinicia la escena. El sistema de muerte real llega más adelante.
	if vida <= 0.0:
		get_tree().reload_current_scene()

func actualizar_barras() -> void:
	barra_vida.value = vida
	barra_resistencia.value = resistencia

## Al empezar la partida, gira al jugador y la cámara para mirar al enemigo.
## Así no hay que darle la vuelta a mano cada vez que se inicia la escena.
## Si no hay enemigo, la malla se coloca mirando hacia donde mira la cámara.
func orientar_inicio() -> void:
	var objetivo := get_tree().get_first_node_in_group("enemigo") as Node3D
	if objetivo != null:
		var hacia := objetivo.global_position - global_position
		hacia.y = 0.0
		if hacia.length() > 0.001:
			# Mismo ángulo para el pivote de la cámara y para la malla (el frente es -Z).
			var angulo := atan2(-hacia.x, -hacia.z)
			pivote_camara.rotation.y = angulo
			malla.rotation.y = angulo
		return

	# Sin enemigo: solo se alinea la malla con la cámara, sin giro raro.
	var base_inicial := camara.global_transform.basis
	var adelante_inicial := -base_inicial.z
	adelante_inicial.y = 0.0
	if adelante_inicial.length() > 0.001:
		malla.rotation.y = atan2(-adelante_inicial.x, -adelante_inicial.z)
