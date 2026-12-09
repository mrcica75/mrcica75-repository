extends Node2D
signal fired(origin: Vector2, direction: Vector2, hostile: bool)
@export var max_hp := 3
@export var body_color := Color("d75b65")
var hp := 3
var cooldown := 0.8
func _ready() -> void:
 hp = max_hp
func velocity_to(target: Vector2, dt: float, wave: int) -> Vector2:
 return (target-position).normalized()*(82+wave*12)
func step(target: Vector2, dt: float, wave: int, room: Rect2, others: Array) -> void:
 var v := velocity_to(target,dt,wave)
 for other in others:
  if other == self: continue
  var offset: Vector2 = position-other.position
  if offset.length()>0.01 and offset.length()<34: v += offset.normalized()*45
 position = (position+v*dt).clamp(room.position+Vector2.ONE*18,room.end-Vector2.ONE*18)
 queue_redraw()
func _draw() -> void:
 draw_set_transform(Vector2(0,15),0,Vector2(1,0.35))
 draw_circle(Vector2.ZERO,21,Color(0,0,0,0.35))
 draw_set_transform(Vector2.ZERO)
 if $Sprite2D.texture == null:
  draw_circle(Vector2.ZERO,18,body_color)
  draw_circle(Vector2(-6,-4),3,Color("211a29"))
  draw_circle(Vector2(6,-4),3,Color("211a29"))
 draw_rect(Rect2(-18,-28,36,4),Color("17141e"))
 draw_rect(Rect2(-18,-28,36.0*hp/max_hp,4),Color("efb4a2"))
