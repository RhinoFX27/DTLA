extends Node2D

const CHARM_SCENE_PATH = "res://Keychains/Scenes/charm.tscn"

var player_charms = ["Odd Beats Even"]
var charms_instantiated = []
var charm_database_reference
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	charm_database_reference = preload("res://Keychains/Scripts/charm_database.gd")
	for charm in player_charms:
		var charm_scene = preload(CHARM_SCENE_PATH)
		var new_charm = charm_scene.instantiate()
		var charm_ability_script_path = str(charm_database_reference.BATTLE_CHARMS[charm][2])
		new_charm.ability_script = load(charm_ability_script_path).new()
		new_charm.modifies_damage = charm_database_reference.BATTLE_CHARMS[charm][3]
		$".".add_child(new_charm)
		charms_instantiated.append(new_charm)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
