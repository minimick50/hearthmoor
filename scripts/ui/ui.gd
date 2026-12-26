class_name Ui
extends RefCounted
## Shared look for the interface: felt patches with stitched edges, the two typefaces, and the colours of heather, embers and wool.

## Headings, figures, and anything good.
const ORANGE := Color("#f6bd55")
const YELLOW := Color("#ffe39a")
const GREEN := Color("#b4dc86")
const CREAM := Color("#f1e7d8")
const INK := Color("#2f2138")
## What each kind of panel is cut from.
const CLOTH := {"stone": "felt_heather", "dark": "felt_night", "parchment": "felt_cream", "moss": "felt_moss", "ember": "felt_ember"}
## Writing comes out in these, whatever shade was asked for. Dark ones are for cream felt and light ones for the rest.
const SHADES := {"7f0000": "a03f22", "000000": "2f2138", "5a3a1a": "6b4636", "000080": "4d3c8a", "005f00": "4b6a24", "2050a0": "44589c", "1a1612": "2f2138", "1a3a8a": "47408e", "a00000": "b03a22",
	"6a5a40": "7d6672", "4a3f2c": "5c4a62", "4a4030": "5c4a62", "c00000": "c2452a", "a01818": "b03a22", "5a2a10": "8a4a22", "0000c0": "8a4a22", "a02010": "b03a22",
	"ff981f": "f6bd55", "ffff00": "ffe39a", "00ff00": "b4dc86", "e0d4b8": "eadfcf", "e8dcc0": "f1e7d8", "00ff80": "c9b6f0", "ff9040": "f6bd55", "00ffff": "a8d8d0"}
## The colours that patches and buttons are drawn in, for the names they used to have.
const PATCHES := {"5d5040": "574271", "75654f": "6b5488", "7a2f22": "8f3d22", "3c352b": "3a2d4a", "4d4335": "4b3963", "8a2f1f": "b9522f", "6a5a3a": "b9522f", "a87a1f": "c98f2c", "2a3f8a": "55703f", "d8c078": "c98f2c", "3a3227": "33264a", "2b251d": "291e38", "2a241c": "291e38", "7a6a52": "8a76a6", "a08c6c": "a894c4"}
static var font_big: FontFile
static var font: FontFile
static var theme: Theme

static func ink(c: Color) -> Color:
	var k := c.to_html(false)
	return Color(Color("#" + SHADES[k]), c.a) if SHADES.has(k) else c
static func dye(c: Color) -> Color:
	var k := c.to_html(false)
	return Color("#" + PATCHES[k]) if PATCHES.has(k) else c
## The same colour, light enough to read over the world or on dark felt.
static func bright(c: Color) -> Color:
	c = ink(c)
	if c.s < 0.35 and c.v < 0.5: return CREAM
	c = Color.from_hsv(c.h, c.s, 1.0)
	# Blues are dark even when they are bright, so they need more white in them than the rest.
	while c.get_luminance() < 0.62: c = c.lerp(Color.WHITE, 0.15)
	return c

static func setup() -> void:
	if theme: return
	font = load("res://assets/fonts/hearth_text.woff2")
	font_big = load("res://assets/fonts/hearth_title.woff2")
	for f: FontFile in [font, font_big]:
		f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_ONE_HALF
	theme = Theme.new()
	theme.default_font = font
	theme.default_font_size = 18
	for k in ["Label", "Button", "LineEdit", "RichTextLabel"]: theme.set_font("font", k, font)
	theme.set_stylebox("normal", "Button", button_box(Color("#574271")))
	theme.set_stylebox("hover", "Button", button_box(Color("#6b5488")))
	theme.set_stylebox("pressed", "Button", button_box(Color("#8f3d22")))
	theme.set_stylebox("disabled", "Button", button_box(Color("#3a2d4a")))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme.set_color("font_color", "Button", CREAM)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", Color.WHITE)
	theme.set_color("font_disabled_color", "Button", Color("#8d7c9e"))
	theme.set_color("font_color", "LineEdit", CREAM)
	theme.set_color("font_placeholder_color", "LineEdit", Color("#9d8cb0"))
	theme.set_color("caret_color", "LineEdit", ORANGE)
	theme.set_constant("minimum_character_width", "LineEdit", 0)
	theme.set_color("selection_color", "LineEdit", Color("#8f5a9a"))
	theme.set_stylebox("normal", "LineEdit", box(Color("#241a31"), Color("#5a4676"), 2, 7))
	theme.set_stylebox("focus", "LineEdit", box(Color("#241a31"), ORANGE, 2, 7))
	theme.set_stylebox("panel", "TooltipPanel", box(Color("#efe3cb"), Color("#8a6248"), 2, 9))
	theme.set_color("font_color", "TooltipLabel", INK)
	theme.set_font("font", "TooltipLabel", font)
	theme.set_font_size("font_size", "TooltipLabel", 17)
	var track := box(Color(0.10, 0.06, 0.15, 0.45), Color(0, 0, 0, 0), 0, 4)
	theme.set_stylebox("scroll", "VScrollBar", track)
	theme.set_stylebox("scroll", "HScrollBar", track)
	for n in ["grabber", "grabber_highlight", "grabber_pressed"]: theme.set_stylebox(n, "VScrollBar", box(Color("#a894c4") if n != "grabber" else Color("#8a76a6"), Color(0, 0, 0, 0), 0, 4))
	theme.set_stylebox("slider", "HSlider", box(Color("#241a31"), Color("#5a4676"), 1, 3))
	for n in ["grabber_area", "grabber_area_highlight"]: theme.set_stylebox(n, "HSlider", box(Color("#c98f2c"), Color(0, 0, 0, 0), 0, 3))

