extends Control
func _ready() -> void:
 $Start.pressed.connect(func(): get_tree().change_scene_to_file("res://Main.tscn"))
 $Quit.pressed.connect(func(): get_tree().quit())
