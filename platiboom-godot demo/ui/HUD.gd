extends Node2D
var hp := 6
var wave := 1
var count := 0
var state := "play"
var font := ThemeDB.fallback_font
func _draw() -> void:
 for i in range(6):
  draw_circle(Vector2(62+i*29,48),10,Color("ef697d") if i<hp else Color("493541"))
 draw_string(font,Vector2(260,55),"CRYPT CRAWLER / WAVE %d / 3"%wave,HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color.WHITE)
 draw_string(font,Vector2(650,55),"Enemies: %d"%count,HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.WHITE)
 draw_string(font,Vector2(48,623),"WASD: Move   Arrows: Shoot   R: Restart   M: Menu",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("b8a9bc"))
 if state != "play":
  draw_rect(Rect2(0,0,960,640),Color(0.05,0.04,0.08,0.83))
  center_text("DUNGEON CLEARED" if state=="won" else "GAME OVER",310,48)
  center_text("R: Restart / M: Menu",365,24)
func center_text(s: String,y: float,size: int) -> void:
 var w := font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 draw_string(font,Vector2((960-w)/2,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color.WHITE)
