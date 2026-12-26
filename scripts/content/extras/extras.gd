extends Pack
## Pets. Each is a small friend with a long wait: one comes from each boss, and others turn up while you work.
## A pack adds more through the PETS table: {item id: {npc: row for DB.NPCS, says: [lines], from: how to get it}}.

func _init() -> void: id = "extras"

## What a pet is, what it says, and where it comes from. kill: monster. do: [what Game.note reports, one in this many].
static var PETS := {
	"pet_ossie": {"npc": {"model": "human", "look": "pet_ossie", "scale": 0.42}, "says": ["Kneel. ...Lower than me. No, lower.", "I had a bigger crown. It fell off."], "kill": ["hollow_king", 250]},
	"pet_cinder": {"npc": {"model": "drake", "scale": 0.22}, "says": ["Cinder coughs up a spark and looks very pleased.", "Cinder has set fire to a daisy."], "kill": ["drake", 900]},
	"pet_squeak": {"npc": {"model": "rat", "scale": 0.8}, "says": ["Squeak hands you a card. It says: CONSULTANT.", "Squeak would like it in writing."], "kill": ["excellency", 200]},
	"pet_ding": {"npc": {"model": "maud", "scale": 0.42}, "says": ["DING.", "...ding?"], "kill": ["old_maud", 300]},
	"pet_tenth": {"npc": {"model": "tentacle", "scale": 0.24}, "says": ["Tenth waves. You wave back. It waves again.", "Tenth is holding your bootlace, in case you drift off."], "kill": ["ninefingers", 120]},
	"pet_clink": {"npc": {"model": "clinker", "scale": 0.5}, "says": ["Clink lets off a very small amount of steam.", "Clink would like some coal. One piece. Warm."], "kill": ["old_clinker", 150]},
	"pet_sprig": {"npc": {"model": "winifred", "scale": 0.2}, "says": ["Sprig leans towards the light. The light is you.", "Sprig has eaten a fly and is very proud."], "kill": ["winifred", 130]},
	"pet_tantrum": {"npc": {"model": "sands_temper", "scale": 0.3}, "says": ["FOUR MINUTES.", "Tantrum hasn't forgiven the stairs."], "kill": ["kings_temper", 150]},
	"pet_blot": {"npc": {"model": "critter", "tint": {"body": "#15131a", "wing": "#3a3a5c"}, "scale": 0.8}, "says": ["Blot leaves a small dark mark on the floor, and looks at it for a while.", "Blot has crossed something out. You'll never know what."], "kill": ["tallyman", 200]},
	"pet_kid": {"npc": {"model": "goat", "scale": 0.5}, "says": ["Kid has eaten your receipt.", "Kid is standing on something it shouldn't be standing on."], "kill": ["bess_boss", 200]},
	"pet_wee": {"npc": {"model": "human", "look": "jarl", "scale": 0.42}, "says": ["HA! ...sorry. Ha.", "Shhh. The snow."], "kill": ["jarl", 200]},
	"pet_cole": {"npc": {"model": "drake", "tint": {"vc": "#8a8194"}, "scale": 0.22}, "says": ["Coal has warmed your boots. From the inside.", "Coal is asleep in the fire, and snoring sparks."], "kill": ["matriarch", 200]},
	"pet_knit": {"npc": {"model": "ridge_drake", "scale": 0.24}, "says": ["Purl has knitted you something. It has five sleeves.", "Purl breathes on your tea. It's warm again."], "kill": ["la_boss", 120]},
	"pet_moth": {"npc": {"model": "butterfly", "tint": {"body": "#5a2f6a", "wing": "#b48ae0"}, "scale": 1.1, "float": true}, "says": ["Bombazine has a look at your ear.", "Bombazine bumps gently into the nearest light."], "from": "Mother Dimity, in the Moth Market"},
	"pet_flake": {"npc": {"model": "jack_5", "scale": 0.30}, "says": ["Flake has sat on your foot. You can't feel your foot.", "Flake waves at a cloud."], "kill": ["jk_jack", 999999]},
	"pet_dinky": {"npc": {"model": "ra_dinky", "scale": 1.0}, "says": ["Dinky boils, very quietly, to show she can.", "Dinky has seen a hill. She's thinking about it.", "Toot."]},
	"pet_barnacle": {"npc": {"model": "crab", "tint": {"body": "#3f7f86"}, "scale": 0.3}, "says": ["Barnacle has your shoelace, and won't be discussing it.", "Barnacle waves the big claw. You wave back. It wasn't waving at you."], "kill": ["gi_crab", 999999]},
	"pet_smudge": {"npc": {"model": "dust_sheet", "scale": 0.42}, "says": ["Smudge has gone under the table, and thinks you can't see it.", "Smudge says boo. You say boo. Everybody is very happy."], "kill": ["n13_lady", 999999]},
	"pet_twig": {"npc": {"model": "critter", "tint": {"body": "#6a4a2a", "wing": "#4a7a2f"}, "scale": 0.9}, "says": ["Twig is watching you hold that axe.", "Twig has buried something. It was yours."], "do": ["chop", 3500]},
	"pet_pebble": {"npc": {"model": "crab", "tint": {"body": "#8f8a80", "wing": "#6a655c"}, "scale": 0.4}, "says": ["Pebble sits very still until you stop looking.", "Pebble has met your pickaxe, and has notes."], "do": ["mine", 3500]},
	"pet_nip": {"npc": {"model": "crab", "tint": {"body": "#d86a3a", "wing": "#a8482a"}, "scale": 0.42}, "says": ["Nip offers you a very small claw to shake.", "Nip goes left. Nip always goes left."], "do": ["fish", 3500]},
	"pet_shiny": {"npc": {"model": "bird", "tint": {"body": "#1a1c24", "wing": "#e8ecf0"}, "scale": 0.8}, "says": ["Shiny has found you a button. It's yours.", "Shiny looks at your ring and thinks."], "do": ["steal", 3000]},
	"pet_tuft": {"npc": {"model": "lynx", "scale": 0.4}, "says": ["Tuft pounces on your shadow and wins.", "Tuft is asleep on her feet. She'll deny it."], "do": ["hunt", 1500]},
	"pet_hop": {"npc": {"model": "frog", "tint": {"body": "#6a9a3a"}, "scale": 0.7}, "says": ["Ribbit.", "Ribbit ribbit."], "do": ["harvest", 1500]},
	"pet_skipper": {"npc": {"model": "bird", "tint": {"body": "#f0f0ec", "wing": "#8a9098"}, "scale": 0.95}, "says": ["Skipper would have tacked by now.", "Skipper is counting the biscuits."], "do": ["salvage", 700]},
	"pet_ember": {"npc": {"model": "newt", "tint": {"body": "#e8682a", "wing": "#f0b040"}, "scale": 0.8}, "says": ["Ember has made the kettle boil by sitting near it.", "Ember is toasting something. You hope it's bread."], "do": ["light", 3500]}}

