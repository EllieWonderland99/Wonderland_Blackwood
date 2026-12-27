extends CharacterBody3D
## Enemigo con IA. Fase 3 de WONDERLAND (primer paso: patrulla y detección por distancia).
## Estados: PATRULLA cuando no ve al jugador, PERSECUCION cuando lo detecta, ATACAR al
## llegar a su alcance. La visión en cono, el aviso antes del golpe y la reacción al daño
## llegan en los pasos siguientes. La vida se muestra en una barra roja sobre la cabeza.

## Estados posibles del enemigo.
enum Estado { PATRULLA, PERSECUCION, ATACAR }

@export var vida_maxima: float = 100.0
@export var gravedad: float = 20.0

## Movimiento: velocidad al patrullar y al perseguir. La de perseguir es menor que la del
## jugador (4), así se le puede escapar, pero el de patrulla es más lenta y tranquila.
@export var velocidad_patrulla: float = 1.2
@export var velocidad_persecucion: float = 2.5
## Rapidez con la que gira para mirar hacia donde camina.
@export var velocidad_giro: float = 10.0

## Detección: a esta distancia deja de patrullar y empieza a perseguir al jugador.
@export var rango_deteccion: float = 12.0

## Ataque: distancia a la que se detiene a golpear, daño y tiempo entre golpes.
@export var alcance_ataque: float = 2.0
@export var dano_ataque: float = 15.0
@export var tiempo_entre_ataques: float = 1.5

## Puntos de patrulla: un nodo con hijos Marker3D colocados en el escenario.
## El enemigo camina de uno a otro en bucle mientras no detecta al jugador.
@export var contenedor_patrulla: Node3D

## Barra de vida sobre la cabeza: a qué altura va, y su ancho y alto en metros.
@export var altura_barra: float = 2.2
@export var ancho_barra: float = 1.0
@export var alto_barra: float = 0.12
## Colores de la barra: fondo oscuro y vida en rojo.
@export var color_fondo: Color = Color(0.05, 0.05, 0.05, 0.85)
@export var color_vida: Color = Color(1.0, 0.05, 0.05)

@onready var malla: MeshInstance3D = $MeshInstance3D

## Vida actual. Empieza llena.
var vida: float = 0.0
## Estado actual de la IA.
var estado: int = Estado.PATRULLA
## Nodo que agrupa la barra y la orienta hacia la cámara.
var barra: Node3D = null
## Relleno de la barra cuyo ancho cambia con la vida.
var relleno: MeshInstance3D = null
## Tiempo que falta para poder volver a atacar.
var tiempo_ataque: float = 0.0
## Referencia al jugador, buscada por su grupo.
var jugador: Node3D = null
## Posiciones de los puntos de patrulla, copiadas al arrancar.
var puntos_patrulla: Array[Vector3] = []
## Índice del punto de patrulla al que va ahora.
var indice_patrulla: int = 0

func _ready() -> void:
	vida = vida_maxima
	# Se apunta al grupo para que el jugador pueda encontrarlo al arrancar y mirarlo.
	add_to_group("enemigo")
	# Color fijo del cuerpo: la vida ya no tiñe la malla, se ve en la barra.
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.55, 0.22, 0.22)
	malla.material_override = material

	# Guarda las posiciones de los puntos de patrulla (hijos Marker3D del contenedor).
	if contenedor_patrulla != null:
		for hijo in contenedor_patrulla.get_children():
			if hijo is Marker3D:
				puntos_patrulla.append(hijo.global_position)

	crear_barra()
	actualizar_barra()

func _physics_process(delta: float) -> void:
	# Gravedad, para que se apoye en el suelo como el jugador.
	if not is_on_floor():
		velocity.y -= gravedad * delta

	# Localiza al jugador por su grupo si todavía no lo tiene.
	if jugador == null:
		jugador = get_tree().get_first_node_in_group("jugador")

	# Distancia al jugador (si no hay jugador, se queda muy lejos).
	var distancia := 9999.0
	if jugador != null:
		var hacia := jugador.global_position - global_position
		hacia.y = 0.0
		distancia = hacia.length()

	# Decide el estado según la distancia y actúa en consecuencia.
	if distancia <= alcance_ataque:
		estado = Estado.ATACAR
	elif distancia <= rango_deteccion:
		estado = Estado.PERSECUCION
	else:
		estado = Estado.PATRULLA

	match estado:
		Estado.ATACAR:
			# Se detiene frente al jugador para golpear.
			velocity.x = 0.0
			velocity.z = 0.0
			if jugador != null:
				mirar_hacia(jugador.global_position, delta)
		Estado.PERSECUCION:
			if jugador != null:
				caminar_hacia(jugador.global_position, velocidad_persecucion, delta)
		Estado.PATRULLA:
			patrullar(delta)

	move_and_slide()

	# La barra mira siempre a la cámara.
	orientar_barra()

	# Ataque: solo en estado ATACAR y cuando toca.
	tiempo_ataque = max(tiempo_ataque - delta, 0.0)
	if estado == Estado.ATACAR and jugador != null and tiempo_ataque == 0.0:
		tiempo_ataque = tiempo_entre_ataques
		if jugador.has_method("recibir_dano"):
			# Se pasa el atacante para que un parry perfecto pueda devolverle el daño.
			jugador.recibir_dano(dano_ataque, self)

