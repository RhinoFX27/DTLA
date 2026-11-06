extends Node2D

signal hovered
signal hovered_off

var starting_position
var ability_script
var targets

func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)

func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)
