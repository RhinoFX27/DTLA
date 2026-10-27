extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_1_pressed() -> void:
	$DialoguePlayer.start_dialogue("res://Text Box Stuff/DialogueFiles/test1.json")


func _on_button_2_pressed() -> void:
	$DialoguePlayer.start_dialogue("res://Text Box Stuff/DialogueFiles/test2.json")


func _on_button_3_pressed() -> void:
	$DialoguePlayer.start_dialogue("res://Text Box Stuff/DialogueFiles/test3.json")


func _on_button_4_pressed() -> void:
	$DialoguePlayer.start_dialogue("res://Text Box Stuff/DialogueFiles/test4.json")


func _on_button_5_pressed() -> void:
	$DialoguePlayer.start_dialogue("res://Text Box Stuff/DialogueFiles/test5.json")
