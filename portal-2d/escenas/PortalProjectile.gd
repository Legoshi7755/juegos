extends Node2D
## Proyectil que viaja hasta la superficie. Si impacta una pared portalable,
## le pide al mundo que coloque el portal; si no, desaparece.

const VELOCIDAD := 520.0

var destino: Vector2
var normal: Vector2
var color: String = "naranja"
var valido: bool = false


func iniciar(origen: Vector2, destino_: Vector2, normal_: Vector2, color_: String, valido_: bool) -> void:
	global_position = origen
	destino = destino_
	normal = normal_
	color = color_
	valido = valido_
	queue_redraw()


func _process(delta: float) -> void:
	var restante := destino - global_position
	var paso := VELOCIDAD * delta
	if restante.length() <= paso:
		global_position = destino
		_llegar()
	else:
		global_position += restante.normalized() * paso
	queue_redraw()


func _llegar() -> void:
	if valido and get_parent().has_method("colocar_portal"):
		get_parent().colocar_portal(color, destino, normal)
	queue_free()


func _draw() -> void:
	var c := Color(1.0, 0.55, 0.0) if color == "naranja" else Color(0.0, 0.5, 1.0)
	draw_circle(Vector2.ZERO, 3.0, c)
	draw_circle(Vector2.ZERO, 1.5, Color.WHITE)
