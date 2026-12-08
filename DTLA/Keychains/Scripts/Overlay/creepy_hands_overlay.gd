extends Control

@onready var hand_array: Array = [$AnimatedHands1, $AnimatedHands2, $AnimatedHands3, $AnimatedHands4, $AnimatedHands5, $AnimatedHands6]

const TIME_BETWEEN_HANDS_BASE = 1.0
const SANITY_LOSS_APPEARANCE_MULTIPLIER = 0.4
const HAND_HOVER_ROTATION_AMOUNT = 0.03
const HAND_HOVER_ROTATION_SPEED = 0.06

var time_between_hands = 1.0
var time_since = 0.0
var _hover_tweens : Array[Tween]
var hand_original_rotations : Array

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# The hands should appear and dissapear faster as the player loses sanity, but these formulas will limit how fast it can get
	var sanity_ratio = GlobalRunManager.player_current_sanity / GlobalRunManager.player_max_sanity
	var appearance_speed_multiplier = (1 - SANITY_LOSS_APPEARANCE_MULTIPLIER) + SANITY_LOSS_APPEARANCE_MULTIPLIER * sanity_ratio
	var random_offset = randf_range(0.0, 0.2)
	time_between_hands = TIME_BETWEEN_HANDS_BASE * appearance_speed_multiplier + random_offset
	
	for hand in hand_array:
		hand_original_rotations.append(hand.rotation)
	
	for i in range(2):
		hand_array.pick_random().visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time_since += delta
	if time_since > time_between_hands:
		time_since -= time_between_hands
		var hand = hand_array.pick_random()
		hand.visible = !hand.visible
		hand_array.pick_random().visible = true


func _on_mouse_entered() -> void:
	for _hover_tween in _hover_tweens:
		if _hover_tween and _hover_tween.is_valid():
			_hover_tween.kill()
	
	for i in range(len(hand_array)):
		var rotate_right = hand_original_rotations[i] + HAND_HOVER_ROTATION_AMOUNT
		var rotate_left = hand_original_rotations[i] - HAND_HOVER_ROTATION_AMOUNT
		
		var _hover_tween = create_tween()
		_hover_tween.set_loops()
		_hover_tween.set_trans(Tween.TRANS_SINE)
		_hover_tween.set_ease(Tween.EASE_IN_OUT)
		
		_hover_tween.tween_property(hand_array[i], "rotation", rotate_right, HAND_HOVER_ROTATION_SPEED)
		_hover_tween.tween_property(hand_array[i], "rotation", rotate_left, HAND_HOVER_ROTATION_SPEED)
		
		_hover_tweens.append(_hover_tween)


func _on_mouse_exited() -> void:
	for _hover_tween in _hover_tweens:
		if _hover_tween and _hover_tween.is_valid():
			_hover_tween.kill()
	for i in range(len(hand_array)):
		hand_array[i].rotation = hand_original_rotations[i]
