class_name NewGameManager
extends RefCounted

var _NameDB = null
func _get_name_db():
	if _NameDB == null:
		_NameDB = load("res://scripts/game/services/player_name_database.gd")
	return _NameDB

var NAT_MAP = {
	"ARG": "Argentina", "URU": "Uruguay", "PAR": "Paraguay", "COL": "Colombia",
	"CHI": "Chile", "ECU": "Ecuador", "PER": "Peru", "VEN": "Venezuela", "BOL": "Bolivia",
	"POR": "Portugal", "ESP": "Spain", "ITA": "Italy", "FRA": "France", "GER": "Germany", "NED": "Netherlands"
}

func _rename_for_nationality(p, nat_code: String):
	var full_name = NAT_MAP.get(nat_code, "")
	if full_name == "":
		return
	var NameDB = _get_name_db()
	if NameDB.names.has(full_name):
		var data = NameDB.names[full_name]
		var first = data["first_names"][randi() % data["first_names"].size()]
		var last = data["last_names"][randi() % data["last_names"].size()]
		p.Name = first + " " + last

func create_game_world():
	var ctx = GameManager.context
	ctx.clear()
	randomize()
	var comps = _create_competitions_and_leagues(ctx)
	var generator = PlayerGenerator.new()
	for comp in comps:
		var division = _get_division_index(comp.Name)
		var club_datas = BrazilianClubs.get_club_data(division)
		var quality = _get_quality_for_division(division)
		var league = _find_league(ctx, comp.Name)
		for data in club_datas:
			var club = _create_club(data, comp, league)
			ctx.add_club(club)
			_generate_squad(generator, club, quality, ctx, division)
		_create_season(ctx, comp)
	_generate_free_agents(generator, ctx)
	GameManager.ensure_all_club_staff(false)
	return comps

func _find_league(ctx: GameDataContext, comp_name: String) -> League:
	for l in ctx.leagues:
		if l.Name == comp_name:
			return l
	return null

func _create_competitions_and_leagues(ctx: GameDataContext) -> Array:
	var comps = []
	for i in range(3):
		var name = BrazilianClubs.get_league_name(i)
		var tier = BrazilianClubs.get_league_tier(i)
		var league = League.new("league_brazil_tier_" + str(tier), name, "Brazil", tier, 0, 0)
		league.PromotionSpots = 4 if i > 0 else 0
		league.RelegationSpots = 4 if i < 2 else 0
		ctx.leagues.append(league)
		var comp = Competition.new("brazil_tier_" + str(tier), name, "Brazil", tier, 0)
		comp.PromotionSpots = 4 if i > 0 else 0
		comp.RelegationSpots = 4 if i < 2 else 0
		comp.HasReturnFixtures = true
		ctx.competitions.append(comp)
		comps.append(comp)
	return comps

func _create_club(data: Dictionary, comp: Competition, league: League) -> Club:
	var club_id = comp.Name + "_" + data["short"]
	var club = Club.new(club_id, data["name"], data["short"], data["reputation"], data["capacity"])
	club.PrimaryColor = data["primary"]
	club.SecondaryColor = data["secondary"]
	club.Country = "Brazil"
	club.LeagueId = league.Id if league != null else ""
	club.StadiumName = data["name"] + " Stadium"
	comp.add_club(club_id)
	if league != null:
		league.ClubIds.append(club_id)
	return club

var FOREIGN_NATIONALITIES = ["ARG", "URU", "PAR", "COL", "CHI", "ECU", "PER", "VEN", "BOL", "POR", "ESP", "ITA", "FRA", "GER", "NED"]

func _random_nationality(force_foreign: bool = false) -> String:
	if force_foreign:
		return FOREIGN_NATIONALITIES[randi() % FOREIGN_NATIONALITIES.size()]
	if randf() < 0.15:
		return FOREIGN_NATIONALITIES[randi() % FOREIGN_NATIONALITIES.size()]
	return "Brazil"

func _generate_squad(generator: PlayerGenerator, club: Club, quality_base: float, ctx: GameDataContext, division: int = -1):
	var players_from_db = _try_generate_real_players(club, division, ctx)
	var existing = players_from_db.size()
	var target = maxi(22, existing + 2)
	var profile = GenerationProfile.new()
	profile.quality_level = quality_base + (randf() - 0.5) * 0.15
	profile.club_id = club.Id
	profile.nationality = "Brazil"
	var remaining = target - existing
	if remaining > 0:
		var squad = generator.generate_squad(profile, remaining)
		for p in squad:
			var nat = _random_nationality()
			p.Nationality = nat
			if nat != "Brazil":
				_rename_for_nationality(p, nat)
			p.ClubId = club.Id
			p.Wage = p.Wage * (0.5 + club.Reputation / 200.0)
			p.ContractEnd = {"year": 2027 + randi() % 3, "month": 12, "day": 31}
			ctx.add_player(p)
			club.add_player(p.Id)
	club.Budget = club.Reputation * 50000.0 + randf() * 500000.0
	club.Balance = club.Budget * 3.0
	var base_pos = int(round((100.0 - float(club.Reputation)) * 0.4 + 1.0))
	club.PreviousSeasonPosition = clampi(base_pos + randi() % 3 - 1, 1, 20)
	_generate_youth(generator, club, quality_base, ctx)

