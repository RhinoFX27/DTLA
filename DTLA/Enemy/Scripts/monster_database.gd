class_name MonsterPool

const STANDARD_MONSTERS = [
	preload("res://Enemy/Data/monster_alex.tres"),
	preload("res://Enemy/Data/monster_black.tres"),
	preload("res://Enemy/Data/monster_red.tres"),
	preload("res://Enemy/Data/monster_club.tres"),
]

const ELITE_MONSTERS = [
	preload("res://Enemy/Data/monster_big_jimmy.tres"),
	preload("res://Enemy/Data/monster_big_terry.tres"),
	preload("res://Enemy/Data/monster_guy.tres"),
	preload("res://Enemy/Data/monster_insane_neme.tres")
]
const  Boss_MONSTERS = [
	preload("res://Enemy/Data/monster_michael_jordan.tres")
]
static func get_random_standard() -> MonsterData:
	return STANDARD_MONSTERS.pick_random()

static func get_random_elite() -> MonsterData:
	return ELITE_MONSTERS.pick_random()

static func get_random_boss() -> MonsterData:
	return Boss_MONSTERS.pick_random()