func tables() -> Dictionary:
	var npcs := {}
	for p: String in PETS:
		var row: Dictionary = PETS[p].npc.duplicate()
		row.merge({"name": DB_NAMES[p], "examine": "It's decided you're its person.", "options": ["Pet", "Pick-up"], "called": true})
		npcs[p] = row
	return {"NPCS": npcs, "COLLECTION": {"Pets": PETS.keys()},
		"LOOKS": {"pet_ossie": {"skin": "#e4e0d0", "hair": "#e4e0d0", "shirt": "#4a2a5a", "legs": "#4a2a5a", "head": "#e8c040", "trim": "#e8c040", "feet": "#3a2a20", "cape": "#5a2a6a", "show": [], "parts": ["skull_head", "ribs", "limb_bones", "crown", "cape"]}}}
const DB_NAMES := {"pet_dinky": "Dinky", "pet_moth": "Bombazine", "pet_smudge": "Smudge", "pet_barnacle": "Barnacle", "pet_flake": "Flake", "pet_knit": "Purl", "pet_cole": "Coal", "pet_wee": "Wee Hroald", "pet_kid": "Kid", "pet_blot": "Blot", "pet_tantrum": "Tantrum", "pet_sprig": "Sprig", "pet_clink": "Clink", "pet_ossie": "Ossie", "pet_cinder": "Cinder", "pet_squeak": "Squeak", "pet_ding": "Ding", "pet_tenth": "Tenth", "pet_twig": "Twig", "pet_pebble": "Pebble", "pet_nip": "Nip", "pet_shiny": "Shiny", "pet_tuft": "Tuft", "pet_hop": "Hop", "pet_skipper": "Skipper", "pet_ember": "Ember"}

