extends TextureProgressBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_health()

func current_health():
	max_value = get_parent().max_hp
	value = get_parent().current_hp
	$MaxValueLabel.text = str(int(max_value))
	$ValueLabel.text = str(int(value))
