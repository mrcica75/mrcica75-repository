extends Node2D
signal fired(origin: Vector2, direction: Vector2, hostile: bool)
@export var speed := 245.0
@export var max_hp := 6
var hp := 6
var facing := Vector2.DOWN
var invincible := 0.0
var cooldown := 0.0
func step(dt: float, room: Rect2) -> void:
 invincible = maxf(0, invincible-dt)
 cooldown = maxf(0, cooldown-dt)
 var movement := Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
 position = (position + movement.normalized()*speed*dt).clamp(room.position+Vector2.ONE*18,room.end-Vector2.ONE*18)
 if movement != Vector2.ZERO: facing = movement.normalized()
 var aim := Vector2(float(Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_UP)))
 if aim != Vector2.ZERO:
  facing = aim.normalized()
  if cooldown <= 0:
   fired.emit(position+facing*22,facing,false)
   cooldown = 0.19
 var shown := invincible <= 0 or int(invincible*14)%2 == 0
 $Sprite2D.visible = shown
 queue_redraw()
func hurt() -> void:
 if invincible <= 0:
  hp = maxi(0,hp-1)
  invincible = 1.0
func _draw() -> void:
 draw_set_transform(Vector2(0,15),0,Vector2(1,0.35))
 draw_circle(Vector2.ZERO,21,Color(0,0,0,0.35))
 draw_set_transform(Vector2.ZERO)
 if $Sprite2D.texture != null: return
 if invincible > 0 and int(invincible*14)%2 != 0: return
 draw_circle(Vector2(0,8),13,Color("648a9e"))
 draw_circle(Vector2(0,-5),17,Color("e9d8bd"))
 var eye := facing*5+Vector2(0,-5)
 draw_circle(eye+facing.orthogonal()*5,3,Color("282333"))
 draw_circle(eye-facing.orthogonal()*5,3,Color("282333"))
