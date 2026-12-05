extends Sprite2D
class_name PlayerStar

var apex_bank: Array
var curr_apex: ApexNode

func move_star(target_room: MapRoom, snag: String, direct: bool = false):
	var target_apex: ApexNode = target_room.room_apex
	var target_pos: Vector2
	
	match snag:
		"Inner":
			target_pos = target_room.snag_inner
		"Outer":
			target_pos = target_room.snag_outer
	
	if curr_apex != target_apex:
		if not direct:
			await move(curr_apex.global_position)
			
		await move(target_apex.global_position)
	
	curr_apex = target_apex
	
	await move(target_pos)
	return

func move(pos: Vector2):
	var tween: Tween = create_tween()
	
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(self, "global_position", pos, 0.5)
	
	return tween.finished
