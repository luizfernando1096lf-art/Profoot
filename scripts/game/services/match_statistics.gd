class_name MatchStatistics
extends RefCounted

var club_id: String
var club_name: String
var possession: int = 0
var shots: int = 0
var shots_on_target: int = 0
var fouls: int = 0
var yellow_cards: int = 0
var red_cards: int = 0
var corners: int = 0
var offsides: int = 0
var saves: int = 0
var free_kicks: int = 0
var throw_ins: int = 0

func shots_off_target() -> int:
	return shots - shots_on_target

func _init(p_club_id: String, p_club_name: String):
	club_id = p_club_id
	club_name = p_club_name
