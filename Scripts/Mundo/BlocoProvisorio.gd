@tool
class_name BlocoProvisorio
extends StaticBody2D
## Bloco provisório (graybox) para montar cenários na perspectiva Top-Down 3/4.
##
## NÃO é arte final: serve para construir e testar o espaço (tamanho, colisão, ordem de
## desenho) antes dos tilesets e sprites definitivos. Quando a arte chegar, cada bloco é
## trocado por um Sprite2D/TileMap com o mesmo ponto de ancoragem e a mesma colisão.
##
## Convenção 3/4 (leia antes de posicionar):
## - A origem do nó é o PONTO DE ORDENAÇÃO (Y-sort). Quem tem Y maior aparece na frente.
## - A base do objeto no chão (a "pegada") fica ANCORA pixels abaixo da origem.
## - Pegada: largura x profundidade. É ela que colide (só a base, nunca o objeto todo),
##   por isso o jogador passa "atrás" de árvores, móveis e paredes do fundo.
## - Face da frente: retângulo de `altura` pixels logo acima da borda da frente da pegada.
## - Topo: a pegada deslocada para cima em `altura` pixels. É o que se vê "de cima".
## - altura = 0 desenha só o topo (paredes laterais/sul, cercas baixas, tapetes elevados).
##
## Para posicionar: position = (centro_x, y_da_borda_da_frente - ANCORA).
## O valor ANCORA vem da colisão do jogador (retângulo 20x12 a 13 px abaixo da origem):
## com ele o jogador passa à frente do objeto exatamente quando seus pés passam da base.

## Distância (px) entre a origem do nó e a borda da frente da pegada.
const ANCORA := 8.0
const COR_BORDA := Color(0, 0, 0, 0.55)

@export var largura: float = 32.0:
	set(v):
		largura = v
		queue_redraw()
@export var profundidade: float = 16.0:
	set(v):
		profundidade = v
		queue_redraw()
@export var altura: float = 16.0:
	set(v):
		altura = v
		queue_redraw()
@export var cor_topo: Color = Color(0.78, 0.70, 0.58):
	set(v):
		cor_topo = v
		queue_redraw()
@export var cor_frente: Color = Color(0.60, 0.52, 0.42):
	set(v):
		cor_frente = v
		queue_redraw()
## Texto de identificação do bloco (só provisório). Vazio = sem texto.
@export var rotulo: String = "":
	set(v):
		rotulo = v
		queue_redraw()
## Desligue para um limite invisível (ex.: borda do mapa)
@export var visivel_provisorio: bool = true:
	set(v):
		visivel_provisorio = v
		queue_redraw()
@export var colide: bool = true

func _ready() -> void:
	if Engine.is_editor_hint() or not colide:
		return
	var forma := RectangleShape2D.new()
	forma.size = Vector2(largura, profundidade)
	var colisao := CollisionShape2D.new()
	colisao.shape = forma
	colisao.position = Vector2(0, ANCORA - profundidade / 2.0)
	add_child(colisao)

func _draw() -> void:
	if not visivel_provisorio:
		return
	var x0 := -largura / 2.0
	var frente := Rect2(x0, ANCORA - altura, largura, altura)
	var topo := Rect2(x0, ANCORA - altura - profundidade, largura, profundidade)
	if altura > 0.0:
		draw_rect(frente, cor_frente)
		draw_rect(frente, COR_BORDA, false, 1.0)
	draw_rect(topo, cor_topo)
	draw_rect(topo, COR_BORDA, false, 1.0)
	if rotulo != "":
		var fonte := ThemeDB.fallback_font
		var area := frente if altura >= 10.0 else topo
		draw_string(fonte, Vector2(area.position.x, area.position.y + area.size.y / 2.0 + 3.0),
				rotulo, HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 8, Color(0, 0, 0, 0.85))