## Camina hacia un punto a una velocidad dada y gira la malla en esa dirección.
func caminar_hacia(destino: Vector3, velocidad_movimiento: float, delta: float) -> void:
	var hacia := destino - global_position
	hacia.y = 0.0
	if hacia.length() < 0.05:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var direccion := hacia.normalized()
	velocity.x = direccion.x * velocidad_movimiento
	velocity.z = direccion.z * velocidad_movimiento
	mirar_direccion(direccion, delta)

## Gira la malla para mirar hacia un punto, sin moverse (útil al atacar).
func mirar_hacia(destino: Vector3, delta: float) -> void:
	var hacia := destino - global_position
	hacia.y = 0.0
	if hacia.length() > 0.05:
		mirar_direccion(hacia.normalized(), delta)

## Aplica el giro hacia una dirección horizontal (el frente del nodo es -Z).
func mirar_direccion(direccion: Vector3, delta: float) -> void:
	var giro_objetivo := atan2(-direccion.x, -direccion.z)
	malla.rotation.y = lerp_angle(malla.rotation.y, giro_objetivo, min(velocidad_giro * delta, 1.0))

## Recorre los puntos de patrulla en bucle mientras no hay jugador cerca.
func patrullar(delta: float) -> void:
	if puntos_patrulla.is_empty():
		# Sin puntos de patrulla, se queda quieto.
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var objetivo := puntos_patrulla[indice_patrulla]
	var hacia := objetivo - global_position
	hacia.y = 0.0
	# Al llegar cerca de un punto, pasa al siguiente (y vuelve al primero al final).
	if hacia.length() < 0.4:
		indice_patrulla = (indice_patrulla + 1) % puntos_patrulla.size()
		objetivo = puntos_patrulla[indice_patrulla]
	caminar_hacia(objetivo, velocidad_patrulla, delta)

## Construye la barra por código: un fondo oscuro y un relleno rojo delante.
func crear_barra() -> void:
	barra = Node3D.new()
	barra.position = Vector3(0, altura_barra, 0)
	add_child(barra)

	var fondo := MeshInstance3D.new()
	var cuadro_fondo := QuadMesh.new()
	cuadro_fondo.size = Vector2(ancho_barra, alto_barra)
	fondo.mesh = cuadro_fondo
	fondo.material_override = _material_barra(color_fondo)
	fondo.position = Vector3(0, 0, 0.001)
	barra.add_child(fondo)

	relleno = MeshInstance3D.new()
	var cuadro_relleno := QuadMesh.new()
	cuadro_relleno.size = Vector2(ancho_barra, alto_barra)
	relleno.mesh = cuadro_relleno
	relleno.material_override = _material_barra(color_vida)
	barra.add_child(relleno)

## Material sin sombreado para que la barra se vea igual desde cualquier ángulo.
func _material_barra(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material

## Gira la barra sobre el eje vertical para que mire a la cámara.
func orientar_barra() -> void:
	var camara := get_viewport().get_camera_3d()
	if camara == null:
		return
	var hacia := camara.global_position - barra.global_position
	barra.global_rotation = Vector3(0, atan2(hacia.x, hacia.z), 0)

## Ajusta el ancho del relleno según la vida y lo mantiene pegado a la izquierda.
func actualizar_barra() -> void:
	if relleno == null:
		return
	var proporcion := vida / vida_maxima
	proporcion = clamp(proporcion, 0.0, 1.0)
	relleno.scale.x = proporcion
	relleno.position.x = -(ancho_barra * (1.0 - proporcion)) * 0.5

## El jugador llama a esta función cuando su golpe alcanza al enemigo.
func recibir_dano(cantidad: float) -> void:
	vida = max(vida - cantidad, 0.0)
	actualizar_barra()
	if vida <= 0.0:
		queue_free()
