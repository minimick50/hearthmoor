class_name Combat
extends RefCounted
## How a blow is worked out: how good the attacker is against how good the defender is, and then how hard it lands. The rhythm is in beat.gd.


static func prayer_mult(stat: String) -> float:
	return Vows.more(stat)

static func hit_chance(atk: float, dfn: float) -> float:
	if atk > dfn: return 1.0 - (dfn + 2.0) / (2.0 * (atk + 1.0))
	return atk / (2.0 * (dfn + 1.0))

static func style() -> String:
	if Game.autocast != "": return "magic"
	return "ranged" if Game.weapon().has("range") else "melee"

## Everybody knows a little more than nothing.
const START := 9
static func effective(stat: String) -> int: return int(floorf(Game.cur(stat) * prayer_mult(stat))) + START

static func attack_roll(kind: String) -> int:
	var sure := Moods.aim() * Moods.handy() * Sets.aim()
	match kind:
		"ranged": return int(effective("ranged") * (Game.bonus("atk_ranged") + 64) * sure)
		"magic": return int(effective("magic") * (Game.bonus("atk_magic") + 64) * sure)
	return int(effective("attack") * (Game.bonus("atk_melee") + 64) * Knacks.more("attack") * sure)

static func max_hit(kind: String, spell := "") -> int: return int(heft(kind, spell))
## The hardest that you can hit, before it is rounded. Which way it is rounded is a matter of luck, so that every little counts.
static func heft(kind: String, spell := "") -> float:
	match kind:
		"ranged": return (effective("ranged") * (Game.bonus("rstr") + 64) + 320) / 640.0 * Moods.weight() * Sets.hard()
		"magic": return DB.spell(spell).max * cast_weight(spell) * (1.0 + Game.bonus("mdmg") / 100.0) * Weather.help("spell") * Moods.weight() * Sets.hard()
	return (effective("strength") * (Game.bonus("str") + 64.0 * swing()) + 320) / 640.0 * Knacks.more("strength") * Moods.weight() * Sets.hard()
## Whatever takes longer to swing comes down harder, or nobody would ever pick up anything bigger than a paring knife. Later on the weapon
## itself does most of the work, and this fades away: none of it is left at level 90.
static func swing() -> float:
	if not Game.equip.has("weapon"): return 1.0
	return lerpf(1.0, pow(int(Game.weapon().get("speed", 4)) / 3.0, 1.12), clampf((90.0 - Game.lvl("strength")) / 70.0, 0.0, 1.0))
static func lucky(n: float) -> int: return int(n) + (1 if randf() < n - int(n) else 0)

static func defence_roll(kind: String) -> int:
	var d := effective("defence")
	if kind == "magic": d = int(0.7 * effective("magic") + 0.3 * d)
	return int(d * (Game.bonus("def_" + kind) + 64) * Moods.guard())

## guard in a monster's row makes it harder or easier to hit with one kind of attack: {"melee": 1.0, "ranged": 1.4, "magic": 0.6}.
static func npc_def_roll(n: Npc, kind := "melee") -> int: return int((int(n.def.def) + 9) * 64 * float(n.def.get("guard", {}).get(kind, 1.0)))

const ELEMENTS := {"air": "#e8eef5", "water": "#3f78e8", "earth": "#8f6a32", "fire": "#f0501e"}
## What each kind of weather is like when it's thrown at somebody: ticks between one and the next, how heavy it is, and what is said about it.
const CASTS := {"air": [4, 0.84, "Quick."], "water": [5, 1.0, "Whatever's soaked hits you 20% softer for a while."], "earth": [6, 1.26, "Slow and heavy."], "fire": [5, 0.92, "It goes on burning for a moment."]}
static func element(spell: String) -> String:
	if spell == "" or DB.spell(spell).has("hedge"): return ""
	for e: String in ELEMENTS: if DB.spell(spell).get("col", "") == ELEMENTS[e]: return e
	return ""
static func cast_speed(spell: String) -> int: return CASTS[element(spell)][0] if element(spell) != "" else 5
static func cast_weight(spell: String) -> float: return CASTS[element(spell)][1] if element(spell) != "" else 1.0
## What is left behind when it has landed.
static func _after(p: Player, n: Npc, spell: String, dmg: int, delay: int) -> void:
	match element(spell):
		"water": Game.world.later(delay, func() -> void: if is_instance_valid(n): n.soaked = Game.ticks + 14)
		"fire": for k in 2: Game.world.later(delay + 2 + k * 2, func() -> void: if is_instance_valid(n) and not n.dead and lucky(dmg * 0.08) > 0: land(p, n, lucky(dmg * 0.08), "magic", true))

