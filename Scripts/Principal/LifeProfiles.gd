class_name LifeProfiles
extends RefCounted
## Perfis de vida do Day by Day: três experiências de vida distintas.
## Aqui ficam só as definições. Escolha do perfil, mapas e consequências próprias de
## cada um entram em etapas seguintes, depois de aprovadas.

const NONE := ""
const SMALL_TOWN := "cidade_pequena"
const BIG_CITY := "cidade_grande"
const COUNTRYSIDE := "interior"

const DATA := {
	SMALL_TOWN: {
		"nome": "Cidade pequena",
		"descricao": "Uma cidade tranquila, com vizinhos conhecidos, proximidade entre moradores, menos estabelecimentos e uma rotina mais pacata.",
		"tags": ["familiaridade", "comunidade", "simplicidade"],
	},
	BIG_CITY: {
		"nome": "Cidade grande",
		"descricao": "Uma experiência urbana movimentada, com mais estabelecimentos, pessoas, possibilidades e estímulos, e também as consequências próprias dessa vida.",
		"tags": ["movimento", "possibilidades", "estimulos"],
	},
	COUNTRYSIDE: {
		"nome": "Interior",
		"descricao": "Uma vida no campo, com trabalhos rurais, alimentação mais saudável, deslocamentos diferentes e uma rotina próxima da natureza.",
		"tags": ["natureza", "trabalho_rural", "rotina_no_campo"],
	},
}

## Ids dos três perfis, na ordem de exibição
static func all_ids() -> Array:
	return [SMALL_TOWN, BIG_CITY, COUNTRYSIDE]

## Verdadeiro se o id é um dos três perfis (NONE não é válido)
static func is_valid(id: String) -> bool:
	return DATA.has(id)

## Dicionário com nome, descricao e tags; vazio para um id desconhecido
static func get_info(id: String) -> Dictionary:
	return DATA.get(id, {})

## Nome para exibir na interface ("" para um id desconhecido)
static func display_name(id: String) -> String:
	return str(get_info(id).get("nome", ""))

## Sorteia um perfil (para o caso de a vida ser definida ao acaso no nascimento)
static func random_id() -> String:
	return all_ids().pick_random()
