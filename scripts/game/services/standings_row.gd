class_name StandingsRow
extends RefCounted

var position: int = 0
var club_id: String
var club_name: String
var points: int = 0
var played: int = 0
var wins: int = 0
var draws: int = 0
var losses: int = 0
var goals_for: int = 0
var goals_against: int = 0
var turno_points: int = 0
var returno_points: int = 0
var form_string: String = ""
var last_five_results: Array = []

func goal_difference() -> int:
	return goals_for - goals_against

func average() -> float:
	if played > 0:
		return float(points) / float(played)
	return 0.0

func _init(p_club_id: String, p_club_name: String):
	club_id = p_club_id
	club_name = p_club_name

func add_result(is_win: bool, is_draw: bool):
	if is_win:
		last_five_results.append("V")
	elif is_draw:
		last_five_results.append("E")
	else:
		last_five_results.append("D")
	if last_five_results.size() > 5:
		last_five_results.remove_at(0)
	form_string = ""
	for r in last_five_results:
		form_string += r
