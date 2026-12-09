extends "res://enemies/Enemy.gd"
func velocity_to(target: Vector2, dt: float, wave: int) -> Vector2:
 var offset := target-position
 var direction := offset.normalized()
 cooldown -= dt
 if cooldown <= 0:
  fired.emit(position,direction,true)
  cooldown = 1.5
 if offset.length()>240: return direction*65
 if offset.length()<150: return -direction*65
 return Vector2.ZERO
