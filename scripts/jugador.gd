extends CharacterBody3D
## Movimiento y cámara del jugador. Fase 1 de WONDERLAND.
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

@onready var pivote_camara: Node3D = $PivoteCamara
@onready var camara: Camera3D = $PivoteCamara/BrazoResorte/Camara
@onready var malla: MeshInstance3D = $MeshInstance3D

## Tiempo que le queda a la esquiva en curso.
var tiempo_esquiva: float = 0.0
## Tiempo que falta para poder volver a esquivar.
var tiempo_espera: float = 0.0
## Dirección que lleva la esquiva en curso.
var direccion_esquiva: Vector3 = Vector3.ZERO

func _ready() -> void:
	# Captura el ratón para girar la cámara. Escape lo libera.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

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
	# Gravedad mientras el cuerpo está en el aire.
	if not is_on_floor():
		velocity.y -= gravedad * delta

	# Cuenta atrás de la espera de la esquiva.
	tiempo_espera = max(tiempo_espera - delta, 0.0)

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

	# Salto: solo si está tocando el suelo.
	if Input.is_action_just_pressed("saltar") and is_on_floor():
		velocity.y = fuerza_salto

	# Esquiva: impulso corto en la dirección en la que se mueve o mira la cámara.
	if Input.is_action_just_pressed("esquivar") and tiempo_espera == 0.0:
		if direccion.length() > 0.1:
			direccion_esquiva = direccion
		else:
			direccion_esquiva = adelante
		tiempo_esquiva = duracion_esquiva
		tiempo_espera = duracion_esquiva + espera_esquiva

	if tiempo_esquiva > 0.0:
		# Durante la esquiva se ignora el teclado y manda el impulso.
		tiempo_esquiva -= delta
		velocity.x = direccion_esquiva.x * impulso_esquiva
		velocity.z = direccion_esquiva.z * impulso_esquiva
	else:
		velocity.x = direccion.x * velocidad
		velocity.z = direccion.z * velocidad

	move_and_slide()
