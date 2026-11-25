extends Node2D
class_name MapRoom

signal roomClicked(room: MapRoom, type: MapMaster.RType)
signal type_changed(room: MapRoom)

# Coordinates for player animation tweening
@export var snag_outer: Vector2
@export var snag_inner: Vector2
@export var room_apex: ApexNode

@export var room_type: MapMaster.RType = MapMaster.RType.NONE:
	set(value):
		room_type = value
		
		if is_node_ready():
			update_visuals()
			type_changed.emit(self)

@export var room_properties: Array[RoomProperty]

@onready var area_holder: Area2D = $Area2D
@onready var interior_holder: Sprite2D = $Interior
@onready var icon_holder: Sprite2D = $Icon
@onready var name_holder: Label = $Name
@onready var door_holder: MapDoor = $Door

var label_tween: Tween
var interior_tween: Tween

var tentacles: Array[MapTentacle] = []

var fade_lock: bool = false
var click_lock: bool = false

func _ready() -> void:
	name_holder.text = get_name()
	name_holder.modulate.a = 0.0
	interior_holder.modulate.a = 0.0
	
	area_holder.mouse_entered.connect(_on_mouse_entered)
	area_holder.mouse_exited.connect(_on_mouse_exited)
	area_holder.input_event.connect(_on_area_input)
	
	update_visuals()
	float_icon()

# Gets called when room Area2D is clicked, emits signal to MapMaster, handles input
func _on_area_input(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if not (event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
			return
		if room_type == MapMaster.RType.EXPLORED or room_type == MapMaster.RType.INFECTED:
			return
		if click_lock:
			return
		roomClicked.emit(self, room_type)
		viewport.set_input_as_handled()

# ===== Visual and Signal Connect Functions =====

func update_visuals() -> void:
	if room_type == MapMaster.RType.EXPLORED:
		retract_tentacles()
		fade_lock = true
		click_lock = true
	elif room_type == MapMaster.RType.INFECTED:
		sprout_tentacles()
		fade_lock = true
		click_lock = true
	elif room_type == MapMaster.RType.BOSS:
		fade_lock = true
		click_lock = true
	else:
		retract_tentacles()
		click_lock = false
		fade_lock = false

func open_door() -> void:
	await door_holder.swing_open()
	fade_interior(0.7)
	fade_lock = true
	return

func close_door() -> void:
	await door_holder.swing_closed()
	return

func _on_mouse_entered() -> void:
	fade_label(1.0)
	if not fade_lock: fade_interior(0.3)
	
	for prop in room_properties:
		prop.on_hover_enter(self)

func _on_mouse_exited() -> void:
	fade_label(0.0)
	if not fade_lock: fade_interior(0.0)
	
	for prop in room_properties:
		prop.on_hover_exit(self)

# ===== Room Property related Helper Functions =====

func add_property(prop: RoomProperty) -> void:
	var list: Array[RoomProperty] = []
	list.assign(room_properties)
	list.push_front(prop)
	room_properties = list
	
	room_properties[0].on_prop_applied(self)
	
func remove_property(prop: Script) -> void:
	var list: Array[RoomProperty] = []
	list.assign(room_properties)
	
	for i in range(list.size() - 1, -1):
		if is_instance_of(list[i], prop):
			list.remove_at(i)
	
	room_properties = list

func remove_inner_property_for(target_inner_room: MapRoom) -> void:
	var list: Array[RoomProperty] = []
	list.assign(room_properties)
	
	for i in range(list.size() - 1, -1, -1):
		var property := list[i] as InnerRoomProperty
		
		if property != null and property.inner_room == target_inner_room:
			list.remove_at(i)
			room_properties = list
			return

func get_property(type: Script) -> bool:
	for prop in room_properties:
		if is_instance_of(prop, type):
			return true
	return false

# ===== Tentacle visuals realted functions =====

func sprout_tentacles(spacing: float = 28.0, size: float = 1.0) -> void:
	if not tentacles.is_empty():
		grow_tentacles(size)
		return
	
	var poly := ShapeUtil.get_local_polygon(area_holder)
	for point in ShapeUtil.sample_perimeter(poly, spacing):
		var t := MapTentacle.new()
		t.polygon = poly
		t.base = point.pos
		t.normal = point.normal
		t.tangent = point.tangent
		t.max_length = randf_range(35.0, 70.0)
		add_child(t)
		tentacles.append(t)
		var tween := create_tween()
		tween.tween_interval(randf() * 0.3)
		tween.set_trans(Tween.TRANS_BACK)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(t, "grow", size, 0.6)

func grow_tentacles(size: float) -> void:
	for t in tentacles:
		create_tween().tween_property(t, "grow", size, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func retract_tentacles() -> void:
	for t in tentacles:
		var tw := create_tween()
		tw.tween_property(t, "grow", 0.0, 0.4)
		tw.tween_callback(t.queue_free)
	tentacles.clear()

# ===== Fade and Float Tween Functions =====

func fade_label(target: float) -> void:
	if label_tween and label_tween.is_valid():
		label_tween.kill()
	
	label_tween = create_tween()
	label_tween.set_trans(Tween.TRANS_SINE)
	label_tween.set_ease(Tween.EASE_OUT)
	
	label_tween.tween_property(name_holder, "modulate:a", target, 0.3)
	
func fade_interior(target: float) -> void:
	if interior_tween and interior_tween.is_valid():
		interior_tween.kill()
	
	interior_tween = create_tween()
	interior_tween.set_trans(Tween.TRANS_SINE)
	interior_tween.set_ease(Tween.EASE_OUT)
	
	interior_tween.tween_property(interior_holder, "modulate:a", target, 0.3)
	
func float_icon() -> void:
	var base_y: float = icon_holder.position.y
	
	await get_tree().create_timer(randf_range(0.0, 1.5)).timeout
	
	var tween = create_tween().set_loops()
	
	tween.tween_property(icon_holder, "position:y", base_y - 10.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(icon_holder, "position:y", base_y, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
