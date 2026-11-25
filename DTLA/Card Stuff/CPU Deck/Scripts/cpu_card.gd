extends Node2D

signal hovered
signal hovered_off

var starting_position
var card_value
var card_suit
var raw_card_data : Array = []

func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)

func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)
