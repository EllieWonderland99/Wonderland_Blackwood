extends CharacterBody3D
## Movimiento y cámara del jugador. Fase 1 de WONDERLAND.
## Se coloca en el nodo raíz Jugador.

@export var velocidad: float = 4.0
@export var gravedad: float = 20.0
@export var sensibilidad_raton: float = 0.0025

@onready var pivote_camara: Node3D = $PivoteCamara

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

	# Lectura de las cuatro direcciones del teclado.
	var entrada := Input.get_vector("izquierda", "derecha", "adelante", "atras")

	# Convierte la entrada al espacio del mundo usando el giro de la cámara.
	var direccion := Vector3(entrada.x, 0.0, entrada.y).rotated(Vector3.UP, pivote_camara.global_rotation.y)

	velocity.x = direccion.x * velocidad
	velocity.z = direccion.z * velocidad

	move_and_slide()
