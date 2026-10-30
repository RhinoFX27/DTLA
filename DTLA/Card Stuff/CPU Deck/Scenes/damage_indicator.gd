extends RichTextLabel

@onready var start_position: Vector2 = position
var tween

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

func show_damage_popup(amount: int):
	if amount <= 0:
		return
	if tween and tween.is_valid():
		tween.kill()
	text = str(amount)
	self_modulate.a = 1.0
	visible = true
	position = start_position
	
	tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_parallel(true)
	
	tween.tween_property(self, "position:y", -40, 2.0).as_relative()
	tween.tween_property(self, "self_modulate:a", 0.0, 2.0)
	tween.chain().tween_callback(_on_tween_finished)

func _on_tween_finished():
	visible = false
	position = start_position
