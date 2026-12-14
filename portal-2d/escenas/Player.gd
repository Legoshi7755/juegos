extends CharacterBody2D
## Jugador plataformero (paso 1) y disparador de portales (paso 3).

const VELOCIDAD := 110.0        # velocidad de carrera (px/s)
const ACELERACION_SUELO := 900.0
const ACELERACION_AIRE := 500.0
const FRICCION_SUELO := 700.0
const SALTO := -300.0           # impulso de salto (negativo = arriba)
const ALCANCE_MIRA := 220.0     # distancia máxima del disparo (px)

const ESCENA_PROYECTIL := preload("res://escenas/PortalProjectile.tscn")

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var mira: RayCast2D = $Mira

var gravedad: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var mirando: float = 1.0


func _ready() -> void:
	sprite.sprite_frames = _crear_frames()
	sprite.play("idle")


func _physics_process(delta: float) -> void:
	# Gravedad estándar
	if not is_on_floor():
		velocity.y += gravedad * delta

	# Movimiento horizontal. En el aire no se frena el impulso que traen
	# los portales: solo se acelera si la velocidad es menor que la de carrera.
	var eje := Input.get_axis("izquierda", "derecha")
	if eje != 0.0:
		mirando = eje
		var objetivo := eje * VELOCIDAD
		var acelerando: bool = abs(velocity.x) < VELOCIDAD or signf(velocity.x) != eje
		if acelerando:
			var accel := ACELERACION_SUELO if is_on_floor() else ACELERACION_AIRE
			velocity.x = move_toward(velocity.x, objetivo, accel * delta)
	elif is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, FRICCION_SUELO * delta)

	# Salto
	if Input.is_action_just_pressed("saltar") and is_on_floor():
		velocity.y = SALTO
		$Sonido.stream = load("res://audio/jump.wav")
		$Sonido.play()

	move_and_slide()

	# Disparo de portales hacia el mouse
	mira.target_position = get_local_mouse_position().limit_length(ALCANCE_MIRA)
	if Input.is_action_just_pressed("disparo_naranja"):
		disparar("naranja")
	if Input.is_action_just_pressed("disparo_azul"):
		disparar("azul")

	_actualizar_animacion()


func disparar(color: String) -> void:
	mira.force_raycast_update()
	var destino: Vector2
	var normal := Vector2.ZERO
	var valido := false
	if mira.is_colliding():
		destino = mira.get_collision_point()
		normal = mira.get_collision_normal()
		var choque: Object = mira.get_collider()
		valido = choque is Node and (choque as Node).is_in_group("portalable")
	else:
		destino = to_global(mira.target_position)

	var proyectil := ESCENA_PROYECTIL.instantiate()
	get_parent().add_child(proyectil)
	proyectil.iniciar(global_position, destino, normal, color, valido)

	$Sonido.stream = load("res://audio/tap.wav")
	$Sonido.play()


func _actualizar_animacion() -> void:
	sprite.flip_h = mirando < 0.0
	if not is_on_floor():
		sprite.play("salto" if velocity.y < 0.0 else "caida")
	elif abs(velocity.x) > 10.0:
		sprite.play("correr")
	else:
		sprite.play("idle")


func _crear_frames() -> SpriteFrames:
	var f := SpriteFrames.new()
	f.remove_animation("default")
	_agregar(f, "idle", ["res://arte/jugador/idle_0.png", "res://arte/jugador/idle_1.png"], 2.0)
	_agregar(f, "correr", [
		"res://arte/jugador/correr_0.png", "res://arte/jugador/correr_1.png",
		"res://arte/jugador/correr_2.png", "res://arte/jugador/correr_3.png",
	], 10.0)
	_agregar(f, "salto", ["res://arte/jugador/salto.png"], 1.0)
	_agregar(f, "caida", ["res://arte/jugador/caida.png"], 1.0)
	return f


func _agregar(f: SpriteFrames, nombre: String, rutas: Array, fps: float) -> void:
	f.add_animation(nombre)
	f.set_animation_speed(nombre, fps)
	f.set_animation_loop(nombre, true)
	for ruta in rutas:
		f.add_frame(nombre, load(ruta))
