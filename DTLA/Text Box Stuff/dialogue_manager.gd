extends Node

@onready var textbox_ui: CanvasLayer = $TextBoxUI

# Structure your dialogue sequence timeline chronologically
var dialogue_timeline: Array[Dictionary] = [
	{"name": "Tom", "line": "Hey! Did you hear about the old ruins down south?"},
	{"name": "Sarah", "line": "Yeah, they say a legendary item is hidden inside."},
	{"name": "Tom", "line": "Let's go check it out! What could possibly go wrong?"},
	{"name": "Sarah", "line": "...Famous last words, Tom."}
]

var current_line_index: int = 0

func _ready() -> void:
	# Connect to the custom signal we added to your teammate's script
	textbox_ui.all_text_completed.connect(_on_textbox_finished_line)
	
	# Start the conversation
	advance_dialogue()

func advance_dialogue() -> void:
	# Check if there are still lines left in our script timeline
	if current_line_index < dialogue_timeline.size():
		var current_data = dialogue_timeline[current_line_index]
		
		# Pull the specific speaker and text packet, then push it to the textbox UI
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
	# TODO: Trigger event to move back to gameplay
