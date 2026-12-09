extends Node2D
const ROOM := Rect2(48,96,864,496)
func _draw() -> void:
 draw_rect(Rect2(0,0,960,640),Color("17141e"))
 draw_rect(ROOM.grow(12),Color("51404c"))
 draw_rect(ROOM,Color("302733"))
 for x in range(48,912,48):
  for y in range(96,592,48):
   draw_rect(Rect2(x,y,48,minf(48,592-y)),Color("3b303e"),false,1)
