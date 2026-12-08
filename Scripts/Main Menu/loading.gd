extends Node

var path = GameManager.START_SCENE
var loaded = false

@onready var bar = $CanvasLayer/ProgressBar

func _ready():
	GameState.current_state = GameState.State.LOADING

	# Carrega a cena em que o jogador realmente estava (salva em "cena_atual").
	# Se o caminho salvo não existir mais, cai na cena inicial.
	var cena_salva = GameManager.database.get("cena_atual", GameManager.START_SCENE)
	path = cena_salva if ResourceLoader.exists(cena_salva) else GameManager.START_SCENE
	GameManager.game_ready = false
	GameManager.stop_autosave()
	
	var err = ResourceLoader.load_threaded_request(path)
	
	if err != OK:
		print("Erro ao iniciar carregamento:", err)

func _process(_delta):
	if loaded:
		return

	var progress = []
	var status = ResourceLoader.load_threaded_get_status(path, progress)

	# Atualiza barra
	if progress.size() > 0:
		bar.value = progress[0] * 100

	# Sucesso
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		loaded = true
		var scene = ResourceLoader.load_threaded_get(path)
		GameManager.game_ready = true
		GameManager.start_autosave()
		GameState.current_state = GameState.State.PLAYING
		get_tree().change_scene_to_packed(scene)

	# ERRO (isso evita travar infinito)
	elif status == ResourceLoader.THREAD_LOAD_FAILED:
		print("Falha ao carregar a cena!")
