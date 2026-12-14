extends SceneTree
## Guarda una captura del nivel con dos portales colocados.
##   Godot --headless --path . -s res://pruebas/captura.gd
## Resultado: pruebas/capturas/nivel.png

var mundo: Node2D
var fotogramas := 0


func _initialize() -> void:
	mundo = load("res://escenas/World.tscn").instantiate()
	root.add_child(mundo)


func _process(_delta: float) -> bool:
	fotogramas += 1
	if fotogramas == 3:
		var jugador: CharacterBody2D = mundo.get_node("Jugador")
		jugador.global_position = Vector2(200, 120)
		mundo.colocar_portal("naranja", Vector2(352, 120), Vector2.LEFT)
		mundo.colocar_portal("azul", Vector2(328, 176), Vector2.UP)
		return false
	if fotogramas == 30:
		var imagen := root.get_texture().get_image()
		DirAccess.make_dir_recursive_absolute("res://pruebas/capturas")
		imagen.save_png("res://pruebas/capturas/nivel.png")
		print("captura guardada")
		quit(0)
		return true
	return false
