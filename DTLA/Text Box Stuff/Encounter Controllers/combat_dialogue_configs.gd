extends Resource
class_name CombatDialogueConfig

@export_group("Standard Triggers")
@export_file("*.json") var low_sanity_dialogue: String = ""
@export_file("*.json") var enemy_hurt_dialogue: String = ""
@export_file("*.json") var enemy_dead_dialogue: String = ""
@export_file("*.json") var player_dead_dialogue: String = ""
@export_file("*.json") var critical_sanity_dialogue: String = ""

@export_group("Elite Triggers")
@export_file("*.json") var enemy_first_time_dialogue: String = ""

@export_group("Event Triggers")
@export_file("*.json") var instant_event_dialogue: String = ""

@export_group("Custom Thresholds")
@export var low_sanity_threshold: float = 0.5
@export var critical_sanity_threshold: float = 0.2
@export var enemy_hurt_threshold: float = 0.7

@export_group("Callbacks When Complete")
enum RewardType { NONE, STANDARD_CHARM, ELITE_CHARM, BOSS_REWARD }
@export var completion_reward: RewardType = RewardType.NONE
