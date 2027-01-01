extends CharacterBody3D
## Enemigo con IA. Fase 3 de WONDERLAND.
## Estados: PATRULLA cuando no ve al jugador, PERSECUCION cuando lo ve, ATACAR al llegar a su
## alcance, BUSCAR cuando lo pierde de vista (por ejemplo detrás de una pared) y REGRESO para
## volver a su punto inicial si no lo vuelve a ver. La vida se muestra en una barra roja sobre
## la cabeza. La visión comprueba paredes: si hay algo en medio, no te ve.

## Estados posibles del enemigo.
enum Estado { PATRULLA, PERSECUCION, ATACAR, BUSCAR, REGRESO }

@export var vida_maxima: float = 100.0
@export var gravedad: float = 20.0

## Movimiento: velocidad al patrullar y al perseguir. La de perseguir es menor que la del
## jugador (4), así se le puede escapar, pero el de patrulla es más lenta y tranquila.
@export var velocidad_patrulla: float = 1.2
@export var velocidad_persecucion: float = 2.5
## Rapidez con la que gira para mirar hacia donde camina.
@export var velocidad_giro: float = 10.0

## Visión: a esta distancia puede verte, y solo si no hay una pared de por medio.
@export var rango_deteccion: float = 12.0
## Cuántos segundos busca en el último sitio donde te vio antes de rendirse y volver.
@export var tiempo_busqueda: float = 3.0

## Ataque: distancia a la que se detiene a golpear, daño y tiempo entre golpes.
@export var alcance_ataque: float = 2.0
@export var dano_ataque: float = 15.0
@export var tiempo_entre_ataques: float = 1.5

## Aviso antes del golpe: segundos que el enemigo se queda brillando en naranja antes de
## que el golpe salga. Es el tiempo que hay para esquivar o hacer parry.
@export var tiempo_aviso: float = 0.6
## Color del cuerpo mientras avisa el golpe, y color normal del cuerpo.
@export var color_aviso: Color = Color(1.0, 0.62, 0.15)
@export var color_cuerpo: Color = Color(0.55, 0.22, 0.22)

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
## Si está en pleno aviso antes de golpear.
var avisando: bool = false
## Segundos que le quedan al aviso antes de que salga el golpe.
var tiempo_aviso_restante: float = 0.0
## Material del cuerpo, para cambiar su color durante el aviso.
var material_cuerpo: StandardMaterial3D = null
## Referencia al jugador, buscada por su grupo.
var jugador: Node3D = null
## Posiciones de los puntos de patrulla, copiadas al arrancar.
var puntos_patrulla: Array[Vector3] = []
## Índice del punto de patrulla al que va ahora.
var indice_patrulla: int = 0
## Lugar donde apareció el enemigo: a él vuelve si te pierde de vista del todo.
var posicion_inicial: Vector3 = Vector3.ZERO
## Último sitio donde vio al jugador, al que va a buscar cuando lo pierde.
var ultima_posicion_vista: Vector3 = Vector3.ZERO
## Segundos de búsqueda que le quedan antes de volver a su sitio.
var tiempo_busqueda_restante: float = 0.0

