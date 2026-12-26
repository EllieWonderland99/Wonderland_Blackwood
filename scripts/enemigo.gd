extends CharacterBody3D
## Enemigo de prueba. Fase 2 de WONDERLAND.
## Un cubo que por ahora solo recibe daño y muere. Se le llama desde el ataque del jugador.

@export var vida_maxima: float = 100.0
@export var gravedad: float = 20.0

@onready var malla: MeshInstance3D = $MeshInstance3D

## Vida actual. Empieza llena.
var vida: float = 0.0
## Material propio para poder cambiar el color según el daño recibido.
var material: StandardMaterial3D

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
