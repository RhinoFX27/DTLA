class_name Enemy
extends Node2D

signal enemy_defeated

const BASE_CARD_DAMAGE: int = 10
const VULNERABLE_MODIFIER : int = 5
const WEAKENED_MODIFIER : int = 4

const ATTACK_TIMING_INDICATORS : Array = [
	preload("res://Enemy/Sprites/number_plus_Icon.png"),
	preload("res://Enemy/Sprites/number_1_Icon.png"),
	preload("res://Enemy/Sprites/number_2_Icon.png"),
	preload("res://Enemy/Sprites/number_3_Icon.png"),
]

enum ATTACK_TYPE {
	ADD_VALUE,
	SUB_VALUE,
	MOVE_LINE,
	DAMAGE
}


@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $Sprite2D/AnimationPlayer
@onready var health_bar: TextureProgressBar = $TextureProgressBar
@onready var main_scene_ref = get_tree().get_first_node_in_group("GameManager")

var data: MonsterData
var current_hp: int = 50
var max_hp: int = 50
var weaknesses: Array[String] = []
var resistances: Array[String] = []
var bust_damage: int = 10
var vulnerable_stacks: int = 0
var weakened_stacks: int = 0
var attack: ATTACK_TYPE
var turns_until_attack : int = 1
var turns_between_attacks : int = 1
var attack_power : int = 1

var _first_play_of_attack_sound : bool = true

func _ready() -> void:
	if GlobalRunManager.current_monster:
		load_monster(GlobalRunManager.current_monster)
	else:
		health_bar.max_value = max_hp
		health_bar.value = current_hp
	
	update_tooltips()

func load_monster(monster_data: MonsterData) -> void:
	data = monster_data
	max_hp = data.max_hp
	current_hp = data.max_hp
	weaknesses = data.weaknesses.duplicate()
	resistances = data.resistances.duplicate()
	bust_damage = data.bust_damage
	vulnerable_stacks = data.vulnerable_stacks
	weakened_stacks = data.weakened_stacks
	sprite.texture = data.sprite_texture
	
	attack = data.attack
	turns_between_attacks = data.turns_between_attacks
	turns_until_attack = turns_between_attacks
	attack_power = data.attack_power
	
	health_bar.current_health()

func calculate_base_line_damage(line_scored: Array) -> int:
	var total_damage: int = 0
	var card_count: int = 0
	var same_suit: bool = true
	var same_rank: bool = true
	var previous_suit: String = ""
	var previous_rank: String = ""
	
	for slot in line_scored:
		if not slot.card_in_slot or slot.card_in_slot_info == null:
			continue
		
		var card = slot.card_in_slot_info
		var rank_text: String = card.get_node("Rank").text
		var suit_text: String = card.card_suit
		
		if resistances.has(rank_text) or resistances.has(suit_text):
			total_damage += BASE_CARD_DAMAGE - 1
		elif weaknesses.has(rank_text) or weaknesses.has(suit_text):
			total_damage += BASE_CARD_DAMAGE + 1
		else:
			total_damage += BASE_CARD_DAMAGE
		
		if card_count > 0:
			if suit_text != previous_suit:
				same_suit = false
			if rank_text != previous_rank:
				same_rank = false
		
		previous_suit = suit_text
		previous_rank = rank_text
		card_count += 1
	
	if card_count == 0:
		return 0
	
	if card_count < 3:
		total_damage *= 2
	if same_rank:
		total_damage *= 4
	if same_suit:
		total_damage *= 2
	
	if vulnerable_stacks > 0:
		total_damage += VULNERABLE_MODIFIER
		vulnerable_stacks -= 1
	
	return total_damage
	update_tooltips()

func get_bust_damage() -> int:
	var dmg: int = bust_damage
	if weakened_stacks > 0:
		dmg -= WEAKENED_MODIFIER
		weakened_stacks -= 1
		
	update_tooltips()
	return dmg

func take_damage(amount: int) -> void:
	var final_damage: int = max(0, amount)
	current_hp = clamp(current_hp - final_damage, 0, max_hp)
	health_bar.value = current_hp
	
	if anim_player and anim_player.has_animation("hit"):
		anim_player.play("hit")
		$SFX.play()
	
	if current_hp <= 0:
		enemy_defeated.emit()
	
	health_bar.current_health()
	update_tooltips()

func take_action() -> void:
	if GlobalRunManager.tutorial_active:
		return
	
	if turns_until_attack > 1:
		turns_until_attack -= 1
		update_tooltips()
		var tween = create_tween()
		tween.tween_property($AttackIcon/Sprite2D, "self_modulate", Color(0, 0, 0, 1), 0.1)
		tween.tween_property($AttackIcon/Sprite2D, "self_modulate", Color(1, 1, 1, 1), 0.1)
		return
	else:
		turns_until_attack = turns_between_attacks
		update_tooltips()
		_first_play_of_attack_sound = true
		var tween = create_tween()
		tween.tween_property($AttackIcon/Sprite2D, "self_modulate", Color(0, 0, 0, 1), 0.2)
		tween.tween_property($AttackIcon/Sprite2D, "self_modulate", Color(1, 1, 1, 1), 0.2)
		tween.parallel()
		tween.tween_property($AttackIcon/Sprite2D, "scale", Vector2(1.1,1.1), 0.2)
		tween.tween_property($AttackIcon/Sprite2D, "scale", Vector2(1.0,1.0), 0.2)
	
	match attack:
		ATTACK_TYPE.MOVE_LINE:
			_move_random_line()
		ATTACK_TYPE.DAMAGE:
			_damage_player()
		ATTACK_TYPE.SUB_VALUE:
			_subtract_card()
		ATTACK_TYPE.ADD_VALUE:
			_addition_card()
		_:
			pass

