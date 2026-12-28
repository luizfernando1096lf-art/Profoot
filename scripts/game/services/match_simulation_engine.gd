class_name MatchSimulationEngine
extends RefCounted

const BASE_GOAL_RATE = 1.6

var _Enums = null
func _get_enums():
	if _Enums == null:
		_Enums = load("res://scripts/game/enums.gd")
	return _Enums
const HOME_ADVANTAGE_MULTIPLIER = 1.10
const SEGMENTS = 30
const MINUTES_PER_SEGMENT = 3.0

static var minute_weights = [
	3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 5, 5, 4, 4, 4,
	5, 5, 5, 6, 6, 6, 6, 7, 7, 7, 7, 7, 8, 8, 8,
	9, 9, 9, 10, 10, 10, 11, 11, 11, 12, 12, 12, 12, 12, 15,
	15,
	6, 6, 7, 7, 7, 8, 8, 8, 9, 9, 9, 9, 10, 10, 10,
	10, 10, 11, 11, 11, 11, 12, 12, 12, 12, 12, 13, 13, 13, 13,
	14, 14, 14, 14, 14, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15,
	18, 18, 18, 18, 18, 18, 18, 18, 18
]

var _MRD = null
func _get_mrd():
	if _MRD == null:
		_MRD = load("res://scripts/game/services/match_result_detail.gd")
	return _MRD

var _MED = null
func _get_med():
	if _MED == null:
		_MED = load("res://scripts/game/services/match_event_detail.gd")
	return _MED

var _MS = null
func _get_ms():
	if _MS == null:
		_MS = load("res://scripts/game/services/match_statistics.gd")
	return _MS

var _PP = null
func _get_pp():
	if _PP == null:
		_PP = load("res://scripts/game/services/player_performance.gd")
	return _PP

