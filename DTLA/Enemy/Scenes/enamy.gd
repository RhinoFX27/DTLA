extends Sprite2D
var health
var dam

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func process_damg(damge):
	health -= damge 
	update_animation("hit")

func update_animation(input):
	$AnimationPlayer.play(input)

func Update_hpbar(damge):
	$healthbar/TextureProgressBar.value-=damge

func dead(value:float) ->void:
	if value <=0:
		queue_free()

func battle() ->void:
	$healthbar/TextureProgressBar.connect("value_changed",Update_hpbar(dam),dead)