## True if a monster is weak to this spell. element in its row is air, water, earth or fire.
static func weak_to(n: Npc, spell: String) -> bool: return spell != "" and n.def.has("element") and DB.spell(spell).get("col", "") == ELEMENTS[n.def.element]

## The special attack of the weapon in hand, or an empty row.
static func special() -> Dictionary: return DB.SPECIALS.get(Game.weapon().get("special", ""), {})

## A flourish has to be wound up, and what winds it up is hitting things. This is how many more blows have to land.
const WIND := 3.0
static func windup() -> int: return 0 if special().is_empty() else maxi(0, ceili((float(special().cost) - Game.special_energy) / WIND))
static func whole_wind(id: String) -> int: return ceili(float(DB.SPECIALS[id].cost) / WIND)

## Turns the special attack on or off for the next blow.
static func arm() -> void:
	var sp := special()
	if sp.is_empty(): Game.say("There's nothing special about this weapon."); return
	if not Game.special_on and windup() > 0: Game.say("Not yet. Land %s first." % Count.many(windup(), "more blow")); return
	Game.special_on = not Game.special_on
	Game.stats_changed.emit()

## Captain Rhea's helm: better against whatever you know all about.
## Somebody who has read up on a creature does a little better as well.
static func hunting(n: Npc) -> float: return (1.15 if Game.equip.has("head") and Game.equip.head.id == "rhea_helm" and Field.hat(n.id) else 1.0) * Beasts.edge(n.id)

