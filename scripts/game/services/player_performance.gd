class_name PlayerPerformance
extends RefCounted

var player_id: String = ""
var player_name: String = ""
var position: int = -1
var rating: float = 0.0
var goals: int = 0
var assists: int = 0
var shots: int = 0
var shots_on_target: int = 0
var passes: int = 0
var tackles: int = 0
var fouls: int = 0
var yellow_cards: int = 0
var red_cards: int = 0
var saves: int = 0
var minutes_played: int = 0
var pass_accuracy: int = 0
var is_man_of_the_match: bool = false

func rating_stars() -> String:
	if rating >= 9.0:
		return "★★★★★"
	elif rating >= 8.0:
		return "★★★★½"
	elif rating >= 7.0:
		return "★★★★"
	elif rating >= 6.0:
		return "★★★½"
	elif rating >= 5.0:
		return "★★★"
	elif rating >= 4.0:
		return "★★½"
	else:
		return "★★"