func gifts() -> Array: return PETS.keys()
func item_options(item: String) -> Array: return ["Let-out"] if PETS.has(item) else []

func item_act(item: String, _slot: int, opt: String) -> bool:
	if not PETS.has(item) or opt != "Let-out": return false
	if Game.flags.get("pet", "") != "": Game.say("One at a time. They talk about each other."); return true
	Game.remove_item(item)
	Game.flags["pet"] = item
	Game.say("%s shakes itself, looks round and falls in behind you." % DB.item_name(item))
	return true

func npc_act(n: Npc, opt: String) -> bool:
	if not PETS.has(n.id): return false
	if opt == "Pet":
		var line: String = PETS[n.id].says.pick_random()
		n.play("attack", 0.6)
		if line.begins_with(n.def.name): Game.say(line)
		else: n.say(line)
	elif not Game.can_hold(n.id): Game.no_room("There's no room in your satchel, and it isn't going in on top of the fish.")
	else:
		Game.flags.erase("pet")
		Game.give(n.id)
		_gone()
		Game.say("%s climbs into your satchel." % DB.item_name(n.id))
	return true

static var _out: Npc
func _gone() -> void:
	if is_instance_valid(_out): Game.world.remove_npc(_out)
	_out = null

func started() -> void: _out = null

## Keeps the pet at the player's heels, through doors, ships and teleports.
func tick() -> void:
	var id: String = Game.flags.get("pet", "")
	var p: Player = Game.player
	if id == "" or not PETS.has(id):
		if is_instance_valid(_out): _gone()
		return
	if Game.aboard or p.dying:
		_gone()
		return
	if not is_instance_valid(_out) or _out.id != id or _out.dist(p.tile) > 12 or not Game.world.same_floor(_out.tile, p.tile):
		_gone()
		var at := p.tile
		for d: Vector2i in Paths.STEPS: if Game.world.can_step(p.tile, d): at = p.tile + d; break
		_out = Game.world._add_npc(id, at, 0)
		_out.temp = true
		_out.scripted = true
		Game.world._wake()
		return
	if _out.dist(p.tile) <= 1: _out.face_target = p if randf() < 0.1 else _out.face_target; return
	_out.face_target = null
	var way := Game.world.path_to_entity(_out.tile, p)
	if way.is_empty(): return
	var steps: Array[Vector2i] = [way[0]]
	if way.size() > 2: steps.append(way[1])
	_out.travel(steps)

## They choose you, not the other way round.
func _meet(id: String) -> void:
	if Game.owns(id) or Game.flags.get("pet", "") == id: return
	if Game.flags.get("pet", "") == "" and not Game.aboard:
		Game.flags["pet"] = id
		Game.find(id)
		Game.say("You have a funny feeling you're being followed. It's %s." % DB.item_name(id), Color("#7f0000"))
	else:
		Game.give(id)
		Game.say("Something climbs into your satchel and makes itself at home. It's %s." % DB.item_name(id), Color("#7f0000"))
	Sfx.jingle("rare_drop")

func killed(n: Npc) -> void:
	for p: String in PETS: if PETS[p].has("kill") and PETS[p].kill[0] == n.id and randf() * float(PETS[p].kill[1]) < 1.0: _meet(p)

func noted(kind: String, _what: String, _n: int) -> void:
	for p: String in PETS: if PETS[p].has("do") and PETS[p].do[0] == kind and randf() * float(PETS[p].do[1]) < 1.0: _meet(p)

