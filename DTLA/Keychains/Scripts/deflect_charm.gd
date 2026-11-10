extends Node

const REDUCTION = 4

func modifies_incoming_damage(incoming_damage: int):
	return max(1, incoming_damage - REDUCTION)
