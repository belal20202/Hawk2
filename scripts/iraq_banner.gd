class_name IraqBanner
extends Control
## شريط القائمة الرئيسية: علم العراق يرفرف مع «صنع في العراق» و«المصمم بلال».

const FLAG := preload("res://assets/iraq_flag.png")
const GOLD := Color(1.0, 0.84, 0.3)
const W := 520.0
const H := 80.0

var t := 0.0
var title: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(W, H)
	size = custom_minimum_size
	title = _text("صنع في العراق", 32, Color(1.0, 0.92, 0.6), 2, 46)
	_text("المصمم بلال", 20, Color(1, 1, 1), 46, 30)


func _text(s: String, fs: int, col: Color, y: float, h: float) -> Label:
	var l := Label.new()
	l.text = s
	l.position = Vector2(14, y)
	l.size = Vector2(W - 150.0, h)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.06))
	l.add_theme_constant_override("outline_size", 8)
	add_child(l)
	return l


func _process(delta: float) -> void:
	if is_visible_in_tree():
		t += delta
		title.modulate = Color.WHITE.lerp(Color(1.3, 1.2, 0.95), 0.5 + 0.5 * sin(t * 2.5))
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(2, 2, size.x - 4.0, size.y - 4.0), Color(0.07, 0.08, 0.09, 0.9))
	draw_rect(Rect2(2, 2, size.x - 4.0, size.y - 4.0), GOLD, false, 2.0)
	var fw := 96.0
	var fh := 64.0
	var x0 := size.x - fw - 16.0
	var y0 := (size.y - fh) * 0.5
	draw_line(Vector2(x0 - 2.0, 6), Vector2(x0 - 2.0, size.y - 6.0), Color(0.8, 0.82, 0.85), 3.0)
	# العلم شرائح عمودية تتموّج، وتزداد الموجة بالابتعاد عن السارية
	var n := 48
	var tw: float = FLAG.get_width() / float(n)
	for i in range(n):
		var k: float = float(i) / float(n)
		var ph: float = k * 7.0 - t * 5.0
		var dy: float = sin(ph) * 5.0 * k
		var sh: float = 1.0 + cos(ph) * 0.2 * k
		draw_texture_rect_region(FLAG, Rect2(x0 + k * fw, y0 + dy, fw / float(n) + 0.6, fh),
			Rect2(i * tw, 0, tw, FLAG.get_height()), Color(sh, sh, sh))