func _move_random_line():
	for power in range(attack_power):
		var i : int = randi_range(0,5)
		var line = main_scene_ref.line_array[i]
		main_scene_ref.move_line_over(line, false)
		_play_attack_sound()
		await get_tree().create_timer(0.3).timeout

func _damage_player():
	main_scene_ref.deal_damage_to_player(attack_power)
	_play_attack_sound()

func _subtract_card():
	var options : Array = main_scene_ref.grid_array.duplicate()
	var tried : Array = []
	
	for target in options:
		if target.card_in_slot and target.card_in_slot_info.get_node("Rank").text != "2":
			tried.append(target)
	
	if len(tried) == 0:
		tried = options.duplicate()
	var target_slot = tried.pick_random()
	tried.erase(target_slot)
	
	
	
	while(target_slot.card_in_slot == false and len(tried) > 0):
		target_slot = tried.pick_random()
		tried.erase(target_slot)
	if target_slot.card_in_slot == false and len(tried) == 0:
		return
	
	var card = target_slot.card_in_slot_info
	for i in range(attack_power):
		if card.get_node("Rank").text == "A":
			card.get_node("Rank").text = "K"
			card.card_value = 10
		elif card.get_node("Rank").text == "K":
			card.get_node("Rank").text = "Q"
		elif card.get_node("Rank").text == "Q":
			card.get_node("Rank").text = "J"
		elif card.get_node("Rank").text == "J":
			card.get_node("Rank").text = "10"
		elif card.get_node("Rank").text == "2":
			main_scene_ref.deal_damage_to_player(1)
		else:
			card.card_value -= 1
			card.get_node("Rank").text = str(card.card_value)
		_play_attack_sound()
		await get_tree().create_timer(0.2).timeout
	main_scene_ref.update_score()

func _addition_card():
	var options : Array = main_scene_ref.grid_array.duplicate()
	var tried : Array = []
	
	for target in options:
		if target.card_in_slot and target.card_in_slot_info.get_node("Rank").text != "K":
			tried.append(target)
	
	if len(tried) == 0:
		tried = options.duplicate()
	
	var target_slot = tried.pick_random()
	tried.erase(target_slot)
	
	
	while(target_slot.card_in_slot == false and len(tried) > 0):
		target_slot = tried.pick_random()
		tried.erase(target_slot)
	if target_slot.card_in_slot == false and len(tried) == 0:
		return
	
	var card = target_slot.card_in_slot_info
	for i in range(attack_power):
		if card.get_node("Rank").text == "K":
			main_scene_ref.deal_damage_to_player(1)
		elif card.get_node("Rank").text == "Q":
			card.get_node("Rank").text = "K"
		elif card.get_node("Rank").text == "J":
			card.get_node("Rank").text = "Q"
		elif card.get_node("Rank").text == "10":
			card.get_node("Rank").text = "J"
		else:
			card.card_value += 1
			card.get_node("Rank").text = str(card.card_value)
		_play_attack_sound()
		await get_tree().create_timer(0.2).timeout

	main_scene_ref.update_score()

func update_tooltips():
	var resistance_text = "Resists:\n"
	for resist in resistances:
		resistance_text += resist + "\n"
	$ResistanceIcon.tooltip_text = resistance_text
	
	var weakness_text = "Weak Against:\n"
	for weak in weaknesses:
		weakness_text += weak + "\n"
	$WeaknessIcon.tooltip_text = weakness_text
	
	var sleepy_text = "Vulernable for\n" + str(vulnerable_stacks) + " blackjacks.\n\n"
	sleepy_text += "Weakened for\n" + str(weakened_stacks) + " busts."
	$SleepyIcon.tooltip_text = sleepy_text
	
	var attack_text = "Attacks in "  + str(turns_until_attack) + " turn"
	if turns_until_attack > 1:
		attack_text += "s"
	attack_text += " (misses or busts).\n\n"
	
	attack_text += "Will " + _attack_to_string()
	
	$AttackIcon.tooltip_text = attack_text
	
	if turns_until_attack > 3:
		$AttackIcon/IndicatorSprite.texture = ATTACK_TIMING_INDICATORS[0]
	elif turns_until_attack == 3:
		$AttackIcon/IndicatorSprite.texture = ATTACK_TIMING_INDICATORS[3]
	elif turns_until_attack == 2:
		$AttackIcon/IndicatorSprite.texture = ATTACK_TIMING_INDICATORS[2]
	else:
		$AttackIcon/IndicatorSprite.texture = ATTACK_TIMING_INDICATORS[1]
		

func _attack_to_string() -> String:
	if GlobalRunManager.tutorial_active:
		return "not attack in your Grandmother's presence."
	match attack:
		ATTACK_TYPE.MOVE_LINE:
			var str = "move  " + str(attack_power) + " random line of cards.\n\n"
			str += "If a card is pushed off the edge, you will lose sanity equal to it's value."
			return str
		ATTACK_TYPE.DAMAGE:
			return "drain " + str(attack_power) + " sanity from you."
		ATTACK_TYPE.SUB_VALUE:
			var str = "lower the value of a random card by up to " + str(attack_power) + ".\n\n"
			str += "If the card's rank is 2, you will lose\na sanity point each time it would have been lowered."
			return str
		ATTACK_TYPE.ADD_VALUE:
			var str = "raises the value of a random card by up to " + str(attack_power) + ".\n\n"
			str += "If the card's rank is K, you will lose\na sanity point each time it would have been lowered."
			return str
		_:
			return "do something unusual..."

func _play_attack_sound():
	if _first_play_of_attack_sound:
		$AttackSFX.pitch_scale = 1.0
	else:
		$AttackSFX.pitch_scale *= 0.97
	$AttackSFX.play()
	_first_play_of_attack_sound = false
