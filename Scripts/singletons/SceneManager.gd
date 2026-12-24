extends Node
## SceneManager (autoload)
## Troca de cenas com fade, pontos de spawn e persistência de cena/posição.
##
## Uso típico (porta, portal, evento...):
##     SceneManager.change_scene("res://Scenes/Comodos/quarto_amigo.tscn", "porta_da_frente")
##
## Na cena de destino, um SpawnPoint com spawn_id = "porta_da_frente" define onde o
## jogador aparece. Sem spawn_id, o jogador fica onde está no editor (comportamento antigo).

signal scene_change_started(path: String)
signal scene_change_finished(path: String)

const FADE_LAYER := 90 # abaixo do ícone de save manual (layer 100), acima do HUD

## Id do spawn pedido pela última transição. Consumido pelo Player ao nascer.
var pending_spawn_id: String = ""
## Verdadeiro durante toda a transição (o Player usa isso para não andar no fade).
var is_changing := false

var _fade_rect: ColorRect

func _ready() -> void:
	# Precisa continuar rodando mesmo com o jogo pausado (calendário, menus)
	process_mode = Node.PROCESS_MODE_ALWAYS

	var layer := CanvasLayer.new()
	layer.layer = FADE_LAYER
	add_child(layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color.BLACK
	_fade_rect.modulate.a = 0.0
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade_rect)
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

## Troca para outra cena com fade. spawn_id (opcional) escolhe o SpawnPoint de destino.
## persist = true (padrão): a cena nova vira a "cena_atual" do save e a posição salva é
## zerada. Use persist = false para telas que não são mapas (ex.: resumo do sono) ou
## quando o destino é um mapa cuja cena e posição já estão salvas (ex.: acordar na cama).
func change_scene(path: String, spawn_id: String = "", fade_time: float = 0.35, persist: bool = true) -> void:
	if is_changing:
		return
	if not ResourceLoader.exists(path):
		push_error("SceneManager: a cena '%s' não existe." % path)
		return

	is_changing = true
	scene_change_started.emit(path)

	# Bloqueia cliques durante a transição e escurece a tela
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	await _fade_to(1.0, fade_time)

	pending_spawn_id = spawn_id

	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("SceneManager: falha ao trocar para '%s' (erro %d)." % [path, err])
		pending_spawn_id = ""
		await _fade_to(0.0, fade_time)
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		is_changing = false
		return

	# Persistência: o save sempre sabe em qual cena o jogador está.
	# A posição antiga não vale mais na cena nova; o spawn (ou o editor) decide.
	if persist:
		GameManager.database["cena_atual"] = path
		GameManager.database["posicao_player"] = Vector2.ZERO

	# A troca efetiva acontece no fim do frame: espera a cena nova ficar pronta
	# (o Player consome o spawn pendente no próprio _ready).
	await get_tree().process_frame
	await get_tree().process_frame
	pending_spawn_id = ""

	await _fade_to(0.0, fade_time)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_changing = false
	scene_change_finished.emit(path)

## Chamado pelo Player no _ready. Se há um spawn pendente, posiciona o jogador nele
## e devolve true. Se não houver (ou o id não existir na cena), devolve false.
func resolve_spawn(player: Node2D) -> bool:
	if pending_spawn_id == "":
		return false

	for sp in get_tree().get_nodes_in_group(SpawnPoint.GROUP):
		if sp.spawn_id == pending_spawn_id:
			player.global_position = sp.global_position
			if "last_direction" in player:
				player.last_direction = sp.facing
			pending_spawn_id = ""
			return true

	push_warning("SceneManager: spawn '%s' não encontrado na cena atual." % pending_spawn_id)
	pending_spawn_id = ""
	return false

func _fade_to(alpha: float, time: float) -> void:
	if time <= 0.0:
		_fade_rect.modulate.a = alpha
		return
	var tween := create_tween()
	tween.tween_property(_fade_rect, "modulate:a", alpha, time)
	await tween.finished
