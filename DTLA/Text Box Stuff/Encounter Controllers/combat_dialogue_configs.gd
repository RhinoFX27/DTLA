extends Resource
class_name CombatDialogueConfig

@export_group("Art Assets")
@export_file("*.png") var scene_background: String = ""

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

@export_group("Tutorial Triggers Start")
@export_file("*.json") var game_introduced_dialogue: String = ""
@export_file("*.json") var played_row_dialogue: String = ""
@export_file("*.json") var played_col_dialogue: String = ""
@export_file("*.json") var enemy_hurt_tutorial_dialogue: String = ""
@export_file("*.json") var player_hurt_dialogue: String = ""
@export_file("*.json") var player_used_action_card_dialogue: String = ""
@export_file("*.json") var player_hit_blackjack_dialogue: String = ""
@export_file("*.json") var player_hit_bust_dialogue: String = ""
@export_file("*.json") var player_pushed_edge_dialogue: String = ""
@export_file("*.json") var player_selected_charm_dialogue: String = ""

@export_group("Tutorial Triggers End")
@export_file("*.json") var played_row_end_dialogue: String = ""
@export_file("*.json") var played_col_end_dialogue: String = ""
@export_file("*.json") var enemy_hurt_tutorial_end_dialogue: String = ""
@export_file("*.json") var player_hurt_end_dialogue: String = ""
@export_file("*.json") var player_used_action_card_end_dialogue: String = ""
@export_file("*.json") var player_hit_blackjack_end_dialogue: String = ""
@export_file("*.json") var player_hit_bust_end_dialogue: String = ""
@export_file("*.json") var player_pushed_edge_end_dialogue: String = ""
@export_file("*.json") var player_won_tutorial_dialouge: String = ""


@export_group("Custom Thresholds")
@export var low_sanity_threshold: float = 0.5
@export var critical_sanity_threshold: float = 0.2
@export var enemy_hurt_threshold: float = 0.7


@export_group("Callbacks When Complete")
enum RewardType { NONE, STANDARD_CHARM, ELITE_CHARM, BOSS_REWARD, TUTORIAL_CHARM }
@export var completion_reward: RewardType = RewardType.NONE
