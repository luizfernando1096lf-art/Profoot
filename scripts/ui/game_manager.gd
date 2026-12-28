extends Node

var context: GameDataContext
var player_club_id: String = ""
var current_season_id: String = ""
var current_league_id: String = ""
var current_competition_id: String = ""
var current_save_slot: int = -1
var current_save_name: String = ""
var messages: Array = []
var selected_starters: Array = []
var selected_formation: String = "4-4-2"

var cup_competition_id: String = ""
var cup_season_id: String = ""
var cup_groups: Array = []
var cup_group_qualified: Array = []
var is_cup_phase: bool = false
var _league_season_id: String = ""
var resign_mode: bool = false

const CUP_GROUP_ROUNDS = 3
# Economia: valor medio do ingresso e limite do extrato financeiro do clube
# do jogador (para o save nao crescer indefinidamente).
const TICKET_PRICE = 30.0
const FINANCE_LEDGER_LIMIT = 500
# Janela de transferencias: primeiras rodadas e meio da temporada da liga.
const TRANSFER_WINDOW_START_ROUNDS = 3
const TRANSFER_WINDOW_MID_HALF = 2
# Elenco-alvo dos clubes controlados pela IA (reposicao de elenco).
const AI_SQUAD_TARGET = 24

func _ready():
	context = GameDataContext.new()
	var w = get_window()
	w.borderless = false
	if w.mode == Window.MODE_FULLSCREEN or w.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
		w.mode = Window.MODE_WINDOWED

func is_game_active() -> bool:
	return player_club_id != "" and context != null

func get_player_club() -> Club:
	if context == null or player_club_id == "":
		return null
	return context.get_club(player_club_id)

func get_current_season() -> Season:
	if context == null or current_season_id == "":
		return null
	return context.get_season(current_season_id)

func get_current_competition() -> Competition:
	if context == null or current_competition_id == "":
		return null
	return context.get_competition(current_competition_id)

func get_league_standings() -> Array:
	return get_standings_for_league(current_league_id)

func get_standings_for_league(league_id: String) -> Array:
	if context == null or league_id == "":
		return []
	var league = context.get_league(league_id)
	if league == null:
		return []
	var league_clubs = []
	for cid in league.ClubIds:
		var club = context.get_club(cid)
		if club != null:
			league_clubs.append(club)
	var engine = LeagueEngine.new()
	var comp = null
	for c in context.competitions:
		if c.Tier == league.Tier:
			comp = c
			break
	if comp != null and comp.CurrentSeasonId != "":
		var comp_matches = []
		for m in context.matches:
			if m.CompetitionId == comp.Id and m.SeasonId == comp.CurrentSeasonId and m.IsPlayed:
				comp_matches.append(m)
		return engine.build_standings(league_clubs, comp_matches)
	return engine.build_standings_from_clubs(league_clubs, context.matches)

func get_club_squad(club_id: String) -> Array:
	if context == null:
		return []
	var all_players = context.get_club_players(club_id)
	var club = context.get_club(club_id)
	if club == null:
		return all_players
	var result = []
	for p in all_players:
		if club.YouthPlayerIds.has(p.Id):
			continue
		result.append(p)
	return result

func start_new_game(player_club: Club, competition: Competition, season: Season, save_slot: int = -1, save_name: String = "Nova Carreira"):
	player_club_id = player_club.Id
	current_competition_id = competition.Id
	current_season_id = season.Id
	current_league_id = player_club.LeagueId
	current_save_slot = save_slot
	current_save_name = save_name
	messages.clear()
	selected_starters.clear()
	selected_formation = "4-4-2"
	_setup_cup_for_new_game()

func switch_club(club_id: String):
	player_club_id = club_id
	var club = get_player_club()
	if club == null:
		return
	current_league_id = club.LeagueId
	selected_starters.clear()
	selected_formation = "4-4-2"
	var found = false
	for c in context.competitions:
		if c.ClubIds.has(club_id) and c.Format == GameEnums.CompetitionFormat.League:
			current_competition_id = c.Id
			if c.CurrentSeasonId != "":
				_league_season_id = c.CurrentSeasonId
				if not is_cup_phase:
					current_season_id = c.CurrentSeasonId
			found = true
			break
	if not found:
		for c in context.competitions:
			if c.ClubIds.has(club_id):
				current_competition_id = c.Id
				if c.CurrentSeasonId != "":
					if not is_cup_phase:
						current_season_id = c.CurrentSeasonId
				break
	if is_cup_phase and cup_season_id != "":
		current_season_id = cup_season_id
		var cup_comp = context.get_competition(cup_competition_id)
		if cup_comp != null:
			current_competition_id = cup_comp.Id

func resign():
	resign_mode = true

func add_message(text: String):
	messages.append({"text": text, "round": get_current_round()})

func clear_messages():
	messages.clear()

func get_player_next_match() -> Match:
	var round = get_current_round()
	var club = get_player_club()
	if club == null:
		return null
	for m in context.matches:
		if m.SeasonId == current_season_id and m.Round == round and !m.IsPlayed:
			if m.HomeClubId == club.Id or m.AwayClubId == club.Id:
				return m
	return null

func get_player_league_position() -> int:
	var rows = get_league_standings()
	for r in rows:
		if r.club_id == player_club_id:
			return r.position
	return 0

func get_player_standings_snippet(count: int = 5) -> Array:
	var rows = get_league_standings()
	var pos = get_player_league_position()
	var start_idx = maxi(0, pos - 1 - count / 2)
	var end_idx = mini(rows.size(), start_idx + count)
	var result = []
	for i in range(start_idx, end_idx):
		result.append(rows[i])
	return result

func get_weekly_wage_bill() -> float:
	var club = get_player_club()
	if club == null:
		return 0.0
	return _club_weekly_wages(club)

func _club_weekly_wages(club) -> float:
	var total = 0.0
	if club == null or context == null:
		return total
	for pid in club.PlayerIds:
		var p = context.get_player(pid)
		if p != null:
			total += p.Wage
	return total

func get_weekly_staff_wage_bill() -> float:
	var club = get_player_club()
	if club == null or context == null:
		return 0.0
	var total = 0.0
	for s in get_club_staff(club.Id):
		total += s.Wage
	return total

func _apply_round_finances(round_matches: Array, round: int):
	if context == null:
		return
	var season = get_current_season()
	var date = {"year": 2026, "month": 1, "day": 1}
	if season != null:
		if season.StartDate != null:
			date = season.StartDate.duplicate()
		else:
			date["year"] = season.Year
	var players_by_id = {}
	for p in context.players:
		players_by_id[p.Id] = p
	var staff_wages_by_club = {}
	for s in context.staff_members:
		if s == null:
			continue
		staff_wages_by_club[s.ClubId] = staff_wages_by_club.get(s.ClubId, 0.0) + s.Wage
	var sponsor_service = SponsorService.new()
	for club in context.clubs:
		if club == null:
			continue
		var wages = 0.0
		for pid in club.PlayerIds:
			var p = players_by_id.get(pid)
			if p != null:
				wages += p.Wage
		if wages > 0.0:
			club.Budget -= wages
			club.Balance -= wages
			if club.Id == player_club_id:
				_record_club_finance(club.Id, GameEnums.FinanceType.Wages, -wages, "Folha salarial da rodada", date)
		var staff_wages = float(staff_wages_by_club.get(club.Id, 0.0))
		if staff_wages > 0.0:
			club.Budget -= staff_wages
			club.Balance -= staff_wages
			if club.Id == player_club_id:
				_record_club_finance(club.Id, GameEnums.FinanceType.StaffSalary, -staff_wages, "Salarios da comissao tecnica", date)
		# Patrocinios sao pagos mensalmente (a cada 4 rodadas).
		var monthly = sponsor_service.get_sponsor_monthly_revenue(club)
		if monthly > 0.0 and round % 4 == 0:
			club.Budget += monthly
			club.Balance += monthly
			if club.Id == player_club_id:
				_record_club_finance(club.Id, GameEnums.FinanceType.Sponsorship, monthly, "Patrocinios do mes", date)
	for m in round_matches:
		if m == null or not m.IsPlayed or m.Attendance <= 0:
			continue
		var home = context.get_club(m.HomeClubId)
		if home == null:
			continue
		var revenue = float(m.Attendance) * TICKET_PRICE
		home.Budget += revenue
		home.Balance += revenue
		if home.Id == player_club_id:
			var away = context.get_club(m.AwayClubId)
			var opp = away.Name if away != null else "?"
			_record_club_finance(home.Id, GameEnums.FinanceType.TicketRevenue, revenue, "Bilheteria vs " + opp, date)