func simulate(home_club, away_club, home_players: Array, away_players: Array, home_formation: String = "4-4-2", away_formation: String = "4-4-2", staff_bonus_home: float = 1.0, staff_bonus_away: float = 1.0):
	var MRD = _get_mrd()
	var Med = _get_med()

	var result = MRD.new(home_club.Name, away_club.Name)
	result.home_club_id = home_club.Id
	result.away_club_id = away_club.Id
	result.home_formation = home_formation
	result.away_formation = away_formation

	var home_rep = home_club.Reputation if home_club != null else 50
	var away_rep = away_club.Reputation if away_club != null else 50
	var home_momentum = home_club.get_momentum() if home_club != null else 0.0
	var away_momentum = away_club.get_momentum() if away_club != null else 0.0

	var home_eval = _evaluate_squad(home_players, true, staff_bonus_home, home_rep, home_momentum)
	var away_eval = _evaluate_squad(away_players, false, staff_bonus_away, away_rep, away_momentum)

	var home_attack_power = home_eval["attack_rating"] * 0.55 + home_eval["midfield_rating"] * 0.35 + home_eval["defense_rating"] * 0.1
	var away_defense_power = away_eval["defense_rating"] * 0.55 + away_eval["midfield_rating"] * 0.35 + away_eval["goalkeeper_rating"] * 0.1
	var away_attack_power = away_eval["attack_rating"] * 0.55 + away_eval["midfield_rating"] * 0.35 + away_eval["defense_rating"] * 0.1
	var home_defense_power = home_eval["defense_rating"] * 0.55 + home_eval["midfield_rating"] * 0.35 + home_eval["goalkeeper_rating"] * 0.1

	var home_expected = BASE_GOAL_RATE * (home_attack_power / maxf(away_defense_power, 1.0)) * home_eval["condition_modifier"] * home_eval["morale_modifier"]
	home_expected *= _random_multiplier(home_rep, true)

	var away_expected = BASE_GOAL_RATE * (away_attack_power / maxf(home_defense_power, 1.0)) * away_eval["condition_modifier"] * away_eval["morale_modifier"]
	away_expected *= _random_multiplier(away_rep, false)

	var home_goals = _poisson(home_expected)
	var away_goals = _poisson(away_expected)

	result.home_score = home_goals
	result.away_score = away_goals

	var home_goal_data = _distribute_goals(home_goals, home_players, true)
	var away_goal_data = _distribute_goals(away_goals, away_players, false)

	var all_goal_data = []
	for g in home_goal_data:
		all_goal_data.append({"minute": g.minute, "player_id": g.player_id, "assistant_id": g.assistant_id, "club_id": home_club.Id, "is_home": true})
	for g in away_goal_data:
		all_goal_data.append({"minute": g.minute, "player_id": g.player_id, "assistant_id": g.assistant_id, "club_id": away_club.Id, "is_home": false})
	all_goal_data.sort_custom(func(a, b): return a.minute < b.minute)

	var running_home = 0
	var running_away = 0
	for gd in all_goal_data:
		if gd.is_home:
			running_home += 1
		else:
			running_away += 1
		var squad = home_players if gd.is_home else away_players
		var scorer_name = ""
		var assistant_name = ""
		for p in squad:
			if p.Id == gd.player_id:
				scorer_name = p.display_name()
				break
		if gd.assistant_id != null:
			for p in squad:
				if p.Id == gd.assistant_id:
					assistant_name = p.display_name()
					break
		var scoring_team = home_club if gd.is_home else away_club
		var conceding_team = away_club if gd.is_home else home_club
		var desc = _generate_goal_description(scoring_team, conceding_team, scorer_name, assistant_name if assistant_name != "" else "", gd.minute, running_home, running_away, gd.is_home)
		var event = Med.new(gd.minute, _get_enums().MatchEventType.Goal, gd.club_id, gd.player_id, desc)
		if gd.assistant_id != null:
			event.secondary_player_id = gd.assistant_id
		event.home_score_after = running_home
		event.away_score_after = running_away
		result.events.append(event)

	_generate_cards(result, home_players, away_players, home_club.Id, away_club.Id)
	_generate_injuries(result, home_players, away_players, home_club.Id, away_club.Id)
	_generate_substitutions(result, home_players, away_players, home_club.Id, away_club.Id)

	result.events.sort_custom(func(a, b):
		if a.minute != b.minute:
			return a.minute < b.minute
		return a.added_time < b.added_time
	)

	result.home_stats = _calculate_stats(home_club.Id, home_club.Name, home_eval["overall_rating"], away_eval["overall_rating"], home_goals, away_goals, result.get_events_by_club(home_club.Id))
	result.away_stats = _calculate_stats(away_club.Id, away_club.Name, away_eval["overall_rating"], home_eval["overall_rating"], away_goals, home_goals, result.get_events_by_club(away_club.Id))

	result.home_performances = _calculate_performances(home_players, result.events, home_club.Id)
	result.away_performances = _calculate_performances(away_players, result.events, away_club.Id)

	result.man_of_the_match = _determine_man_of_the_match(result.home_performances, result.away_performances)

	return result

func _random_multiplier(reputation: int, is_home: bool) -> float:
	var consistency = 0.6 + float(reputation) / 250.0
	consistency = clamp(consistency, 0.6, 0.95)
	var variance = 0.35 * (1.0 - consistency)
	var base = 1.0 - variance + randf() * variance * 2.0
	if is_home:
		var home_comfort = 0.02 + float(reputation) / 2000.0
		base += home_comfort
	return clamp(base, 0.75, 1.35)

