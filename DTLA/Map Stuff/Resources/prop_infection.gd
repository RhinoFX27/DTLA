extends RoomProperty
class_name InfectionProperty

func on_prop_applied(room: MapRoom) -> void:
	room.sprout_tentacles(28.0, 0.3)

func on_pass_turn(room: MapRoom) -> void:
	if room.room_type == MapMaster.RType.EXPLORED or room.room_type == MapMaster.RType.INFECTED:
		return
	room.room_type = MapMaster.RType.INFECTED
