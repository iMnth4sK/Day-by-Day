extends Area2D
## Portal: leva o jogador a outra cena usando o SceneManager (fade + spawn + save da cena).

# Caminho da cena para onde o player vai ao tocar no portal
@export_file("*.tscn") var cena_destino: String = "res://Scenes/Comodos/quarto_amigo.tscn"

## Id do SpawnPoint na cena de destino. Vazio = o jogador aparece onde está no editor
## (comportamento anterior).
@export var spawn_id_destino: String = ""

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		print("Portal ativado -> ", cena_destino, " (spawn: '", spawn_id_destino, "')")
		SceneManager.change_scene(cena_destino, spawn_id_destino)
