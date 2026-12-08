class_name SpawnPoint
extends Marker2D
## Ponto onde o jogador aparece ao chegar nesta cena por uma transição.
## Coloque um SpawnPoint em cada entrada do mapa e dê a cada um um spawn_id único.

const GROUP := "SpawnPoint"

## Identificador usado por SceneManager.change_scene(path, spawn_id)
@export var spawn_id: String = ""

## Direção para a qual o jogador fica virado ao aparecer
@export_enum("down", "up", "left", "right", "up_left", "up_right", "down_left", "down_right") var facing: String = "down"

func _enter_tree() -> void:
	# Em _enter_tree para que todos os spawns da cena já estejam registrados
	# quando o Player rodar o _ready.
	add_to_group(GROUP)
