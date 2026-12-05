extends Node2D
class_name Background

var glow: ColorRect
var bg_elements

func _ready() -> void:
	glow = $CanvasLayer/Glow
	bg_elements = $"BG Elements"
