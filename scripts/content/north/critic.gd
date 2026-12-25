extends RefCounted
## Dinner for One Ogre, and Grumbold's reviews of everything the player can cook.
## Game.flags: grum_dishes (ids, in order), fancy_day.
const North := preload("north.gd")
const Map := preload("map.gd")
const COURSES := [["baked_potato", 2], ["lobster", 2], ["cake", 2]]
const ROCKS := ["TRAVELLER. STRINGY. TASTED OF WORRY. ONE STAR.", "TAX COLLECTOR. VERY RICH. TWO STAR. WOULD NOT EAT AGAIN. CAN NOT.", "GOAT. SAME AS LAST GOAT. ONE STAR.", "KNIGHT. TOO MUCH PACKAGING. ONE STAR.", "BERRIES. WAS NOT EVEN COOKED. HALF STAR. LONELY PLATE."]
const FANCY := ["trout", "bread", "salmon", "boar", "baked_potato", "cake", "miners_pasty", "tuna", "lobster", "boar_pie", "swordfish", "shortbread"]
const WORDS := {1: ["SMALL.", "WAS THAT IT?", "DID NOT NOTICE EATING IT."], 2: ["FILLED A HOLE. SMALL HOLE.", "HAD WORSE. WAS A BOOT."], 3: ["SOLID. HONEST. LIKE A HILL.", "CHEWED IT TWICE. ON PURPOSE."], 4: ["CLOSED EYES FOR A BIT.", "TOLD THE OTHERS. THEY ARE JEALOUS."], 5: ["CRIED. SMALL TEAR. BIG FOR YOU.", "WILL CARVE THIS ONE DEEP."]}

static func flag(k: String) -> int: return North.flag(k)
static func dishes() -> Array: return Game.flags.get("grum_dishes", [])

static func paint() -> void:
	for o: WorldObject in Game.world.of("star_stone") + Game.world.of("ogre_table"):
		match o.id:
			"star_stone": o.visible = int(o.data.star) < dishes().size()
			"ogre_table": o.set_model("ogre_table_laid" if Quest.stage("ogre") >= 3 else "ogre_table")

## False lets the game carry on, for the doors that lead somewhere.
static func act(o: Entity, opt: String) -> bool:
	match o.id:
		"carved_rock": _read((o as WorldObject).data.rock)
		"star_stone":
			var k := maxi(0, dishes().size() - Map.STARS.size()) + int((o as WorldObject).data.star)
			if k < dishes().size(): var d: String = dishes()[k]; Game.say("%s. %s %s." % [DB.item_name(d).to_upper(), WORDS[stars(d)][k % WORDS[stars(d)].size()], _star_text(stars(d))], Color("#5a3a1a"))
		"ogre_table":
			if opt == "Look-at": Game.say("It has one seat. The other side of it has never been used."); return true
			_lay()
		"grumbolds_pot": _pot_menu()
		"haulage_door":
			if not Quest.done("ogre"): Game.say("An ogre's voice says \"NO\", a long way in. You might ask whoever is in charge of the ogres."); return true
			Game.note("open", "haulage")
			Actions.travel_fade(Vector2i((o as WorldObject).data.to[0], (o as WorldObject).data.to[1]), "You walk the old haulage way. Somebody very large moves over to let you past.")
	return true

static func _read(n: int) -> void:
	Game.say(ROCKS[n], Color("#5a3a1a"))
	if Quest.started("ogre"): return
	North.chat(null, func(t: Talk) -> void:
		await t.note("\"%s\" It's been carved with a chisel, deeply, by somebody who meant it." % ROCKS[n])
		await t.me("These are reviews. Somebody is reviewing everything they eat. Including... Hm.")
		if await Quest.offer(t, "ogre", "I should find this critic a proper meal.", "I should be somewhere else."):
			North.calm()
			await t.note("The chips lead south-east. You carry a pan where it can be seen. The ogres look at it, and then at you, and let you by."))

