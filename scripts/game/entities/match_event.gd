class_name MatchEvent
extends RefCounted

var Minute: int
var PlayerId: String
var Type: int
var ClubId: String
var Detail: String

func _init(minute: int, player_id: String, type: int, club_id: String, detail: String = ""):
	Minute = minute
	PlayerId = player_id
	Type = type
	ClubId = club_id
	Detail = detail

func clone():
	return get_script().new(Minute, PlayerId, Type, ClubId, Detail)

func _to_string() -> String:
	return "[MatchEvent: min=%d, player=%s, type=%d]" % [Minute, PlayerId, Type]
