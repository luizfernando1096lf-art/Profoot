class_name LeagueFixture
extends RefCounted

var competition_id: String = ""
var season_id: String = ""
var turno: Array = []
var returno: Array = []
var turno_round_count: int = 0
var returno_round_count: int = 0

func total_rounds() -> int:
	return turno.size() + returno.size()

func all_matches() -> Array:
	var result: Array = []
	for round in turno:
		result.append_array(round)
	for round in returno:
		result.append_array(round)
	return result

func _init():
	turno = []
	returno = []

func get_round(round_number: int):
	if round_number < turno.size():
		return turno[round_number]
	var returno_index = round_number - turno.size()
	if returno_index >= 0 and returno_index < returno.size():
		return returno[returno_index]
	return null

func is_turno_round(round_number: int) -> bool:
	return round_number < turno.size()

func is_returno_round(round_number: int) -> bool:
	return round_number >= turno.size() and round_number < turno.size() + returno.size()
