extends Node
## Plays sound effects and music. Volumes are 0 to 1 and are kept in the settings file.

var sfx_volume := 0.7
var music_volume := 0.35
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _cache: Dictionary = {}
var _track := ""

func _ready() -> void:
	sfx_volume = Settings.read("sounds")
	music_volume = Settings.read("music")
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	add_child(_music)

func play(id: String, volume := 1.0) -> void:
	if sfx_volume <= 0.0 or DisplayServer.get_name() == "headless": return
	if not _cache.has(id):
		var path := "res://assets/audio/sfx_%s.ogg" % id
		_cache[id] = load(path) if ResourceLoader.exists(path) else null
	if _cache[id] == null: return
	for p in _players:
		if not p.playing:
			p.stream = _cache[id]
			p.volume_db = linear_to_db(sfx_volume * volume)
			p.pitch_scale = randf_range(0.95, 1.05)
			p.play()
			return

func music(id: String) -> void:
	if id == _track or DisplayServer.get_name() == "headless": return
	_track = id
	var st: AudioStreamOggVorbis = load("res://assets/audio/music_%s.ogg" % id)
	st.loop = true
	_music.stream = st
	set_music_volume(music_volume)
	_music.play()

func set_sfx_volume(v: float) -> void:
	sfx_volume = v
	Settings.write("sounds", v)

func set_music_volume(v: float) -> void:
	music_volume = v
	Settings.write("music", v)
	_music.volume_db = linear_to_db(maxf(v, 0.0001))