## Returns false if the attack could not be made.
static func player_attack(p: Player, n: Npc, once := "") -> bool:
	if n.def.has("slayer") and Game.lvl("slayer") < int(n.def.slayer):
		Game.say("You need level %d Lore before you can hurt one of these." % n.def.slayer)
		return false
	if n.id == "hollow_king" and Game.quests.king < 3:
		Game.say("A cold force holds you back.")
		return false
	var spell := once if once != "" else Game.autocast
	var kind := "magic" if spell != "" else style()
	var out_of := false
	var thrown_col := Color(Game.weapon().get("col", "#ffffff"))
	var is_thrown: bool = kind == "ranged" and Game.weapon().get("thrown", false)
	var speed: int = cast_speed(spell) if kind == "magic" else Game.weapon().get("speed", 4)
	if kind == "magic":
		if not Actions.can_cast(spell): return false
		Actions.spend_runes(spell, n)
	elif kind == "ranged":
		var thrown: bool = Game.weapon().get("thrown", false)
		if not thrown and not Game.equip.has("ammo"):
			Game.say("You reach for an arrow and find none.")
			return false
		var from := "weapon" if thrown else "ammo"
		var am: Dictionary = Game.equip[from]
		var spent := not Knacks.lucky("ranged") and not Sets.spares("arrows")
		if spent: am.qty = int(am.qty) - 1
		out_of = am.qty <= 0
		if spent and not thrown and randf() < 0.75: Game.world.later(3, func() -> void: Game.world.drop_item(am.id, 1, n.tile))
	p.attack_cd = speed
	Vows.hitting(n)
	var sp := {}
	if Game.special_on and kind != "magic":
		sp = special()
		if sp.has("far") and n.dist(p.tile) < int(sp.far): Game.say("Too close for %s." % sp.name); sp = {}
		if not sp.is_empty():
			Game.special_energy -= float(sp.cost)
			Game.say("%s!" % sp.name, Color("#7f0000"))
			Game.world.burst(p.position + Vector3(0, 1.4, 0), Color("#ffd860"), 14)
			Sfx.play("smith", 0.5)
			Game.note("special", Game.weapon().special)
		Game.special_on = false
		Game.stats_changed.emit()
	var dmg := 0
	var weak := weak_to(n, spell)
	var beat := Beat.reward(n)
	var after := hunting(n)
	# A bread knife goes there, and then it comes back.
	var saws: bool = kind == "melee" and Game.weapon().get("model", "") == "breadknife"
	# A cleaver never lands lightly.
	var cleaves: bool = kind == "melee" and Game.weapon().get("model", "") == "cleaver"
	var hit: bool = randf() < hit_chance(attack_roll(kind) * after * (1.3 if weak else 1.0) * float(sp.get("acc", 1.0)), npc_def_roll(n, kind)) or sp.get("sure", false) or beat[1]
	var top := lucky(heft(kind, spell) * after * (1.2 if weak else 1.0) * float(sp.get("dmg", 1.0)) * float(beat[0]) * (0.55 if saws else 1.0))
	if hit: dmg = randi_range(maxi(1 if top > 0 else 0, int(top * 0.34) if cleaves else 0), top)
	dmg = mini(dmg, n.hp)
	var delay := 0
	match kind:
		"magic":
			p.model.play("cast", 0.8)
			Sfx.play("magic", 0.7)
			delay = 1 + n.dist(p.tile) / 4
			Game.world.projectile(p, n, Color(DB.spell(spell).col), delay, true)
			# Some spells hold on. Bosses shake it off in a moment.
			if hit and DB.spell(spell).has("hold"): n.stun = maxi(n.stun, 1 if n.def.get("boss", false) else int(DB.spell(spell).hold))
			if hit: _hedge(p, n, DB.spell(spell), dmg, delay); _after(p, n, spell, dmg, delay)
			Game.add_xp("magic", float(DB.spell(spell).xp))
			Game.note("cast", spell)
		"ranged":
			p.model.play("bow" if not is_thrown else "slash", 0.7)
			Sfx.play("bow", 0.7)
			delay = 1 + n.dist(p.tile) / 6
			Game.world.projectile(p, n, thrown_col if is_thrown else Color("#b58a55"), delay, is_thrown)
		_:
			var md: String = Game.weapon().get("model", "")
			p.model.play("stab" if md in ["paring", "dagger", "toasting_fork", ""] else "slash", 0.6)
	if out_of:
		Game.equip.erase("weapon" if is_thrown else "ammo")
		if is_thrown:
			Game.say("That was your last one.")
		Game.equip_changed.emit()
	if not sp.is_empty():
		if sp.has("heal") and dmg > 0: Game.heal(ceili(dmg * float(sp.heal)))
		if sp.has("stun"): n.stun = maxi(n.stun, 1 if n.def.get("boss", false) else int(sp.stun))
		for k in int(sp.get("hits", 1)) - 1:
			var again := randi_range(1, top) if randf() < hit_chance(attack_roll(kind) * float(sp.get("acc", 1.0)), npc_def_roll(n, kind)) else 0
			Game.world.later(1, func() -> void: if is_instance_valid(n): land(p, n, again, kind, again > 0))
		if sp.has("round"):
			for o in Game.world.npcs.duplicate():
				if o == n or o.dead or not o.awake or not o.attackable() or o.max_hp <= 0 or o.dist(p.tile) > int(sp.round) or not Game.world.same_floor(o.tile, p.tile) or o.target != p: continue
				land(p, o, randi_range(1, top) if randf() < hit_chance(attack_roll(kind), npc_def_roll(o, kind)) else 0, kind, true)
	if saws:
		var back := randi_range(1, top) if randf() < hit_chance(attack_roll(kind) * after, npc_def_roll(n, kind)) else 0
		Game.world.later(1, func() -> void: if is_instance_valid(n): land(p, n, back, kind, back > 0))
	if hit and dmg > 0:
		Moods.used()
		if sp.is_empty() and Game.special_energy < 60.0: Game.special_energy = minf(60.0, Game.special_energy + WIND); Game.stats_changed.emit()
		if Sets.twice():
			var second := randi_range(1, top)
			Game.world.later(delay + 1, func() -> void: if is_instance_valid(n): land(p, n, second, kind, true))
	if delay == 0: land(p, n, dmg, kind, hit)
	else: Game.world.later(delay, func() -> void: land(p, n, dmg, kind, hit))
	return true