func _try_generate_real_players(club: Club, division: int, ctx: GameDataContext) -> Array:
	if division != 0:
		return []
	var RealDB = load("res://scripts/game/services/real_player_database.gd")
	var data = RealDB.get_club_players(club.ShortName)
	if data.is_empty():
		return []
	var players = []
	var PlayerClass = load("res://scripts/game/entities/player.gd")
	for entry in data:
		var name = entry[0]
		var age = entry[1]
		var pos = entry[2]
		var nat = entry[3]
		var pace = clampi(entry[4] * 5, 1, 99)
		var shoot = clampi(entry[5] * 5, 1, 99)
		var pass_ = clampi(entry[6] * 5, 1, 99)
		var drib = clampi(entry[7] * 5, 1, 99)
		var def_ = clampi(entry[8] * 5, 1, 99)
		var phys = clampi(entry[9] * 5, 1, 99)
		var pot = clampi(entry[10], 1, 99)
		var pid = club.Id + "_" + name.replace(" ", "_")
		var p = PlayerClass.new(pid, name, age, pos, pace, shoot, pass_, drib, def_, phys, pot)
		p.Nationality = nat
		p.ClubId = club.Id
		var ovr = p.overall()
		p.Wage = round(ovr * 500.0 * (0.5 + club.Reputation / 200.0) / 100.0) * 100.0
		p.Morale = 65
		p.Form = 60 + randi() % 20
		p.Condition = 85 + randi() % 15
		p.IsStar = ovr >= 62
		p.ContractEnd = {"year": 2027 + randi() % 3, "month": 12, "day": 31}
		ctx.add_player(p)
		club.add_player(p.Id)
		players.append(p)
	return players

func _generate_youth(generator: PlayerGenerator, club: Club, quality_base: float, ctx: GameDataContext):
	var youth_profile = GenerationProfile.new()
	# Jovens da base partem de um nivel proporcional ao clube, nao de overall ~8.
	youth_profile.quality_level = clampf(quality_base * 0.7, 0.05, 0.9)
	youth_profile.club_id = club.Id
	youth_profile.nationality = "Brazil"
	youth_profile.min_age = 15
	youth_profile.max_age = 19
	var young = generator.generate_squad(youth_profile, 6 + randi() % 5)
	for p in young:
		p.Nationality = "Brazil"
		p.ClubId = club.Id
		p.Wage = 100.0 + randi() % 200
		p.ContractEnd = {"year": 2027 + randi() % 3, "month": 12, "day": 31}
		p.ContractId = "youth_" + p.Id
		p.Morale = 70
		p.Form = 60
		ctx.add_player(p)
		club.YouthPlayerIds.append(p.Id)

func _generate_free_agents(generator: PlayerGenerator, ctx: GameDataContext):
	var profile = GenerationProfile.new()
	profile.quality_level = 0.55 + randf() * 0.3
	profile.nationality = "Brazil"
	profile.min_age = 20
	profile.max_age = 34
	var count = 30 + randi() % 30
	var free_players = generator.generate_squad(profile, count)
	for p in free_players:
		var nat = _random_nationality(true)
		p.Nationality = nat
		_rename_for_nationality(p, nat)
		p.ClubId = ""
		p.Wage = 500.0 + randi() % 5000
		p.ContractEnd = null
		p.ContractId = ""
		p.Morale = 30 + randi() % 40
		p.Form = 30 + randi() % 30
		ctx.add_player(p)

func _create_season(ctx: GameDataContext, comp: Competition):
	var start_date = {"year": 2026, "month": 4, "day": 13}
	var end_date = {"year": 2026, "month": 12, "day": 15}
	var club_ids = comp.ClubIds
	var n = club_ids.size()
	if n < 2:
		return
	var total_rounds = (n - 1) * 2
	var season = Season.new(comp.Id + "_2026", comp.Id, 2026, total_rounds, start_date, end_date)
	var clubs = []
	for cid in club_ids:
		var club = ctx.get_club(cid)
		if club != null:
			clubs.append(club)
			season.add_club(cid)
	var engine = LeagueEngine.new()
	var fixture = engine.generate_fixture(comp.Id, season.Id, clubs, start_date)
	for match in fixture.all_matches():
		season.add_match(match.Id)
		ctx.add_match(match)
	season.start()
	ctx.add_season(season)
	comp.CurrentSeasonId = season.Id

func _get_division_index(comp_name: String) -> int:
	if "S\u00e9rie A" in comp_name: return 0
	if "S\u00e9rie B" in comp_name: return 1
	if "S\u00e9rie C" in comp_name: return 2
	return 0

func _get_quality_for_division(division: int) -> float:
	match division:
		0: return 0.85
		1: return 0.55
		2: return 0.30
		_: return 0.30
