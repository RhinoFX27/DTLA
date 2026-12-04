extends TextureProgressBar

var maxhealth =100
var currenthealth=30

@onready var value_label: Label = $ValueLabel
@onready var max_value_label: Label = $MaxValueLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func current_health():
	value =currenthealth
	max_value =maxhealth
	
	value_label.text = str(int(value))
	max_value_label.text = str(int(max_value)

func take_damge(damge):
	currenthealth -= damge