## The hedge spells do something besides hurt: burn (over time), chill (slower blows), spread (to its friends) or drain (some comes back to you).
static func _hedge(p: Player, n: Npc, s: Dictionary, dmg: int, delay: int) -> void:
	match s.get("hedge", ""):
		"burn":
			var each := ceili(dmg * 0.1)
			for k in 4: Game.world.later(delay + 2 + k * 2, func() -> void: if is_instance_valid(n) and not n.dead: land(p, n, each, "magic", true))
		"chill": n.attack_cd += 1 if n.def.get("boss", false) else 3
		"spread":
			var near := Game.world.npcs.filter(func(o: Npc) -> bool: return o != n and o.awake and not o.dead and o.attackable() and o.dist(n.tile) <= 1 and (o.id == n.id or o.target == p) and Game.world.same_floor(o.tile, n.tile))
			for o: Npc in near.slice(0, 5):
				var d := ceili(randi_range(1, max_hit("magic", s.id)) * 0.8) if randf() < hit_chance(attack_roll("magic"), npc_def_roll(o, "magic")) else 0
				Game.world.later(delay, func() -> void: if is_instance_valid(o) and not o.dead: land(p, o, d, "magic", d > 0))
		"drain": Game.heal(ceili(dmg * 0.25))

static func land(p: Player, n: Npc, dmg: int, kind: String, hit: bool) -> void:
	if n.dead or not is_instance_valid(n): return
	dmg = mini(dmg, n.hp)
	n.hp -= dmg
	n.last_hit_tick = Game.ticks
	Game.world.hitsplat(n, dmg)
	if kind == "magic" and not hit: Sfx.play("splashspell")
	else: Sfx.play("hit" if dmg > 0 else "block", 0.7)
	n.play("block", 0.4)
	if dmg > 0 and n.hp > 0 and randf() < 0.5: Sfx.shout(n, "hurt")
	n.how = kind
	# When somebody else's game looks after it, that is where it is decided what it does about this.
	var theirs := Company.hit(n, dmg, kind)
	if not theirs and n.target == null and not p.dying: n.target = p; n.attack_cd = maxi(n.attack_cd, 1)
	# Straw teaches less than whatever is trying to kill you.
	Moods.teach(dmg if not n.def.get("spar", false) else dmg / 3, kind)
	if theirs: n.hp = maxi(1, n.hp)
	elif n.hp <= 0: kill(p, n, kind)

static func npc_attack(n: Npc, p: Player, kind: String, force := 1.0) -> void:
	# acc is the monster's accuracy. Weak ones have a large minus, so they mostly miss.
	var roll := (int(n.def.atk) + 9) * maxi(8, 64 + int(n.def.get("acc", 0)))
	var hit := randf() < hit_chance(roll, defence_roll(kind))
	# A light or a heavy blow is rounded by chance, so that it comes out right on the whole.
	var raw := (randi_range(0, int(n.def.max)) if hit else 0) * force * (0.8 if n.soaked > Game.ticks else 1.0)
	var dmg := int(raw) + (1 if randf() < raw - int(raw) else 0)
	if n.def.get("spar", false): dmg = 0
	if not hit:
		Moods.turned(n)
		Field.missed(n)
	if kind == "magic": dmg = lucky(dmg * (1.0 - Sets.effect("spells")))
	dmg = Vows.warded(kind, dmg)
	p.under_attack_by = n
	n.last_hit_tick = Game.ticks
	if randf() < 0.35: Sfx.shout(n, "attack")
	if kind == "melee":
		n.play("slash" if n.def.get("look", "") != "" else "attack", 0.6)
		p.hurt(dmg, n)
		if p.target == null or p.fighting: if p.model.shot == "": p.model.play("block", 0.4)
	else:
		n.play("cast" if kind == "magic" else "bow", 0.7)
		var delay := 1 + n.dist(p.tile) / 5
		var col := Color("#ff6a28") if n.id == "drake" else (Color("#7fe0d8") if kind == "magic" else Color("#b58a55"))
		Game.world.projectile(n, p, col, delay, kind == "magic")
		Game.world.later(delay, func() -> void: if not p.dying: p.hurt(dmg, n))

