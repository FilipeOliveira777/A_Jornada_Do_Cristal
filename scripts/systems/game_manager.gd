
extends Node

signal crystals_updated(collected: int, total: int)
signal all_crystals_collected
signal victory_ready

var crystals_collected: int = 0
var total_crystals: int = 0
var crystals_complete: bool = false

# Futuramente, poderá exigir que o jogador alcance o destino.
var require_final_destination: bool = false
var final_destination_reached: bool = false


func reset_crystals() -> void:
	crystals_collected = 0
	total_crystals = 0
	crystals_complete = false
	final_destination_reached = false
	crystals_updated.emit(0, 0)


func register_crystal() -> void:
	total_crystals += 1
	crystals_updated.emit(crystals_collected, total_crystals)


func collect_crystal(amount: int = 1) -> void:
	crystals_collected += amount
	crystals_updated.emit(crystals_collected, total_crystals)

	if total_crystals > 0 and crystals_collected >= total_crystals:
		if not crystals_complete:
			crystals_complete = true
			all_crystals_collected.emit()
			check_victory_condition()


func reach_final_destination() -> void:
	final_destination_reached = true
	check_victory_condition()


func check_victory_condition() -> void:
	if not crystals_complete:
		return

	if require_final_destination and not final_destination_reached:
		return

	victory_ready.emit()
