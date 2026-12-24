extends Control

@onready var botao_avancar = $Panel/VBoxContainer/BotaoAvancar # Ajuste o caminho se necessário

func _ready():
	# Garante que o botão já vem selecionado para quem joga no teclado/controle
	botao_avancar.grab_focus()
	# Conecta o clique do botão
	botao_avancar.pressed.connect(_on_botao_avancar_pressed)

func _on_botao_avancar_pressed():
	# Processa o sono uma única vez (cliques repetidos / Enter durante o fade)
	if botao_avancar.disabled or SceneManager.is_changing:
		return
	botao_avancar.disabled = true
	print("Botão avançar clicado! Dormindo 8 horas e avançando no GameTime...")
	
	# Chama a função de sono do GameTime (adiciona 8h, calcula virada de dia/mês e salva)
	if GameTime.has_method("sleep"):
		GameTime.sleep(8)
	
	# Carrega dinamicamente o mapa onde o player dormiu
	var mapa_para_carregar = GameManager.database.get("cena_atual", GameManager.START_SCENE)
	if not ResourceLoader.exists(mapa_para_carregar):
		mapa_para_carregar = GameManager.START_SCENE
	# persist = false: cena e posição de despertar já estão salvas (a cama as gravou)
	SceneManager.change_scene(mapa_para_carregar, "", 0.35, false)
