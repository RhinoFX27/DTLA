extends TextureProgressBar

var maxhealth
var currenthealth=maxhealth

@onready var value_label: Label = $ValueLabel
@onready var max_value_label: Label = $MaxValueLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	current_health()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func current_health():
	value =currenthealth
	max_value =maxhealth
	
	var tween = get_tree().create_tween()
	tween.tween_property(self, "self_modulate", Color.BLACK, 0.1)
	tween.tween_property(self, "self_modulate", Color.WHITE, 0.1)
	
	value_label.text = str(int(value))
	max_value_label.text = str(int(max_value))
	
