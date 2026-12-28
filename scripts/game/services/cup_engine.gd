class_name CupEngine
extends RefCounted

const GROUP_COUNT = 15
const TEAMS_PER_GROUP = 4
const GROUP_ROUNDS = 3

func generate_groups(tier0_clubs: Array, tier1_clubs: Array, tier2_clubs: Array) -> Array:
	# Sorteio por potes: cada grupo recebe um clube de cada divisao e os
	# excedentes sao intercalados entre os potes, evitando grupos formados
	# apenas por clubes da mesma serie.
	var tiers = [tier0_clubs.duplicate(), tier1_clubs.duplicate(), tier2_clubs.duplicate()]
	for t in tiers:
		t.shuffle()

	var groups = []
	for i in range(GROUP_COUNT):
		groups.append([])

	# 1) Um clube de cada pote por grupo.
	for clubs in tiers:
		for gi in range(mini(GROUP_COUNT, clubs.size())):
			groups[gi].append(clubs[gi])

	# 2) Excedentes: intercala os potes e distribui um por grupo.
	var extras = []
	var max_extra = 0
	for clubs in tiers:
		max_extra = maxi(max_extra, clubs.size() - GROUP_COUNT)
	for round_i in range(max_extra):
		for clubs in tiers:
			var idx = GROUP_COUNT + round_i
			if idx >= 0 and idx < clubs.size():
				extras.append(clubs[idx])

	var gi = 0
	for club in extras:
		var placed = false
		for attempt in range(GROUP_COUNT):
			var target = (gi + attempt) % GROUP_COUNT
			if groups[target].size() < TEAMS_PER_GROUP:
				groups[target].append(club)
				gi = (target + 1) % GROUP_COUNT
				placed = true
				break
		if not placed:
			break

	return groups

func generate_group_matches(season_id: String, comp_id: String, groups: Array) -> Array:
	var all_matches = []
	for gi in range(groups.size()):
		var g = groups[gi]
		if g.size() < TEAMS_PER_GROUP:
			continue

		var pairings = [
			[0, 1, 2, 3],
			[0, 2, 1, 3],
			[0, 3, 1, 2]
		]

		for r in range(GROUP_ROUNDS):
			var p = pairings[r]
			var mid1 = season_id + "_g" + str(gi) + "_r" + str(r) + "_m0"
			var m1 = _make_match(mid1, season_id, comp_id, r, g[p[0]].Id, g[p[1]].Id)
			all_matches.append(m1)

			var mid2 = season_id + "_g" + str(gi) + "_r" + str(r) + "_m1"
			var m2 = _make_match(mid2, season_id, comp_id, r, g[p[2]].Id, g[p[3]].Id)
			all_matches.append(m2)

	return all_matches

func total_rounds() -> int:
	return GROUP_ROUNDS + 4

func compute_group_standings(groups: Array, all_matches: Array, season_id: String) -> Array:
	var result = []
	for gi in range(groups.size()):
		var g = groups[gi]
		var standings = {}
		for c in g:
			standings[c.Id] = {"club_id": c.Id, "club_name": c.Name, "points": 0, "played": 0, "wins": 0, "draws": 0, "losses": 0, "goals_for": 0, "goals_against": 0}

		for m in all_matches:
			if m.SeasonId != season_id or m.IsPlayed == false:
				continue
			# A tabela de grupos considera apenas a fase de grupos; jogos do
			# mata-mata nao podem somar pontos no grupo.
			if m.Round >= GROUP_ROUNDS:
				continue
			if not standings.has(m.HomeClubId) or not standings.has(m.AwayClubId):
				continue

			var home = standings[m.HomeClubId]
			var away = standings[m.AwayClubId]
			home.played += 1
			away.played += 1
			home.goals_for += m.HomeScore
			home.goals_against += m.AwayScore
			away.goals_for += m.AwayScore
			away.goals_against += m.HomeScore

			if m.HomeScore > m.AwayScore:
				home.points += 3
				home.wins += 1
				away.losses += 1
			elif m.AwayScore > m.HomeScore:
				away.points += 3
				away.wins += 1
				home.losses += 1
			else:
				home.points += 1
				away.points += 1
				home.draws += 1
				away.draws += 1

		var rows = []
		for cid in standings:
			rows.append(standings[cid])

		rows.sort_custom(func(a, b):
			if a.points != b.points: return a.points > b.points
			var gd_a = a.goals_for - a.goals_against
			var gd_b = b.goals_for - b.goals_against
			if gd_a != gd_b: return gd_a > gd_b
			if a.goals_for != b.goals_for: return a.goals_for > b.goals_for
			return a.club_name < b.club_name
		)

		result.append({"group_index": gi, "standings": rows})

	return result

