extends Interactable
## Interruptor de luz. Cada instância controla a sua própria luz.
## Com vários interativos próximos, só o que está em foco (maior prioridade, depois o
## mais próximo) é acionado por vez.

# Arraste o nó do seu PointLight2D para esta variável no Inspector!
@export var luz_associada: PointLight2D

func _init() -> void:
	prompt_text = "Luz"

func _ready() -> void:
	super()
	interacted.connect(_on_interacted)

func _on_interacted(_player: Node2D) -> void:
	if luz_associada:
		luz_associada.enabled = !luz_associada.enabled
		print("Luz alternada!")
