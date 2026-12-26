extends CharacterBody3D
## Enemigo de prueba. Fase 2 de WONDERLAND.
## Recibe daño del ataque del jugador y, para poder probar la guardia y el parry,
## tiene un ataque sencillo por distancia que golpea al jugador cuando está cerca.
## La IA de verdad (patrulla, detección, telegrafiado) llega en la fase 3.

@export var vida_maxima: float = 100.0
@export var gravedad: float = 20.0

## Ataque de prueba: se puede apagar desde el Inspector desmarcando esta casilla.
@export var atacar_al_jugador: bool = true
## Distancia a la que el enemigo alcanza al jugador con su golpe.
@export var alcance_ataque: float = 2.0
## Daño de cada golpe del enemigo.
@export var dano_ataque: float = 15.0
## Segundos entre un golpe y el siguiente.
@export var tiempo_entre_ataques: float = 1.5

@onready var malla: MeshInstance3D = $MeshInstance3D

## Vida actual. Empieza llena.
var vida: float = 0.0
## Material propio para poder cambiar el color según el daño recibido.
var material: StandardMaterial3D
## Tiempo que falta para poder volver a atacar.
var tiempo_ataque: float = 0.0
## Referencia al jugador, buscada por su grupo.
var jugador: Node3D = null

func _ready() -> void:
	vida = vida_maxima
	# Se crea un material por código para no tener que tocar nada en el Inspector.
	material = StandardMaterial3D.new()
	malla.material_override = material
	actualizar_color()

func _physics_process(delta: float) -> void:
	# Gravedad, para que se apoye en el suelo como el jugador.
	if not is_on_floor():
		velocity.y -= gravedad * delta
	move_and_slide()

	# Ataque de prueba por distancia.
	tiempo_ataque = max(tiempo_ataque - delta, 0.0)
	if not atacar_al_jugador:
		return
	if jugador == null:
		jugador = get_tree().get_first_node_in_group("jugador")
	if jugador != null and tiempo_ataque == 0.0:
		if global_position.distance_to(jugador.global_position) <= alcance_ataque:
			tiempo_ataque = tiempo_entre_ataques
			if jugador.has_method("recibir_dano"):
				# Se pasa el atacante para que un parry perfecto pueda devolverle el daño.
				jugador.recibir_dano(dano_ataque, self)

## El jugador llama a esta función cuando su golpe alcanza al enemigo.
func recibir_dano(cantidad: float) -> void:
	vida = max(vida - cantidad, 0.0)
	actualizar_color()
	if vida <= 0.0:
		queue_free()

func actualizar_color() -> void:
	# Verde con la vida llena y rojo cuando está a punto de morir.
	# Así se ve el daño sin necesidad de una barra todavía.
	var proporcion := vida / vida_maxima
	material.albedo_color = Color(1.0 - proporcion, proporcion, 0.2)