static func box(bg: Color, border: Color, w := 2, pad := 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = dye(bg)
	s.border_color = dye(border)
	s.set_border_width_all(w)
	s.set_content_margin_all(pad)
	s.set_corner_radius_all(8)
	return s

static var _boxes: Dictionary = {}
## A plain patch with a thick lower edge, for buttons. The same colour always gives the same box.
static func button_box(c: Color) -> StyleBoxFlat:
	c = dye(c)
	if _boxes.has(c): return _boxes[c]
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = c.darkened(0.42)
	s.border_width_bottom = 3
	s.set_corner_radius_all(9)
	s.set_content_margin_all(4)
	s.content_margin_bottom = 6
	_boxes[c] = s
	return s

## A felt patch with stitches round the edge. "patch_" ones are for pockets and wide buttons, and "chip_" ones for anything less than 50 high.
static func felt(tex: String) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/ui/%s.png" % tex)
	var cut: Array = {"patch": [24.0, 5.0, 8.0], "chip": [16.0, 3.0, 6.0]}.get(tex.get_slice("_", 0), [32.0, 8.0, 12.0])
	s.set_texture_margin_all(cut[0])
	s.set_expand_margin_all(cut[1])
	s.expand_margin_bottom = cut[2]
	s.set_content_margin_all(5.0)
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return s
static func stone(tex := "stone") -> StyleBoxTexture: return felt(CLOTH.get(tex, tex))

## A panel cut from felt.
static func panel(parent: Node, r: Rect2, tex := "stone") -> Panel:
	var p := Panel.new()
	if tex == "dark" and r.size.y < 110.0 and parent is Panel: tex = "well"
	# A well is a place sunk into the felt, for things that are too small to have stitches of their own.
	p.add_theme_stylebox_override("panel", stone(tex) if tex != "well" else box(Color("#291e38"), Color("#1c1328"), 2))
	p.position = r.position
	p.size = r.size
	parent.add_child(p)
	return p

## A round spot. They are all the same little picture in different colours, so that a row of them is drawn in one go.
static var _spot: Texture2D = load("res://assets/ui/spot.png")
static func spot(on: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var full := r * 32.0 / 31.0
	on.draw_texture_rect(_spot, Rect2(c - Vector2(full, full), Vector2(full, full) * 2.0), false, col)

## A button made of a stitched patch.
static func patch(parent: Node, text: String, r: Rect2, fn: Callable, cloth := "heather", sz := 18) -> Button:
	var b := button(parent, text, r, fn, sz)
	var cut := "chip_" if minf(r.size.x, r.size.y) < 50.0 else "patch_"
	for st: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(st, felt(cut + (cloth if st == "normal" else ("gorse" if cloth in ["ember", "moss"] else "ember"))))
	b.add_theme_stylebox_override("disabled", felt(cut + "night"))
	return b

static func label(parent: Node, text: String, pos: Vector2, col := ORANGE, sz := 18, w := 0.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	if w > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = w
		l.horizontal_alignment = align
	l.text = Fingers.words(text)
	l.position = pos
	col = ink(col)
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", sz)
	if sz >= 26: l.add_theme_font_override("font", font_big)
	# Dark words on parchment need no shadow.
	if col.get_luminance() > 0.36:
		l.add_theme_color_override("font_shadow_color", Color(0.08, 0.04, 0.12, 0.7))
		l.add_theme_constant_override("shadow_offset_x", 1)
		l.add_theme_constant_override("shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	if w > 0.0: l.size.x = w
	return l

static func button(parent: Node, text: String, r: Rect2, fn: Callable, sz := 18) -> Button:
	var b := Button.new()
	b.clip_text = true
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", sz)
	b.position = r.position
	b.size = r.size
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
static func qty_color(n: int) -> Color: return Color("#c9b6f0") if n >= 10000000 else (Color("#b4dc86") if n >= 100000 else CREAM)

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

# ---------------------------------------------------------------- what a deed is called
## The scripts know each deed by one name. This is what it says on the card.
const DEEDS := {"Salvage": "Haul up", "Talk-to": "Talk", "Walk here": "Walk", "Sail here": "Sail", "Examine": "Look closely", "Attack": "Fight", "Chop down": "Fell", "Chop": "Fell", "Mine": "Dig", "Prospect": "Look over", "Pickpocket": "Pick a pocket",
	"Wield": "Take in hand", "Wear": "Put on", "Take": "Pick up", "Look-up": "In the monster book", "Look-at": "Look at", "Exchange": "Look at the pegs", "Autocast": "Always cast", "Assignment": "Ask for a job", "Trade": "See what's for sale", "Bank": "Open Left Luggage", "Offer": "Sell", "Value": "Ask the price",
	"Bury": "Lay to rest", "Upgrade": "Do up", "Remove": "Take apart", "Steal-from": "Swap things at", "Read-marker": "Read the marker", "Read-names": "Read the names out", "Pray-at": "Rest at", "Climb-up": "Climb up", "Climb-down": "Climb down", "Pick-lock": "Pick the lock", "Drink": "Have a sip", "Empty": "Empty out", "Net": "Fish with a net", "Bait": "Fish with bait", "Lure": "Fish with a fly", "Cage": "Fish with a pot", "Harpoon": "Fish with a fish spear"}
static func deed(v: String) -> String:
	if DEEDS.has(v): return DEEDS[v]
	if v.begins_with("Withdraw-"): return "Take " + v.substr(9).to_lower()
	if v.begins_with("Deposit-"): return "Put away " + v.substr(8).to_lower()
	if v.begins_with("Use ") and v.ends_with("->"): return "Use the %s on it" % v.substr(4, v.length() - 7).to_lower()
	if v.ends_with("->"): return v.trim_suffix("->") + "at it"
	return v.replace("-", " ") if v.length() < 24 and not " " in v else v
