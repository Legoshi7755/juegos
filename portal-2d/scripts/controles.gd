extends Node
## Autoload: registra las acciones de input del prototipo.
## Se hace en código (no en el Input Map del editor) para que queden documentadas aquí.

func _ready() -> void:
	_registrar_teclas("izquierda", [KEY_A, KEY_LEFT])
	_registrar_teclas("derecha", [KEY_D, KEY_RIGHT])
	_registrar_teclas("saltar", [KEY_SPACE, KEY_W, KEY_UP])
	_registrar_teclas("reiniciar", [KEY_R])
	_registrar_raton("disparo_naranja", MOUSE_BUTTON_LEFT)
	_registrar_raton("disparo_azul", MOUSE_BUTTON_RIGHT)


func _registrar_teclas(accion: String, teclas: Array) -> void:
	if not InputMap.has_action(accion):
		InputMap.add_action(accion)
	for tecla in teclas:
		var evento := InputEventKey.new()
		evento.physical_keycode = tecla
		InputMap.action_add_event(accion, evento)


func _registrar_raton(accion: String, boton: MouseButton) -> void:
	if not InputMap.has_action(accion):
		InputMap.add_action(accion)
	var evento := InputEventMouseButton.new()
	evento.button_index = boton
	InputMap.action_add_event(accion, evento)
