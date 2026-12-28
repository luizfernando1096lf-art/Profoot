class_name LeagueEngine
extends RefCounted

var _LF = null
func _get_lf():
	if _LF == null:
		_LF = load("res://scripts/game/services/league_fixture.gd")
	return _LF

var _M = null
func _get_m():
	if _M == null:
		_M = load("res://scripts/game/entities/match.gd")
	return _M

var _SR = null
func _get_sr():
	if _SR == null:
		_SR = load("res://scripts/game/services/standings_row.gd")
	return _SR

func generate_fixture(competition_id: String, season_id: String, clubs: Array, season_start: Dictionary):
	var LF = _get_lf()
	var M = _get_m()

	var fixture = LF.new()
	fixture.competition_id = competition_id
	fixture.season_id = season_id

	var n = clubs.size()
	if n < 2:
		return fixture

	var is_odd = n % 2 != 0
	var team_count = n if not is_odd else n + 1
	var club_ids = []
	for c in clubs:
		club_ids.append(c.Id)
	if is_odd:
		club_ids.append("")

	var rounds = team_count - 1
	var half = team_count / 2

	for round_num in range(rounds):
		var round_matches = []
		for match_num in range(half):
			var home_idx = match_num
			var away_idx = team_count - 1 - match_num
			var home_id = club_ids[home_idx]
			var away_id = club_ids[away_idx]
			if home_id == "" or away_id == "":
				continue
			if round_num % 2 == 0:
				var mid = competition_id + "_" + season_id + "_t" + str(round_num) + "_m" + str(match_num)
				var mtch = M.new(mid, season_id, competition_id, round_num, home_id, away_id)
				round_matches.append(mtch)
			else:
				var mid = competition_id + "_" + season_id + "_t" + str(round_num) + "_m" + str(match_num)
				var mtch = M.new(mid, season_id, competition_id, round_num, away_id, home_id)
				round_matches.append(mtch)
		if round_matches.size() > 0:
			fixture.turno.append(round_matches)

		var last = club_ids[team_count - 1]
		for i in range(team_count - 1, 1, -1):
			club_ids[i] = club_ids[i - 1]
		club_ids[1] = last

	fixture.turno_round_count = fixture.turno.size()

	for round_idx in range(fixture.turno.size()):
		var returno_matches = []
		for mtch in fixture.turno[round_idx]:
			var rid = mtch.Id.replace("_t" + str(round_idx) + "_", "_r" + str(round_idx) + "_")
			var return_match = M.new(rid, season_id, competition_id, fixture.turno.size() + round_idx, mtch.AwayClubId, mtch.HomeClubId)
			returno_matches.append(return_match)
		fixture.returno.append(returno_matches)

	fixture.returno_round_count = fixture.returno.size()

	return fixture

func simulate_round(round_matches: Array, clubs_map: Dictionary, squads_map: Dictionary, match_engine, all_matches: Array, staff_bonuses: Dictionary = {}):
	for mtch in round_matches:
		if mtch.IsPlayed:
			continue
		var home_club = clubs_map.get(mtch.HomeClubId)
		var away_club = clubs_map.get(mtch.AwayClubId)
		if home_club == null or away_club == null:
			continue
		var home_squad = squads_map.get(mtch.HomeClubId, [])
		var away_squad = squads_map.get(mtch.AwayClubId, [])
		var sb_home = staff_bonuses.get(mtch.HomeClubId, 1.0)
		var sb_away = staff_bonuses.get(mtch.AwayClubId, 1.0)
		var detail = match_engine.simulate(home_club, away_club, home_squad, away_squad, "4-4-2", "4-4-2", sb_home, sb_away)
		var attendance = int(float(home_club.StadiumCapacity) * 0.75)
		mtch.ResultDetail = detail
		mtch.set_result(detail.home_score, detail.away_score, attendance)
		if not all_matches.has(mtch):
			all_matches.append(mtch)

func simulate_full_season(fixture, clubs_map: Dictionary, squads_map: Dictionary, match_engine, all_matches: Array):
	for round_matches in fixture.turno:
		simulate_round(round_matches, clubs_map, squads_map, match_engine, all_matches)
	for round_matches in fixture.returno:
		simulate_round(round_matches, clubs_map, squads_map, match_engine, all_matches)

func apply_match_to_club(mtch, club):
	var is_home = mtch.HomeClubId == club.Id
	var goals_for = mtch.HomeScore if is_home else mtch.AwayScore
	var goals_against = mtch.AwayScore if is_home else mtch.HomeScore
	club.GoalsFor += goals_for
	club.GoalsAgainst += goals_against
	if goals_for > goals_against:
		club.Points += 3
		club.Wins += 1
	elif goals_for < goals_against:
		club.Losses += 1
	else:
		club.Points += 1
		club.Draws += 1

func reset_club_stats(clubs: Array):
	for c in clubs:
		c.Points = 0
		c.GoalsFor = 0
		c.GoalsAgainst = 0
		c.Wins = 0
		c.Draws = 0
		c.Losses = 0
		c.LeaguePosition = 0