# ---------------------------------------------------------------- the dinner
static func talk(t: Talk) -> void:
	match Quest.stage("ogre"):
		0: await t.npc("SMALL. BONY. WOULD NEED SAUCE."); await t.note("He goes back to his chisel. There are carved rocks all over these hills. Perhaps you should read one.")
		1:
			await t.npc("YOU ARE NOT DINNER. YOU HAVE PAN.")
			await t.me("I thought I might cook something. For you. Instead of... me.")
			await t.npc("NOBODY OFFERED BEFORE. THEY SCREAM. THEN GRUMBOLD REVIEWS SCREAM.")
			await t.npc("THREE COURSE. TWO PLATE OF EACH. GRUMBOLD WILL NOT SAY WHAT. GRUMBOLD WILL DESCRIBE.")
			Quest.to("ogre", 2)
			await _clues(t)
		2: await _clues(t)
		3: await _eat(t)
		_:
			await t.npc(["SIT. EAT SOMETHING. YOU ARE THIN AS A REVIEW.", "GRUMBOLD THOUGHT OF A NEW WORD. IT IS \"SUCCULENT\".", "THE OTHERS WANT TO TRY CAKE. GRUMBOLD SAID MAYBE."].pick_random())
			while true:
				match await t.ask(["What do you fancy today?", "I've brought you something to try.", "How many dishes have you had?", "Goodbye."]):
					0: await _fancy(t)
					1: t.leave(); serve_menu(); return
					2: await t.npc("%d DISH. %s" % [dishes().size(), "BRING EIGHT, GET SPOON. BRING TWENTY, GET HAT." if dishes().size() < 8 else ("TWENTY AND YOU GET HAT." if dishes().size() < 20 else "YOU HAVE HAT. KEEP GOING. GRUMBOLD HAS MORE ROCK.")])
					_: return

static func _clues(t: Talk) -> void:
	await t.npc("FIRST. \"IT WAS NEVER BORN, BUT IT WEARS A COAT.\"")
	await t.npc("SECOND. \"A KING WITH HIS BONES ON THE OUTSIDE.\"")
	await t.npc("THIRD. \"ROUND, WITH A FIRE ON TOP. IT WAS FOR SOMEBODY ELSE.\"")
	await t.npc("AND A CANDLE. LAY THE TABLE. IF YOU CAN NOT COOK IT, BUY IT. GRUMBOLD WILL NOT ASK.")

static func _lay() -> void:
	match Quest.stage("ogre"):
		0, 1: Game.say("It's somebody's table. You should ask him first. He's looking at you as if you were on it already."); return
		2: pass
		3: Game.say("It looks very nice. Tell Grumbold."); return
		_: Game.say("There are two seats at it now. The second one is a bit small. It's about your size."); return
	var right := COURSES.filter(func(c: Array) -> bool: return Game.has(c[0], c[1])).size()
	if right < 3 or not Game.has("candle"):
		Game.say("Going by what he said, you have %s of the three courses, two plates of each%s." % [["none", "one", "two", "all"][right], "" if Game.has("candle") else ", and no candle"])
		return
	for c: Array in COURSES: Game.remove_item(c[0], c[1])
	Game.remove_item("candle")
	Quest.to("ogre", 3)
	paint()
	Sfx.play("cook", 0.5)
	Game.player.model.play("use", 0.8)
	Game.say("A potato in its coat. A bellclaw in its armour. Somebody else's birthday cake. You light the candle. It looks quite good, for a rock.")

static func _eat(t: Talk) -> void:
	await t.note("Grumbold sits down. He eats the potatoes. He eats the bellclaws, bones first.")
	await t.note("He looks at the cake for a long time. Then he blows out the candle, and eats that too.")
	await t.npc("FOOD WAS GOOD.")
	await t.me("How many stars?")
	await t.npc("...")
	await t.note("He doesn't pick up the chisel. He doesn't get up, either. He wasn't hungry. He doesn't like eating alone.")
	await t.npc("SIT DOWN. THEN STARS.")
	Quest.finish("ogre")
	North.calm()
	paint()
	await t.note("You sit down. Nobody says anything for a while. It's a good while.")
	await t.npc("FIVE. DO NOT TELL ANYBODY. USE THE POT. USE THE OLD TUNNEL. BRING GRUMBOLD THINGS THAT GRUMBOLD HAS NOT HAD.")

# ---------------------------------------------------------------- star ratings
static func stars(id: String) -> int:
	var h := int(DB.items[id].get("heal", 1))
	return 1 if h <= 4 else (2 if h <= 7 else (3 if h <= 10 else (4 if h <= 13 else 5)))
static func _star_text(n: int) -> String: return ["NO STAR", "ONE STAR", "TWO STAR", "THREE STAR", "FOUR STAR", "FIVE STAR"][n]
static func todays() -> String: return FANCY[North.day() / 7 % FANCY.size()]

