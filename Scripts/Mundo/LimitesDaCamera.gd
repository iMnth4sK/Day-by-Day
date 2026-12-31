extends Node
## Limita a câmera do jogador à área do mapa (em coordenadas do mundo).
## Adicione um nó com este script à cena e ajuste `area` no Inspector.

@export var area: Rect2 = Rect2(0, 0, 640, 360)

func _ready() -> void:
	# O Player ajusta a câmera por conta própria no _ready; espera ele terminar.
	await get_tree().process_frame
	var jogador := get_tree().get_first_node_in_group("Player")
	if jogador == null:
		return
	var camera := jogador.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	camera.limit_left = int(area.position.x)
	camera.limit_top = int(area.position.y)
	camera.limit_right = int(area.end.x)
	camera.limit_bottom = int(area.end.y)
	camera.reset_smoothing()
