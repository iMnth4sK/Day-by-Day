extends Interactable
## Cama. O Interactable cuida da interação (foco, tecla E, alcance); a cama só
## coordena o início do sono: pergunta, guarda onde acordar e chama o SceneManager.
## O tempo avança na tela de resumo (GameTime.sleep), uma única vez por confirmação.

# Carrega o arquivo da cena da interface na memória
const INTERFACE_CAMA_SCENE = preload("res://Scenes/UI/interface_cama.tscn")
const TELA_RESUMO := "res://Scenes/UI/tela_resumo.tscn"

var interface_instanciada: CanvasLayer = null
var janela_dormir: Panel = null
var _dormindo := false # já confirmou: ignora qualquer nova interação/clique

func _init() -> void:
	prompt_text = "Dormir"

func _ready() -> void:
	super()
	interacted.connect(_on_interacted)
	player_exited.connect(_on_player_exited)

func _on_interacted(_player: Node2D) -> void:
	# Interface já aberta ou sono já confirmado: não abre outra
	if interface_instanciada != null or _dormindo:
		return
	criar_e_abrir_interface()

# Sair da área da cama fecha a interface
func _on_player_exited(_player: Node2D) -> void:
	fechar_e_destruir_interface()

func criar_e_abrir_interface() -> void:
	# Instancia a cena da interface e adiciona ela na árvore do jogo
	interface_instanciada = INTERFACE_CAMA_SCENE.instantiate()
	get_tree().current_scene.add_child(interface_instanciada)

	# Pega as referências de dentro da cena que acabou de nascer
	janela_dormir = interface_instanciada.get_node("JanelaDormir")
	var botao_sim = interface_instanciada.get_node("JanelaDormir/BotaoSim")
	var botao_nao = interface_instanciada.get_node("JanelaDormir/BotaoNao")

	# Conecta os botões dinamicamente
	botao_sim.pressed.connect(_on_botao_sim_pressed)
	botao_nao.pressed.connect(_on_botao_nao_pressed)

	# Mostra a janela e foca no Sim
	janela_dormir.visible = true
	botao_sim.grab_focus()

func fechar_e_destruir_interface() -> void:
	if interface_instanciada != null:
		interface_instanciada.queue_free() # Deleta a interface da memória para não pesar
		interface_instanciada = null
		janela_dormir = null

func _on_botao_sim_pressed() -> void:
	# Uma confirmação = um sono (cliques repetidos ou transição em andamento são ignorados)
	if _dormindo or SceneManager.is_changing:
		return
	_dormindo = true
	print("Indo para a tela de resumo... ZzzZz")

	# Onde o jogador acorda: o Marker2D "PontoDeitar" (ou, sem ele, onde está agora)
	var marker = get_node_or_null("PontoDeitar") as Marker2D
	if marker:
		GameManager.database["posicao_player"] = marker.global_position
		print("Salvo no Marker2D:", marker.global_position)
	else:
		var player = get_tree().get_first_node_in_group(GameManager.PLAYER_GROUP)
		if player:
			GameManager.database["posicao_player"] = player.global_position

	# Mapa onde essa cama está (a tela de resumo volta para ele)
	GameManager.database["cena_atual"] = get_tree().current_scene.scene_file_path

	fechar_e_destruir_interface()
	# persist = false: a tela de resumo não é um mapa; cena e posição acima são preservadas
	SceneManager.change_scene(TELA_RESUMO, "", 0.35, false)

# "Não": fecha a interface sem avançar o tempo
func _on_botao_nao_pressed() -> void:
	fechar_e_destruir_interface()