func _evaluate_squad(players: Array, is_home: bool, staff_bonus: float = 1.0, reputation: int = 50, momentum: float = 0.0) -> Dictionary:
	var gk = []
	var def = []
	var mid = []
	var fwd = []
	var e = _get_enums()
	for p in players:
		if p.Position == e.PlayerPosition.Goalkeeper:
			gk.append(p)
		elif p.Position == e.PlayerPosition.Defender:
			def.append(p)
		elif p.Position == e.PlayerPosition.Midfielder:
			mid.append(p)
		elif p.Position == e.PlayerPosition.Forward:
			fwd.append(p)

	var gk_rating = _average_stat(gk, func(p): return p.overall() * (0.5 + 0.5 * p.Condition / 100.0))
	var def_rating = _average_stat(def, func(p): return p.overall() * (0.5 + 0.5 * p.Condition / 100.0))
	var mid_rating = _average_stat(mid, func(p): return p.overall() * (0.5 + 0.5 * p.Condition / 100.0))
	var fwd_rating = _average_stat(fwd, func(p): return p.overall() * (0.5 + 0.5 * p.Condition / 100.0))

	var avg_morale = _average_stat(players, func(p): return float(p.Morale))
	var avg_condition = _average_stat(players, func(p): return float(p.Condition))

	var morale_mod = 0.7 + (avg_morale / 100.0) * 0.6
	var condition_mod = 0.5 + (avg_condition / 100.0) * 0.5

	var home_boost = 1.0
	if is_home:
		home_boost = 1.0 + (HOME_ADVANTAGE_MULTIPLIER - 1.0) * (0.5 + float(reputation) / 200.0)

	var attack_rating = fwd_rating * home_boost
	var midfield_rating = mid_rating * home_boost
	var defense_rating = def_rating * home_boost
	var goalkeeper_rating = gk_rating * home_boost

	var reputation_mod = 0.92 + float(reputation) / 350.0
	var momentum_mod = 1.0 + momentum * 0.08

	staff_bonus = clamp(staff_bonus, 0.8, 1.3)
	var combined = staff_bonus * reputation_mod * momentum_mod
	attack_rating *= combined
	midfield_rating *= combined
	defense_rating *= combined
	goalkeeper_rating *= combined

	var overall = attack_rating * 0.35 + midfield_rating * 0.3 + defense_rating * 0.25 + goalkeeper_rating * 0.10

	return {
		"attack_rating": attack_rating,
		"midfield_rating": midfield_rating,
		"defense_rating": defense_rating,
		"goalkeeper_rating": goalkeeper_rating,
		"overall_rating": overall,
		"morale_modifier": morale_mod,
		"condition_modifier": condition_mod
	}

func _average_stat(players: Array, stat_getter: Callable) -> float:
	if players.size() == 0:
		return 25.0
	var total = 0.0
	for p in players:
		total += stat_getter.call(p)
	return total / float(players.size())

func _distribute_goals(goal_count: int, players: Array, is_home: bool) -> Array:
	var result = []
	if goal_count <= 0:
		return result

	var available = []
	for p in players:
		if p.Position == _get_enums().PlayerPosition.Forward or p.Position == _get_enums().PlayerPosition.Midfielder:
			available.append(p)
	if available.size() == 0:
		available = players.duplicate()

	var weights = []
	var total_weight = 0.0
	var e2 = _get_enums()
	for p in available:
		var w = 1.0
		if p.Position == e2.PlayerPosition.Forward:
			w = 3.0
		elif p.Position == e2.PlayerPosition.Midfielder:
			w = 1.5
		elif p.Position == e2.PlayerPosition.Defender:
			w = 0.5
		elif p.Position == e2.PlayerPosition.Goalkeeper:
			w = 0.1
		weights.append(w)
		total_weight += w

	for g in range(goal_count):
		var r = randf() * total_weight
		var cumulative = 0.0
		var selected = available[0]
		for j in range(available.size()):
			cumulative += weights[j]
			if r <= cumulative:
				selected = available[j]
				break

		var minute = _generate_goal_minute(is_home)

		var assistant_id = null
		if randf() < 0.65 and players.size() > 1:
			var potential = []
			for p in players:
				if p.Id != selected.Id and p.Position != _get_enums().PlayerPosition.Goalkeeper:
					potential.append(p)
			if potential.size() > 0:
				assistant_id = potential[randi() % potential.size()].Id

		result.append({
			"minute": minute,
			"player_id": selected.Id,
			"assistant_id": assistant_id
		})

	result.sort_custom(func(a, b): return a.minute < b.minute)
	return result

func _generate_goal_minute(is_home: bool) -> int:
	var total = 0
	for w in minute_weights:
		total += w
	var r = randi() % total
	var cumulative = 0
	for i in range(minute_weights.size()):
		cumulative += minute_weights[i]
		if r < cumulative:
			if i < 45:
				return i + 1
			elif i == 45:
				return 45 + (randi() % 3) + 1
			elif i <= 90:
				return i
			else:
				return 90 + (randi() % 5) + 1
	return 90