func _record_club_finance(club_id: String, finance_type: int, amount: float, description: String, date):
	if context == null:
		return
	var FinanceClass = load("res://scripts/game/entities/finance_record.gd")
	var record = FinanceClass.new(
		"fin_" + str(Time.get_ticks_usec()) + "_" + str(randi() % 100000),
		club_id,
		finance_type,
		amount,
		date,
		description
	)
	context.add_finance(record)
	while context.finances.size() > FINANCE_LEDGER_LIMIT:
		context.finances.pop_front()

func log_finance(finance_type: int, amount: float, description: String):
	var club = get_player_club()
	if club == null:
		return
	var season = get_current_season()
	var date = {"year": 2026, "month": 1, "day": 1}
	if season != null:
		date["year"] = season.Year
		if season.StartDate != null:
			date = season.StartDate.duplicate()
	_record_club_finance(club.Id, finance_type, amount, description, date)

func get_recent_finances(limit: int = 12) -> Array:
	var result = []
	if context == null or player_club_id == "":
		return result
	for i in range(context.finances.size() - 1, -1, -1):
		var rec = context.finances[i]
		if rec == null or rec.club_id != player_club_id:
			continue
		result.append(rec)
		if result.size() >= limit:
			break
	return result

func get_finance_type_name(finance_type: int) -> String:
	var names = [
		"Transferencia (entrada)", "Transferencia (saida)", "Salarios",
		"Premiacao", "Bilheteria", "Patrocinio", "Merchandising",
		"Estadio", "Comissao tecnica"
	]
	return names[finance_type] if finance_type >= 0 and finance_type < names.size() else "Outros"

func is_transfer_window_open() -> bool:
	var season = get_current_season()
	if season == null:
		return true
	var round = season.CurrentRound
	if is_cup_phase:
		return round < TRANSFER_WINDOW_START_ROUNDS
	if round < TRANSFER_WINDOW_START_ROUNDS:
		return true
	var total = season.TotalRounds
	if total <= 0:
		return true
	var mid = int(total / 2)
	return round >= mid - TRANSFER_WINDOW_MID_HALF and round <= mid + TRANSFER_WINDOW_MID_HALF

# ── Contratos ──────────────────────────────────────────────────────────────
# Saves antigos foram gerados sem contratos coerentes (todos expirados).
# Repara apenas os contratos ausentes/vencidos para a temporada atual, sem
# punir o jogador por dados legados.
func _repair_contract_dates():
	if context == null:
		return
	var season = get_current_season()
	if season == null:
		return
	var year = season.Year
	for p in context.players:
		if p.ClubId == "":
			continue
		if p.ContractEnd == null or int(p.ContractEnd.get("year", 0)) < year:
			p.ContractEnd = _auto_contract_end(year, p)
			if p.ContractId == "":
				p.ContractId = "legacy_" + p.Id

func _auto_contract_end(year: int, p) -> Dictionary:
	var extra = 1 + (abs(p.Id.hash()) % 3)
	return {"year": year + extra, "month": 12, "day": 31}

func _process_contract_expirations(ending_year: int):
	if context == null:
		return
	for club in context.clubs:
		if club == null:
			continue
		var expiring = []
		for pid in club.PlayerIds:
			var p = context.get_player(pid)
			if p == null:
				continue
			if p.ContractEnd == null:
				p.ContractEnd = _auto_contract_end(ending_year, p)
				continue
			if int(p.ContractEnd.get("year", 0)) <= ending_year:
				expiring.append(p)
		if expiring.size() == 0:
			continue
		var is_user = club.Id == player_club_id
		# So libera jogadores se o clube continuar com um elenco saudavel.
		# Caso contrario (ou clubes da IA), renova automaticamente.
		var can_release = is_user and (club.PlayerIds.size() - expiring.size()) >= TransferService.MIN_SQUAD_SIZE + 5
		if can_release:
			for p in expiring:
				club.remove_player(p.Id)
				p.ClubId = ""
				p.ContractId = ""
				p.ContractEnd = null
				selected_starters.erase(p)
				if context.contracts.size() > 0:
					for i in range(context.contracts.size() - 1, -1, -1):
						var c = context.contracts[i]
						if c != null and c.player_id == p.Id:
							context.contracts.remove_at(i)
							break
				add_message(p.display_name() + " deixou o clube: contrato encerrado.")
		else:
			for p in expiring:
				p.ContractEnd = _auto_contract_end(ending_year, p)
				p.Wage = maxf(500.0, round(p.Wage * 1.08 / 100.0) * 100.0)
				if is_user:
					add_message(p.display_name() + " renovou automaticamente ate " + str(p.ContractEnd["year"]) + ".")

func get_expiring_contracts() -> Array:
	var result = []
	var club = get_player_club()
	if club == null or context == null:
		return result
	var season = get_current_season()
	if season == null:
		return result
	for pid in club.PlayerIds:
		var p = context.get_player(pid)
		if p == null or p.ContractEnd == null:
			continue
		if int(p.ContractEnd.get("year", 0)) <= season.Year:
			result.append(p)
	return result

func get_injured_players() -> Array:
	var club = get_player_club()
	if club == null:
		return []
	var result = []
	for pid in club.PlayerIds:
		var p = context.get_player(pid)
		if p != null and p.Injury > 0:
			result.append(p)
	return result

func get_suspended_players() -> Array:
	var club = get_player_club()
	if club == null:
		return []
	var result = []
	for pid in club.PlayerIds:
		var p = context.get_player(pid)
		if p != null and p.RedCardsThisSeason > 0:
			result.append(p)
	return result

func apply_player_growth():
	for p in context.players:
		if p.ClubId == "":
			continue
		var is_youth = false
		for c in context.clubs:
			if c.YouthPlayerIds.has(p.Id):
				is_youth = true
				break
		if is_youth:
			continue
		p.age_one_year()
		p.rest()
		p.Condition = clampi(p.Condition + 10, 0, 100)
		if p.Injury > 0 and p.InjuryDaysRemaining > 0:
			p.InjuryDaysRemaining -= 7
			if p.InjuryDaysRemaining <= 0:
				p.Injury = 0
				p.InjuryDaysRemaining = 0

func _readiness(p) -> float:
	return float(p.overall()) * 0.5 + float(p.Form) * 0.2 + float(p.Morale) * 0.15 + float(p.Condition) * 0.15

func _select_ai_best_xi(club_id: String) -> Array:
	var all_players = get_club_squad(club_id)
	var gks = []
	var defs = []
	var mids = []
	var fwds = []
	for p in all_players:
		if p.Injury > 0 or p.SuspensionMatches > 0:
			continue
		match p.Position:
			0: gks.append(p)
			1: defs.append(p)
			2: mids.append(p)
			3: fwds.append(p)
	gks.sort_custom(func(a, b): return _readiness(a) > _readiness(b))
	defs.sort_custom(func(a, b): return _readiness(a) > _readiness(b))
	mids.sort_custom(func(a, b): return _readiness(a) > _readiness(b))
	fwds.sort_custom(func(a, b): return _readiness(a) > _readiness(b))
	var xi = []
	if gks.size() > 0: xi.append(gks[0])
	var def_count = mini(4, defs.size())
	for i in range(def_count): xi.append(defs[i])
	var mid_count = mini(4, mids.size())
	for i in range(mid_count): xi.append(mids[i])
	var fwd_count = mini(2, fwds.size())
	for i in range(fwd_count): xi.append(fwds[i])
	if xi.size() < 11:
		var bench = []
		for p in all_players:
			if !xi.has(p) and p.Injury == 0 and p.SuspensionMatches == 0:
				bench.append(p)
		bench.sort_custom(func(a, b): return _readiness(a) > _readiness(b))
		while xi.size() < 11 and bench.size() > 0:
			xi.append(bench.pop_front())
	return xi

func _build_user_lineup() -> Array:
	# Mantem a escolha do usuario, mas remove lesionados/suspensos e
	# completa as vagas com os melhores jogadores disponiveis.
	var xi = []
	for p in selected_starters:
		if p != null and p.ClubId == player_club_id and p.Injury == 0 and p.SuspensionMatches == 0:
			xi.append(p)
	if xi.size() < 11:
		var pool = get_club_squad(player_club_id)
		pool.sort_custom(func(a, b): return _readiness(a) > _readiness(b))
		for p in pool:
			if xi.size() >= 11:
				break
			if p.Injury == 0 and p.SuspensionMatches == 0 and not xi.has(p):
				xi.append(p)
	return xi

func get_club_staff_bonus(club_id: String) -> float:
	var staff = get_club_staff(club_id)
	var head_ability = 50.0
	var assist_ability = 50.0
	var fitness_ability = 50.0
	for s in staff:
		match s.Role:
			0: head_ability = float(s.Ability)
			1: assist_ability = float(s.Ability)
			4: fitness_ability = float(s.Ability)
	var bonus = 1.0 + (head_ability / 100.0) * 0.15 + (assist_ability / 100.0) * 0.05 + (fitness_ability / 100.0) * 0.03
	return bonus

