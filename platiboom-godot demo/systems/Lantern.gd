extends CanvasLayer
var state := "play"
var player := Vector2(480,340)
var facing := Vector2.DOWN
var font := ThemeDB.fallback_font
const MAX_CHARGE := 11.0
const DRAIN := 0.32
const LAMP_BUTTON := Rect2(790, 12, 150, 70)
const PANEL := Rect2(280, 150, 400, 350)
var charge := 0.0
var crank_open := false
var crank_angle := 0.0
var crank_target := 0.0
var dragging := false
var drag_angle := 0.0
var drag_progress := 0.0
var darkness: ColorRect
var light_material: ShaderMaterial
var hud: Node2D

func _ready() -> void:
	var layer := self
	darkness = ColorRect.new()
	darkness.size = Vector2(960, 640)
	darkness.mouse_filter = Control.MOUSE_FILTER_IGNORE
	light_material = ShaderMaterial.new()
	light_material.shader = preload("res://systems/Darkness.gdshader")
	darkness.material = light_material
	layer.add_child(darkness)
	hud = Node2D.new()
	layer.add_child(hud)
	hud.draw.connect(_draw_lantern_ui)
	update_lantern(0.0)

func update_lantern(dt: float) -> void:
	if state == "play":
		charge = maxf(0.0, charge - DRAIN * dt)
	crank_angle = move_toward(crank_angle, crank_target, dt * 30.0)
	light_material.set_shader_parameter("player_pos", player)
	light_material.set_shader_parameter("facing", facing)
	light_material.set_shader_parameter("charge", charge / MAX_CHARGE)
	darkness.visible = state == "play"
	hud.queue_redraw()

func wind() -> void:
	# Round up to the next notch so eleven quick scrolls fill an empty lamp.
	# Fixed issue, where mouse rotation isn't cranking the lamp.
	charge = minf(MAX_CHARGE, charge + 1.0)
	crank_target += TAU
	update_lantern(0.0)

func _input(event: InputEvent) -> void:
	if state != "play": return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Q:
			crank_open = not crank_open
			dragging = false
			hud.queue_redraw()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		crank_open = false
		dragging = false
	if event is InputEventMouseButton:
		var m := hud.get_global_mouse_position()
		if event.button_index == MOUSE_BUTTON_LEFT:
			if not event.pressed:
				dragging = false
			# elif which handles the clickablity of the lamp crank
			elif LAMP_BUTTON.has_point(m):
				crank_open = not crank_open
			elif crank_open and Rect2(625, 160, 45, 40).has_point(m):
				crank_open = false
			elif crank_open and m.distance_to(Vector2(480, 315)) < 100:
				dragging = true
				drag_angle = (m - Vector2(480, 315)).angle()
				drag_progress = 0.0
		elif crank_open and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			wind()
	if event is InputEventMouseMotion and crank_open and dragging:
		var a := (hud.get_global_mouse_position() - Vector2(480, 315)).angle()
		drag_progress += absf(wrapf(a - drag_angle, -PI, PI))
		drag_angle = a
		while drag_progress >= TAU:
			drag_progress -= TAU
			wind()
	hud.queue_redraw()

func _draw_lantern_ui() -> void:
	if state != "play": return
	var gold := Color("e9b65b")
	var ink := Color("17141e")
	hud.draw_rect(LAMP_BUTTON, ink)
	hud.draw_rect(LAMP_BUTTON, gold, false, 2)
	hud.draw_string(font, Vector2(802, 35), "LANTERN  %d/11" % int(ceilf(charge)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, gold)
	for i in range(11):
		hud.draw_rect(Rect2(802 + i * 12, 44, 9, 15), gold if charge > i else Color("413a38"))
	hud.draw_string(font, Vector2(802, 74), "[Q] to crank", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	if not crank_open: return
	hud.draw_rect(PANEL, Color("211c25"))
	hud.draw_rect(PANEL, gold, false, 3)
	hud.draw_string(font, Vector2(307, 185), "WIND THE LANTERN", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, gold)
	hud.draw_string(font, Vector2(642, 185), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	var c := Vector2(480, 315)
	hud.draw_rect(Rect2(425, 226, 110, 155), Color("55483e"))
	hud.draw_rect(Rect2(437, 239, 86, 66), Color("3b3028").lerp(gold, charge / MAX_CHARGE))
	hud.draw_circle(c, 58, Color("312b32"))
	hud.draw_arc(c, 58, 0, TAU, 48, gold, 3, true)
	var tip := c + Vector2.from_angle(crank_angle + drag_progress) * 70
	hud.draw_line(c, tip, Color("b9a38b"), 13, true)
	hud.draw_circle(c, 13, gold)
	hud.draw_circle(tip, 15, Color("80513b"))
	hud.draw_string(font, Vector2(395, 413), "%d / 11 NOTCHES" % int(ceilf(charge)), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, gold)
	hud.draw_string(font, Vector2(308, 449), "Scroll or drag the crank in circles", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	hud.draw_string(font, Vector2(335, 476), "[Q] / ESC to close", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("b8a9bc"))