func _generate_goal_description(scoring_team, conceding_team, scorer_name: String, assistant_name: String, minute: int, home_score: int, away_score: int, is_home_goal: bool) -> String:
	var prefix = ""
	if minute <= 15:
		prefix = "Early goal! "
	elif minute >= 85 and minute <= 90:
		prefix = "Late goal! "
	elif minute > 90:
		prefix = "Stoppage time goal! "
	var suffix = " (" + str(minute) + "')"
	var score_str = str(home_score) + "-" + str(away_score)
	if assistant_name != "":
		return prefix + scorer_name + " scores for " + scoring_team.Name + ", assist by " + assistant_name + "! " + score_str + suffix
	return prefix + scorer_name + " scores for " + scoring_team.Name + "! " + score_str + suffix

func _generate_cards(result, home_players: Array, away_players: Array, home_club_id: String, away_club_id: String):
	var Med = _get_med()
	var teams = [
		{"players": home_players, "club_id": home_club_id},
		{"players": away_players, "club_id": away_club_id}
	]
	for td in teams:
		var avg_physical = _average_stat(td.players, func(p): return float(p.Physical))
		var avg_morale = _average_stat(td.players, func(p): return float(p.Morale))
		var avg_condition = _average_stat(td.players, func(p): return float(p.Condition))
		var aggression = (avg_physical * 0.4 + avg_morale * 0.3 + (100.0 - avg_condition) * 0.3) / 100.0
		var yellow_lambda = 1.5 + aggression * 2.0
		var yellow_count = _poisson(yellow_lambda)
		yellow_count = clampi(yellow_count, 0, 5)
		var booked = []
		var used = {}
		for c in range(yellow_count):
			if td.players.size() == 0:
				break
			var attempts = 0
			var p = td.players[randi() % td.players.size()]
			while used.has(p.Id) and attempts < 10:
				p = td.players[randi() % td.players.size()]
				attempts += 1
			if used.has(p.Id):
				continue
			used[p.Id] = true
			var minute = randi() % 90 + 1
			var event = Med.new(minute, _get_enums().MatchEventType.YellowCard, td.club_id, p.Id, "Yellow card for " + p.display_name())
			result.events.append(event)
			booked.append(p)
			if randf() < 0.25:
				var second_min = mini(minute + 1 + randi() % 10, 95)
				var second_event = Med.new(second_min, _get_enums().MatchEventType.SecondYellow, td.club_id, p.Id, "Second yellow card for " + p.display_name() + " - sent off!")
				result.events.append(second_event)
		if booked.size() > 0 and randf() < 0.08:
			var p = booked[randi() % booked.size()]
			var minute = randi() % 90 + 1
			var event = Med.new(minute, _get_enums().MatchEventType.RedCard, td.club_id, p.Id, "Straight red card for " + p.display_name() + "!")
			result.events.append(event)

func _generate_injuries(result, home_players: Array, away_players: Array, home_club_id: String, away_club_id: String):
	var Med = _get_med()
	var teams = [
		{"players": home_players, "club_id": home_club_id},
		{"players": away_players, "club_id": away_club_id}
	]
	for td in teams:
		var avg_condition = _average_stat(td.players, func(p): return float(p.Condition))
		var avg_physical = _average_stat(td.players, func(p): return float(p.Physical))
		var injury_prob = (100.0 - avg_condition) * 0.002 + (100.0 - avg_physical) * 0.001
		injury_prob = clamp(injury_prob, 0.0, 0.3)
		if randf() < injury_prob and td.players.size() > 0:
			var p = td.players[randi() % td.players.size()]
			var minute = randi() % 90 + 1
			var event = Med.new(minute, _get_enums().MatchEventType.Injury, td.club_id, p.Id, "Injury to " + p.display_name())
			result.events.append(event)

func _generate_substitutions(result, home_players: Array, away_players: Array, home_club_id: String, away_club_id: String):
	var Med = _get_med()
	var teams = [
		{"players": home_players, "club_id": home_club_id},
		{"players": away_players, "club_id": away_club_id}
	]
	for td in teams:
		var sorted_players = td.players.duplicate()
		sorted_players.sort_custom(func(a, b): return a.Condition < b.Condition)
		var sub_count = mini(3, sorted_players.size())
		for c in range(sub_count):
			var p = sorted_players[c]
			if p.Condition >= 70:
				continue
			var minute = 55 + randi() % 31
			var event = Med.new(minute, _get_enums().MatchEventType.Substitution, td.club_id, p.Id, "Substitution: " + p.display_name() + " replaced")
			result.events.append(event)