func simulate_next_round() -> Array:
	var season = get_current_season()
	if season == null or season.is_complete():
		return []
	var competition = get_current_competition()
	if competition == null:
		return []
	var round = season.CurrentRound
	_advance_injury_recovery()
	var suspended_this_round = _get_suspended_ids()
	var round_matches = []
	var league_season_map = {}
	if is_cup_phase:
		for m in context.matches:
			if m.SeasonId == current_season_id and m.Round == round and !m.IsPlayed:
				round_matches.append(m)
		if round_matches.size() == 0 and round >= CUP_GROUP_ROUNDS:
			_generate_cup_knockout_round(round)
			for m in context.matches:
				if m.SeasonId == current_season_id and m.Round == round and !m.IsPlayed:
					round_matches.append(m)
	else:
		for c in context.competitions:
			if c.Format != GameEnums.CompetitionFormat.League:
				continue
			if c.CurrentSeasonId == "":
				continue
			var s = context.get_season(c.CurrentSeasonId)
			if s != null and !s.is_complete():
				league_season_map[s.Id] = s
		for m in context.matches:
			if m.Round == round and !m.IsPlayed and league_season_map.has(m.SeasonId):
				round_matches.append(m)
	if round_matches.size() == 0:
		if not is_cup_phase:
			for s_id in league_season_map:
				league_season_map[s_id].advance_round()
		else:
			season.advance_round()
		return []
	var clubs_map = {}
	var squads_map = {}
	for club in context.clubs:
		clubs_map[club.Id] = club
		if club.Id == player_club_id:
			var user_lineup = _build_user_lineup()
			squads_map[club.Id] = user_lineup if user_lineup.size() == 11 else _select_ai_best_xi(club.Id)
		else:
			squads_map[club.Id] = _select_ai_best_xi(club.Id)
	var staff_bonuses = {}
	for club in context.clubs:
		staff_bonuses[club.Id] = get_club_staff_bonus(club.Id)
	var engine = MatchSimulationEngine.new()
	var league_engine = LeagueEngine.new()
	league_engine.simulate_round(round_matches, clubs_map, squads_map, engine, context.matches, staff_bonuses)
	# Empates no mata-mata da Copa precisam ser resolvidos ANTES de
	# registrar estatisticas, moral, forma e mensagens.
	if is_cup_phase and round >= CUP_GROUP_ROUNDS:
		_resolve_cup_knockout_draws(round_matches, clubs_map, squads_map)
	for match in round_matches:
		var home_club_obj = clubs_map.get(match.HomeClubId)
		var away_club_obj = clubs_map.get(match.AwayClubId)
		if home_club_obj != null:
			home_club_obj.record_match_result("W" if match.winner_club_id() == match.HomeClubId else ("L" if match.loser_club_id() == match.HomeClubId else "D"))
		if away_club_obj != null:
			away_club_obj.record_match_result("W" if match.winner_club_id() == match.AwayClubId else ("L" if match.loser_club_id() == match.AwayClubId else "D"))
	for match in round_matches:
		var home_club = clubs_map.get(match.HomeClubId)
		var away_club = clubs_map.get(match.AwayClubId)
		if not is_cup_phase:
			if home_club != null:
				league_engine.apply_match_to_club(match, home_club)
			if away_club != null:
				league_engine.apply_match_to_club(match, away_club)
		_record_player_stats(match)
		_process_player_condition(match)
		_process_injuries(match)
		if match.is_club_participant(player_club_id):
			var opp = away_club if match.HomeClubId == player_club_id else home_club
			var opp_name = opp.Name if opp != null else "?"
			var score = str(match.HomeScore) + "-" + str(match.AwayScore)
			if match.HasPenalties:
				score += " (pen " + str(match.HomePenalties) + "-" + str(match.AwayPenalties) + ")"
			var result_str = "Vitoria" if match.winner_club_id() == player_club_id else ("Derrota" if match.loser_club_id() == player_club_id else "Empate")
			add_message(result_str + " contra " + opp_name + " (" + score + ")")
			var club = get_player_club()
			if club != null:
				for pid in club.PlayerIds:
					var p = context.get_player(pid)
					if p != null:
						if match.winner_club_id() == player_club_id:
							p.apply_morale_change(3)
						elif match.loser_club_id() == player_club_id:
							p.apply_morale_change(-1)
						else:
							p.apply_morale_change(1)

	_apply_round_finances(round_matches, round)
	_serve_suspensions(suspended_this_round)

	if not is_cup_phase:
		for s_id in league_season_map:
			league_season_map[s_id].advance_round()
	else:
		season.advance_round()
	return round_matches

func _generate_cup_knockout_round(round: int):
	var eng = CupEngine.new()
	var qualified = eng.get_qualified_for_knockout(cup_groups, context.matches, cup_season_id)
	var prev_round = round - 1
	var prev_matches = []
	for m in context.matches:
		if m.SeasonId == cup_season_id and m.Round == prev_round and m.IsPlayed:
			prev_matches.append(m)
	prev_matches.sort_custom(func(a, b): return a.Id < b.Id)
	var ko_matches = eng.generate_knockout_round(cup_season_id, cup_competition_id, round, qualified, prev_matches)
	var cup_season_obj = context.get_season(cup_season_id)
	for m in ko_matches:
		context.add_match(m)
		if cup_season_obj != null:
			cup_season_obj.add_match(m.Id)
	var ko_names = ["Oitavas", "Quartas", "Semi", "Final"]
	var ko_idx = round - CUP_GROUP_ROUNDS
	var phase_name = ko_names[ko_idx] if ko_idx < ko_names.size() else "Mata-mata"
	add_message("Copa do Brasil: " + phase_name + " gerada!")

func _resolve_cup_knockout_draws(round_matches: Array, clubs_map: Dictionary, squads_map: Dictionary):
	for ko_match in round_matches:
		if not ko_match.IsPlayed or ko_match.HomeScore != ko_match.AwayScore:
			continue
		_resolve_knockout_match(ko_match, clubs_map, squads_map)

func _resolve_knockout_match(ko_match: Match, clubs_map: Dictionary, squads_map: Dictionary):
	var detail = ko_match.ResultDetail
	var home_rep = _club_reputation(clubs_map, ko_match.HomeClubId)
	var away_rep = _club_reputation(clubs_map, ko_match.AwayClubId)
	if detail == null:
		# Sem detalhe nao e possivel registrar gols da prorrogacao;
		# decide diretamente nos penaltis para garantir um vencedor.
		var pens_only = _penalty_shootout(home_rep, away_rep)
		ko_match.set_penalty_result(pens_only[0], pens_only[1])
		return

	var home_squad = squads_map.get(ko_match.HomeClubId, [])
	var away_squad = squads_map.get(ko_match.AwayClubId, [])

	# Prorrogacao (30 min): chance de gol proporcional a reputacao.
	var home_et = 0
	var away_et = 0
	if randf() < clampf(0.22 + float(home_rep - away_rep) * 0.004, 0.08, 0.45):
		home_et += 1
	if randf() < clampf(0.18 + float(away_rep - home_rep) * 0.004, 0.06, 0.40):
		away_et += 1

	for i in range(home_et):
		_add_extra_time_goal(detail, ko_match.HomeClubId, _club_name_from_map(clubs_map, ko_match.HomeClubId), home_squad, true)
	for i in range(away_et):
		_add_extra_time_goal(detail, ko_match.AwayClubId, _club_name_from_map(clubs_map, ko_match.AwayClubId), away_squad, false)

	if home_et + away_et > 0:
		detail.events.sort_custom(func(a, b):
			if a.minute != b.minute:
				return a.minute < b.minute
			return a.added_time < b.added_time
		)

	ko_match.HomeScore = detail.home_score
	ko_match.AwayScore = detail.away_score

	if detail.home_score != detail.away_score:
		return

	var pens = _penalty_shootout(home_rep, away_rep)
	ko_match.set_penalty_result(pens[0], pens[1])
	detail.home_penalties = pens[0]
	detail.away_penalties = pens[1]
	detail.has_penalties = true

func _club_reputation(clubs_map: Dictionary, club_id: String) -> int:
	var club = clubs_map.get(club_id)
	return club.Reputation if club != null else 50

func _club_name_from_map(clubs_map: Dictionary, club_id: String) -> String:
	var club = clubs_map.get(club_id)
	return club.Name if club != null else club_id

func _add_extra_time_goal(detail, club_id: String, club_name: String, squad: Array, is_home: bool):
	var scorer = _pick_et_scorer(squad)
	if scorer == null:
		return
	var minute = 91 + randi() % 30
	var new_home = detail.home_score + (1 if is_home else 0)
	var new_away = detail.away_score + (1 if not is_home else 0)
	var desc = "Gol na prorrogacao de " + scorer.display_name() + " para " + club_name + " (" + str(minute) + "')"
	var ev = MatchEventDetail.new(minute, GameEnums.MatchEventType.Goal, club_id, scorer.Id, desc)
	ev.home_score_after = new_home
	ev.away_score_after = new_away
	detail.events.append(ev)
	detail.home_score = new_home
	detail.away_score = new_away
	var perfs = detail.home_performances if is_home else detail.away_performances
	for perf in perfs:
		if perf != null and perf.player_id == scorer.Id:
			perf.goals += 1
			break

