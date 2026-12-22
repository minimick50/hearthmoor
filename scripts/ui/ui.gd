class_name Ui
extends RefCounted
## Shared look for the interface: fonts, colours, panels and buttons.

const ORANGE := Color("#ff981f")
const YELLOW := Color("#ffff00")
const GREEN := Color("#00ff00")
static var font_big: FontFile
static var font: FontFile
static var theme: Theme

static func setup() -> void:
	if theme: return
	font = load("res://assets/fonts/jersey-15-latin-400-normal.woff2")
	font_big = load("res://assets/fonts/jersey-10-latin-400-normal.woff2")
	for f: FontFile in [font, font_big]:
		f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	theme = Theme.new()
	theme.default_font = font
	theme.default_font_size = 18
	for k in ["Label", "Button", "LineEdit", "RichTextLabel"]: theme.set_font("font", k, font)
	theme.set_stylebox("normal", "Button", button_box(Color("#5d5040")))
	theme.set_stylebox("hover", "Button", button_box(Color("#75654f")))
	theme.set_stylebox("pressed", "Button", button_box(Color("#7a2f22")))
	theme.set_stylebox("disabled", "Button", button_box(Color("#3c352b")))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme.set_color("font_color", "Button", ORANGE)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", Color.WHITE)
	theme.set_color("font_disabled_color", "Button", Color("#8a7f6f"))
	theme.set_stylebox("normal", "LineEdit", box(Color("#2b251d"), Color("#120f0b"), 1, 5))
	theme.set_stylebox("focus", "LineEdit", box(Color("#2b251d"), ORANGE, 1, 5))
	var sb := box(Color("#2a241c"), Color("#15110c"), 1, 5)
	var tip := box(Color("#ffffa0"), Color.BLACK, 1, 6)
	theme.set_stylebox("panel", "TooltipPanel", tip)
	theme.set_color("font_color", "TooltipLabel", Color.BLACK)
	theme.set_font("font", "TooltipLabel", font)
	theme.set_font_size("font_size", "TooltipLabel", 17)
	theme.set_stylebox("scroll", "VScrollBar", sb)
	for n in ["grabber", "grabber_highlight", "grabber_pressed"]: theme.set_stylebox(n, "VScrollBar", box(Color("#7a6a52"), Color("#a08c6c"), 1, 5))

static func box(bg: Color, border: Color, w := 2, pad := 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(w)
	s.set_content_margin_all(pad)
	s.anti_aliasing = false
	return s

static func button_box(c: Color) -> StyleBoxFlat:
	var s := box(c, Color("#1d1812"), 2, 4)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 1
	return s

static func stone(tex := "stone") -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/ui/%s.png" % tex)
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return s

## A stone or parchment panel with a carved border.
static func panel(parent: Node, r: Rect2, tex := "stone") -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", stone(tex))
	p.position = r.position
	p.size = r.size
	parent.add_child(p)
	var b := ReferenceRect.new()
	b.set_script(load("res://scripts/ui/bevel.gd"))
	b.editor_only = true
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.add_child(b)
	return p

static func label(parent: Node, text: String, pos: Vector2, col := ORANGE, sz := 18, w := 0.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	if w > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = w
		l.horizontal_alignment = align
	l.text = text
	l.position = pos
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", sz)
	if sz >= 26: l.add_theme_font_override("font", font_big)
	# Dark words on parchment need no shadow.
	if col.get_luminance() > 0.36:
		l.add_theme_color_override("font_shadow_color", Color.BLACK)
		l.add_theme_constant_override("shadow_offset_x", 1)
		l.add_theme_constant_override("shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	if w > 0.0: l.size.x = w
	return l

static func button(parent: Node, text: String, r: Rect2, fn: Callable, sz := 18) -> Button:
	var b := Button.new()
	b.text = text
	b.position = r.position
	b.size = r.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", sz)
	b.clip_text = true
	b.pressed.connect(func() -> void: Sfx.play("click", 0.5); fn.call())
	parent.add_child(b)
	return b

static func icon(parent: Node, tex: Texture2D, pos: Vector2, sz := 36.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.position = pos
	t.size = Vector2(sz, sz)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t

static func scroll(parent: Node, r: Rect2) -> VBoxContainer:
	var s := ScrollContainer.new()
	s.position = r.position
	s.size = r.size
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(s)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(v)
	return v

static func qty_text(n: int) -> String:
	if n >= 10000000: return "%dM" % (n / 1000000)
	if n >= 100000: return "%dK" % (n / 1000)
	return str(n)
static func qty_color(n: int) -> Color: return Color("#00ff80") if n >= 10000000 else (Color.WHITE if n >= 100000 else YELLOW)

## "a Mining" or "an Agility".
static func an(word: String) -> String: return ("an " if word.substr(0, 1).to_lower() in ["a", "e", "i", "o", "u"] else "a ") + word

static func commas(n: int) -> String:
	var s := str(absi(n))
	var o := ""
	while s.length() > 3:
		o = "," + s.right(3) + o
		s = s.left(-3)
	return ("-" if n < 0 else "") + s + o

static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()
