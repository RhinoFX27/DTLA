extends Node2D

const CHARM_SCENE_PATH = "res://Keychains/Scenes/charm.tscn"
@export var spacing: float = 60.0

# Starting charms
var player_charms = ["Royalty Edged", "Odd Beats Even"]#, "Even Beats Odd", "Double Edge Sword", "Lowbrow", "Average Joe", "High Horse", "Four Chambered Heart"]
var charms_instantiated = []
var charm_database_reference

func _ready() -> void:
	charm_database_reference = load("res://Keychains/Scripts/charm_database.gd")
	
	for charm in player_charms:
		_instantiate_and_add_charm(charm)


## Use this to add new charms to player: ex. $"Player Objects/CharmHolder".acquire_new_charm("Even Beats Odd")
func acquire_new_charm(charm_name: String) -> void:
	# check if the charm exists in our database
	if not charm_database_reference.BATTLE_CHARMS.has(charm_name):
		push_error("Charm name '" + charm_name + "' not found in database!")
		return
		

	player_charms.append(charm_name)
	_instantiate_and_add_charm(charm_name)


# Instantiates the charm so it actually functions
func _instantiate_and_add_charm(charm_name: String) -> void:
	var charm_scene = preload(CHARM_SCENE_PATH)
	var new_charm = charm_scene.instantiate()
	
	var data = charm_database_reference.BATTLE_CHARMS[charm_name]
	var charm_ability_script_path = str(data[2])
	
	new_charm.ability_script = load(charm_ability_script_path).new()
	new_charm.modifies_damage = data[3]
	new_charm.name = charm_name
	
	var tooltip_control = new_charm.get_node_or_null("TooltipControl")
	if tooltip_control:
		tooltip_control.tooltip_text = data[4]
	
	var sprite = new_charm.get_node_or_null("CharmSprite")
	if sprite:
		sprite.texture = load(data[1])
	
	add_child(new_charm)
	charms_instantiated.append(new_charm)
	_rearrange_charms()


# Spaces out charms
func _rearrange_charms() -> void:
	var total_charms = charms_instantiated.size()
	if total_charms == 0:
		return
		
	var total_width = (total_charms - 1) * spacing
	var start_x = -total_width / 2.0
	
	for i in range(charms_instantiated.size()):
		var charm = charms_instantiated[i]

		var next_x = i * spacing
		
		charm.position = Vector2(start_x + next_x, 0)