func _pick_et_scorer(squad: Array):
	var weighted = []
	for p in squad:
		if p == null:
			continue
		var weight = 0
		match p.Position:
			GameEnums.PlayerPosition.Forward: weight = 3
			GameEnums.PlayerPosition.Midfielder: weight = 2
			GameEnums.PlayerPosition.Defender: weight = 1
			_: weight = 0
		for i in range(weight):
			weighted.append(p)
	if weighted.size() == 0:
		if squad.size() == 0:
			return null
		return squad[randi() % squad.size()]
	return weighted[randi() % weighted.size()]

func _penalty_shootout(home_rep: int, away_rep: int) -> Array:
	var home_score = 0
	var away_score = 0
	var home_chance = clampf(0.62 + float(home_rep - 50) * 0.003, 0.55, 0.85)
	var away_chance = clampf(0.62 + float(away_rep - 50) * 0.003, 0.55, 0.85)
	for i in range(5):
		if randf() < home_chance:
			home_score += 1
		if randf() < away_chance:
			away_score += 1
	var guard = 0
	while home_score == away_score and guard < 20:
		guard += 1
		var home_goal = randf() < home_chance
		var away_goal = randf() < away_chance
		if home_goal and not away_goal:
			home_score += 1
		elif away_goal and not home_goal:
			away_score += 1
	if home_score == away_score:
		if home_rep >= away_rep:
			home_score += 1
		else:
			away_score += 1
	return [home_score, away_score]

func _record_player_stats(match: Match):
	var detail = match.ResultDetail
	if detail == null:
		return
	_record_club_player_stats(match.HomeClubId, detail.home_performances, detail.events)
	_record_club_player_stats(match.AwayClubId, detail.away_performances, detail.events)

func _record_club_player_stats(club_id: String, performances: Array, events: Array):
	if performances == null:
		return
	if events == null:
		events = []
	var goals_by_player = {}
	var assists_by_player = {}
	var yellow_by_player = {}
	var red_by_player = {}
	var end_minute_by_player = {}
	for e in events:
		if e.club_id != club_id:
			continue
		match e.type:
			GameEnums.MatchEventType.Goal:
				goals_by_player[e.player_id] = goals_by_player.get(e.player_id, 0) + 1
				if e.secondary_player_id != "":
					assists_by_player[e.secondary_player_id] = assists_by_player.get(e.secondary_player_id, 0) + 1
			GameEnums.MatchEventType.YellowCard:
				yellow_by_player[e.player_id] = yellow_by_player.get(e.player_id, 0) + 1
			GameEnums.MatchEventType.SecondYellow:
				# Segundo amarelo = amarelo + expulsao.
				yellow_by_player[e.player_id] = yellow_by_player.get(e.player_id, 0) + 1
				red_by_player[e.player_id] = red_by_player.get(e.player_id, 0) + 1
				end_minute_by_player[e.player_id] = mini(end_minute_by_player.get(e.player_id, 120), e.minute)
			GameEnums.MatchEventType.RedCard:
				red_by_player[e.player_id] = red_by_player.get(e.player_id, 0) + 1
				end_minute_by_player[e.player_id] = mini(end_minute_by_player.get(e.player_id, 120), e.minute)
			GameEnums.MatchEventType.Substitution:
				end_minute_by_player[e.player_id] = mini(end_minute_by_player.get(e.player_id, 120), e.minute)
	for perf in performances:
		if perf == null:
			continue
		var p = context.get_player(perf.player_id)
		if p == null:
			continue
		var minutes = perf.minutes_played if perf.minutes_played > 0 else 90
		if end_minute_by_player.has(p.Id):
			minutes = mini(minutes, end_minute_by_player[p.Id])
		var g = goals_by_player.get(p.Id, 0)
		var a = assists_by_player.get(p.Id, 0)
		var yc = yellow_by_player.get(p.Id, 0)
		var rc = red_by_player.get(p.Id, 0)
		p.record_match(g, a, yc, rc, clampi(minutes, 0, 120))
		p.apply_form_change(g * 3 + a * 2 - yc - rc * 3)

func _process_player_condition(match: Match):
	var detail = match.ResultDetail
	if detail == null:
		return
	var played = {}
	if detail.home_performances != null:
		for perf in detail.home_performances:
			if perf != null:
				played[perf.player_id] = true
	if detail.away_performances != null:
		for perf in detail.away_performances:
			if perf != null:
				played[perf.player_id] = true
	for cid in [match.HomeClubId, match.AwayClubId]:
		for p in get_club_squad(cid):
			if not played.has(p.Id):
				p.Condition = clampi(p.Condition + 5, 0, 100)

func _process_injuries(match: Match):
	var detail = match.ResultDetail
	if detail == null:
		return
	for e in detail.events:
		if e.type != GameEnums.MatchEventType.Injury:
			continue
		var p = context.get_player(e.player_id)
		if p == null or p.Injury > 0:
			continue
		var severity = 1 + randi() % 3
		p.set_injury(severity)
		if e.club_id == player_club_id:
			add_message(p.display_name() + " se lesionou (" + str(p.InjuryDaysRemaining) + " dias)")

func _advance_injury_recovery():
	# Uma rodada equivale a aproximadamente uma semana de recuperacao.
	for p in context.players:
		if p.InjuryDaysRemaining > 0:
			p.InjuryDaysRemaining = maxi(0, p.InjuryDaysRemaining - 7)
			if p.InjuryDaysRemaining == 0:
				p.Injury = GameEnums.InjuryStatus.Fit

func _get_suspended_ids() -> Dictionary:
	var ids = {}
	for p in context.players:
		if p.SuspensionMatches > 0:
			ids[p.Id] = true
	return ids

func _serve_suspensions(suspended_ids: Dictionary):
	for pid in suspended_ids:
		var p = context.get_player(pid)
		if p != null:
			p.SuspensionMatches = maxi(0, p.SuspensionMatches - 1)

func get_round_matches(round: int) -> Array:
	var result = []
	if is_cup_phase:
		for m in context.matches:
			if m.SeasonId == current_season_id and m.Round == round:
				result.append(m)
	else:
		var league_season_ids = {}
		for c in context.competitions:
			if c.Format == GameEnums.CompetitionFormat.League and c.CurrentSeasonId != "":
				league_season_ids[c.CurrentSeasonId] = true
		for m in context.matches:
			if m.Round == round and league_season_ids.has(m.SeasonId):
				result.append(m)
	return result

func get_current_round() -> int:
	var season = get_current_season()
	if season == null:
		return 0
	return season.CurrentRound

func get_total_rounds() -> int:
	var season = get_current_season()
	if season == null:
		return 0
	return season.TotalRounds

func save_game(slot: int = -1) -> bool:
	if slot < 0:
		slot = current_save_slot
	if slot < 0:
		return false

	if cup_groups.size() > 0:
		context.cup_groups_data = []
		for g in cup_groups:
			var gids = []
			for c in g:
				gids.append(c.Id)
			context.cup_groups_data.append(gids)

	var starter_ids = []
	for starter in selected_starters:
		if starter != null:
			starter_ids.append(starter.Id)

	context.cup_state = {
		"is_cup_phase": is_cup_phase,
		"cup_competition_id": cup_competition_id,
		"cup_season_id": cup_season_id,
		"_league_season_id": _league_season_id,
		"player_club_id": player_club_id,
		"current_season_id": current_season_id,
		"current_league_id": current_league_id,
		"current_competition_id": current_competition_id,
		"current_save_slot": current_save_slot,
		"current_save_name": current_save_name,
		"selected_formation": selected_formation,
		"selected_starters": starter_ids
	}

	var saver = SaveSystem.new()
	return saver.save_game(context, slot, current_save_name)

func load_game(slot: int = 0) -> bool:
	var saver = SaveSystem.new()
	var loaded = saver.load_game(slot)
	if loaded != null:
		context = loaded
		current_save_slot = slot
		var info = saver.get_save_info(slot)
		current_save_name = info.get("save_name", "Jogo " + str(slot))
		messages.clear()
		_restore_cup_state()
		_repair_contract_dates()
		ensure_all_club_staff(false)
		_ensure_minimum_ai_squads()
		return true
	return false

