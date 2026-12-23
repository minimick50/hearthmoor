class_name Speed
extends Label
## How quickly the game is running, and on what. Turned on in the settings, for finding out why it is slow somewhere.

var hud: Hud
var _worst := 0.0
var _in := 0.0
var _frames := 0
var _painter := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_font_size_override("font_size", 15)
	add_theme_color_override("font_color", Ui.CREAM)
	add_theme_constant_override("outline_size", 6)
	add_theme_color_override("font_outline_color", Color("#1a1024"))
	position = Vector2(14, 114)
	set_shown(Settings.read("show_speed", false))

func set_shown(on: bool) -> void:
	visible = on
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), on)
	if on and _painter == "":
		_painter = RenderingServer.get_video_adapter_name()
		if OS.has_feature("web"):
			var said: Variant = JavaScriptBridge.eval("(function(){try{var g=document.createElement('canvas').getContext('webgl2');var e=g.getExtension('WEBGL_debug_renderer_info');return String(g.getParameter(e?e.UNMASKED_RENDERER_WEBGL:g.RENDERER))}catch(x){return ''}})()")
			if said is String and said != "": _painter = said

func _process(delta: float) -> void:
	if not visible: return
	position.y = maxf(114.0, hud.party.position.y + hud.party.size.y + 6.0) if hud.party.visible else 114.0
	_worst = maxf(_worst, delta)
	_in += delta
	_frames += 1
	if _in < 1.0: return
	var vp := get_viewport().get_viewport_rid()
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(vp)
	var w := get_window()
	var lines := PackedStringArray(["%d pictures a second, the slowest took %d ms" % [roundi(_frames / _in), roundi(_worst * 1000.0)]])
	lines.append("game %.1f ms, sending %.1f ms%s" % [Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, RenderingServer.viewport_get_measured_render_time_cpu(vp), ", painting %.1f ms" % gpu if gpu > 0.0 else ""])
	lines.append("%d x %d, %d things, %dk triangles" % [w.size.x, w.size.y, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	lines.append(_painter)
	text = "\n".join(lines)
	_worst = 0.0; _in = 0.0; _frames = 0
