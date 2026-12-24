class_name SpellCell
extends Control
## One spell in the spellbook: a paper charm, or a ticket if it takes you somewhere (tools/make_charms.py).

var spell: Dictionary
var panels: Panels
var ok := false

func _init() -> void:
	size = Vector2(42, 42)

func refresh() -> void:
	ok = Actions.can_cast(spell.id, true)
	var need := ""
	for r: String in spell.runes: need += "\n%s: %d / %d" % [DB.item_name(r), Game.count(r), spell.runes[r]]
	tooltip_text = "%s (level %d)\n%s%s" % [spell.name, spell.level, ("Hits up to %d. %s" % [roundi(spell.max * Combat.cast_weight(spell.id)), spell.get("text", Combat.CASTS[Combat.element(spell.id)][2] if Combat.element(spell.id) != "" else "")]).strip_edges() if spell.type == "combat" else spell.get("desc", ""), need]
	queue_redraw()

func _draw() -> void:
	var on: bool = panels.hud.sel_spell == spell.id or Game.autocast == spell.id
	draw_style_box(Ui.button_box(Color("#d8a848") if on else Color("#33264a")), Rect2(Vector2.ZERO, size))
	draw_texture_rect(DB.icon("charm_" + spell.id), Rect2(1, 1, 40, 40), false, Color.WHITE if ok else Color(0.50, 0.46, 0.60, 0.85))
	# What it takes, while it is still out of reach.
	if Game.lvl("magic") >= int(spell.level): return
	var at := Vector2(size.x - 17, size.y - 3)
	draw_string_outline(Ui.font, at, str(spell.level), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color("#2a1838"))
	draw_string(Ui.font, at, str(spell.level), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffb090"))

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		var e := panels.spell_entries(spell)
		if ev.button_index == MOUSE_BUTTON_LEFT: e[0].fn.call()
		elif ev.button_index == MOUSE_BUTTON_RIGHT: Game.hud.open_menu(get_global_mouse_position(), e)
		accept_event()
