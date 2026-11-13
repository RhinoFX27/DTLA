extends TextureProgressBar



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalRunManager.sanity_changed.connect(_on_sanity_changed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_sanity_changed():
	value = GlobalRunManager.player_current_sanity
	max_value = GlobalRunManager.player_max_sanity
	
	var tween = get_tree().create_tween()
	tween.tween_property(self, "self_modulate", Color.BLACK, 0.1)
	tween.tween_property(self, "self_modulate", Color.WHITE, 0.1)
