class_name Interactable
extends Area2D
## Componente genérico de interação.
##
## Como usar: adicione um Interactable (Area2D) à cena, dê a ele um CollisionShape2D
## que cubra a área de alcance e conecte o sinal `interacted` ao que deve acontecer
## (abrir uma porta, falar com um NPC, ligar uma luz, usar a cama...).
##
## - O aviso "[E] texto" aparece só para o interativo em foco.
## - Com vários interativos ao alcance, vence o de maior `priority`; em empate, o mais
##   próximo do jogador. Assim, dois objetos sobrepostos nunca disparam juntos.
## - Não interage com o jogo pausado nem durante transições de cena.

## O jogador entrou no alcance
signal player_entered(player: Node2D)
## O jogador saiu do alcance
signal player_exited(player: Node2D)
## O jogador apertou o botão de interação com este objeto em foco
signal interacted(player: Node2D)

## Desligue para desativar a interação (ex.: porta trancada)
@export var enabled: bool = true
## Texto do aviso, ex.: "Dormir", "Falar", "Ligar a luz"
@export var prompt_text: String = "Interagir"
## Mostra o aviso sobre o objeto quando ele está em foco
@export var show_prompt: bool = true
## Posição do aviso em relação ao interativo
@export var prompt_offset: Vector2 = Vector2(0, -28)
## Maior prioridade vence quando há sobreposição
@export var priority: int = 0
## Ação de input que dispara a interação (a ação "interact" já existe no projeto)
@export var action_name: StringName = &"interact"

# Interativos com o jogador ao alcance (compartilhado entre todas as instâncias)
static var _in_range: Array = []

var _player: Node2D = null
var _prompt: Label = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_create_prompt()
	set_process(false)

func _exit_tree() -> void:
	_in_range.erase(self)

func _create_prompt() -> void:
	_prompt = Label.new()
	_prompt.text = "[E] %s" % prompt_text
	_prompt.position = prompt_offset
	_prompt.z_index = 100
	_prompt.visible = false
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_prompt)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	_player = body
	if not _in_range.has(self):
		_in_range.append(self)
	set_process(true)
	player_entered.emit(body)

func _on_body_exited(body: Node2D) -> void:
	if body != _player:
		return
	_in_range.erase(self)
	_player = null
	_prompt.visible = false
	set_process(false)
	player_exited.emit(body)

func _process(_delta: float) -> void:
	_prompt.text = "[E] %s" % prompt_text
	_prompt.position = to_local(get_focus_position()) + prompt_offset
	_prompt.visible = show_prompt and _can_interact() and _get_focused() == self

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not event.is_action_pressed(action_name):
		return
	if not _can_interact() or _get_focused() != self:
		return
	get_viewport().set_input_as_handled()
	interact()

## Ponto usado para desempatar o foco e posicionar o aviso: o centro do primeiro
## CollisionShape2D filho (o Area2D pode estar na origem da cena com a forma deslocada).
func get_focus_position() -> Vector2:
	for child in get_children():
		if child is CollisionShape2D:
			return (child as CollisionShape2D).global_position
	return global_position

## Dispara a interação por código (também usada pelo input)
func interact() -> void:
	if _can_interact() and _player != null:
		interacted.emit(_player)

func _can_interact() -> bool:
	return enabled and not get_tree().paused and not SceneManager.is_changing

# Escolhe, entre os interativos ao alcance, o que está em foco
static func _get_focused() -> Interactable:
	var best: Interactable = null
	var best_dist := INF
	for item in _in_range:
		if not is_instance_valid(item) or not item.enabled or item._player == null:
			continue
		var dist: float = item.get_focus_position().distance_to(item._player.global_position)
		if best == null or item.priority > best.priority \
				or (item.priority == best.priority and dist < best_dist):
			best = item
			best_dist = dist
	return best
