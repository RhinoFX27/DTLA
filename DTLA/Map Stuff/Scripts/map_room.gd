extends Area2D
class_name MapRoom

signal roomClicked(room: MapRoom, type: MapMaster.RType, apex: ApexNode)

# Coordinates for player animation tweening
@export var snag_outer: Vector2
@export var snag_inner: Vector2

@export var room_type: MapMaster.RType = MapMaster.RType.NONE

@export var room_apex: ApexNode

var room_name: String
var room_icon: CompressedTexture2D

var icon_holder: Sprite2D
var name_holder: Label
var door_holder: MapDoor

var fade_tween: Tween

func _ready() -> void:
	# Fetch unique room icon sprite node
	icon_holder = get_node("Icon")
	name_holder = get_node("Name")
	door_holder = get_node("Door")
	
	name_holder.text = get_name()
	name_holder.modulate.a = 0.0
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	
	float_icon()

# Gets called when room Area2D is clicked, emits signal to MapMaster, handles input
func _input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if room_type != MapMaster.RType.EXPLORED:
				roomClicked.emit(self, room_type, room_apex)
				viewport.set_input_as_handled()
	

func open_door() -> void:
	await door_holder.swing_open()
	return

func close_door() -> void:
	await door_holder.swing_closed()
	return

func _on_mouse_entered() -> void:
	fade_label(1.0)

func _on_mouse_exited() -> void:
	fade_label(0.0)
	
func fade_label(target: float) -> void:
	if fade_tween and fade_tween.is_valid():
		fade_tween.kill()
	
	fade_tween = create_tween()
	fade_tween.set_trans(Tween.TRANS_SINE)
	fade_tween.set_ease(Tween.EASE_OUT)
	
	fade_tween.tween_property(name_holder, "modulate:a", target, 0.3)
	
func float_icon() -> void:
	var base_y: int = icon_holder.position.y
	
	await get_tree().create_timer(randf_range(0.0, 1.5)).timeout
	
	var tween = create_tween().set_loops()
	
	tween.tween_property(icon_holder, "position:y", base_y - 15.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(icon_holder, "position:y", base_y, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
