extends Node2D
const ROOM := Rect2(48,96,864,496)
const PLAYER = preload("res://actors/Player.tscn")
const CHASER = preload("res://enemies/Chaser.tscn")
const SHOOTER = preload("res://enemies/Shooter.tscn")
const PROJECTILE = preload("res://systems/Projectile.tscn")
var player
var enemies: Array = []
var bullets: Array = []
var wave := 1
var state := "play"
@onready var lantern = $Lantern
@onready var hud = $HUDLayer/HUD
func _ready() -> void:
 player = PLAYER.instantiate()
 add_child(player)
 player.position = Vector2(480,340)
 player.fired.connect(fire)
 spawn_wave()
func spawn_wave() -> void:
 for b in bullets: b.queue_free()
 bullets.clear()
 for i in range(wave+2):
  spawn_enemy(CHASER,Vector2(130+i*155,155 if i%2==0 else 520))
 for i in range(wave):
  spawn_enemy(SHOOTER,Vector2(810,190+i*130))
func spawn_enemy(scene: PackedScene, pos: Vector2) -> void:
 var e = scene.instantiate()
 add_child(e)
 e.position = pos
 e.fired.connect(fire)
 enemies.append(e)
func fire(pos: Vector2,direction: Vector2,hostile: bool) -> void:
 var b = PROJECTILE.instantiate()
 b.position = pos
 b.velocity = direction*(210.0 if hostile else 480.0)
 b.hostile = hostile
 add_child(b)
 bullets.append(b)
func _unhandled_key_input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo:
  if event.physical_keycode==KEY_R: get_tree().reload_current_scene()
  elif event.physical_keycode==KEY_M: get_tree().change_scene_to_file("res://ui/Menu.tscn")
func _physics_process(dt: float) -> void:
 if state != "play": return
 player.step(dt,ROOM)
 for e in enemies:
  e.step(player.position,dt,wave,ROOM,enemies)
  if player.position.distance_to(e.position)<33: player.hurt()
 for i in range(bullets.size()-1,-1,-1):
  var b = bullets[i]
  b.position += b.velocity*dt
  var remove := not ROOM.has_point(b.position)
  if not remove:
   if b.hostile:
    if player.position.distance_to(b.position)<22:
     player.hurt()
     remove = true
   else:
    for j in range(enemies.size()-1,-1,-1):
     var e = enemies[j]
     if e.position.distance_to(b.position)<23:
      e.hp -= 1
      if e.hp<=0:
       enemies.remove_at(j)
       e.queue_free()
      remove = true
      break
  if remove:
   bullets.remove_at(i)
   b.queue_free()
 if player.hp<=0: state = "lost"
 elif enemies.is_empty():
  if wave==3: state = "won"
  else:
   wave += 1
   player.position = Vector2(480,340)
   player.hp = mini(player.max_hp,player.hp+1)
   spawn_wave()
 lantern.player = player.position
 lantern.facing = player.facing
 lantern.state = state
 lantern.update_lantern(dt)
 hud.hp = player.hp
 hud.wave = wave
 hud.count = enemies.size()
 hud.state = state
 hud.queue_redraw()
