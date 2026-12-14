extends SceneTree
## Prueba headless de la mecánica de portales. Ejecutar desde la raíz del proyecto:
##   Godot --headless --path . -s res://pruebas/prueba_teletransporte.gd
##
## [1] Fórmula exacta: portal naranja en una pared (normal izquierda) y azul en el suelo
##     (normal arriba). Un cuerpo que entra yendo a 200 px/s a la derecha debe salir
##     yendo hacia arriba a 200 px/s, desde el portal azul.
## [2] Física real: el jugador camina hacia el portal naranja y debe aparecer cerca del azul
##     subiendo.
## [3] Disparo: desde el jugador, un RayCast hacia el techo (portalable) crea un portal azul
##     con normal hacia abajo.

var mundo: Node2D
var jugador: CharacterBody2D
var fotogramas := 0
var fase := 0
var fallo := false


func _initialize() -> void:
	mundo = load("res://escenas/World.tscn").instantiate()
	root.add_child(mundo)


func _process(_delta: float) -> bool:
	fotogramas += 1

	if fase == 0 and fotogramas == 2:
		jugador = mundo.get_node("Jugador")
		jugador.global_position = Vector2(330, 120)
		jugador.velocity = Vector2.ZERO
		mundo.colocar_portal("naranja", Vector2(352, 120), Vector2.LEFT)
		mundo.colocar_portal("azul", Vector2(328, 176), Vector2.UP)
		var naranja: Area2D = mundo.portales["naranja"]
		var azul: Area2D = mundo.portales["azul"]
		var enlazados: bool = naranja.other_portal == azul and azul.other_portal == naranja
		print("[1] portales enlazados: ", enlazados)
		fallo = fallo or not enlazados

		# [1] Fórmula exacta con un cuerpo de prueba fuera del mundo
		var cuerpo := CharacterBody2D.new()
		mundo.add_child(cuerpo)
		cuerpo.velocity = Vector2(200, 0)
		naranja._on_body_entered(cuerpo)
		var exacta: bool = (cuerpo.velocity - Vector2(0, -200)).length() < 0.5 \
			and (cuerpo.global_position - (azul.global_position + Vector2.UP * 20.0)).length() < 0.5
		print("[1] velocidad=", cuerpo.velocity, " pos=", cuerpo.global_position, " -> ", "OK" if exacta else "FALLO")
		fallo = fallo or not exacta
		cuerpo.queue_free()

		# [2] Física real: el jugador se lanza contra el portal naranja
		if jugador.has_meta("just_teleported"):
			jugador.remove_meta("just_teleported")
		jugador.global_position = Vector2(330, 120)
		jugador.velocity = Vector2(200, 0)
		fase = 1
		fotogramas = 0
		return false

	if fase == 1 and jugador.has_meta("just_teleported"):
		var cerca: bool = jugador.global_position.distance_to(Vector2(328, 156)) < 24.0
		var sube: bool = jugador.velocity.y < 0.0
		print("[2] salida fisica -> pos=", jugador.global_position, " vel=", jugador.velocity, " -> ",
			"OK" if cerca and sube else "FALLO")
		fallo = fallo or not (cerca and sube)
		fase = 2
		fotogramas = 0
		jugador.global_position = Vector2(100, 30)
		jugador.velocity = Vector2.ZERO
		jugador.mira.target_position = Vector2(0, -100)
		return false

	if fase == 1 and fotogramas > 300:
		print("[2] FALLO: el jugador nunca fue teletransportado")
		fallo = true
		quit(1)
		return true

	# [3] Disparo hacia el techo desde (100, 30)
	if fase == 2 and fotogramas == 5:
		jugador.disparar("azul")
		return false

	if fase == 2 and fotogramas > 60:
		var portal = mundo.portales.get("azul")
		var ok: bool = portal != null and is_instance_valid(portal) and (portal.direction - Vector2.DOWN).length() < 0.01
		print("[3] disparo al techo -> portal azul con normal abajo: ", "OK" if ok else "FALLO")
		fallo = fallo or not ok
		quit(1 if fallo else 0)
		return true

	return false