func _restore_cup_state():
	var cs = context.cup_state
	player_club_id = cs.get("player_club_id", player_club_id)
	current_season_id = cs.get("current_season_id", current_season_id)
	current_league_id = cs.get("current_league_id", current_league_id)
	current_competition_id = cs.get("current_competition_id", current_competition_id)
	current_save_slot = cs.get("current_save_slot", current_save_slot)
	current_save_name = cs.get("current_save_name", current_save_name)

	is_cup_phase = cs.get("is_cup_phase", false)
	cup_competition_id = cs.get("cup_competition_id", "")
	cup_season_id = cs.get("cup_season_id", "")
	_league_season_id = cs.get("_league_season_id", "")

	cup_groups = []
	for gids in context.cup_groups_data:
		var g = []
		for cid in gids:
			var c = context.get_club(cid)
			if c != null:
				g.append(c)
		cup_groups.append(g)

	selected_formation = cs.get("selected_formation", "4-4-2")
	selected_starters = []
	var starter_ids = cs.get("selected_starters", [])
	if typeof(starter_ids) == TYPE_ARRAY:
		for pid in starter_ids:
			var p = context.get_player(pid)
			if p != null and p.ClubId == player_club_id and p.Injury == 0 and p.SuspensionMatches == 0:
				selected_starters.append(p)
	if selected_starters.size() != 11:
		selected_starters.clear()

	if is_cup_phase and cup_season_id != "":
		current_season_id = cup_season_id
		var cup_comp = context.get_competition(cup_competition_id)
		if cup_comp != null:
			current_competition_id = cup_comp.Id

func list_saves() -> Array:
	var saver = SaveSystem.new()
	return saver.list_saves()

func find_free_save_slot(max_slots: int = 99) -> int:
	var saver = SaveSystem.new()
	for slot in range(max_slots + 1):
		if not saver.slot_exists(slot):
			return slot
	return -1

# ── Staff Management ─────────────────────────────────────────────────────────

func get_club_staff(club_id: String) -> Array:
	var result = []
	for s in context.staff_members:
		if s.ClubId == club_id:
			result.append(s)
	return result

func generate_initial_staff(club_id: String):
	ensure_club_staff(club_id)

func ensure_club_staff(club_id: String, announce: bool = true):
	var club = context.get_club(club_id)
	if club == null:
		return
	var roles = [0, 1, 2, 3, 4]
	var season = get_current_season()
	var year = season.Year if season != null else 2026
	var base_ability = int(28.0 + float(club.Reputation) * 0.55)
	for role in roles:
		if get_staff_by_role(club_id, role) != null:
			continue
		var sid = club_id + "_staff_" + str(role)
		if _staff_id_exists(sid):
			sid = sid + "_" + str(randi())
		var sname = _random_staff_name()
		var ability = clampi(base_ability + randi() % 15 - 7, 20, 95)
		var wage = 500.0 + ability * 30
		var staff = StaffMember.new(sid, sname, role, ability, wage)
		staff.ClubId = club_id
		staff.Age = 28 + randi() % 33
		staff.ContractEnd = {"year": year + 2, "month": 12, "day": 31}
		context.staff_members.append(staff)
		if club_id == player_club_id and announce:
			add_message(sname + " chegou para ser " + staff.get_role_name() + ".")

func ensure_all_club_staff(announce: bool = true):
	if context == null:
		return
	for c in context.clubs:
		ensure_club_staff(c.Id, announce)

func _staff_id_exists(staff_id: String) -> bool:
	for s in context.staff_members:
		if s.Id == staff_id:
			return true
	return false

func fire_staff(staff_id: String):
	for i in range(context.staff_members.size()):
		if context.staff_members[i].Id == staff_id:
			context.staff_members.remove_at(i)
			return true
	return false

func hire_staff_from_market(candidate: StaffMember, club_id: String):
	if candidate.ClubId != "":
		return null
	candidate.ClubId = club_id
	candidate.Wage = candidate.Wage * 1.1
	context.staff_members.append(candidate)
	add_message(candidate.Name + " contratado como " + candidate.get_role_name())
	return candidate

func has_staff_role(club_id: String, role: int) -> bool:
	for s in get_club_staff(club_id):
		if s.Role == role:
			return true
	return false

func get_staff_by_role(club_id: String, role: int):
	for s in get_club_staff(club_id):
		if s.Role == role:
			return s
	return null

func generate_staff_market(club_id: String) -> Array:
	var club = context.get_club(club_id)
	if club == null:
		return []
	var base_quality = club.Reputation / 200.0
	var candidates = []
	var used_names = []
	for s in context.staff_members:
		used_names.append(s.Name)
	var roles = [0, 1, 2, 3, 4]
	for role in roles:
		for j in range(4 + randi() % 3):
			var name = _random_staff_name()
			var attempts = 0
			while used_names.has(name) and attempts < 20:
				name = _random_staff_name()
				attempts += 1
			used_names.append(name)
			var ability_var = (randf() - 0.5) * 30
			var ability = clampi(int(30 + base_quality * 50 + ability_var), 1, 99)
			var wage = 500.0 + ability * 25 + randf() * 1000
			var sid = "candidate_" + str(randi())
			var staff = StaffMember.new(sid, name, role, ability, wage)
			staff.Age = 28 + randi() % 25
			candidates.append(staff)
	candidates.sort_custom(func(a, b): return a.Ability > b.Ability)
	if candidates.size() > 20:
		candidates = candidates.slice(0, 20)
	return candidates

func evolve_staff():
	var seasons = {}
	for c in context.clubs:
		var rows = []
		var engine = LeagueEngine.new()
		var league = context.get_league(c.LeagueId)
		if league != null:
			var league_clubs = []
			for cid in league.ClubIds:
				var cl = context.get_club(cid)
				if cl != null: league_clubs.append(cl)
			rows = engine.build_standings_from_clubs(league_clubs, context.matches)
		var position = 999
		var total = 1
		for r in rows:
			if r.club_id == c.Id:
				position = r.position
				total = rows.size()
				break
		var perf = float(total - position) / float(maxi(total, 1))
		for s in get_club_staff(c.Id):
			var delta = 0
			if s.Role == 0:
				delta = int((perf - 0.5) * 10)
			else:
				delta = int((perf - 0.5) * 5)
			s.Ability = clampi(s.Ability + delta + randi() % 3 - 1, 1, 99)
			s.Age += 1
			if s.Age > 65:
				fire_staff(s.Id)
				add_message(s.Name + " se aposentou!")

func _random_staff_name() -> String:
	var first_names = ["Carlos", "Jose", "Paulo", "Luis", "Marcos", "Fernando", "Ricardo", "Eduardo", "Rafael", "Bruno", "Diego", "Alex", "Pedro", "Roberto", "Andre", "Fabio", "Marcio", "Vitor", "Gustavo", "Renato"]
	var last_names = ["Silva", "Santos", "Oliveira", "Souza", "Lima", "Costa", "Pereira", "Almeida", "Nascimento", "Barbosa", "Ribeiro", "Carvalho", "Gomes", "Martins", "Araujo", "Melo", "Cavalcanti", "Dias", "Fernandes", "Teixeira"]
	return first_names[randi() % first_names.size()] + " " + last_names[randi() % last_names.size()]

# ── Youth Academy ────────────────────────────────────────────────────────────

const YOUTH_MAX = 20

func get_youth_players() -> Array:
	var club = get_player_club()
	if club == null:
		return []
	return context.get_club_youth_players(club.Id)

func generate_youth_player(club_id: String):
	var club = context.get_club(club_id)
	var current = club.YouthPlayerIds.size() if club != null else 0
	if club == null or current >= YOUTH_MAX:
		return null
	var pid = "youth_" + club_id + "_" + str(randi())
	var first_names = ["Joao", "Lucas", "Mateus", "Felipe", "Gabriel", "Vinicius", "Thiago", "Igor", "Caio", "Enzo", "Miguel", "Arthur", "Davi", "Heitor", "Bernardo"]
	var last_names = ["Silva", "Santos", "Oliveira", "Souza", "Lima", "Costa", "Pereira", "Almeida", "Nascimento", "Barbosa"]
	var name = first_names[randi() % first_names.size()] + " " + last_names[randi() % last_names.size()]
	var pos = randi() % 4
	# Base proporcional a reputacao do clube: clubes grandes revelam jovens
	# melhores, mas com potencial variavel.
	var rep = club.Reputation
	var base = clampi(int(8.0 + float(rep) * 0.35 + randi() % 12 - 6), 8, 50)
	var potential = clampi(base + 12 + randi() % 28 + int(float(rep) * 0.08), base, 96)
	var p = Player.new(pid, name, 16 + randi() % 4, pos, base, base, base, base, base, base, potential)
	p.ClubId = club_id
	p.Wage = 100.0 + randi() % 200
	p.Morale = 70
	p.Form = 60
	var season = get_current_season()
	var year = season.Year if season != null else 2026
	p.ContractEnd = {"year": year + 1 + randi() % 3, "month": 12, "day": 31}
	p.ContractId = "youth_" + pid
	context.add_player(p)
	club.YouthPlayerIds.append(pid)
	return p