func get_qualified_for_knockout(groups: Array, all_matches: Array, season_id: String) -> Array:
	# Formato: 15 vencedores de grupo + o melhor segundo colocado = 16 times.
	# O mata-mata comeca nas oitavas de final (8 jogos).
	var group_data = compute_group_standings(groups, all_matches, season_id)

	var all_qualified = []
	var all_runners_up = []

	for gd in group_data:
		var rows = gd.standings
		if rows.size() >= 2:
			all_qualified.append({"club_id": rows[0].club_id, "club_name": rows[0].club_name, "group": gd.group_index, "rank": 1, "points": rows[0].points, "gd": rows[0].goals_for - rows[0].goals_against, "gf": rows[0].goals_for})
			all_runners_up.append({"club_id": rows[1].club_id, "club_name": rows[1].club_name, "group": gd.group_index, "rank": 2, "points": rows[1].points, "gd": rows[1].goals_for - rows[1].goals_against, "gf": rows[1].goals_for})

	all_runners_up.sort_custom(func(a, b):
		if a.points != b.points: return a.points > b.points
		if a.gd != b.gd: return a.gd > b.gd
		if a.gf != b.gf: return a.gf > b.gf
		return a.club_name < b.club_name
	)

	var best_runner_up = all_runners_up[0] if all_runners_up.size() > 0 else null
	if best_runner_up != null:
		all_qualified.append(best_runner_up)

	all_qualified.sort_custom(func(a, b):
		if a.points != b.points: return a.points > b.points
		if a.gd != b.gd: return a.gd > b.gd
		if a.gf != b.gf: return a.gf > b.gf
		return a.club_name < b.club_name
	)

	for i in range(all_qualified.size()):
		all_qualified[i].seed = i

	return all_qualified

func generate_knockout_round(season_id: String, comp_id: String, round: int, qualified_teams: Array, prev_round_matches: Array) -> Array:
	var ko_round = round - GROUP_ROUNDS
	var match_count = _get_match_count_for_round(round)

	if ko_round == 0:
		return _generate_r16(season_id, comp_id, round, qualified_teams)
	else:
		return _generate_later_ko_round(season_id, comp_id, round, match_count, prev_round_matches)

func _generate_r16(season_id: String, comp_id: String, round: int, qualified: Array) -> Array:
	var matches = []
	var match_count = 8
	for i in range(match_count):
		var home_idx = i
		var away_idx = qualified.size() - 1 - i
		if home_idx >= qualified.size() or away_idx >= qualified.size():
			continue
		var mid = season_id + "_ko_r" + str(round) + "_m" + str(i)
		var m = _make_match(mid, season_id, comp_id, round, qualified[home_idx].club_id, qualified[away_idx].club_id)
		matches.append(m)
	return matches

func _generate_later_ko_round(season_id: String, comp_id: String, round: int, match_count: int, prev_round_matches: Array) -> Array:
	var matches = []
	for i in range(match_count):
		var home_idx = i * 2
		var away_idx = i * 2 + 1
		var home_id = ""
		var away_id = ""
		if home_idx < prev_round_matches.size():
			home_id = prev_round_matches[home_idx].winner_club_id()
		if away_idx < prev_round_matches.size():
			away_id = prev_round_matches[away_idx].winner_club_id()
		# Nunca cria confrontos com clubes ficticios ("bye"): se um
		# vencedor nao foi definido, a partida nao pode ser gerada.
		if home_id == "" or away_id == "":
			continue
		var mid = season_id + "_ko_r" + str(round) + "_m" + str(i)
		var m = _make_match(mid, season_id, comp_id, round, home_id, away_id)
		matches.append(m)
	return matches

func _get_match_count_for_round(round: int) -> int:
	var ko_round = round - GROUP_ROUNDS
	match ko_round:
		0: return 8
		1: return 4
		2: return 2
		3: return 1
		_: return 0

func _make_match(id: String, season_id: String, comp_id: String, round: int, home: String, away: String):
	var M = load("res://scripts/game/entities/match.gd")
	return M.new(id, season_id, comp_id, round, home, away)
