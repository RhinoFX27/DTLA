extends Node2D
class_name Background

var glow: ColorRect

func _ready() -> void:
	glow = $CanvasLayer/Glow
