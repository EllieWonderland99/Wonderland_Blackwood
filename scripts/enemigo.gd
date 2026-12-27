extends CharacterBody3D
## Enemigo de prueba. Fase 2 de WONDERLAND.
## Camina persiguiendo al jugador, recibe daño de su ataque y, para poder probar
## la guardia y el parry, golpea al jugador cuando está cerca.
## La IA de verdad (patrulla, detección, telegrafiado) llega en la fase 3.
## La vida se muestra en una barra roja que flota sobre la cabeza, siempre mirando a la cámara.

@export var vida_maxima: float = 100.0
@export var gravedad: float = 20.0

## Persecución: velocidad con la que camina hacia el jugador.
## Es menor que la del jugador (4), así se le puede escapar, pero siempre te sigue.
@export var velocidad_enemigo: float = 2.5
## Rapidez con la que gira para mirar hacia donde camina.
@export var velocidad_giro: float = 10.0

## Ataque de prueba: se puede apagar desde el Inspector desmarcando esta casilla.
@export var atacar_al_jugador: bool = true
## Distancia a la que el enemigo deja de caminar y alcanza al jugador con su golpe.
@export var alcance_ataque: float = 2.0
## Daño de cada golpe del enemigo.
@export var dano_ataque: float = 15.0
## Segundos entre un golpe y el siguiente.
@export var tiempo_entre_ataques: float = 1.5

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
## Nodo que agrupa la barra y la orienta hacia la cámara.
var barra: Node3D = null
## Relleno de la barra cuyo ancho cambia con la vida.
var relleno: MeshInstance3D = null
## Tiempo que falta para poder volver a atacar.
var tiempo_ataque: float = 0.0
## Referencia al jugador, buscada por su grupo.
var jugador: Node3D = null

func _ready() -> void:
	vida = vida_maxima
	# Se apunta al grupo para que el jugador pueda encontrarlo al arrancar y mirarlo.
	add_to_group("enemigo")
	# Color fijo del cuerpo: la vida ya no tiñe la malla, se ve en la barra.
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.55, 0.22, 0.22)
	malla.material_override = material

	crear_barra()
	actualizar_barra()

func _physics_process(delta: float) -> void:
	# Gravedad, para que se apoye en el suelo como el jugador.
	if not is_on_floor():
		velocity.y -= gravedad * delta

	# Localiza al jugador por su grupo si todavía no lo tiene.
	if jugador == null:
		jugador = get_tree().get_first_node_in_group("jugador")

	# Persecución: camina hacia el jugador mientras esté fuera del alcance de golpe.
	var distancia := 9999.0
	if jugador != null:
		var hacia := jugador.global_position - global_position
		hacia.y = 0.0
		distancia = hacia.length()
		if distancia > alcance_ataque and distancia > 0.01:
			var direccion := hacia / distancia
			velocity.x = direccion.x * velocidad_enemigo
			velocity.z = direccion.z * velocidad_enemigo
			# Gira la malla para mirar hacia donde camina (el frente es -Z).
			var giro_objetivo := atan2(-direccion.x, -direccion.z)
			malla.rotation.y = lerp_angle(malla.rotation.y, giro_objetivo, min(velocidad_giro * delta, 1.0))
		else:
			# Ya está en rango: se detiene para golpear.
			velocity.x = 0.0
			velocity.z = 0.0
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	move_and_slide()

	# La barra mira siempre a la cámara, girando solo sobre el eje vertical.
	orientar_barra()

	# Ataque de prueba por distancia.
	tiempo_ataque = max(tiempo_ataque - delta, 0.0)
	if atacar_al_jugador and jugador != null and tiempo_ataque == 0.0 and distancia <= alcance_ataque:
		tiempo_ataque = tiempo_entre_ataques
		if jugador.has_method("recibir_dano"):
			# Se pasa el atacante para que un parry perfecto pueda devolverle el daño.
			jugador.recibir_dano(dano_ataque, self)

## Construye la barra por código: un fondo oscuro y un relleno rojo delante.
func crear_barra() -> void:
	barra = Node3D.new()
	barra.position = Vector3(0, altura_barra, 0)
	add_child(barra)

	# Fondo: cuadro oscuro un poco más grande que el relleno.
	var fondo := MeshInstance3D.new()
	var cuadro_fondo := QuadMesh.new()
	cuadro_fondo.size = Vector2(ancho_barra, alto_barra)
	fondo.mesh = cuadro_fondo
	fondo.material_override = _material_barra(color_fondo)
	fondo.position = Vector3(0, 0, 0.001)
	barra.add_child(fondo)

	# Relleno: la parte roja que baja con el daño.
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
	# Con el cuadro centrado, se desplaza para que el borde izquierdo no se mueva.
	relleno.position.x = -(ancho_barra * (1.0 - proporcion)) * 0.5

## El jugador llama a esta función cuando su golpe alcanza al enemigo.
func recibir_dano(cantidad: float) -> void:
	vida = max(vida - cantidad, 0.0)
	actualizar_barra()
	if vida <= 0.0:
		queue_free()