func promote_youth(player_id: String) -> bool:
	var club = get_player_club()
	if club == null:
		return false
	var idx = club.YouthPlayerIds.find(player_id)
	if idx < 0:
		return false
	if club.PlayerIds.size() >= 35:
		return false
	var p = context.get_player(player_id)
	if p == null:
		return false
	club.YouthPlayerIds.remove_at(idx)
	club.PlayerIds.append(player_id)
	add_message(p.display_name() + " promovido ao elenco principal!")
	return true

func sell_youth(player_id: String) -> bool:
	var club = get_player_club()
	if club == null:
		return false
	var idx = club.YouthPlayerIds.find(player_id)
	if idx < 0:
		return false
	var p = context.get_player(player_id)
	if p == null:
		return false
	var fee = maxf(1000.0, float(p.overall()) * 500.0 + randf() * 2000.0)
	club.Budget += fee
	club.Balance += fee
	club.YouthPlayerIds.remove_at(idx)
	p.ClubId = ""
	p.ContractId = ""
	p.ContractEnd = null
	var season = get_current_season()
	var year = season.Year if season != null else 2026
	_record_club_finance(club.Id, GameEnums.FinanceType.TransferIncome, fee, "Venda de " + p.display_name() + " (base)", {"year": year, "month": 12, "day": 1})
	add_message(p.display_name() + " vendido da base por " + ThemePalette.format_money(fee))
	return true

func develop_youth_players():
	if context == null:
		return
	for club in context.clubs:
		_develop_club_youth(club)

func _develop_club_youth(club):
	if club == null:
		return
	var is_user = club.Id == player_club_id
	var season = get_current_season()
	var year = season.Year if season != null else 2026
	for pid in club.YouthPlayerIds.duplicate():
		var p = context.get_player(pid)
		if p == null:
			continue
		p.Age += 1
		if p.Age > 20:
			if club.PlayerIds.size() < 35:
				club.YouthPlayerIds.erase(pid)
				club.PlayerIds.append(pid)
				p.ContractEnd = _auto_contract_end(year, p)
				p.ContractId = "youth_" + p.Id
				if is_user:
					add_message(p.display_name() + " completou 21 anos e foi promovido ao elenco principal.")
			elif is_user:
				add_message(p.display_name() + " completou 21 anos mas o elenco principal esta cheio!")
		else:
			var growth_roll = randf()
			var growth = 0
			var old_ovr = p.overall()
			if growth_roll < 0.25:
				growth = 1 + randi() % 3
				p.apply_growth(growth)
			elif growth_roll < 0.55:
				growth = 1
				p.apply_growth(growth)
			elif growth_roll < 0.80:
				growth = -1
				p.apply_growth(growth)
			else:
				growth = -(1 + randi() % 2)
				p.apply_growth(growth)
			var new_ovr = p.overall()
			if is_user:
				if growth > 0:
					add_message(p.display_name() + " evoluiu na base! (" + str(old_ovr) + " -> " + str(new_ovr) + ")")
				elif growth < 0:
					add_message(p.display_name() + " regrediu na base... (" + str(old_ovr) + " -> " + str(new_ovr) + ")")
	# Clubes da IA mantem a base abastecida sem depender do usuario.
	if not is_user and club.YouthPlayerIds.size() < 8:
		var to_add = mini(1 + randi() % 2, 8 - club.YouthPlayerIds.size())
		for i in range(to_add):
			generate_youth_player(club.Id)

# ── Player Retirement ──────────────────────────────────────────────────────

func _retire_old_players():
	var to_remove = []
	for p in context.players:
		if p.Age > 40:
			to_remove.append(p)
	for p in to_remove:
		var club = context.get_club(p.ClubId)
		if club != null:
			club.remove_player(p.Id)
			club.YouthPlayerIds.erase(p.Id)
		for i in range(context.contracts.size() - 1, -1, -1):
			var c = context.contracts[i]
			if c != null and c.player_id == p.Id:
				context.contracts.remove_at(i)
		selected_starters.erase(p)
		context.players.erase(p)
	if to_remove.size() > 0:
		add_message(str(to_remove.size()) + " jogadores se aposentaram (acima de 40 anos).")

# ── AI Squad Replenishment ──────────────────────────────────────────────────

func _club_quality(club) -> float:
	if club == null:
		return 0.3
	return clampf(0.15 + float(club.Reputation) / 100.0 * 0.8, 0.15, 0.9)

func _ai_needed_position(counts: Dictionary, targets: Dictionary) -> int:
	var best_pos = -1
	var best_need = 0
	for pos in [0, 1, 2, 3]:
		var need = int(targets.get(pos, 0)) - int(counts.get(pos, 0))
		if need > best_need:
			best_need = need
			best_pos = pos
	return best_pos

func _ai_find_free_agent(club, pos: int):
	var min_ovr = maxi(20, int(float(club.Reputation) * 0.45))
	var best = null
	for p in context.players:
		if p.ClubId != "" or p.Position != pos:
			continue
		if p.overall() < min_ovr or p.Age > 34:
			continue
		if best == null or p.overall() > best.overall():
			best = p
	return best

func _ai_generate_player(club, pos: int):
	var generator = PlayerGenerator.new()
	var profile = GenerationProfile.new()
	profile.quality_level = _club_quality(club)
	profile.position = pos
	profile.min_age = 18
	profile.max_age = 29
	profile.club_id = club.Id
	profile.nationality = "Brazil"
	var p = generator.generate(profile)
	p.Wage = maxf(500.0, round(p.Wage / 100.0) * 100.0)
	var season = get_current_season()
	var year = season.Year if season != null else 2026
	p.ContractEnd = _auto_contract_end(year, p)
	p.ContractId = "ai_" + p.Id
	p.Morale = 55
	context.add_player(p)
	club.add_player(p.Id)
	return p

func _ai_fill_club(club, target_total: int):
	var counts = {0: 0, 1: 0, 2: 0, 3: 0}
	for pid in club.PlayerIds:
		var p = context.get_player(pid)
		if p != null:
			counts[p.Position] = counts.get(p.Position, 0) + 1
	var targets = {0: 3, 1: 8, 2: 8, 3: 5}
	var season = get_current_season()
	var year = season.Year if season != null else 2026
	var max_size = TransferService.MAX_SQUAD_SIZE
	while club.PlayerIds.size() < target_total and club.PlayerIds.size() < max_size:
		var pos = _ai_needed_position(counts, targets)
		if pos < 0:
			break
		var p = _ai_find_free_agent(club, pos)
		if p == null:
			p = _ai_generate_player(club, pos)
		elif p.ClubId == "":
			p.ClubId = club.Id
			club.add_player(p.Id)
			p.Wage = maxf(500.0, round(p.Wage / 100.0) * 100.0)
			p.ContractEnd = _auto_contract_end(year, p)
			p.ContractId = "ai_" + p.Id
		if p == null:
			break
		counts[pos] = counts.get(pos, 0) + 1

func _replenish_ai_squads(target_total: int = AI_SQUAD_TARGET):
	if context == null:
		return
	for club in context.clubs:
		if club == null or club.Id == player_club_id:
			continue
		if club.PlayerIds.size() >= target_total:
			continue
		_ai_fill_club(club, target_total)

func _ensure_minimum_ai_squads():
	if context == null:
		return
	for club in context.clubs:
		if club == null or club.Id == player_club_id:
			continue
		if club.PlayerIds.size() < TransferService.MIN_SQUAD_SIZE:
			_ai_fill_club(club, AI_SQUAD_TARGET)

func _refresh_free_agent_pool(count: int = 18):
	if context == null:
		return
	var generator = PlayerGenerator.new()
	var profile = GenerationProfile.new()
	profile.quality_level = 0.55 + randf() * 0.25
	profile.nationality = "Brazil"
	profile.min_age = 19
	profile.max_age = 33
	for i in range(count):
		var p = generator.generate(profile)
		p.ClubId = ""
		p.Wage = maxf(500.0, round(p.Wage / 100.0) * 100.0)
		p.ContractEnd = null
		p.ContractId = ""
		p.Morale = 40 + randi() % 30
		context.add_player(p)

# ── Promotion / Relegation ──────────────────────────────────────────────────