func build_standings(clubs: Array, matches: Array) -> Array:
	var SR = _get_sr()
	var rows = []
	var club_map = {}
	for c in clubs:
		var row = SR.new(c.Id, c.Name)
		club_map[c.Id] = row
		rows.append(row)
	var turno_threshold = clubs.size() - 1
	for mtch in matches:
		if not mtch.IsPlayed:
			continue
		var home_row = club_map.get(mtch.HomeClubId)
		var away_row = club_map.get(mtch.AwayClubId)
		if home_row == null or away_row == null:
			continue
		home_row.played += 1
		away_row.played += 1
		home_row.goals_for += mtch.HomeScore
		home_row.goals_against += mtch.AwayScore
		away_row.goals_for += mtch.AwayScore
		away_row.goals_against += mtch.HomeScore
		if mtch.Round < turno_threshold:
			home_row.turno_points += 3 if mtch.HomeScore > mtch.AwayScore else (1 if mtch.HomeScore == mtch.AwayScore else 0)
			away_row.turno_points += 3 if mtch.AwayScore > mtch.HomeScore else (1 if mtch.HomeScore == mtch.AwayScore else 0)
		else:
			home_row.returno_points += 3 if mtch.HomeScore > mtch.AwayScore else (1 if mtch.HomeScore == mtch.AwayScore else 0)
			away_row.returno_points += 3 if mtch.AwayScore > mtch.HomeScore else (1 if mtch.HomeScore == mtch.AwayScore else 0)
		if mtch.HomeScore > mtch.AwayScore:
			home_row.wins += 1
			home_row.points += 3
			away_row.losses += 1
			home_row.add_result(true, false)
			away_row.add_result(false, false)
		elif mtch.AwayScore > mtch.HomeScore:
			away_row.wins += 1
			away_row.points += 3
			home_row.losses += 1
			home_row.add_result(false, false)
			away_row.add_result(true, false)
		else:
			home_row.draws += 1
			away_row.draws += 1
			home_row.points += 1
			away_row.points += 1
			home_row.add_result(false, true)
			away_row.add_result(false, true)
	return sort_standings(rows)

func build_standings_from_clubs(clubs: Array, all_matches: Array) -> Array:
	var SR = _get_sr()
	var rows = []
	for c in clubs:
		var row = SR.new(c.Id, c.Name)
		row.points = c.Points
		row.played = c.Wins + c.Draws + c.Losses
		row.wins = c.Wins
		row.draws = c.Draws
		row.losses = c.Losses
		row.goals_for = c.GoalsFor
		row.goals_against = c.GoalsAgainst
		rows.append(row)
	return sort_standings(rows)

func sort_standings(rows: Array) -> Array:
	rows.sort_custom(func(a, b):
		if a.points != b.points:
			return a.points > b.points
		var a_gd = a.goal_difference()
		var b_gd = b.goal_difference()
		if a_gd != b_gd:
			return a_gd > b_gd
		if a.goals_for != b.goals_for:
			return a.goals_for > b.goals_for
		return a.club_name < b.club_name
	)
	for i in range(rows.size()):
		rows[i].position = i + 1
	return rows

func sort_clubs_by_standings(clubs: Array) -> Array:
	var sorted = clubs.duplicate()
	sorted.sort_custom(func(a, b):
		if a.Points != b.Points:
			return a.Points > b.Points
		var a_gd = a.GoalsFor - a.GoalsAgainst
		var b_gd = b.GoalsFor - b.GoalsAgainst
		if a_gd != b_gd:
			return a_gd > b_gd
		if a.GoalsFor != b.GoalsFor:
			return a.GoalsFor > b.GoalsFor
		return a.Name < b.Name
	)
	for i in range(sorted.size()):
		sorted[i].LeaguePosition = i + 1
	return sorted

func get_club_matches(club_id: String, all_matches: Array) -> Array:
	var result = []
	for m in all_matches:
		if m.HomeClubId == club_id or m.AwayClubId == club_id:
			result.append(m)
	return result

func build_turno_standings(clubs: Array, matches: Array) -> Array:
	var n = clubs.size()
	var turno_matches = []
	for m in matches:
		if m.IsPlayed and m.Round < n - 1:
			turno_matches.append(m)
	return build_standings(clubs, turno_matches)

func build_returno_standings(clubs: Array, matches: Array) -> Array:
	var n = clubs.size()
	var returno_matches = []
	for m in matches:
		if m.IsPlayed and m.Round >= n - 1:
			returno_matches.append(m)
	return build_standings(clubs, returno_matches)

func format_standings_table(rows: Array) -> String:
	var result = ""
	result += "Pos | Clube                     | P   | J   | V   | E   | D   | GP  | GC  | SG  | %    | F\n"
	result += "----+---------------------------+-----+-----+-----+-----+-----+-----+-----+-----+------+---\n"
	for row in rows:
		var pct = 0.0
		if row.played > 0:
			pct = float(row.points) / (float(row.played) * 3.0) * 100.0
		result += str(row.position).rpad(3) + " | "
		result += row.club_name.rpad(25) + " | "
		result += str(row.points).rpad(3) + " | "
		result += str(row.played).rpad(3) + " | "
		result += str(row.wins).rpad(3) + " | "
		result += str(row.draws).rpad(3) + " | "
		result += str(row.losses).rpad(3) + " | "
		result += str(row.goals_for).rpad(3) + " | "
		result += str(row.goals_against).rpad(3) + " | "
		result += str(row.goal_difference()).rpad(3) + " | "
		result += str(snapped(pct, 0.1)).rpad(4) + " | "
		result += row.form_string + "\n"
	return result
