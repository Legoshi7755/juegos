extends Area2D
## Portal fijo. Actúa como sistema de referencia: al entrar, el cuerpo sale
## por el otro portal conservando la velocidad, rotada según las normales.

## Normal de salida del portal (apunta hacia la sala).
@export var direction: Vector2 = Vector2.RIGHT
## Portal con el que está enlazado.
@export var other_portal: Node2D
## "naranja" o "azul".
@export_enum("naranja", "azul") var color: String = "naranja"

const DISTANCIA_SALIDA := 20.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	sprite.sprite_frames = _crear_frames()
	sprite.play("default")


## Orienta el portal sobre la superficie: el eje +Y local es la normal.
func orientar(normal: Vector2) -> void:
	direction = normal
	rotation = normal.angle() - PI / 2.0


func _on_body_entered(body) -> void:
	if body.has_meta("just_teleported"):
		return
	if other_portal == null or not is_instance_valid(other_portal):
		return

	var angle_in := direction.angle()
	var angle_out: float = other_portal.direction.angle()
	var rotacion := angle_out - angle_in + PI

	# Lo que entra por un lado sale por el lado del otro portal (flip de 180°).
	body.velocity = body.velocity.rotated(rotacion)
	body.global_position = other_portal.global_position + other_portal.direction * DISTANCIA_SALIDA

	body.set_meta("just_teleported", true)
	other_portal.efecto_salida()
	await get_tree().create_timer(0.1).timeout
	if is_instance_valid(body):
		body.remove_meta("just_teleported")


## Partículas y sonido en la salida (paso 4: pulido).
func efecto_salida() -> void:
	var particulas := CPUParticles2D.new()
	get_parent().add_child(particulas)
	particulas.global_position = global_position
	particulas.one_shot = true
	particulas.explosiveness = 1.0
	particulas.amount = 18
	particulas.lifetime = 0.45
	particulas.spread = 180.0
	particulas.gravity = Vector2.ZERO
	particulas.initial_velocity_min = 40.0
	particulas.initial_velocity_max = 90.0
	particulas.scale_amount_min = 1.0
	particulas.scale_amount_max = 2.0
	particulas.color = _color_godot()
	particulas.emitting = true
	particulas.finished.connect(particulas.queue_free)

	var sonido := AudioStreamPlayer.new()
	sonido.stream = load("res://audio/coin.wav")
	add_child(sonido)
	sonido.play()
	sonido.finished.connect(sonido.queue_free)


func _color_godot() -> Color:
	return Color(1.0, 0.55, 0.0) if color == "naranja" else Color(0.0, 0.5, 1.0)


func _crear_frames() -> SpriteFrames:
	var f := SpriteFrames.new()
	f.remove_animation("default")
	f.add_animation("default")
	f.set_animation_speed("default", 8.0)
	f.set_animation_loop("default", true)
	for n in range(4):
		f.add_frame("default", load("res://arte/portales/%s_%d.png" % [color, n]))
	return f
