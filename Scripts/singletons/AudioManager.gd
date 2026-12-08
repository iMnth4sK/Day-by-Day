extends Node
## AudioManager (autoload)
## Música com crossfade (bus "Musica") e efeitos sonoros em pool (bus "SFX").
## Os volumes do jogador (Master/Musica) continuam sendo controlados pelas Opções.
##
## Exemplos:
##     AudioManager.play_music("verdant_grove")          # id registrado em music_tracks
##     AudioManager.play_music("res://Audio/outra.ogg", 2.0)
##     AudioManager.stop_music(1.5)
##     AudioManager.play_sfx("res://Audio/porta.ogg")

signal music_changed(track_id: String)

const MUSIC_BUS := "Musica"
const SFX_BUS := "SFX"
const SFX_POOL_SIZE := 8
const SILENT_DB := -60.0

## Faixas conhecidas: id -> caminho. Novas músicas entram aqui (ou use o caminho direto).
var music_tracks: Dictionary = {
	"verdant_grove": "res://Audio/The Verdant Grove.ogg",
}

## Id (ou caminho) da música tocando agora; vazio se não há música.
var current_music_id: String = ""

var _music_players: Array[AudioStreamPlayer] = [] # dois players alternados (crossfade)
var _active_index := 0
var _sfx_pool: Array[AudioStreamPlayer] = []
var _fade_tween: Tween

func _ready() -> void:
	# A música e os sons continuam com o jogo pausado (menu de pausa, calendário)
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		_music_players.append(_make_player(MUSIC_BUS))
	for i in SFX_POOL_SIZE:
		_sfx_pool.append(_make_player(SFX_BUS))

func _make_player(bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus_name if AudioServer.get_bus_index(bus_name) != -1 else "Master"
	add_child(player)
	return player

# =========================
# MÚSICA
# =========================

## Toca uma música com crossfade. `track` é um id de music_tracks ou um caminho res://.
## Se a mesma música já está tocando, não faz nada.
func play_music(track: String, fade_time: float = 1.0, loop: bool = true) -> void:
	var path: String = music_tracks.get(track, track)
	if track == current_music_id and _music_players[_active_index].playing:
		return
	if not ResourceLoader.exists(path):
		push_warning("AudioManager: música '%s' não encontrada." % track)
		return

	var stream: AudioStream = load(path)
	if loop:
		stream.set("loop", true) # só faz efeito em streams que têm loop (ex.: OGG)

	var outgoing := _music_players[_active_index]
	_active_index = 1 - _active_index
	var incoming := _music_players[_active_index]
	incoming.stop() # se ainda estava sumindo de uma troca anterior, encerra de vez
	incoming.stream = stream
	incoming.volume_db = SILENT_DB if fade_time > 0.0 else 0.0
	incoming.play()

	current_music_id = track
	_crossfade(incoming, outgoing, fade_time)
	music_changed.emit(track)

## Para a música atual com fade-out.
func stop_music(fade_time: float = 1.0) -> void:
	var player := _music_players[_active_index]
	if not player.playing:
		return
	current_music_id = ""
	_kill_fade()
	if fade_time <= 0.0:
		player.stop()
	else:
		_fade_tween = create_tween()
		_fade_tween.tween_property(player, "volume_db", SILENT_DB, fade_time)
		_fade_tween.tween_callback(player.stop)
	music_changed.emit("")

func is_music_playing() -> bool:
	return _music_players[_active_index].playing

func _crossfade(incoming: AudioStreamPlayer, outgoing: AudioStreamPlayer, fade_time: float) -> void:
	_kill_fade()
	if fade_time <= 0.0:
		incoming.volume_db = 0.0
		outgoing.stop()
		return
	_fade_tween = create_tween().set_parallel(true)
	_fade_tween.tween_property(incoming, "volume_db", 0.0, fade_time)
	if outgoing.playing:
		_fade_tween.tween_property(outgoing, "volume_db", SILENT_DB, fade_time)
	_fade_tween.chain().tween_callback(outgoing.stop)

func _kill_fade() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()

# =========================
# EFEITOS SONOROS
# =========================

## Toca um efeito sonoro (AudioStream ou caminho res://). Até SFX_POOL_SIZE sons ao
## mesmo tempo; se o pool estiver cheio o som é descartado. Devolve o player usado.
func play_sfx(sound: Variant, volume_db: float = 0.0, pitch_scale: float = 1.0) -> AudioStreamPlayer:
	var stream: AudioStream = null
	if sound is AudioStream:
		stream = sound
	elif sound is String and ResourceLoader.exists(sound):
		stream = load(sound)

	if stream == null:
		push_warning("AudioManager: efeito sonoro inválido: %s" % str(sound))
		return null

	for player in _sfx_pool:
		if not player.playing:
			player.stream = stream
			player.volume_db = volume_db
			player.pitch_scale = pitch_scale
			player.play()
			return player
	return null
