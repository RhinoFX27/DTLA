extends Control

func _make_custom_tooltip(tooltipText):
	var tooltip = preload("res://Game Management/custom_tooltip.tscn").instantiate()
	tooltip.text = tooltipText
	return tooltip
