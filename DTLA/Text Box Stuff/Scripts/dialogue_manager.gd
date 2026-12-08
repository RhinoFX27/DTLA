extends Node

@onready var textbox_ui: CanvasLayer = $TextBoxUI

var dialogue_timeline: Array[Dictionary] = [

]

var current_line_index: int = 0

func _ready() -> void:
	textbox_ui.all_text_completed.connect(_on_textbox_finished_line)
	advance_dialogue()

func advance_dialogue() -> void:
	if current_line_index < dialogue_timeline.size():
		var current_data = dialogue_timeline[current_line_index]
		
		var speaker = current_data["name"]
		var text_line = current_data["line"]
		
		current_line_index += 1
		textbox_ui.Que_text(speaker, text_line)
	else:
		_on_dialogue_sequence_ended()

func _on_textbox_finished_line() -> void:
	advance_dialogue()

func _on_dialogue_sequence_ended() -> void:
	print("Conversation complete")
