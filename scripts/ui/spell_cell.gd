class_name SpellCell
extends Control
## One spell in the spellbook. The symbol is drawn from its element colour.

var spell: Dictionary
var panels: Panels
var ok := false

func _init() -> void:
	size = Vector2(42, 42)

func refresh() -> void:
	ok = Actions.can_cast(spell.id, true)
	var need := ""
	for r: String in spell.runes: need += "\n%s: %d / %d" % [DB.item_name(r), Game.count(r), spell.runes[r]]
	tooltip_text = "%s (level %d)\n%s%s" % [spell.name, spell.level, ("Hits up to %d. %s" % [spell.max, spell.get("text", "")]).strip_edges() if spell.type == "combat" else spell.get("desc", ""), need]
	queue_redraw()

func _draw() -> void:
	var on: bool = panels.hud.sel_spell == spell.id or Game.autocast == spell.id
	draw_style_box(Ui.button_box(Color("#6a5a3a") if on else Color("#3c352b")), Rect2(Vector2.ZERO, size))
	if on: draw_rect(Rect2(1, 1, size.x - 2, size.y - 2), Color.WHITE, false, 1)
	var c := Color(spell.col) if ok else Color(spell.col).darkened(0.65)
	var m := size / 2.0
	match spell.type:
		"combat":
			# One ball for a small spell, more for a bigger one. Spells with a picture of their own show that instead.
			var n := 1 + ["strike", "bolt", "blast"].find(String(spell.id).get_slice("_", 1))
			if String(spell.id).begins_with("great_"): n = 4
			if n == 0 and spell.get("icon", "") != "": draw_texture_rect(DB.icon(spell.icon), Rect2(m - Vector2(15, 17), Vector2(30, 30)), false, Color.WHITE if ok else Color(0.35, 0.35, 0.35))
			for i in maxi(n, 1 if spell.get("icon", "") == "" else 0):
				var a := i * TAU / maxi(n, 1) - PI / 2
				var r := 9.0 - mini(n, 3)
				var p := m + (Vector2.from_angle(a) * 9.0 if n > 1 else Vector2.ZERO)
				draw_circle(p, r, c.darkened(0.5)); draw_circle(p, r - 2.0, c); draw_circle(p - Vector2(2, 2), 2.0, c.lightened(0.6))
			draw_line(m + Vector2(-14, 14), m + Vector2(-7, 7), c, 2)
			draw_line(m + Vector2(-9, 15), m + Vector2(-3, 9), c, 2)
		"teleport":
			draw_arc(m, 17, 0, TAU, 24, c, 3)
			if spell.get("icon", "") != "": draw_texture_rect(DB.icon(spell.icon), Rect2(m - Vector2(12, 12), Vector2(24, 24)), false, Color.WHITE if ok else Color(0.35, 0.35, 0.35))
			else: draw_colored_polygon(PackedVector2Array([m + Vector2(0, -7), m + Vector2(5, 4), m + Vector2(-5, 4)]), c.lightened(0.5))
		"item": draw_texture_rect(DB.icon({"low_alch": "coins", "high_alch": "gold_bar", "superheat": "iron_bar", "loafcraft": "bread", "straighten": "oak_plank"}[spell.id]), Rect2(m - Vector2(16, 16), Vector2(32, 32)), false, Color.WHITE if ok else Color(0.35, 0.35, 0.35))

	if spell.has("hedge"): for k in int(String(spell.id).right(1)) + 1: draw_circle(Vector2(7 + k * 6, 7), 2.0, c.lightened(0.3))
	# What it takes, while it is still out of reach.
	if Game.lvl("magic") < int(spell.level): draw_string(Ui.font, Vector2(size.x - 16, size.y - 3), str(spell.level), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ff9070"))

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		var e := panels.spell_entries(spell)
		if ev.button_index == MOUSE_BUTTON_LEFT: e[0].fn.call()
		elif ev.button_index == MOUSE_BUTTON_RIGHT: Game.hud.open_menu(get_global_mouse_position(), e)
		accept_event()