func _apply_promotion_relegation():
	var comps = []
	for c in context.competitions:
		if c.Format == GameEnums.CompetitionFormat.League:
			comps.append(c)
	comps.sort_custom(func(a, b): return a.Tier < b.Tier)
	if comps.size() < 2:
		return
	var engine = LeagueEngine.new()
	var all_decisions = []
	for i in range(comps.size() - 1):
		var higher = comps[i]
		var lower = comps[i + 1]
		var relegation_count = higher.RelegationSpots
		if relegation_count <= 0:
			continue
		var higher_season = context.get_season(higher.CurrentSeasonId)
		var higher_matches = []
		if higher_season != null:
			for m in context.matches:
				if m.CompetitionId == higher.Id and m.SeasonId == higher.CurrentSeasonId and m.IsPlayed:
					higher_matches.append(m)
		var lower_season = context.get_season(lower.CurrentSeasonId)
		var lower_matches = []
		if lower_season != null:
			for m in context.matches:
				if m.CompetitionId == lower.Id and m.SeasonId == lower.CurrentSeasonId and m.IsPlayed:
					lower_matches.append(m)
		var higher_clubs = []
		for cid in higher.ClubIds:
			var c = context.get_club(cid)
			if c != null: higher_clubs.append(c)
		var lower_clubs = []
		for cid in lower.ClubIds:
			var c = context.get_club(cid)
			if c != null: lower_clubs.append(c)
		var higher_rows = engine.build_standings(higher_clubs, higher_matches) if higher_matches.size() > 0 else engine.build_standings_from_clubs(higher_clubs, [])
		var lower_rows = engine.build_standings(lower_clubs, lower_matches) if lower_matches.size() > 0 else engine.build_standings_from_clubs(lower_clubs, [])
		var relegated_ids = []
		var promoted_ids = []
		for j in range(relegation_count):
			var idx = higher_rows.size() - 1 - j
			if idx >= 0:
				relegated_ids.append(higher_rows[idx].club_id)
		for j in range(relegation_count):
			if j < lower_rows.size():
				promoted_ids.append(lower_rows[j].club_id)
		all_decisions.append({
			"higher": higher, "lower": lower,
			"relegated_ids": relegated_ids, "promoted_ids": promoted_ids
		})
	for dec in all_decisions:
		var higher = dec["higher"]
		var lower = dec["lower"]
		var relegated_ids = dec["relegated_ids"]
		var promoted_ids = dec["promoted_ids"]
		var higher_league = null
		var lower_league = null
		for l in context.leagues:
			if l.Id == "league_brazil_tier_" + str(higher.Tier):
				higher_league = l
			if l.Id == "league_brazil_tier_" + str(lower.Tier):
				lower_league = l
		for cid in relegated_ids:
			var cl = context.get_club(cid)
			if cl == null: continue
			higher.ClubIds.erase(cid)
			lower.ClubIds.append(cid)
			if higher_league != null: higher_league.ClubIds.erase(cid)
			if lower_league != null: lower_league.ClubIds.append(cid)
			cl.LeagueId = lower_league.Id if lower_league != null else ""
			add_message(cl.Name + " foi rebaixado para " + lower.Name + "!")
		for cid in promoted_ids:
			var cl = context.get_club(cid)
			if cl == null: continue
			lower.ClubIds.erase(cid)
			higher.ClubIds.append(cid)
			if lower_league != null: lower_league.ClubIds.erase(cid)
			if higher_league != null: higher_league.ClubIds.append(cid)
			cl.LeagueId = higher_league.Id if higher_league != null else ""
			add_message(cl.Name + " foi promovido para " + higher.Name + "!")
		var player_club = get_player_club()
		if player_club != null:
			current_league_id = player_club.LeagueId
			for cp in context.competitions:
				if cp.ClubIds.has(player_club.Id):
					current_competition_id = cp.Id
					break

# ── Season Transition ───────────────────────────────────────────────────────

func end_season():
	var club = get_player_club()
	if club == null:
		return
	for p in context.players:
		if p.ClubId != "":
			p.rest()
			p.Condition = 100
			p.Morale = clampi(p.Morale + 5, 0, 100)
			# Recesso: recupera ate 30 dias de lesao, sem cura instantanea.
			if p.InjuryDaysRemaining > 0:
				p.InjuryDaysRemaining = maxi(0, p.InjuryDaysRemaining - 30)
				if p.InjuryDaysRemaining == 0:
					p.Injury = GameEnums.InjuryStatus.Fit
	apply_player_growth()
	develop_youth_players()
	var ending_season = get_current_season()
	if ending_season != null:
		var eng = LeagueEngine.new()
		for comp in context.competitions:
			var season_id = comp.CurrentSeasonId
			if season_id == "":
				continue
			# O campeao da copa e registrado no mata-mata por
			# _record_cup_champion(); aqui so entram campeonatos por pontos.
			if comp.Format != GameEnums.CompetitionFormat.League:
				continue
			var comp_matches = []
			for m in context.matches:
				if m.CompetitionId == comp.Id and m.SeasonId == season_id and m.IsPlayed:
					comp_matches.append(m)
			if comp_matches.size() == 0: continue
			var comp_clubs = []
			for cid in comp.ClubIds:
				var cc = context.get_club(cid)
				if cc != null: comp_clubs.append(cc)
			if comp_clubs.size() < 2: continue
			var rows = eng.build_standings(comp_clubs, comp_matches)
			if rows.size() > 0:
				var champ = rows[0]
				var comp_season = context.get_season(season_id)
				var year = comp_season.Year if comp_season != null else ending_season.Year
				var exists = false
				for rec in context.champion_history:
					if rec.comp_id == comp.Id and rec.year == year:
						exists = true
						break
				if not exists:
					context.champion_history.append({
						"comp_id": comp.Id,
						"comp_name": comp.Name,
						"year": year,
						"club_id": champ.club_id,
						"club_name": champ.club_name,
						"points": champ.points,
						"played": champ.played,
						"wins": champ.wins,
						"draws": champ.draws,
						"losses": champ.losses,
						"goals_for": champ.goals_for,
						"goals_against": champ.goals_against
					})
					add_message("Campeao: " + champ.club_name + " (" + comp.Name + ")!")
	for c in context.clubs:
		c.LeaguePosition = 0
	var eng2 = LeagueEngine.new()
	for comp in context.competitions:
		if comp.Format != GameEnums.CompetitionFormat.League:
			continue
		if comp.CurrentSeasonId == "":
			continue
		var comp_season = context.get_season(comp.CurrentSeasonId)
		if comp_season == null:
			continue
		var comp_matches = []
		for m in context.matches:
			if m.CompetitionId == comp.Id and m.SeasonId == comp.CurrentSeasonId and m.IsPlayed:
				comp_matches.append(m)
		if comp_matches.size() == 0:
			continue
		var comp_clubs = []
		for cid in comp.ClubIds:
			var cc = context.get_club(cid)
			if cc != null:
				comp_clubs.append(cc)
		if comp_clubs.size() < 2:
			continue
		var rows = eng2.build_standings(comp_clubs, comp_matches)
		var total = rows.size()
		for r in rows:
			var rc = context.get_club(r.club_id)
			if rc != null:
				rc.LeaguePosition = r.position
				rc.PreviousSeasonPosition = r.position
				var prize = float(total - r.position + 1) / float(total) * 2000000.0
				rc.Budget += prize
				rc.Balance += prize * 0.5
				if rc.Id == player_club_id:
					_record_club_finance(rc.Id, GameEnums.FinanceType.PrizeMoney, prize, "Premiacao - " + comp.Name, {"year": ending_season.Year, "month": 12, "day": 15})
	# Evolui a comissao tecnica antes de aplicar acesso/queda e zerar as
	# estatisticas dos clubes usadas para calcular a performance da temporada.
	evolve_staff()
	if ending_season != null:
		var expiring_count = get_expiring_contracts().size()
		if expiring_count > 0:
			add_message(str(expiring_count) + " jogador(es) com contrato vencendo nesta temporada.")
		_process_contract_expirations(ending_season.Year)
	_apply_promotion_relegation()
	for c in context.clubs:
		c.FormHistory.clear()
		c.reset_season_stats()
	var season = get_current_season()
	if season != null:
		var pos = get_player_league_position()
		if pos <= 4: add_message("Classificado para competicao continental!")
		elif pos <= 10: add_message("Meio de tabela - temporada regular.")
		else: add_message("Temporada abaixo do esperado.")
	for p in context.players:
		p.reset_season_stats()
	generate_youth_player(club.Id)
	_retire_old_players()
	_replenish_ai_squads()
	_refresh_free_agent_pool()
	ensure_all_club_staff()
	add_message("Temporada encerrada! Iniciando proximo ano...")
	start_next_season()

func is_cup_active() -> bool:
	return is_cup_phase

func reset_cup_state():
	cup_competition_id = ""
	cup_season_id = ""
	cup_groups = []
	cup_group_qualified = []
	is_cup_phase = false

