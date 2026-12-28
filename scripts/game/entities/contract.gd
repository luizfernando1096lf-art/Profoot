class_name Contract
extends RefCounted

var id: String
var player_id: String
var club_id: String
var type: int
var start_date: Dictionary
var end_date: Dictionary
var wage: float
var signing_bonus: float
var release_clause: float

func _init(p_id: String, p_player_id: String, p_club_id: String, p_type: int, p_start_date: Dictionary, p_end_date: Dictionary, p_wage: float, p_signing_bonus: float, p_release_clause: float = 0.0):
	assert(p_id != "", "Contract id must be non-empty")
	assert(p_player_id != "", "Player id must be non-empty")
	assert(p_club_id != "", "Club id must be non-empty")
	assert(p_wage >= 0.0, "Wage must be non-negative")
	id = p_id
	player_id = p_player_id
	club_id = p_club_id
	type = p_type
	start_date = p_start_date.duplicate()
	end_date = p_end_date.duplicate()
	wage = p_wage
	signing_bonus = p_signing_bonus
	release_clause = p_release_clause

func is_expired(current_date: Dictionary) -> bool:
	return _date_to_days(current_date) > _date_to_days(end_date)

func months_remaining(current_date: Dictionary) -> int:
	var diff = _date_to_days(end_date) - _date_to_days(current_date)
	return maxi(0, int(diff / 30))

static func _date_to_days(d: Dictionary) -> int:
	return d.get("year", 0) * 365 + d.get("month", 0) * 30 + d.get("day", 0)

func _to_string() -> String:
	return "[Contract: id=%s, player=%s, club=%s, wage=%.1f]" % [id, player_id, club_id, wage]