func _calculate_stats(club_id: String, club_name: String, self_strength: float, opponent_strength: float, goals_scored: int, goals_conceded: int, club_events: Array):
	var MS = _get_ms()
	var stats = MS.new(club_id, club_name)
	var strength_ratio = self_strength / maxf(self_strength + opponent_strength, 1.0)
	stats.possession = clampi(int(round(strength_ratio * 100.0)), 25, 75)
	stats.shots = clampi(int(round(float(goals_scored) * 4.0 + 5.0 + randf() * 5.0)), 0, 40)
	stats.shots_on_target = clampi(int(round(float(stats.shots) * (0.3 + randf() * 0.2))), 0, stats.shots)
	stats.fouls = clampi(int(round(8.0 + randf() * 7.0)), 0, 30)
	stats.corners = clampi(int(round(strength_ratio * 8.0 + randf() * 3.0)), 0, 20)
	stats.offsides = clampi(int(round(randf() * 4.0)), 0, 10)
	stats.saves = clampi(int(round(float(goals_conceded) * 2.0 + randf() * 3.0)), 0, 20)
	stats.free_kicks = clampi(int(round(10.0 + randf() * 8.0)), 0, 30)
	stats.throw_ins = clampi(int(round(15.0 + randf() * 10.0)), 0, 40)
	for e in club_events:
		if e.type == _get_enums().MatchEventType.YellowCard:
			stats.yellow_cards += 1
		elif e.type == _get_enums().MatchEventType.SecondYellow:
			# Segundo amarelo conta como amarelo e como expulsao.
			stats.yellow_cards += 1
			stats.red_cards += 1
		elif e.type == _get_enums().MatchEventType.RedCard:
			stats.red_cards += 1
	return stats

func _calculate_performances(players: Array, events: Array, club_id: String) -> Array:
	var PP = _get_pp()
	var result = []
	for p in players:
		var perf = PP.new()
		perf.player_id = p.Id
		perf.player_name = p.display_name()
		perf.position = p.Position
		perf.minutes_played = 90
		var base = float(p.overall()) / 10.0
		var morale_bonus = (float(p.Morale) - 50.0) / 50.0 * 0.5
		var form_bonus = (float(p.Form) - 50.0) / 50.0 * 0.3
		var condition_bonus = (float(p.Condition) - 70.0) / 30.0 * 0.2
		var random_factor = (randf() - 0.5) * 1.0
		var goals = 0
		var assists = 0
		var yc = 0
		var rc = 0
		for e in events:
			if e.club_id != club_id:
				continue
			if e.type == _get_enums().MatchEventType.Goal:
				if e.player_id == p.Id:
					goals += 1
				if e.secondary_player_id == p.Id:
					assists += 1
			if e.type == _get_enums().MatchEventType.YellowCard:
				if e.player_id == p.Id:
					yc += 1
			elif e.type == _get_enums().MatchEventType.SecondYellow:
				if e.player_id == p.Id:
					yc += 1
					rc += 1
			elif e.type == _get_enums().MatchEventType.RedCard:
				if e.player_id == p.Id:
					rc += 1
		var goal_bonus = float(goals) * 0.5
		var assist_bonus = float(assists) * 0.3
		var card_penalty = float(yc) * 0.2 + float(rc) * 0.5
		perf.rating = snapped(base + morale_bonus + form_bonus + condition_bonus + random_factor + goal_bonus + assist_bonus - card_penalty, 0.1)
		perf.rating = clamp(perf.rating, 1.0, 10.0)
		perf.goals = goals
		perf.assists = assists
		result.append(perf)
	return result

func _determine_man_of_the_match(home_performances: Array, away_performances: Array):
	var all = []
	all.append_array(home_performances)
	all.append_array(away_performances)
	all.sort_custom(func(a, b):
		if a.rating != b.rating:
			return a.rating > b.rating
		if a.goals != b.goals:
			return a.goals > b.goals
		return a.assists > b.assists
	)
	if all.size() > 0:
		all[0].is_man_of_the_match = true
		return all[0]
	return null

func _poisson(lambda: float) -> int:
	var L = exp(-lambda)
	var p = 1.0
	var k = 0
	while p > L:
		k += 1
		p *= randf()
	return k - 1