func _setup_cup_for_new_game():
	reset_cup_state()

	var cup_comp = Competition.new("copa_do_brasil", "Copa do Brasil", "Brazil", 1, GameEnums.CompetitionFormat.GroupStageKnockout)
	context.add_competition(cup_comp)
	cup_competition_id = cup_comp.Id

	var all_clubs = []
	for c in context.clubs:
		cup_comp.add_club(c.Id)
		var tier = 0
		var league = context.get_league(c.LeagueId)
		if league != null:
			tier = league.Tier - 1
		all_clubs.append({"club": c, "tier": tier})

	var eng = CupEngine.new()
	var tier0 = []
	var tier1 = []
	var tier2 = []
	for entry in all_clubs:
		match entry.tier:
			0: tier0.append(entry.club)
			1: tier1.append(entry.club)
			2: tier2.append(entry.club)
	cup_groups = eng.generate_groups(tier0, tier1, tier2)

	_create_cup_season(2026, cup_comp)

	_league_season_id = current_season_id
	is_cup_phase = true
	current_season_id = cup_season_id
	current_competition_id = cup_comp.Id

func _create_cup_season(year: int, cup_comp: Competition):
	if cup_comp == null:
		return
	var eng = CupEngine.new()
	var total_r = eng.total_rounds()
	var sid = cup_comp.Id + "_" + str(year)
	var start_date = {"year": year, "month": 1, "day": 10}
	var end_date = {"year": year, "month": 3, "day": 30}
	var season = Season.new(sid, cup_comp.Id, year, total_r, start_date, end_date)

	var cup_matches = eng.generate_group_matches(sid, cup_comp.Id, cup_groups)
	for m in cup_matches:
		season.add_match(m.Id)
		context.add_match(m)

	season.start()
	context.add_season(season)
	cup_comp.CurrentSeasonId = sid
	cup_comp.SeasonIds.append(sid)
	cup_season_id = sid

func _setup_cup_for_next_season(year: int):
	reset_cup_state()
	var cup_comp = context.get_competition("copa_do_brasil")
	if cup_comp == null:
		return

	cup_competition_id = cup_comp.Id
	var all_clubs = []
	for c in context.clubs:
		var tier = 0
		var league = context.get_league(c.LeagueId)
		if league != null:
			tier = league.Tier - 1
		all_clubs.append({"club": c, "tier": tier})

	var eng = CupEngine.new()
	var tier0 = []
	var tier1 = []
	var tier2 = []
	for entry in all_clubs:
		match entry.tier:
			0: tier0.append(entry.club)
			1: tier1.append(entry.club)
			2: tier2.append(entry.club)
	cup_groups = eng.generate_groups(tier0, tier1, tier2)
	_create_cup_season(year, cup_comp)
	is_cup_phase = true
	current_season_id = cup_season_id
	current_competition_id = cup_comp.Id

func get_cup_group_standings() -> Array:
	if cup_groups.size() == 0:
		return []
	var eng = CupEngine.new()
	return eng.compute_group_standings(cup_groups, context.matches, cup_season_id)

func finish_cup_and_start_league():
	_record_cup_champion()
	is_cup_phase = false
	cup_season_id = ""
	if _league_season_id != "":
		current_season_id = _league_season_id
		var league_season = context.get_season(_league_season_id)
		if league_season != null:
			var league_comp = context.get_competition(league_season.CompetitionId)
			if league_comp != null:
				current_competition_id = league_comp.Id
	add_message("Copa do Brasil encerrada! Inicio do Campeonato Brasileiro.")

func _record_cup_champion():
	var cup_season_obj = context.get_season(cup_season_id)
	if cup_season_obj == null:
		return
	var final_round = cup_season_obj.TotalRounds - 1
	var final_match = null
	for m in context.matches:
		if m.SeasonId == cup_season_id and m.Round == final_round and m.IsPlayed:
			final_match = m
			break
	if final_match == null:
		return
	var winner_id = final_match.winner_club_id()
	if winner_id == "":
		return
	var winner = context.get_club(winner_id)
	if winner == null:
		return

	var exists = false
	for rec in context.champion_history:
		if rec.comp_id == "copa_do_brasil" and rec.year == cup_season_obj.Year:
			exists = true
			break
	if not exists:
		var cup_played = 0
		var cup_wins = 0
		var cup_draws = 0
		var cup_losses = 0
		var cup_gf = 0
		var cup_ga = 0
		var cup_points = 0
		for m in context.matches:
			if m.SeasonId != cup_season_id or not m.IsPlayed:
				continue
			if m.HomeClubId != winner_id and m.AwayClubId != winner_id:
				continue
			cup_played += 1
			var is_home = m.HomeClubId == winner_id
			var gf = m.HomeScore if is_home else m.AwayScore
			var ga = m.AwayScore if is_home else m.HomeScore
			cup_gf += gf
			cup_ga += ga
			if gf > ga:
				cup_wins += 1
				cup_points += 3
			elif gf < ga:
				cup_losses += 1
			else:
				cup_draws += 1
				cup_points += 1
		context.champion_history.append({
			"comp_id": "copa_do_brasil",
			"comp_name": "Copa do Brasil",
			"year": cup_season_obj.Year,
			"club_id": winner_id,
			"club_name": winner.Name,
			"points": cup_points, "played": cup_played, "wins": cup_wins, "draws": cup_draws, "losses": cup_losses,
			"goals_for": cup_gf,
			"goals_against": cup_ga
		})
		add_message(winner.Name + " venceu a Copa do Brasil!")
	else:
		add_message("Copa do Brasil encerrada.")

func start_next_season():
	var season = get_current_season()
	if season == null:
		return
	var next_year = season.Year + 1
	var start_date = {"year": next_year, "month": 4, "day": 13}
	var end_date = {"year": next_year, "month": 12, "day": 15}
	for c in context.competitions:
		if c.Format != GameEnums.CompetitionFormat.League:
			continue
		var club_ids = c.ClubIds
		var n = club_ids.size()
		if n < 2:
			continue
		var total_rounds = (n - 1) * 2
		var new_season = Season.new(c.Id + "_" + str(next_year), c.Id, next_year, total_rounds, start_date, end_date)
		var clubs = []
		for cid in club_ids:
			var cl = context.get_club(cid)
			if cl != null:
				clubs.append(cl)
				new_season.add_club(cid)
		var engine = LeagueEngine.new()
		var fixture = engine.generate_fixture(c.Id, new_season.Id, clubs, start_date)
		for match in fixture.all_matches():
			new_season.add_match(match.Id)
			context.add_match(match)
		new_season.start()
		context.add_season(new_season)
		c.CurrentSeasonId = new_season.Id
		c.SeasonIds.append(new_season.Id)
		if c.Id == current_competition_id:
			_league_season_id = new_season.Id
	selected_starters.clear()
	add_message("Nova temporada " + str(next_year) + " iniciada!")

	_setup_cup_for_next_season(next_year)

# ── Sponsors ───────────────────────────────────────────────────────────────

func get_sponsor_service() -> SponsorService:
	return SponsorService.new()

func get_sponsor_offers() -> Array:
	var club = get_player_club()
	if club == null: return []
	var season = get_current_season()
	var year = season.Year if season != null else 2026
	var ss = get_sponsor_service()
	ss.expire_deals(club, year)
	return ss.generate_offers(club, year)

func accept_sponsor(offer) -> bool:
	var club = get_player_club()
	if club == null: return false
	var season = get_current_season()
	var year = season.Year if season != null else 2026
	var ss = get_sponsor_service()
	ss.accept_offer(club, offer, year)
	var s = offer.sponsor
	add_message("Acordo com " + s.Name + " fechado! (" + ("Master" if s.Category == 0 else "Secundario") + ")")
	return true

func cancel_sponsor(deal_id: String) -> bool:
	var club = get_player_club()
	if club == null: return false
	var ss = get_sponsor_service()
	return ss.cancel_deal(club, deal_id)

func get_active_sponsors() -> Array:
	var club = get_player_club()
	if club == null: return []
	var ss = get_sponsor_service()
	return ss.get_active_sponsors(club)

func get_sponsor_annual_revenue() -> float:
	var club = get_player_club()
	if club == null: return 0.0
	var ss = get_sponsor_service()
	return ss.get_sponsor_annual_revenue(club)

# ── Fan Mood & Board Pressure ──────────────────────────────────────────────

func calculate_fan_mood() -> int:
	var club = get_player_club()
	if club == null:
		return 3
	var pos = get_player_league_position()
	var total = get_total_rounds()
	if total <= 1:
		return 3
	var pct = float(pos) / float(total)
	if pct <= 0.15: return 0
	elif pct <= 0.30: return 1
	elif pct <= 0.50: return 2
	elif pct <= 0.75: return 3
	else: return 4

func calculate_board_pressure() -> int:
	var mood = calculate_fan_mood()
	var club = get_player_club()
	if club == null:
		return 0
	var avg_morale = 0
	var count = 0
	for pid in club.PlayerIds:
		var p = context.get_player(pid)
		if p != null:
			avg_morale += p.Morale
			count += 1
	if count > 0:
		avg_morale /= count
	if avg_morale < 30 and mood >= 3:
		return 4
	if avg_morale < 50 and mood >= 2:
		return 2
	return mood / 2
