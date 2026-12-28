class_name Match
extends RefCounted

const GameEnums = preload("res://scripts/game/enums.gd")

var Id: String
var SeasonId: String
var CompetitionId: String
var Round: int
var Stage: int = 0
var HomeClubId: String
var AwayClubId: String
var HomeScore: int = 0
var AwayScore: int = 0
var HomePenalties: int = 0
var AwayPenalties: int = 0
var Attendance: int = 0
var Date = null
var IsPlayed: bool = false
var HasPenalties: bool = false
var Events: Array = []
var ResultDetail = null

func _init(id: String, season_id: String, competition_id: String, round: int, home_club_id: String, away_club_id: String, date = null):
	assert(id != "", "Match id must be non-empty")
	assert(home_club_id != away_club_id, "Home and away clubs must be different")
	Id = id
	SeasonId = season_id
	CompetitionId = competition_id
	Round = round
	HomeClubId = home_club_id
	AwayClubId = away_club_id
	Date = date

func result() -> int:
	if !IsPlayed:
		return -1
	if HasPenalties and HomePenalties != AwayPenalties:
		return GameEnums.MatchResult.HomeWin if HomePenalties > AwayPenalties else GameEnums.MatchResult.AwayWin
	if HomeScore > AwayScore:
		return GameEnums.MatchResult.HomeWin
	elif AwayScore > HomeScore:
		return GameEnums.MatchResult.AwayWin
	else:
		return GameEnums.MatchResult.Draw

func winner_club_id() -> String:
	if !IsPlayed:
		return ""
	if HasPenalties and HomePenalties != AwayPenalties:
		return HomeClubId if HomePenalties > AwayPenalties else AwayClubId
	if HomeScore > AwayScore:
		return HomeClubId
	elif AwayScore > HomeScore:
		return AwayClubId
	return ""

func loser_club_id() -> String:
	if !IsPlayed:
		return ""
	if HasPenalties and HomePenalties != AwayPenalties:
		return AwayClubId if HomePenalties > AwayPenalties else HomeClubId
	if HomeScore > AwayScore:
		return AwayClubId
	elif AwayScore > HomeScore:
		return HomeClubId
	return ""

func is_draw() -> bool:
	return IsPlayed and not HasPenalties and HomeScore == AwayScore

func set_result(home_score: int, away_score: int, attendance: int):
	HomeScore = maxi(0, home_score)
	AwayScore = maxi(0, away_score)
	Attendance = maxi(0, attendance)
	IsPlayed = true

func set_penalty_result(home_pen: int, away_pen: int):
	HomePenalties = maxi(0, home_pen)
	AwayPenalties = maxi(0, away_pen)
	HasPenalties = true

func add_event(event):
	Events.append(event)

func get_club_goals(club_id: String) -> int:
	if club_id == HomeClubId:
		return HomeScore
	elif club_id == AwayClubId:
		return AwayScore
	return 0

func get_club_goals_conceded(club_id: String) -> int:
	if club_id == HomeClubId:
		return AwayScore
	elif club_id == AwayClubId:
		return HomeScore
	return 0

func is_club_participant(club_id: String) -> bool:
	return club_id == HomeClubId or club_id == AwayClubId

func total_goals() -> int:
	return HomeScore + AwayScore

func goal_difference() -> int:
	return HomeScore - AwayScore

func clone():
	var m = get_script().new(Id, SeasonId, CompetitionId, Round, HomeClubId, AwayClubId, Date)
	m.Stage = Stage
	m.HomeScore = HomeScore
	m.AwayScore = AwayScore
	m.HomePenalties = HomePenalties
	m.AwayPenalties = AwayPenalties
	m.Attendance = Attendance
	m.IsPlayed = IsPlayed
	m.HasPenalties = HasPenalties
	for e in Events:
		m.Events.append(e.clone())
	if Date != null:
		m.Date = Date.duplicate()
	return m

func _to_string() -> String:
	return "[Match: %s vs %s, %d-%d]" % [HomeClubId, AwayClubId, HomeScore, AwayScore]
