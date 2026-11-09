extends Node2D
class_name MapRoom

signal roomClicked(room: MapRoom, type: MapMaster.RType)
signal type_changed(room: MapRoom)

@onready var area_holder: Area2D = $Area2D
@onready var icon_holder: Sprite2D = $Icon
@onready var name_holder: Label = $Name
@onready var door_holder: MapDoor = $Door

# Coordinates for player animation tweening
@export var snag_outer: Vector2
@export var snag_inner: Vector2

@export var room_type: MapMaster.RType = MapMaster.RType.NONE:
	set(value):
		room_type = value
		type_changed.emit(self)

@export var room_apex: ApexNode

var fade_tween: Tween
var _tentacles: Array[MapTentacle] = []

func _ready() -> void:
	name_holder.text = get_name()
	name_holder.modulate.a = 0.0
	
	area_holder.mouse_entered.connect(_on_mouse_entered)
	area_holder.mouse_exited.connect(_on_mouse_exited)
	area_holder.input_event.connect(_on_area_input)
	
	float_icon()

# Gets called when room Area2D is clicked, emits signal to MapMaster, handles input
func _on_area_input(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if not (event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
			return
		if not (room_type != MapMaster.RType.EXPLORED and room_type != MapMaster.RType.INFECTED):
			return
		roomClicked.emit(self, room_type)
		viewport.set_input_as_handled()


func open_door() -> void:
	await door_holder.swing_open()
	return

func close_door() -> void:
	await door_holder.swing_closed()
	return

func sprout_tentacles(spacing : float = 28.0, length: float = randf_range(35.0, 70.0)) -> void:
	retract_tentacles()
	var poly := ShapeUtil.get_local_polygon(area_holder)
	for s in ShapeUtil.sample_perimeter(poly, spacing):
		var t := MapTentacle.new()
		t.polygon = poly
		t.base = s.pos
		t.normal = s.normal
		t.tangent = s.tangent
		t.max_length = length
		add_child(t)
		_tentacles.append(t)
		var tw := create_tween()
		tw.tween_interval(randf() * 0.3)                  # staggered start
		tw.tween_property(t, "grow", 1.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func retract_tentacles() -> void:
	for t in _tentacles:
		var tw := create_tween()
		tw.tween_property(t, "grow", 0.0, 0.4)
		tw.tween_callback(t.queue_free)
	_tentacles.clear()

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
	
	tween.tween_property(icon_holder, "position:y", base_y - 10.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(icon_holder, "position:y", base_y, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
