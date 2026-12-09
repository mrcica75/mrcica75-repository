extends Node2D
var velocity := Vector2.ZERO
var hostile := false
func _draw() -> void:
 draw_circle(Vector2.ZERO,6,Color("ff926b") if hostile else Color("8de4f2"))