static func _fancy(t: Talk) -> void:
	if flag("fancy_day") == North.day(): await t.npc("GRUMBOLD HAD IT. GRUMBOLD IS THINKING ABOUT IT. COME TOMORROW."); return
	await t.npc("TODAY GRUMBOLD THINKS OF: %s. ONE. GRUMBOLD WILL PAY." % DB.item_name(todays()).to_upper())
	if not Game.has(todays()) or await t.ask(["Here you are.", "I'll see what I can do."]) != 0: return
	Game.remove_item(todays())
	Game.flags["fancy_day"] = North.day()
	var pay := 150 * stars(todays())
	Game.give("coins", pay)
	Game.add_xp("cooking", 45.0 * int(DB.items[todays()].heal))
	await t.npc("YES. THAT. %d COINS. FROM THE TAX COLLECTOR." % pay)

static func serve_menu() -> void:
	if not Quest.done("ogre"): Game.say("He'd only start with your arm. He needs a proper invitation to dinner."); return
	var list: Array = []
	for s: Variant in Game.inv: if s != null and DB.items[s.id].has("heal") and not s.id in dishes() and not s.id in list: list.append(s.id)
	if list.is_empty(): Game.say("You have nothing he hasn't had. He's had: %d dishes." % dishes().size()); return
	Game.hud.pick("What will Grumbold try?", list.map(func(i: String) -> String: return DB.item_name(i)) + ["Nothing."], func(i: int) -> void: if i < list.size(): serve(list[i]))

static func serve(id: String) -> void:
	if not Quest.done("ogre"): Game.say("Grumbold sniffs it. \"NOT ON A PLATE,\" he says."); return
	if id in dishes(): Game.say("\"HAD IT,\" says Grumbold, and points at a rock."); return
	if not Game.remove_item(id): return
	Game.flags["grum_dishes"] = dishes() + [id]
	var n := stars(id)
	Game.add_xp("cooking", 60.0 + 25.0 * int(DB.items[id].heal))
	Game.give("coins", 40 * n)
	Game.note("cook", "grumbold")
	Sfx.play("eat")
	for g: Npc in Game.world.npcs: if g.id == "grumbold": g.say(_star_text(n) + ".", 3.0); g.play("slash", 0.8)
	Game.say("\"%s %s.\" He carves it on a rock. Dishes reviewed: %d." % [WORDS[n].pick_random(), _star_text(n), dishes().size()], Color("#5a3a1a"))
	paint()
	if dishes().size() == 8: Game.give("tasting_spoon"); Game.say("Grumbold gives you his second-best spoon. It's as long as your arm. \"FOR TASTING,\" he says. \"OR HITTING.\"", Color("#7f0000"))
	if dishes().size() == 20: Game.give("star_hat"); Game.say("Grumbold puts a very tall hat on your head, with one finger. Everything you eat will do you a little more good.", Color("#7f0000"))

# ---------------------------------------------------------------- the pot
static func _recipe(raw: String) -> Dictionary:
	for r in DB.recipes: if r.skill == "cooking" and r.station == "cook" and r["in"].size() == 1 and r["in"].has(raw) and int(r["in"][raw]) == 1 and DB.items[r.out].has("heal"): return r
	return {}

static func _pot_menu() -> void:
	if not Quest.done("ogre"): Game.say("Something in it looks back at you. It is Grumbold's pot. You'd want to be asked."); return
	var list: Array = []
	for s: Variant in Game.inv: if s != null and not s.id in list and not _recipe(s.id).is_empty(): list.append(s.id)
	if list.is_empty(): Game.say("You have nothing raw to put in it."); return
	if list.size() == 1: cook_five(list[0]); return
	Game.hud.pick("What goes in the pot?", list.map(func(i: String) -> String: return DB.item_name(i)) + ["Nothing."], func(i: int) -> void: if i < list.size(): cook_five(list[i]))

## Five at a time, never burned. The pot does part of the work, so each one teaches a little less.
static func cook_five(raw: String) -> void:
	if not Quest.done("ogre"): Game.say("It is Grumbold's pot. You'd want to be asked."); return
	var r := _recipe(raw)
	if r.is_empty(): Game.say("That doesn't want boiling."); return
	if not Actions.need("cooking", r.level, "cook that"): return
	var p: Player = Game.player
	p.stop()
	p.start("use", 10, func() -> bool:
		var n := mini(5, Game.count(raw))
		if n == 0: return false
		Game.remove_item(raw, n)
		Game.give(r.out, n)
		Game.add_xp("cooking", float(r.xp) * n * 0.6)
		Game.event("cook")
		Game.note("cook", r.out, n)
		Sfx.play("cook", 0.7)
		Game.say("The pot goes round once, and %d of them come up done." % n if n > 1 else "The pot goes round once, and it comes up done.")
		return Game.has(raw), 4)
