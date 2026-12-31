@tool
extends Area2D
## Porta/saída entre cenas (provisória). Ao tocar nela, o jogador vai para `cena_destino`,
## aparecendo no SpawnPoint cujo `spawn_id` é `spawn_id_destino` (via SceneManager).
##
## Regra de ouro: o SpawnPoint de destino deve ficar FORA da área desta porta (e da porta
## de volta), senão o jogador nasce dentro do gatilho e volta na hora.
##
## Sem cena_destino, ou com `ativa` desligado, a porta é só visual (ex.: padaria ainda sem
## interior). O desenho é provisório e some quando a arte final entrar (desligue `mostrar_area`).

@export_file("*.tscn") var cena_destino: String = ""
@export var spawn_id_destino: String = ""
@export var ativa: bool = true
## Tamanho do gatilho, centrado no nó
@export var tamanho: Vector2 = Vector2(40, 32):
	set(v):
		tamanho = v
		queue_redraw()
## Retângulo da porta desenhado na fachada/parede (relativo ao nó). Tamanho 0 = não desenha.
@export var rect_porta: Rect2 = Rect2(0, 0, 0, 0):
	set(v):
		rect_porta = v
		queue_redraw()
@export var rotulo: String = "":
	set(v):
		rotulo = v
		queue_redraw()
@export var cor: Color = Color(0.85, 0.55, 0.20, 1.0):
	set(v):
		cor = v
		queue_redraw()
## Mostra a área do gatilho (semitransparente) para facilitar o teste
@export var mostrar_area: bool = true:
	set(v):
		mostrar_area = v
		queue_redraw()

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var forma := RectangleShape2D.new()
	forma.size = tamanho
	var colisao := CollisionShape2D.new()
	colisao.shape = forma
	add_child(colisao)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not ativa or cena_destino == "" or not body.is_in_group("Player"):
		return
	print("Porta ", name, " -> ", cena_destino, " (spawn: '", spawn_id_destino, "')")
	SceneManager.change_scene(cena_destino, spawn_id_destino)

func _draw() -> void:
	if mostrar_area:
		var area := Rect2(-tamanho / 2.0, tamanho)
		draw_rect(area, Color(cor, 0.30))
		draw_rect(area, Color(cor, 0.9), false, 1.0)
	if rect_porta.size != Vector2.ZERO:
		draw_rect(rect_porta, cor)
		draw_rect(rect_porta, Color(0, 0, 0, 0.6), false, 1.0)
	if rotulo != "":
		draw_string(ThemeDB.fallback_font, Vector2(-tamanho.x / 2.0, 3.0), rotulo,
				HORIZONTAL_ALIGNMENT_CENTER, tamanho.x, 8, Color(0, 0, 0, 0.85))
