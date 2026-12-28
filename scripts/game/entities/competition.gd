class_name Competition
extends RefCounted

const GameEnums = preload("res://scripts/game/enums.gd")

var Id: String
var Name: String
var Country: String
var Tier: int
var Format: int
var PointsForWin: int = 3
var PointsForDraw: int = 1
var PromotionSpots: int = 0
var RelegationSpots: int = 0
var PlayoffSpots: int = 0
var ClubIds: Array = []
var SeasonIds: Array = []
var MatchesPerFixture: int = 1
var HasReturnFixtures: bool = false
var MaxForeignPlayers: int = 99
var MaxSquadSize: int = 99
var MinPlayersInSquad: int = 11
var CurrentSeasonId: String = ""

func _init(id: String, name: String, country: String, tier: int, format: int):
	assert(id != "", "Competition id must be non-empty")
	assert(name != "", "Competition name must be non-empty")
	assert(tier >= 1, "Tier must be at least 1")
	Id = id
	Name = name
	Country = country
	Tier = tier
	Format = format

func display_name() -> String:
	return Name

func total_rounds() -> int:
	var n = ClubIds.size()
	if n < 2:
		return 0
	match Format:
		GameEnums.CompetitionFormat.League:
			if HasReturnFixtures:
				return (n - 1) * 2
			return n - 1
		GameEnums.CompetitionFormat.Cup:
			return int(ceil(log(n) / log(2.0)))
		GameEnums.CompetitionFormat.GroupStageKnockout:
			return 6 + int(ceil(log(n / 2.0) / log(2.0)))
		GameEnums.CompetitionFormat.LeagueWithPlayoffs:
			var league_rounds = (n - 1) * 2
			return league_rounds + 3
	return 0

func is_valid_participant_count() -> bool:
	var n = ClubIds.size()
	match Format:
		GameEnums.CompetitionFormat.League:
			return n >= 2
		GameEnums.CompetitionFormat.Cup:
			return n >= 2
		GameEnums.CompetitionFormat.GroupStageKnockout:
			return n >= 4 and n % 4 == 0
		GameEnums.CompetitionFormat.LeagueWithPlayoffs:
			return n >= 4
	return false

func add_club(club_id: String):
	if !ClubIds.has(club_id):
		ClubIds.append(club_id)

func remove_club(club_id: String):
	ClubIds.erase(club_id)

func add_season(season_id: String):
	if !SeasonIds.has(season_id):
		SeasonIds.append(season_id)

func get_promotion_slots() -> int:
	return PromotionSpots

func get_relegation_slots() -> int:
	return RelegationSpots

func sort_standings(clubs: Array) -> Array:
	var sorted = clubs.duplicate()
	sorted.sort_custom(func(a, b):
		var ca = a
		var cb = b
		if ca.Points != cb.Points:
			return ca.Points > cb.Points
		var gd_a = ca.goal_difference()
		var gd_b = cb.goal_difference()
		if gd_a != gd_b:
			return gd_a > gd_b
		if ca.GoalsFor != cb.GoalsFor:
			return ca.GoalsFor > cb.GoalsFor
		return ca.Name < cb.Name
	)
	return sorted

func clone():
	var c = get_script().new(Id, Name, Country, Tier, Format)
	c.PointsForWin = PointsForWin
	c.PointsForDraw = PointsForDraw
	c.PromotionSpots = PromotionSpots
	c.RelegationSpots = RelegationSpots
	c.PlayoffSpots = PlayoffSpots
	c.ClubIds = ClubIds.duplicate()
	c.SeasonIds = SeasonIds.duplicate()
	c.MatchesPerFixture = MatchesPerFixture
	c.HasReturnFixtures = HasReturnFixtures
	c.MaxForeignPlayers = MaxForeignPlayers
	c.MaxSquadSize = MaxSquadSize
	c.MinPlayersInSquad = MinPlayersInSquad
	c.CurrentSeasonId = CurrentSeasonId
	return c

func _to_string() -> String:
	return "[Competition: id=%s, name=%s, tier=%d, format=%d]" % [Id, Name, Tier, Format]
