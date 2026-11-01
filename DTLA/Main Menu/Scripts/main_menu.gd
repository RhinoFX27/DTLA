extends Node2D

@export_file("*.tscn") var next_scene_path: String
@onready var play_button: TextureButton = $PlayButton
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play_button.connect("pressed", _on_play_button_pressed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_play_button_pressed() -> void:
	print("Loading first scene")
	get_tree().paused = false
	var error = get_tree().change_scene_to_file(next_scene_path)
	if error != OK:
		push_error("Failed to load scene! Error code: ", error)
