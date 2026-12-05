extends RoomProperty
class_name LinkedProperty

@export var linked_path: NodePath

var linked_room: MapRoom

func on_prop_applied(room: MapRoom) -> void:
	linked_room = room.get_node(linked_path)
	