func _ready() -> void:
	vida = vida_maxima
	posicion_inicial = global_position
	# Se apunta al grupo para que el jugador pueda encontrarlo al arrancar y mirarlo.
	add_to_group("enemigo")
	# Color fijo del cuerpo: la vida ya no tiñe la malla, se ve en la barra.
	material_cuerpo = StandardMaterial3D.new()
	material_cuerpo.albedo_color = color_cuerpo
	malla.material_override = material_cuerpo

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

	# ¿Puede ver al jugador? Hace falta estar dentro del rango y que no haya pared en medio.
	var ve_al_jugador := false
	if jugador != null and distancia <= rango_deteccion:
		ve_al_jugador = _tiene_linea_de_vision()
	if ve_al_jugador:
		# Mientras lo ve, apunta el último sitio donde lo vio.
		ultima_posicion_vista = jugador.global_position

	# Decide el estado.
	if ve_al_jugador:
		if distancia <= alcance_ataque:
			estado = Estado.ATACAR
		else:
			estado = Estado.PERSECUCION
	elif estado == Estado.PERSECUCION or estado == Estado.ATACAR:
		# Acaba de perderlo de vista: se pone a buscarlo en el último sitio donde lo vio.
		estado = Estado.BUSCAR
		tiempo_busqueda_restante = tiempo_busqueda
	elif estado == Estado.BUSCAR:
		tiempo_busqueda_restante -= delta
		if tiempo_busqueda_restante <= 0.0:
			# Se cansó de buscar: vuelve a su punto inicial porque lo perdió de vista.
			estado = Estado.REGRESO
			indice_patrulla = 0

	# Actúa según el estado.
	match estado:
		Estado.ATACAR:
			velocity.x = 0.0
			velocity.z = 0.0
			if jugador != null:
				mirar_hacia(jugador.global_position, delta)
		Estado.PERSECUCION:
			if jugador != null:
				caminar_hacia(jugador.global_position, velocidad_persecucion, delta)
		Estado.BUSCAR:
			buscar(delta)
		Estado.REGRESO:
			volver_a_casa(delta)
		Estado.PATRULLA:
			patrullar(delta)

	move_and_slide()

	# La barra mira siempre a la cámara.
	orientar_barra()

	# Ataque con aviso: el enemigo se ilumina un momento antes de golpear, para que el golpe
	# se pueda leer y esquivar o hacer parry. Si te alejas o te pierde de vista, el aviso se
	# cancela y no hay golpe.
	tiempo_ataque = max(tiempo_ataque - delta, 0.0)
	if avisando and estado != Estado.ATACAR:
		cancelar_aviso()
	if estado == Estado.ATACAR and jugador != null and tiempo_ataque == 0.0:
		if not avisando:
			# Empieza el aviso: se queda quieto, te mira y se pone naranja.
			avisando = true
			tiempo_aviso_restante = tiempo_aviso
			material_cuerpo.albedo_color = color_aviso
		else:
			tiempo_aviso_restante -= delta
			if tiempo_aviso_restante <= 0.0:
				# Se acabó el aviso: sale el golpe y empieza la espera entre golpes.
				cancelar_aviso()
				tiempo_ataque = tiempo_entre_ataques
				if jugador.has_method("recibir_dano"):
					# Se pasa el atacante para que un parry perfecto pueda devolverle el daño.
					jugador.recibir_dano(dano_ataque, self)

## Comprueba con un rayo si hay visión directa al jugador (sin paredes de por medio).
func _tiene_linea_de_vision() -> bool:
	if jugador == null:
		return false
	var desde := global_position + Vector3(0, 1.5, 0)
	var hasta := jugador.global_position + Vector3(0, 1.2, 0)
	var espacio := get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta)
	consulta.exclude = [self]
	var resultado := espacio.intersect_ray(consulta)
	if resultado.is_empty():
		# El rayo llegó sin chocar con nada: hay visión directa.
		return true
	# Si lo primero que golpea es el jugador, lo ve; si es una pared, no.
	return resultado.collider == jugador

## Va al último sitio donde vio al jugador y, al llegar, mira alrededor mientras busca.
func buscar(delta: float) -> void:
	var hacia := ultima_posicion_vista - global_position
	hacia.y = 0.0
	if hacia.length() > 0.4:
		caminar_hacia(ultima_posicion_vista, velocidad_persecucion, delta)
	else:
		# Ya está en el sitio: se queda quieto y gira despacio buscando con la mirada.
		velocity.x = 0.0
		velocity.z = 0.0
		malla.rotation.y += 1.5 * delta

## Vuelve a su punto inicial; al llegar, reanuda la patrulla.
func volver_a_casa(delta: float) -> void:
	var hacia := posicion_inicial - global_position
	hacia.y = 0.0
	if hacia.length() < 0.4:
		estado = Estado.PATRULLA
		velocity.x = 0.0
		velocity.z = 0.0
	else:
		caminar_hacia(posicion_inicial, velocidad_patrulla, delta)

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

## Cancela el aviso en curso y devuelve el color normal del cuerpo, sin golpear.
func cancelar_aviso() -> void:
	avisando = false
	tiempo_aviso_restante = 0.0
	if material_cuerpo != null:
		material_cuerpo.albedo_color = color_cuerpo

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
	fondo.position = Vector3(0, 0, -0.001)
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
