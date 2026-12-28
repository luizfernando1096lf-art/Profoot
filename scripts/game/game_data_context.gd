class_name GameDataContext
extends RefCounted

var clubs: Array = []
var players: Array = []
var leagues: Array = []
var competitions: Array = []
var seasons: Array = []
var matches: Array = []
var transfers: Array = []
var contracts: Array = []
var finances: Array = []
var staff_members: Array = []
var world_history: Array = []
var hall_of_fame: Array = []
var global_events: Array = []
var promises: Array = []
var champion_history: Array = []
var cup_groups_data: Array = []
var cup_state: Dictionary = {}

func _init():
	clear()

func clear():
	clubs = []
	players = []
	leagues = []
	competitions = []
	seasons = []
	matches = []
	transfers = []
	contracts = []
	finances = []
	staff_members = []
	world_history = []
	hall_of_fame = []
	global_events = []
	promises = []
	champion_history = []
	cup_groups_data = []
	cup_state = {}

func get_player(id: String):
	for p in players:
		if p.Id == id:
			return p
	return null

func get_club(id: String):
	for c in clubs:
		if c.Id == id:
			return c
	return null

func get_league(id: String):
	for l in leagues:
		if l.Id == id:
			return l
	return null

func get_season(id: String):
	for s in seasons:
		if s.Id == id:
			return s
	return null

func get_match(id: String):
	for m in matches:
		if m.Id == id:
			return m
	return null

func get_competition(id: String):
	for c in competitions:
		if c.Id == id:
			return c
	return null

func get_contract(id: String):
	for c in contracts:
		if c.id == id:
			return c
	return null

func get_transfer(id: String):
	for t in transfers:
		if t.Id == id:
			return t
	return null

func add_player(player):
	players.append(player)

func add_club(club):
	clubs.append(club)

func add_league(league):
	leagues.append(league)

func add_competition(competition):
	competitions.append(competition)

func add_season(season):
	seasons.append(season)

func add_match(match):
	matches.append(match)

func add_transfer(transfer):
	transfers.append(transfer)

func add_contract(contract):
	contracts.append(contract)

func add_finance(record):
	finances.append(record)

func get_club_youth_players(club_id: String) -> Array:
	var result = []
	var club = get_club(club_id)
	if club == null:
		return result
	for pid in club.YouthPlayerIds:
		var p = get_player(pid)
		if p != null:
			result.append(p)
	return result

func get_club_players(club_id: String) -> Array:
	var result = []
	for p in players:
		if p.ClubId == club_id:
			result.append(p)
	return result

func get_club_matches(club_id: String) -> Array:
	var result = []
	for m in matches:
		if m.HomeClubId == club_id or m.AwayClubId == club_id:
			result.append(m)
	return result

func get_club_transfers(club_id: String) -> Array:
	var result = []
	for t in transfers:
		if t.FromClubId == club_id or t.ToClubId == club_id:
			result.append(t)
	return result
