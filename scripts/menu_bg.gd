class_name MenuBg
extends Control
## خلفية «غرفة العمليات» المتحركة للقائمة وشاشة التحميل: خريطة تكتيكية داكنة بخطوط كنتورية وشبكة،
## رادار كبير بشعاع دوّار ونقاط اتصال، مسارات طائرات صديقة (سماوي) ومعادية (أحمر)، أرتال آليات تتحرك،
## علامات استهداف نابضة ووميض انفجارات بعيدة. ألوانها فحمية وسماوية بلا أي لون بني أو جوزي.
## تظليل علوي وسفلي يحفظ وضوح الكتابة.

const TEAL := Color(0.15, 0.85, 0.95)
const RED := Color(1.0, 0.3, 0.25)
const AMBER := Color(1.0, 0.78, 0.2)

var t := 0.0
var blips: Array = []
var paths: Array = []
var contours: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for i in range(11):
		blips.append(Vector2(randf() * TAU, 0.2 + randf() * 0.75))
	# مسارات الطائرات: نقطة بداية ومنتصف ونهاية (نسب من الشاشة)، السرعة، الطور، هل هي معادية
	paths = [
		[Vector2(-0.05, 0.78), Vector2(0.45, 0.05), Vector2(1.05, 0.35), 0.045, 0.0, false],
		[Vector2(1.05, 0.9), Vector2(0.55, 0.25), Vector2(-0.05, 0.12), 0.036, 0.4, true],
		[Vector2(-0.05, 0.2), Vector2(0.5, 0.62), Vector2(1.05, 0.7), 0.052, 0.7, false],
		[Vector2(1.05, 0.15), Vector2(0.4, 0.45), Vector2(-0.05, 0.55), 0.03, 0.15, true],
	]
	for i in range(7):
		contours.append([Vector2(randf(), randf()), 0.06 + randf() * 0.1, randf() * 10.0])


func _process(delta: float) -> void:
	if is_visible_in_tree():
		t += delta
		queue_redraw()


func _draw() -> void:
	var s: Vector2 = size
	if s.x < 10.0 or s.y < 10.0:
		return
	_base(s)
	_grid(s)
	_contour_lines(s)
	_radar(s)
	_flights(s)
	_convoys(s)
	_targets(s)
	_flares(s)
	_frame(s)
	_vignette(s)


func _base(s: Vector2) -> void:
	var top := Color(0.02, 0.03, 0.04)
	var bot := Color(0.06, 0.075, 0.09)
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(0, s.y)]), PackedColorArray([top, top, bot, bot]))


func _grid(s: Vector2) -> void:
	var step := 80.0
	var off: float = fposmod(t * 7.0, step)
	var c := Color(TEAL.r, TEAL.g, TEAL.b, 0.05)
	var x: float = -off
	while x < s.x:
		draw_line(Vector2(x, 0), Vector2(x, s.y), c, 1.0)
		x += step
	var y: float = -off
	while y < s.y:
		draw_line(Vector2(0, y), Vector2(s.x, y), c, 1.0)
		y += step
	# نطاق مسح أفقي بطيء
	var by: float = fposmod(t * 55.0, s.y + 60.0) - 30.0
	draw_rect(Rect2(0, by, s.x, 34.0), Color(TEAL.r, TEAL.g, TEAL.b, 0.035))


