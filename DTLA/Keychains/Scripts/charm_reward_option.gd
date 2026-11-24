extends TextureButton

@onready var name_label: RichTextLabel = $VBoxContainer/Label
@onready var charm_sprite: TextureRect = $VBoxContainer/CharmSprite
@onready var desc_label: RichTextLabel = $VBoxContainer/DescLabel

var charm_database = load("res://Keychains/Scripts/charm_database.gd")
var charm_name_id: String = ""
var parent_screen_reference: CanvasLayer = null

func _ready() -> void:
	process_mode = PROCESS_MODE_WHEN_PAUSED
	pressed.connect(_on_button_pressed)

# Called by the selection screen when creation charm options
func initialize_option(charm_name: String, screen_node: CanvasLayer) -> void:
	charm_name_id = charm_name
	parent_screen_reference = screen_node
	var data = charm_database.BATTLE_CHARMS[charm_name]
	
	# Update the visible UI elements on the card
	if name_label:
		name_label.text = data[0]
	if charm_sprite:
		charm_sprite.texture = load(data[1])
	if data.size() > 4:
		var formatted_desc = data[4].replace("\n", " ").replace("  ", " ")
		desc_label.text = formatted_desc

func _on_button_pressed() -> void:
	parent_screen_reference.select_charm(charm_name_id)
