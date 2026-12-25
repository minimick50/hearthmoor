extends Node
## Plays sounds. Effects have several takes and can come from a place. Music belongs to places, fades from one to the next and unlocks as you explore.
## Drop-in for scripts/core/sfx.gd: Sfx.play(), Sfx.music() and set_music_volume() still work.

signal track_unlocked(id: String)

## Track id: name shown in the music tab, and where it is found.
static var TRACKS := {
	"town": ["Market Morning", "Hearthmoor."], "farm": ["Hens First", "The farm at Millbrook."], "wilds": ["Off the Path", "The open country."], "tallow": ["Never Quite Dark", "A city on the mainland."],
	"fen": ["The Names in the Bell", "A marsh in the south."], "depths": ["Under the Hill", "Anywhere under the ground."], "sea": ["Fair Wind", "Out at sea."]}
## Object id to looping sound: file, and how many tiles away it can be heard.
static var LOOPS := {"campfire": ["loop_fire", 7.0], "fire": ["loop_fire", 7.0], "furnace": ["loop_fire", 6.0], "range": ["loop_fire", 3.5]}
## Sounds creatures make by themselves now and then.
static var VOICES := {"cow": ["cow", 14.0], "dairy_cow": ["cow", 14.0], "chicken": ["cluck", 9.0], "sheep": ["baa", 12.0], "goblin": ["goblin_attack", 26.0], "rat": ["squeak", 20.0], "sewer_rat": ["squeak", 16.0], "wolf": ["growl", 22.0], "the_goose": ["honk", 11.0], "heron": ["gull", 40.0]}
## What monsters shout in a fight. Those that are missing say nothing.
static var FIGHT := {"goblin": "goblin", "goblin_brute": "goblin", "paper_imp": "goblin", "rat": "squeak", "sewer_rat": "squeak", "excellency": "squeak", "wolf": "growl", "chicken": "cluck", "cow": "cow"}
const STEPS := {MapData.T.GRASS: "grass", MapData.T.DARKGRASS: "grass", MapData.T.MOSS: "grass", MapData.T.DRYGRASS: "grass", MapData.T.HEATH: "grass", MapData.T.JUNGLE: "grass", MapData.T.BOG: "shallows", MapData.T.SAND: "sand", MapData.T.DESERT: "sand", MapData.T.ASH: "sand", MapData.T.SNOW: "snow", MapData.T.ICE: "snow", MapData.T.WOOD: "wood", MapData.T.DARKWOOD: "wood", MapData.T.DOCK: "wood", MapData.T.STONE: "stone", MapData.T.MARBLE: "stone", MapData.T.TILES: "stone", MapData.T.COBBLE: "stone", MapData.T.SLATE: "stone", MapData.T.CAVE: "stone"}
const HEAR := 16.0

var sfx_volume := 0.7
var music_volume := 0.35
var area_volume := 0.6
## area: follows the map. single: repeats one track. shuffle: any unlocked track.
var mode := "area"
var unlocked: Dictionary = {}
var track := ""
var _takes: Dictionary = {}
var _last: Dictionary = {}
var _when: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _decks: Array[AudioStreamPlayer] = []
var _deck := 0
var _loops: Dictionary = {}
var _jingle: AudioStreamPlayer
var _want := ""
var _want_for := 0.0
var _rest := 0.0
var _duck := 1.0
var _next_voice := 4.0

func _ready() -> void:
	sfx_volume = Settings.read("sounds")
	music_volume = Settings.read("music")
	for i in 14: _players.append(_player())
	for i in 2: _decks.append(_player(true))
	_jingle = _player()

func _player(long := false) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	# In the browser a long file is decoded in one go the first time it plays, which freezes the game. Streaming avoids that.
	if long: p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(p)
	return p

## Tests without a screen set this to hear the logic run.
var always := false
func _silent() -> bool: return DisplayServer.get_name() == "headless" and not always

# ---------------------------------------------------------------- effects
## Every recording of an effect: sfx_chop_1, sfx_chop_2 and so on, or just sfx_chop.
func takes(id: String) -> Array:
	if not _takes.has(id):
		var l: Array = []
		for k in range(1, 9):
			var q := "res://assets/audio/sfx_%s_%d.ogg" % [id, k]
			if not ResourceLoader.exists(q): break
			l.append(load(q))
		if l.is_empty() and ResourceLoader.exists("res://assets/audio/sfx_%s.ogg" % id): l.append(load("res://assets/audio/sfx_%s.ogg" % id))
		_takes[id] = l
	return _takes[id]

