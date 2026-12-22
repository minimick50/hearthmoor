class_name SpellCell
extends Control
## One spell in the spellbook. The symbol is drawn from its element colour.

var spell: Dictionary
var panels: Panels
var ok := false

func _init() -> void:
	size = Vector2(48, 46)

func refresh() -> void:
	ok = Actions.can_cast(spell.id, true)
	var need := ""
	for r: String in spell.runes: need += "\n%s: %d / %d" % [DB.item_name(r), Game.count(r), spell.runes[r]]
	tooltip_text = "%s (level %d)\n%s%s" % [spell.name, spell.level, spell.get("desc", "Hits up to %d." % spell.get("max", 0)), need]
	queue_redraw()

func _draw() -> void:
	var on: bool = panels.hud.sel_spell == spell.id or Game.autocast == spell.id
	draw_style_box(Ui.button_box(Color("#6a5a3a") if on else Color("#3c352b")), Rect2(Vector2.ZERO, size))
	if on: draw_rect(Rect2(1, 1, size.x - 2, size.y - 2), Color.WHITE, false, 1)
	var c := Color(spell.col) if ok else Color(spell.col).darkened(0.65)
	var m := size / 2.0
	match spell.type:
		"combat":
			var n := 1 + ["strike", "bolt", "blast"].find(String(spell.id).get_slice("_", 1))
			for i in n:
				var a := i * TAU / n - PI / 2
				var p := m + (Vector2.from_angle(a) * 9.0 if n > 1 else Vector2.ZERO)
				draw_circle(p, 9.0 - n, c.darkened(0.5)); draw_circle(p, 7.0 - n, c); draw_circle(p - Vector2(2, 2), 2.0, c.lightened(0.6))
			draw_line(m + Vector2(-14, 14), m + Vector2(-7, 7), c, 2)
			draw_line(m + Vector2(-9, 15), m + Vector2(-3, 9), c, 2)
		"teleport":
			draw_arc(m, 14, 0, TAU, 20, c, 3); draw_arc(m, 8, 0, TAU, 16, c.lightened(0.3), 2)
			draw_colored_polygon(PackedVector2Array([m + Vector2(0, -7), m + Vector2(5, 4), m + Vector2(-5, 4)]), c.lightened(0.5))
		"item": draw_texture_rect(DB.icon({"low_alch": "coins", "high_alch": "gold_bar", "superheat": "iron_bar", "loafcraft": "bread", "straighten": "oak_plank"}[spell.id]), Rect2(m - Vector2(16, 16), Vector2(32, 32)), false, Color.WHITE if ok else Color(0.35, 0.35, 0.35))

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		var e := panels.spell_entries(spell)
		if ev.button_index == MOUSE_BUTTON_LEFT: e[0].fn.call()
		elif ev.button_index == MOUSE_BUTTON_RIGHT: Game.hud.open_menu(get_global_mouse_position(), e)
		accept_event()
