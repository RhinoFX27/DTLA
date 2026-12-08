class_name MonsterData
extends Resource

@export var monster_name: String = "MonsterName"
@export var sprite_texture: Texture2D
@export var neutral_dialogue_sprite: String = ""
@export var angry_dialogue_sprite: String = ""
@export_range(1,1000) var max_hp: int = 100

@export_group("Attacks")
@export var attack : Enemy.ATTACK_TYPE = Enemy.ATTACK_TYPE.DAMAGE
@export_range(1, 50) var attack_power : int = 1
@export var turns_between_attacks : int = 2

@export_group("Card Modifiers")
@export var weaknesses: Array[String] = []
@export var resistances: Array[String] = []

@export_group("Combat & Status")
@export_range(1,100) var bust_damage: int = 10
@export_range(0,10) var vulnerable_stacks: int = 2
@export_range(0,10) var weakened_stacks: int = 6
