class_name Enemy
extends Node2D

signal enemy_defeated

const BASE_CARD_DAMAGE: int = 10
const VULNERABLE_MODIFIER : int = 5
const WEAKENED_MODIFIER : int = 4

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $Sprite2D/AnimationPlayer
@onready var health_bar: TextureProgressBar = $TextureProgressBar

var data: MonsterData
var current_hp: int = 50
var max_hp: int = 50
var weaknesses: Array[String] = []
var resistances: Array[String] = []
var bust_damage: int = 10
var vulnerable_stacks: int = 0
var weakened_stacks: int = 0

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
