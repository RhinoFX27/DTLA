extends Node2D

var ability_script
var modifies_damage

@onready var sprite: Sprite2D = $CharmSprite

# Visual for when a charm's ability has an effect
func flash_activation() -> void: 
	var tween = create_tween().set_parallel(true)
	
	# Reset scale and rotation back to default
	scale = Vector2.ONE
	rotation = 0.0
	sprite.modulate = Color.WHITE
	
	
	tween.tween_property(self, "scale", Vector2(1.3, 0.7), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(self, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	
	var random_tilt = randf_range(-0.15, 0.15)
	tween.tween_property(self, "rotation", random_tilt, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(self, "rotation", 0.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(sprite, "modulate", Color(2.0, 0.636, 1.715, 1.0), 0.08)
	tween.chain().tween_property(sprite, "modulate", Color.WHITE, 0.2)