func shots(t: Node) -> void:
	for a: Array in [["pet_ossie", 60, 66], ["pet_cinder", 61, 66], ["pet_ding", 62, 67], ["pet_squeak", 63, 66], ["pet_tuft", 64, 66], ["pet_pebble", 65, 67], ["pet_shiny", 66, 66], ["pet_twig", 60, 68], ["pet_nip", 62, 69], ["pet_hop", 64, 68], ["pet_skipper", 66, 68], ["pet_ember", 65, 69]]:
		var n := Game.world._add_npc(a[0], Vector2i(a[1], a[2]), 0)
		n.scripted = true
		n._facing = 0.0
	t.go(63, 70, 0, 40, 9)
	await t.snap("pets", 1.5)
	t.go(63, 63, 0, 40, 18)
	await t.snap("square", 6.0)
	t.go(52, 57, -60, 45, 13)
	await t.snap("bank", 4.0)
	t.go(101, 26, 0, 42, 16)
	await t.snap("mine", 5.0)
	Game.hud.windows.open_rankings("")
	await t.snap("rank", 0.4)
	Game.hud.windows.open_settings()
	await t.snap("settings", 0.4)
	Game.hud.close_windows()

func test(t: Node) -> void:
	var p: Player = Game.player
	t.check(DB_NAMES.size() == PETS.size(), "every pet has a name")
	for id: String in PETS:
		t.check(DB.items.has(id) and DB.item_name(id) == DB.NPCS[id].name, "%s is an item and an animal" % id)
		if PETS[id].has("kill"): t.check(DB.NPCS.has(PETS[id].kill[0]), "%s comes from a monster that exists" % id)
	_meet("pet_twig")
	t.ticks(2)
	t.check(is_instance_valid(_out) and _out.id == "pet_twig", "a pet turns up")
	_meet("pet_nip")
	t.check(Game.has("pet_nip"), "a second one waits in the bag")
	_meet("pet_twig")
	t.check(not Game.has("pet_twig"), "nobody gets the same one twice")
	p.walk_to(Vector2i(63, 76))
	t.until(func() -> bool: return p.path.is_empty(), 60)
	t.ticks(4)
	t.check(_out.dist(p.tile) <= 2, "it keeps up")
	p.teleport(Vector2i(100, 28))
	t.ticks(2)
	t.check(is_instance_valid(_out) and _out.dist(p.tile) <= 2, "and follows through a teleport")
	npc_act(_out, "Pick-up")
	t.ticks(2)
	t.check(Game.has("pet_twig") and not is_instance_valid(_out), "it goes back in the bag")
	item_act("pet_nip", 0, "Let-out")
	t.ticks(1)
	t.check(_out.id == "pet_nip" and not Game.has("pet_nip"), "and another comes out")
	Game.flags.erase("pet")
	t.ticks(1)
	# Special attacks
	t.fresh(80)
	Game.equip = {"weapon": {"id": "tollhammer", "qty": 1}}
	var cow: Npc = t.npc("cow")
	t.near(cow)
	Combat.arm()
	t.check(Game.special_on, "the flourish is armed")
	p.interact(cow, "Attack")
	t.until(func() -> bool: return not Game.special_on, 20)
	t.check(Game.special_energy <= 51.0 and (cow.hp < cow.max_hp or cow.dead), "Toll uses up what was wound, and can't miss")
	p.stop(); Game.special_energy = 41.0; Combat.arm()
	t.check(not Game.special_on and Combat.windup() == 3, "three more blows before there's another")
	Game.auto_retaliate = false; p.stop(); t.ticks(60); Game.auto_retaliate = true; t.check(Combat.windup() == 3, "waiting does nothing")
	for i in 60: if Combat.windup() > 0: cow.dead = false; cow.hp = cow.max_hp; Combat.player_attack(p, cow)
	t.check(Combat.windup() == 0, "landing them does")
	for i: String in DB.items: if DB.items[i].has("special"): t.check(DB.SPECIALS.has(DB.items[i].special), "%s has a flourish that exists" % i)
	Game.equip.clear()
