extends Node2D
## Mundo de prueba: construye el nivel desde un mapa de texto y coloca portales.
##
## Leyenda del mapa:
##   #  piedra (no portalable)     P  superficie portalable
##   S  punto de aparición          .  aire

const TAM := 16

const MAPA := [
	"PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP",
	"#..............................P",
	"#..............................P",
	"#..............................P",
	"#.............PPPPP............P",
	"#..............................P",
	"#.....#####....................P",
	"#.....#####...........P........P",
	"#.....................P........P",
	"#.....................P........P",
	"#.S...................P........P",
	"####################PPPPPP#####P",
	"################################",
]

@onready var suelo: TileMapLayer = $Suelo
@onready var portalable: TileMapLayer = $Portalable
@onready var jugador: CharacterBody2D = $Jugador

var portales: Dictionary = {}          # color -> Portal
var posicion_inicial := Vector2.ZERO


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#1b1d2a"))
	_construir_nivel()
	_ajustar_camara()
	_crear_interfaz()
	jugador.global_position = posicion_inicial


func _physics_process(_delta: float) -> void:
	# Cayó fuera del nivel: vuelve al punto de aparición
	if jugador.global_position.y > MAPA.size() * TAM + 64:
		_reiniciar()
	if Input.is_action_just_pressed("reiniciar"):
		_reiniciar()


func _construir_nivel() -> void:
	for fila in range(MAPA.size()):
		var texto: String = MAPA[fila]
		for columna in range(texto.length()):
			var celda := Vector2i(columna, fila)
			match texto[columna]:
				"#":
					suelo.set_cell(celda, 0, Vector2i(0, 0))
				"P":
					portalable.set_cell(celda, 0, Vector2i(1, 0))
				"S":
					posicion_inicial = Vector2(columna * TAM + TAM / 2.0, fila * TAM + TAM / 2.0)


func _ajustar_camara() -> void:
	var camara: Camera2D = jugador.get_node("Camara")
	camara.limit_left = 0
	camara.limit_top = 0
	camara.limit_right = MAPA[0].length() * TAM
	camara.limit_bottom = MAPA.size() * TAM


## Llamado por PortalProjectile al impactar una superficie portalable.
func colocar_portal(color: String, punto: Vector2, normal: Vector2) -> void:
	var opuesto := "azul" if color == "naranja" else "naranja"

	# Reemplaza el portal del mismo color
	if portales.has(color):
		var viejo: Node = portales[color]
		if is_instance_valid(viejo):
			viejo.queue_free()
	if portales.has(opuesto) and is_instance_valid(portales[opuesto]):
		portales[opuesto].other_portal = null

	var escena: PackedScene = load("res://escenas/Portal.tscn")
	var portal: Area2D = escena.instantiate()
	portal.color = color
	portal.global_position = punto
	add_child(portal)
	portal.orientar(normal)
	portales[color] = portal

	# Referencia cruzada si el otro portal ya existe
	if portales.has(opuesto) and is_instance_valid(portales[opuesto]):
		portal.other_portal = portales[opuesto]
		portales[opuesto].other_portal = portal

	var sonido := AudioStreamPlayer.new()
	sonido.stream = load("res://audio/power_up.wav")
	add_child(sonido)
	sonido.play()
	sonido.finished.connect(sonido.queue_free)


func _reiniciar() -> void:
	for portal in portales.values():
		if is_instance_valid(portal):
			portal.queue_free()
	portales.clear()
	jugador.global_position = posicion_inicial
	jugador.velocity = Vector2.ZERO


func _crear_interfaz() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	var etiqueta := Label.new()
	etiqueta.text = "Clic izq: portal naranja   Clic der: portal azul\nA/D mover   Espacio saltar   R reiniciar"
	etiqueta.position = Vector2(4, 4)
	etiqueta.add_theme_font_override("font", load("res://fuentes/PixelOperator8.ttf"))
	etiqueta.add_theme_font_size_override("font_size", 8)
	capa.add_child(etiqueta)