static func kill(p: Player, n: Npc, kind: String) -> void:
	n.die()
	Sfx.shout(n, "death")
	if n.def.get("boss", false): Sfx.jingle("boss_down")
	if p.target == n: p.stop()
	if p.under_attack_by == n: p.under_attack_by = null
	Game.kills[n.id] = int(Game.kills.get(n.id, 0)) + 1
	Game.event("kill")
	Game.note("kill", n.id)
	Sets.beaten()
	# What only exists in somebody else's story is not part of yours.
	if not n.borrowed: Packs.killed(n)
	if kind == "ranged": Game.event("shoot")
	if kind == "magic": Game.event("cast")
	for d: Array in roll_drops(n.def):
		if d[0] == "coins": d[1] = ceili(int(d[1]) * (1.0 + Sets.effect("coins")))
		Game.world.drop_item(d[0], d[1], n.center_tile())
		Field.found(n, d[0])
		if d.size() > 2:
			Game.say("Something rare: %s. Kills so far: %d." % [Count.thing(d[0]), int(Game.kills[n.id])], Color("#7f0000"))
			Game.note("rare", d[0])
			Sfx.jingle("rare_drop")
	Field.beaten(n)
	_motes_home(n)
	if n.id == "goblin" and Game.quests.ledger == 1 and not Game.has("stolen_ledger"):
		if int(Game.kills.goblin) % 3 == 0 or randf() < 0.3:
			Game.world.drop_item("stolen_ledger", 1, n.center_tile())
			Game.say("The snib drops a chewed ledger.", Color("#7f0000"))
	if n.id == "hollow_king":
		if Game.quests.king == 3:
			Game.give("hollow_crown")
			Game.set_quest("king", 4)
			Game.say("The Hollow King falls. You take his crown.", Color("#7f0000"))
		Game.big_news = Game.ticks

## The motes that were thrown at it go back to a staff of their own kind.
static func _motes_home(n: Npc) -> void:
	var kind: String = Game.weapon().get("infinite", "")
	var back := int(n.motes.get(kind, 0))
	n.motes.clear()
	if back <= 0: return
	Game.give(kind, back)
	if int(Game.flags.get("motes_told", 0)) < 3:
		Game.flags["motes_told"] = int(Game.flags.get("motes_told", 0)) + 1
		Game.say("%s come back to your staff." % Count.items(kind, back))
	if DisplayServer.get_name() == "headless" or not n.awake: return
	var col: Color = {"air_rune": Color("#e8eef5"), "water_rune": Color("#6fa0ff"), "earth_rune": Color("#c09a58"), "fire_rune": Color("#ff9a4a")}.get(kind, Color("#e8d8ff"))
	for i in mini(9, 3 + back / 3):
		var m := MeshInstance3D.new()
		var b := SphereMesh.new()
		b.radius = 0.055; b.height = 0.11; b.radial_segments = 6; b.rings = 3
		m.mesh = b
		m.material_override = Models.tinted(col, true)
		Game.world.effects.add_child(m)
		var from := n.position + Vector3(randf_range(-0.4, 0.4), randf_range(0.2, 1.0), randf_range(-0.4, 0.4))
		var up := from + Vector3(randf_range(-0.5, 0.5), 1.2, randf_range(-0.5, 0.5))
		m.position = from
		var t := m.create_tween()
		t.tween_interval(i * 0.05)
		t.tween_method(func(f: float) -> void:
			var to := Game.player.position + Vector3(0, 1.3, 0)
			m.position = from.lerp(up, f).lerp(up.lerp(to, f), f), 0.0, 1.0, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		t.tween_callback(m.queue_free)

static func roll_drops(def: Dictionary) -> Array:
	var out: Array = []
	for a: Array in def.get("always", []): out.append([a[0], randi_range(a[1], a[2])])
	_roll(def.get("drops", []), out)
	# Rare things are rolled on their own: [item, one in this many kills].
	# A lucky coin from the contract board gives one boss a second go.
	var goes := 1
	if def.get("boss", false) and int(Game.flags.get("lucky", 0)) > 0: goes = 2; Game.flags.erase("lucky")
	for i in goes: for d: Array in def.get("rare", []): if randf() * float(d[1]) < 1.0: out.append([d[0], 1, true])
	return out

static func _roll(list: Array, out: Array) -> void:
	var total := 0
	for d: Array in list: total += int(d[3])
	if total <= 0: return
	var r := randi_range(1, total)
	for d: Array in list:
		r -= int(d[3])
		if r > 0: continue
		if String(d[0]).begins_with("@"): _roll(DB.DROP_TABLES[String(d[0]).substr(1)], out)
		elif d[0] != "nothing": out.append([d[0], randi_range(d[1], d[2])])
		return
