extends Control

@onready var input_name = $LineEdit
@onready var transition = $Transition

func _ready() -> void:
	await transition.fade_in()


func _on_button_pressed():

	var player_name = input_name.text.strip_edges()
	if player_name.is_empty():
		player_name = "Novo Jogador"

	# SALVA O NOME NO DATABASE
	GameManager.database["player_name"] = player_name

	# ESCREVE O SAVE NO DISCO
	# save_game() ignora chamadas com game_ready falso; aqui o jogo novo precisa
	# criar o arquivo do slot de imediato (o Loading volta a controlar o flag).
	GameManager.game_ready = true
	GameManager.save_game()
	GameManager.game_ready = false

	await transition.fade_out()

	get_tree().change_scene_to_file("res://Scenes/Main Menu/Loading.tscn")

const MAX_NAME_LENGTH = 12
#maximo de letras = 12

func _on_line_edit_text_changed(new_text: String) -> void:
	if new_text.length() > MAX_NAME_LENGTH:
		$LineEdit.text = new_text.left(MAX_NAME_LENGTH)
		$LineEdit.caret_column = MAX_NAME_LENGTH
