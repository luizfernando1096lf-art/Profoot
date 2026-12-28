class_name MatchResultDetail
extends RefCounted

const HOME_WIN = 0
const AWAY_WIN = 1
const DRAW = 2
const GOAL = 0
const OWN_GOAL = 1

var home_club_id: String = ""
var away_club_id: String = ""
var home_club_name: String
var away_club_name: String
var home_score: int = 0
var away_score: int = 0
var home_penalties: int = 0
var away_penalties: int = 0
var has_penalties: bool = false
var home_stats = null
var away_stats = null
var events: Array = []
var home_performances: Array = []
var away_performances: Array = []
var man_of_the_match = null
var home_formation: String = ""
var away_formation: String = ""
var duration_minutes: int = 90
var added_time_minutes: int = 0

func _init(p_home_club_name: String, p_away_club_name: String):
	home_club_name = p_home_club_name
	away_club_name = p_away_club_name
	events = []
	home_performances = []
	away_performances = []

func match_result():
	if has_penalties:
		if home_penalties > away_penalties:
			return HOME_WIN
		elif away_penalties > home_penalties:
			return AWAY_WIN
		else:
			return DRAW
	if home_score > away_score:
		return HOME_WIN
	elif away_score > home_score:
		return AWAY_WIN
	return DRAW

func is_draw() -> bool:
	return not has_penalties and home_score == away_score

func winner_club_id():
	var res = match_result()
	if res == HOME_WIN:
		return home_club_id
	elif res == AWAY_WIN:
		return away_club_id
	return null

func loser_club_id():
	var res = match_result()
	if res == HOME_WIN:
		return away_club_id
	elif res == AWAY_WIN:
		return home_club_id
	return null

func total_goals() -> int:
	return home_score + away_score

func get_events_by_club(p_club_id: String) -> Array:
	var result: Array = []
	for e in events:
		if e.club_id == p_club_id:
			result.append(e)
	return result

func get_goals() -> Array:
	var result: Array = []
	for e in events:
		if e.type == GOAL or e.type == OWN_GOAL:
			result.append(e)
	return result

func get_top_performers(count: int = 5) -> Array:
	var all: Array = []
	all.append_array(home_performances)
	all.append_array(away_performances)
	all.sort_custom(func(a, b): return a.rating > b.rating)
	return all.slice(0, count)

func score_line() -> String:
	return home_club_name + " " + str(home_score) + "-" + str(away_score) + " " + away_club_name