## Plays one take of an effect, never the same take twice running and never twice within 40 ms.
func play(id: String, volume := 1.0, pitch := 0.05) -> void:
	var l := takes(id)
	if sfx_volume <= 0.0 or volume <= 0.01 or _silent() or l.is_empty(): return
	var now := Time.get_ticks_msec()
	if now - int(_when.get(id, -1000)) < 40: return
	_when[id] = now
	var k := randi() % l.size()
	if l.size() > 1 and k == int(_last.get(id, -1)): k = (k + 1) % l.size()
	_last[id] = k
	var use: AudioStreamPlayer = null
	for p in _players: if not p.playing: use = p; break
	if use == null: use = _players.pick_random()
	use.stream = l[k]
	use.volume_db = linear_to_db(sfx_volume * volume * randf_range(0.88, 1.0))
	use.pitch_scale = randf_range(1.0 - pitch, 1.0 + pitch)
	use.play()

## Plays an effect that happens somewhere in the world. It fades with distance from the player.
func at(id: String, where: Vector3, volume := 1.0) -> void:
	if Game.player == null: return
	var d := where.distance_to(Game.player.position)
	if d < HEAR: play(id, volume * pow(1.0 - d / HEAR, 1.4))

## A reward tune. The music dips while it plays.
func jingle(id: String) -> void:
	var path := "res://assets/audio/jingle_%s.ogg" % id
	if _silent() or sfx_volume <= 0.0 or not ResourceLoader.exists(path): return
	_jingle.stream = load(path)
	_jingle.volume_db = linear_to_db(sfx_volume)
	_jingle.play()

# ---------------------------------------------------------------- music
## Called every tick with the track the place asks for.
func music(id: String) -> void:
	if id == _want: return
	_want = id
	_want_for = 0.0

func set_music_volume(v: float) -> void:
	music_volume = v
	Settings.write("music", v)

func set_sfx_volume(v: float) -> void:
	sfx_volume = v
	Settings.write("sounds", v)

## The player puts a foot down.
func step(ground: int, running: bool) -> void: play("step_" + STEPS.get(ground, "path"), 0.8 if running else 0.6, 0.08)

## A monster shouts: "attack", "hurt" or "death".
func shout(n: Npc, what: String) -> void:
	if not FIGHT.has(n.id): return
	var id: String = FIGHT[n.id]
	at(id + "_" + what if id == "goblin" else id, n.position, 0.8)

func unlock(id: String) -> void:
	if unlocked.has(id) or not TRACKS.has(id): return
	unlocked[id] = true
	track_unlocked.emit(id)
	if Game.world and Game.hud and Game.hud.main.playing: Game.say("A new tune for the collection: %s." % TRACKS[id][0], Color("#7f0000"))

## Starts a track from the music tab and keeps to it.
func choose(id: String) -> void:
	mode = "single"
	_start(id)

func _start(id: String) -> void:
	var online := OS.has_feature("web")
	if not online and not ResourceLoader.exists("res://assets/audio/music_%s.ogg" % id): return
	track = id
	_rest = 0.0
	if _silent(): return
	var st := _tune(id, online)
	if st == null: return
	_deck = 1 - _deck
	st.loop = false
	_decks[_deck].stream = st
	_decks[_deck].volume_db = -60.0
	_decks[_deck].play()

# In a browser the music is not part of the first download. Each piece is fetched the first time that it is wanted.
var _tunes: Dictionary = {}
var _coming: Dictionary = {}
func _tune(id: String, online: bool) -> AudioStreamOggVorbis:
	if not online: return load("res://assets/audio/music_%s.ogg" % id)
	if _tunes.has(id): return _tunes[id]
	if music_volume > 0.0 and not _coming.has(id): _fetch(id)
	return null

func _fetch(id: String) -> void:
	_coming[id] = true
	var req := HTTPRequest.new()
	add_child(req)
	var here: String = str(JavaScriptBridge.eval("new URL('.', location.href).href"))
	if req.request("%smusic/%s.ogg" % [here, id]) == OK:
		var got: Array = await req.request_completed
		if got[0] == HTTPRequest.RESULT_SUCCESS and got[1] == 200:
			var st := AudioStreamOggVorbis.load_from_buffer(got[3])
			if st != null: _tunes[id] = st
	req.queue_free()
	if _tunes.has(id):
		if track == id and not _decks[_deck].playing: _start(id)
	else:
		# No luck. Try again in a while.
		await get_tree().create_timer(60.0).timeout
	_coming.erase(id)