func _blob(c: Vector2, r: float, seed_v: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(41):
		var a: float = TAU * float(i) / 40.0
		var k: float = 1.0 + 0.18 * sin(a * 3.0 + seed_v + t * 0.12) + 0.09 * sin(a * 5.0 - seed_v)
		pts.append(c + Vector2(cos(a), sin(a)) * r * k)
	return pts


func _contour_lines(s: Vector2) -> void:
	for ct in contours:
		var c: Vector2 = Vector2((ct[0] as Vector2).x * s.x, (ct[0] as Vector2).y * s.y)
		var r0: float = float(ct[1]) * s.y
		for k in range(1, 5):
			draw_polyline(_blob(c, r0 * float(k) * 0.9, float(ct[2]) + float(k)), Color(TEAL.r, TEAL.g, TEAL.b, 0.085 - 0.012 * float(k)), 1.3)


func _radar(s: Vector2) -> void:
	var rc := Vector2(s.x * 0.34, s.y * 0.52)
	var R: float = s.y * 0.4
	for k in range(1, 5):
		draw_arc(rc, R * float(k) / 4.0, 0.0, TAU, 64, Color(TEAL.r, TEAL.g, TEAL.b, 0.1), 1.2)
	draw_line(rc + Vector2(-R, 0), rc + Vector2(R, 0), Color(TEAL.r, TEAL.g, TEAL.b, 0.1), 1.0)
	draw_line(rc + Vector2(0, -R), rc + Vector2(0, R), Color(TEAL.r, TEAL.g, TEAL.b, 0.1), 1.0)
	for i in range(24):
		var a: float = TAU * float(i) / 24.0
		var d := Vector2(cos(a), sin(a))
		draw_line(rc + d * R, rc + d * (R + (10.0 if i % 6 == 0 else 5.0)), Color(TEAL.r, TEAL.g, TEAL.b, 0.35), 1.5)
	var sw: float = fposmod(t * 0.7, TAU)
	for i in range(28):
		var a0: float = sw - float(i) * 0.035
		var a1: float = a0 - 0.035
		var poly := PackedVector2Array([rc, rc + Vector2(cos(a0), sin(a0)) * R, rc + Vector2(cos(a1), sin(a1)) * R])
		draw_colored_polygon(poly, Color(TEAL.r, TEAL.g, TEAL.b, 0.2 * (1.0 - float(i) / 28.0)))
	draw_line(rc, rc + Vector2(cos(sw), sin(sw)) * R, Color(TEAL.r, TEAL.g, TEAL.b, 0.7), 2.0)
	for b in blips:
		var bv: Vector2 = b
		var da: float = fposmod(sw - bv.x, TAU)
		var al: float = clampf(1.0 - da / (TAU * 0.55), 0.0, 1.0)
		if al > 0.02:
			var p: Vector2 = rc + Vector2(cos(bv.x), sin(bv.x)) * bv.y * R
			draw_circle(p, 3.5, Color(RED.r, RED.g, RED.b, al * 0.9))
			draw_arc(p, 8.0 + (1.0 - al) * 6.0, 0.0, TAU, 16, Color(RED.r, RED.g, RED.b, al * 0.5), 1.2)


func _bez(p0: Vector2, p1: Vector2, p2: Vector2, u: float) -> Vector2:
	var k: float = 1.0 - u
	return p0 * k * k + p1 * 2.0 * k * u + p2 * u * u


func _flights(s: Vector2) -> void:
	for pa in paths:
		var p0: Vector2 = Vector2((pa[0] as Vector2).x * s.x, (pa[0] as Vector2).y * s.y)
		var p1: Vector2 = Vector2((pa[1] as Vector2).x * s.x, (pa[1] as Vector2).y * s.y)
		var p2: Vector2 = Vector2((pa[2] as Vector2).x * s.x, (pa[2] as Vector2).y * s.y)
		var col: Color = RED if bool(pa[5]) else TEAL
		# المسار المخطط بنقاط خافتة
		var line := PackedVector2Array()
		for i in range(33):
			line.append(_bez(p0, p1, p2, float(i) / 32.0))
		draw_polyline(line, Color(col.r, col.g, col.b, 0.1), 1.0)
		var u: float = fposmod(t * float(pa[3]) + float(pa[4]), 1.0)
		var pos: Vector2 = _bez(p0, p1, p2, u)
		var nxt: Vector2 = _bez(p0, p1, p2, minf(u + 0.01, 1.0))
		var ang: float = (nxt - pos).angle()
		# ذيل متلاشٍ خلف الطائرة
		var tp := PackedVector2Array()
		var tc := PackedColorArray()
		for i in range(14):
			tp.append(_bez(p0, p1, p2, maxf(u - float(i) * 0.012, 0.0)))
			tc.append(Color(col.r, col.g, col.b, 0.55 * (1.0 - float(i) / 14.0)))
		draw_polyline_colors(tp, tc, 2.0)
		var ic := PackedVector2Array([Vector2(13, 0), Vector2(-9, 7), Vector2(-4, 0), Vector2(-9, -7)])
		var out := PackedVector2Array()
		for q in ic:
			out.append(pos + (q as Vector2).rotated(ang))
		draw_colored_polygon(out, Color(col.r, col.g, col.b, 0.95))
		draw_arc(pos, 17.0, 0.0, TAU, 20, Color(col.r, col.g, col.b, 0.35), 1.2)


func _convoys(s: Vector2) -> void:
	for lane in range(3):
		var y: float = s.y * (0.88 + 0.045 * float(lane))
		draw_line(Vector2(0, y + 9.0), Vector2(s.x, y + 9.0), Color(TEAL.r, TEAL.g, TEAL.b, 0.07), 1.0)
		var dir: float = 1.0 if lane % 2 == 0 else -1.0
		var hostile: bool = lane == 1
		var col: Color = RED if hostile else TEAL
		for k in range(5):
			var x: float = fposmod(t * (34.0 + 12.0 * float(lane)) * dir + float(k) * 270.0 + float(lane) * 95.0, s.x + 200.0) - 100.0
			draw_rect(Rect2(x - 9.0, y - 3.0, 18.0, 8.0), Color(col.r, col.g, col.b, 0.6))
			draw_rect(Rect2(x - 4.0, y - 7.0, 8.0, 5.0), Color(col.r, col.g, col.b, 0.8))
			draw_line(Vector2(x, y - 5.0), Vector2(x + 12.0 * dir, y - 5.0), Color(col.r, col.g, col.b, 0.9), 2.0)


func _targets(s: Vector2) -> void:
	var spots := [Vector2(0.62, 0.3), Vector2(0.78, 0.58), Vector2(0.5, 0.74), Vector2(0.9, 0.22)]
	for i in range(spots.size()):
		var sp: Vector2 = spots[i]
		var p := Vector2(sp.x * s.x, sp.y * s.y)
		var pulse: float = 0.5 + 0.5 * sin(t * 2.4 + float(i) * 1.7)
		draw_arc(p, 10.0 + pulse * 7.0, 0.0, TAU, 20, Color(RED.r, RED.g, RED.b, 0.55 - pulse * 0.3), 1.5)
		draw_circle(p, 2.5, Color(RED.r, RED.g, RED.b, 0.9))
		var bl := 16.0
		for sx in [-1.0, 1.0]:
			for sy in [-1.0, 1.0]:
				var corner := p + Vector2(sx * bl, sy * bl)
				draw_line(corner, corner + Vector2(-sx * 6.0, 0), Color(AMBER.r, AMBER.g, AMBER.b, 0.7), 1.5)
				draw_line(corner, corner + Vector2(0, -sy * 6.0), Color(AMBER.r, AMBER.g, AMBER.b, 0.7), 1.5)


func _flares(s: Vector2) -> void:
	var slot_len := 2.6
	var slot: int = int(t / slot_len)
	for sl in [slot, slot - 1]:
		var age: float = t - float(sl) * slot_len
		if age < 0.0 or age > 1.5:
			continue
		var hx: float = fposmod(absf(sin(float(sl) * 12.9898) * 43758.5453), 1.0)
		var hy: float = fposmod(absf(sin(float(sl) * 78.233) * 12345.6789), 1.0)
		var p := Vector2(0.08 * s.x + hx * 0.84 * s.x, 0.18 * s.y + hy * 0.6 * s.y)
		var k: float = age / 1.5
		draw_circle(p, 8.0 + 40.0 * k, Color(1.0, 0.55, 0.15, 0.22 * (1.0 - k)))
		draw_circle(p, 4.0 + 12.0 * k, Color(1.0, 0.9, 0.6, 0.5 * (1.0 - k)))


func _frame(s: Vector2) -> void:
	var c := Color(TEAL.r, TEAL.g, TEAL.b, 0.55)
	var m := 14.0
	var l := 34.0
	draw_line(Vector2(m, m), Vector2(m + l, m), c, 2.0)
	draw_line(Vector2(m, m), Vector2(m, m + l), c, 2.0)
	draw_line(Vector2(s.x - m, m), Vector2(s.x - m - l, m), c, 2.0)
	draw_line(Vector2(s.x - m, m), Vector2(s.x - m, m + l), c, 2.0)
	draw_line(Vector2(m, s.y - m), Vector2(m + l, s.y - m), c, 2.0)
	draw_line(Vector2(m, s.y - m), Vector2(m, s.y - m - l), c, 2.0)
	draw_line(Vector2(s.x - m, s.y - m), Vector2(s.x - m - l, s.y - m), c, 2.0)
	draw_line(Vector2(s.x - m, s.y - m), Vector2(s.x - m, s.y - m - l), c, 2.0)


func _vignette(s: Vector2) -> void:
	var dark := Color(0.0, 0.01, 0.02, 0.7)
	var clear := Color(0.0, 0.01, 0.02, 0.0)
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s.x, 0), Vector2(s.x, s.y * 0.22), Vector2(0, s.y * 0.22)]), PackedColorArray([dark, dark, clear, clear]))
	draw_polygon(PackedVector2Array([Vector2(0, s.y * 0.78), Vector2(s.x, s.y * 0.78), Vector2(s.x, s.y), Vector2(0, s.y)]), PackedColorArray([clear, clear, dark, dark]))
