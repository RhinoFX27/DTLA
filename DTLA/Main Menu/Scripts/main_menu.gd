extends Node2D

@export_file("*.tscn") var next_scene_path: String
@onready var play_button: TextureButton = $PlayButton
@onready var tutorial_with_button: Button = $TutorialOption/TutorialWithButton
@onready var tutorial_without_button: Button = $TutorialOption/TutorialWithoutButton
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play_button.connect("pressed", _choose_tutorial)
	tutorial_with_button.connect("pressed", _on_with_tutorial_pressed)
	tutorial_without_button.connect("pressed", _on_without_tutorial_pressed)

func _choose_tutorial() -> void:
	$TutorialOption.visible = true

func _on_with_tutorial_pressed() -> void:
	GlobalRunManager.tutorial_setting = true
	_on_play_button_pressed()
	
func _on_without_tutorial_pressed() -> void:
	GlobalRunManager.tutorial_setting = false
	_on_play_button_pressed()


func _on_play_button_pressed() -> void:
	print("Loading first scene")
	get_tree().paused = false
	var error = get_tree().change_scene_to_file(next_scene_path)
	if error != OK:
		push_error("Failed to load scene! Error code: ", error)