func _music(delta: float) -> void:
	_want_for += delta
	if mode == "area" and _want != "" and _want != track:
		# Stepping over a border and back should not change the tune, so the new place has to last a few seconds.
		if track == "" or _want_for > 3.0: unlock(_want); _start(_want)
	elif track != "" and not _decks[_deck].playing and not _silent():
		# After a track ends there is a short rest with only the sounds of the place.
		_rest += delta
		if _rest > (25.0 if mode == "area" else 1.0): _start(track if mode != "shuffle" or unlocked.is_empty() else unlocked.keys().pick_random())
	_duck = move_toward(_duck, 0.25 if _jingle.playing else 1.0, delta * (4.0 if _jingle.playing else 0.7))
	for i in 2:
		var goal := music_volume * _duck if i == _deck else 0.0
		var now := db_to_linear(_decks[i].volume_db)
		now = move_toward(now, goal, delta * maxf(music_volume, 0.1) / 1.6)
		_decks[i].volume_db = linear_to_db(maxf(now, 0.0005))
		if i != _deck and now <= 0.001 and _decks[i].playing: _decks[i].stop()

# ---------------------------------------------------------------- the sounds of a place
## Finds the nearest fire, fountain and so on, and lets nearby animals speak.
func _area() -> void:
	var near: Dictionary = {}
	# Without a type, because they may all have gone with the world that they were in.
	for id: String in LOOPS: for o: Variant in Game.world.of(id):
		if not is_instance_valid(o) or not o.visible: continue
		var q: Array = LOOPS[id]
		var v: float = 1.0 - o.position.distance_to(Game.player.position) / float(q[1])
		if v > float(near.get(q[0], 0.0)): near[q[0]] = v
	for f: String in ["loop_rain", "loop_wind"]: if Weather.sound(f) > 0.02: near[f] = Weather.sound(f)
	for f: String in near:
		if not _loops.has(f) and ResourceLoader.exists("res://assets/audio/%s.ogg" % f):
			var p := _player(true)
			var st: AudioStreamOggVorbis = load("res://assets/audio/%s.ogg" % f)
			st.loop = true
			p.stream = st
			_loops[f] = p
	for f: String in _loops:
		var p: AudioStreamPlayer = _loops[f]
		var v := area_volume * pow(clampf(near.get(f, 0.0), 0.0, 1.0), 1.5)
		if v > 0.01 and not p.playing and not _silent(): p.play()
		if v <= 0.01 and p.playing: p.stop()
		var loud := linear_to_db(maxf(v, 0.0005))
		if absf(p.volume_db - loud) > 0.05: create_tween().tween_property(p, "volume_db", loud, 0.5)

func _voices() -> void:
	var l: Array = []
	for n in Game.world.about(): if is_instance_valid(n) and VOICES.has(n.id) and n.visible and not n.dead and n.position.distance_to(Game.player.position) < HEAR: l.append(n)
	if l.is_empty(): return
	var n: Npc = l.pick_random()
	at(VOICES[n.id][0], n.position, area_volume)
	_next_voice = float(VOICES[n.id][1]) * randf_range(0.5, 1.3) / sqrt(l.size())

var _beat := 0.0
func _process(delta: float) -> void:
	_music(delta)
	# The world is thrown away when the player goes back to the title screen, but this keeps running.
	if not is_instance_valid(Game.world) or not is_instance_valid(Game.player) or not is_instance_valid(Game.hud) or Game.world.is_queued_for_deletion() or not is_instance_valid(Game.hud.main) or not Game.hud.main.playing: return
	_beat += delta
	_next_voice -= delta
	if _beat > 0.6: _beat = 0.0; _area()
	if _next_voice <= 0.0: _next_voice = 3.0; _voices()

## What to save, and how to put it back.
func to_dict() -> Dictionary: return {"unlocked": unlocked.keys(), "mode": mode, "area": area_volume}
func from_dict(d: Dictionary) -> void:
	unlocked.clear()
	for t: String in d.get("unlocked", []): unlocked[t] = true
	mode = d.get("mode", "area")
	area_volume = float(d.get("area", 0.6))
