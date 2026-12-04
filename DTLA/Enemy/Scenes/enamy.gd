extends Sprite2D

var main = "res://Enemy/Scripts/bad_guys.gd"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func process_damg(damge):
	 
	update_animation("hit")

func update_animation(input):
	$AnimationPlayer.play(input)
