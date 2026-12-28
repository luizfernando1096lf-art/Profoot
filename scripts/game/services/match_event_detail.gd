class_name MatchEventDetail
extends RefCounted

var minute: int
var added_time: int = 0
var type: int
var club_id: String
var player_id: String
var secondary_player_id: String = ""
var description: String
var home_score_after: int = -1
var away_score_after: int = -1

func _init(p_minute: int, p_type: int, p_club_id: String, p_player_id: String, p_description: String):
	minute = clampi(p_minute, 1, 120)
	type = p_type
	club_id = p_club_id
	player_id = p_player_id
	description = p_description

func minute_display() -> String:
	if added_time > 0:
		return str(minute) + "+" + str(added_time) + "'"
	return str(minute) + "'"
