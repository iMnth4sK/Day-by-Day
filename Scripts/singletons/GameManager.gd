extends Node

# Cena inicial padrão de um jogo novo (e fallback para saves sem cena válida)
const START_SCENE := "res://Scenes/Comodos/Quarto.tscn"
# Grupo único do jogador (o mesmo definido em player.tscn e no project.godot)
const PLAYER_GROUP := "Player"

## Emitido quando o perfil de vida do save atual muda (id de LifeProfiles)
signal life_profile_changed(id: String)

var settings = {
	"autosave": true,
	"master_volume": 1.0,
	"music_volume": 1.0
}

# -- CONFIGURAÇÃO DE AUTOSAVE --
var autosave_timer : Timer
var auto_save_enabled := true 

# --- CONTROLE DE SLOT ---
var current_slot := 1
var game_ready := false

# --- DATABASE ---
var database = {}

func _ready():
	reset_data()
	setup_autosave_timer()
	load_settings()
	
func setup_autosave_timer():
	autosave_timer = Timer.new()
	autosave_timer.wait_time = 300
	autosave_timer.one_shot = false
	autosave_timer.autostart = false
	autosave_timer.connect("timeout", _on_autosave_timeout)
	add_child(autosave_timer)
	
func _on_autosave_timeout():
	if not game_ready or not auto_save_enabled: 
		return
	
	# --- NOVA TRAVA: Evita salvar em telas indesejadas ---
	var cena_atual = get_tree().current_scene
	if cena_atual != null:
		var telas_proibidas = ["MainMenu", "TelaResumo"]
		if cena_atual.name in telas_proibidas:
			print("Auto-save pulado: Jogador está na tela ", cena_atual.name)
			return
	# -----------------------------------------------------
	
	# Autosave com ícone sincronizado
	Interface.play_autosave()
	save_game(true) # Passamos true para indicar que é autosave
	print("Auto-save periódico realizado!")

func get_save_path():
	return "user://save_%d.dat" % current_slot

func get_default_data():
	return {
		"save_version": 1,
		"player_name": "Novo Jogador",
		"itens_coletados": 0,
		"npc_conversa_concluida": false,
		"posicao_player": Vector2.ZERO,
		"cena_atual": START_SCENE,
		"perfil_vida": LifeProfiles.NONE, # ainda não escolhido (ver LifeProfiles)
		"time": {
			"day": 1,
			"year": 1,
			"age": 6,
			"life_stage": "child"
		}
	}

func reset_data():
	database = get_default_data()

# --- PERFIL DE VIDA ---
# Id do perfil de vida do save atual ("" = ainda não definido)
func get_life_profile() -> String:
	return str(database.get("perfil_vida", LifeProfiles.NONE))

# Define o perfil de vida do save atual (aceita "" para limpar)
func set_life_profile(id: String) -> void:
	if id != LifeProfiles.NONE and not LifeProfiles.is_valid(id):
		push_warning("Perfil de vida inválido: '%s'" % id)
		return
	database["perfil_vida"] = id
	life_profile_changed.emit(id)
	
func merge_save_data(defaults: Dictionary, loaded: Dictionary):
	for key in defaults.keys():
		if not loaded.has(key):
			loaded[key] = defaults[key]
		elif defaults[key] is Dictionary:
			merge_save_data(defaults[key], loaded[key])
	return loaded

# =========================
# SAVE (Ajustado para funcionar Manual e Auto)
# =========================
func save_game(is_autosave: bool = false):
	if not game_ready:
		return
	
	# Se for autosave e a opção estiver desligada, cancela
	if is_autosave and not auto_save_enabled:
		return

	# 1️⃣ Pega dados do player
	var player = get_tree().get_first_node_in_group(PLAYER_GROUP)
	if player:
		player.save_player_data()
		# Com o jogador em cena, a cena atual é a cena do save (qualquer mapa).
		# Sem jogador (tela de resumo, menus) a cena salva não é sobrescrita.
		var cena = get_tree().current_scene
		if cena != null and cena.scene_file_path != "":
			database["cena_atual"] = cena.scene_file_path

	# 2️⃣ Pega dados do tempo
	database["time"] = GameTime.get_save_data()

	# 3️⃣ Escreve no disco
	var file = FileAccess.open(get_save_path(), FileAccess.WRITE)
	if file:
		file.store_var(database)
		file.close()
		print("SAVE OK - SLOT:", current_slot)

# =========================
# LOAD
# =========================
func load_game():
	var path = get_save_path()
	if not FileAccess.file_exists(path):
		reset_data()
		save_game()
		return

	var file = FileAccess.open(path, FileAccess.READ)
	if file:
		var data = file.get_var()
		file.close()
		if data is Dictionary:
			database = merge_save_data(get_default_data(), data)
			GameTime.load_from_save()
			print("SAVE SLOT", current_slot, "CARREGADO!")

func delete_save(slot: int):
	var path = "user://save_%d.dat" % slot
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

# Chamada para botões de Menu
func force_save():
	Interface.play_autosave()
	save_game(false) # false indica que NÃO é autosave, ignora a trava

func stop_autosave():
	if autosave_timer:
		autosave_timer.stop()

func start_autosave():
	if autosave_timer:
		autosave_timer.start()

# --- SETTINGS ---
func save_settings():
	var file = FileAccess.open("user://settings.dat", FileAccess.WRITE)
	if file:
		file.store_var(settings)
		file.close()

func load_settings():
	if not FileAccess.file_exists("user://settings.dat"):
		save_settings()
		return
		
	var file = FileAccess.open("user://settings.dat", FileAccess.READ)
	if file:
		var loaded = file.get_var()
		file.close()
		# Mescla sobre os padrões: arquivos antigos sem alguma chave não quebram nada
		if loaded is Dictionary:
			for key in loaded.keys():
				settings[key] = loaded[key]

	auto_save_enabled = settings.get("autosave", true)

	# Aplica volumes salvos (geral -> bus Master, música -> bus Musica)
	apply_bus_volume("Master", settings.get("master_volume", 1.0))
	apply_bus_volume("Musica", settings.get("music_volume", 1.0))

# Aplica um volume linear (0.0 a 1.0) a um bus de áudio
func apply_bus_volume(bus_name: String, linear_volume: float) -> void:
	var bus_idx = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(maxf(linear_volume, 0.0001)))
	AudioServer.set_bus_mute(bus_idx, linear_volume < 0.01)
