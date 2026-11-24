extends RoomProperty
class_name InnerRoomProperty

@export var inner_path: NodePath

var inner_room: MapRoom
var room_tween: Tween

func on_prop_applied(room: MapRoom) -> void:
	inner_room = room.get_node_or_null(inner_path)
	
	inner_room.visible = true
	inner_room.icon_holder.modulate.a = 0.0
	inner_room.name_holder.modulate.a = 0.0
	inner_room.click_lock = true
	
	var new_apex: ApexNode = ApexNode.new()
	
	room.add_child(new_apex)
	inner_room.room_apex = new_apex
	

func on_pass_turn(room: MapRoom) -> void:
	if room.room_type == MapMaster.RType.INFECTED:
		if room_tween and room_tween.is_valid():
			room_tween.kill()
		
		inner_room.visible = false
		inner_room.click_lock = true
		
	
	if room.room_type == MapMaster.RType.EXPLORED:
		if room_tween and room_tween.is_valid():
			room_tween.kill()
		
		inner_room.click_lock = false
		inner_room.visible = true
		
		inner_room.icon_holder.modulate.a = 1.0
		inner_room.name_holder.modulate.a = 0.0

func on_hover_enter(room: MapRoom) -> void:
	if room.room_type == MapMaster.RType.INFECTED:
		return
		
	if room.room_type == MapMaster.RType.EXPLORED:
		if room_tween and room_tween.is_valid():
			room_tween.kill()
		
		inner_room.fade_label(0.5)
		return
		
	if room_tween and room_tween.is_valid():
		room_tween.kill()
		
	room_tween = room.create_tween()
	room_tween.set_trans(Tween.TRANS_SINE)
	room_tween.set_ease(Tween.EASE_OUT)
	room_tween.tween_property(inner_room.icon_holder, "modulate:a", 0.5, 0.3)

func on_hover_exit(room: MapRoom) -> void:
	if room.room_type == MapMaster.RType.INFECTED:
		return
		
	if room.room_type == MapMaster.RType.EXPLORED:
		if room_tween and room_tween.is_valid():
			room_tween.kill()
		
		inner_room.fade_label(0.0)
		return
	
	if room_tween and room_tween.is_valid():
		room_tween.kill()
		
	room_tween = room.create_tween()
	room_tween.set_trans(Tween.TRANS_SINE)
	room_tween.set_ease(Tween.EASE_OUT)
	room_tween.tween_property(inner_room.icon_holder, "modulate:a", 0.0, 0.3)
