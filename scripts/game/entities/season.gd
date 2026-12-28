class_name Season
extends RefCounted

const GameEnums = preload("res://scripts/game/enums.gd")

var Id: String
var CompetitionId: String
var Year: int
var Phase: int = 0
var CurrentRound: int = 0
var TotalRounds: int = 0
var StartDate = null
var EndDate = null
var MatchIds: Array = []
var ParticipatingClubIds: Array = []

func _init(id: String, competition_id: String, year: int, total_rounds: int, start_date = null, end_date = null):
	assert(id != "", "Season id must be non-empty")
	assert(year > 0, "Year must be positive")
	assert(total_rounds > 0, "Total rounds must be positive")
	Id = id
	CompetitionId = competition_id
	Year = year
	TotalRounds = total_rounds
	StartDate = start_date
	EndDate = end_date
	Phase = GameEnums.SeasonPhase.PreSeason

func is_complete() -> bool:
	return Phase == GameEnums.SeasonPhase.Finished

func rounds_remaining() -> int:
	return maxi(0, TotalRounds - CurrentRound)

func start():
	assert(Phase == GameEnums.SeasonPhase.PreSeason, "Season can only start from PreSeason phase")
	Phase = GameEnums.SeasonPhase.InProgress

func finish():
	assert(Phase == GameEnums.SeasonPhase.InProgress, "Season can only finish from InProgress phase")
	Phase = GameEnums.SeasonPhase.Finished
	CurrentRound = TotalRounds

func advance_round():
	assert(Phase == GameEnums.SeasonPhase.InProgress, "Season must be InProgress to advance round")
	CurrentRound += 1
	if CurrentRound >= TotalRounds:
		finish()

func add_match(match_id: String):
	if !MatchIds.has(match_id):
		MatchIds.append(match_id)

func add_club(club_id: String):
	if !ParticipatingClubIds.has(club_id):
		ParticipatingClubIds.append(club_id)

func generate_round_robin_matches(club_ids: Array, competition) -> Array:
	var clubs = club_ids.duplicate()
	var result = []

	if clubs.size() % 2 == 1:
		clubs.append(null)

	var n = clubs.size()
	var num_rounds = n - 1

	for r in num_rounds:
		var match_round = r + 1
		for i in n / 2:
			var home = clubs[i]
			var away = clubs[n - 1 - i]
			if home == null or away == null:
				continue
			if r % 2 == 1:
				var tmp = home
				home = away
				away = tmp
			var match_date = null
			if StartDate != null:
				match_date = {"year": StartDate["year"], "month": StartDate["month"], "day": StartDate["day"] + match_round * 7}
			var m = load("res://scripts/game/entities/match.gd").new(Id + "_r" + str(match_round) + "_" + str(i), Id, CompetitionId, match_round, home, away, match_date)
			result.append(m)
		var last = clubs.pop_back()
		clubs.insert(1, last)

	var first_half = result.duplicate()
	for m in first_half:
		var return_round = m.Round + num_rounds
		var match_date = null
		if StartDate != null:
			match_date = {"year": StartDate["year"], "month": StartDate["month"], "day": StartDate["day"] + return_round * 7}
		var rm = load("res://scripts/game/entities/match.gd").new(Id + "_r" + str(return_round) + "_" + str(m.Round), Id, CompetitionId, return_round, m.AwayClubId, m.HomeClubId, match_date)
		result.append(rm)

	var distinct_rounds = []
	for m in result:
		if !distinct_rounds.has(m.Round):
			distinct_rounds.append(m.Round)
	TotalRounds = distinct_rounds.size()

	return result

func is_date_in_season(date) -> bool:
	if StartDate == null or EndDate == null:
		return false
	var d = date["year"] * 365 + date["month"] * 30 + date["day"]
	var s = StartDate["year"] * 365 + StartDate["month"] * 30 + StartDate["day"]
	var e = EndDate["year"] * 365 + EndDate["month"] * 30 + EndDate["day"]
	return d >= s and d <= e

func get_week_of_season(date) -> int:
	if StartDate == null:
		return 0
	var d = date["year"] * 365 + date["month"] * 30 + date["day"]
	var s = StartDate["year"] * 365 + StartDate["month"] * 30 + StartDate["day"]
	return maxi(0, (d - s) / 7)

func clone():
	var s = get_script().new(Id, CompetitionId, Year, TotalRounds, StartDate, EndDate)
	s.Phase = Phase
	s.CurrentRound = CurrentRound
	s.MatchIds = MatchIds.duplicate()
	s.ParticipatingClubIds = ParticipatingClubIds.duplicate()
	if StartDate != null:
		s.StartDate = StartDate.duplicate()
	if EndDate != null:
		s.EndDate = EndDate.duplicate()
	return s

func _to_string() -> String:
	return "[Season: id=%s, comp=%s, year=%d, phase=%d, round=%d/%d]" % [Id, CompetitionId, Year, Phase, CurrentRound, TotalRounds]
