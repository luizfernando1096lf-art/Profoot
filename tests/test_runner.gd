extends Node

# Testes de integração do Profoot (headless).
# Executar com:
#   godot --headless --path . res://tests/test_runner.tscn
# Usa apenas o slot de teste 98 e remove o arquivo ao final.

const GameEnums = preload("res://scripts/game/enums.gd")
const TEST_SLOT := 98
const TEST_SAVE_NAME := "Teste Automatizado"

var _checks := 0
var _failures := 0
var _expected_played := 0

func _ready():
	print("========================================")
	print(" PROFOOT - TESTES AUTOMATIZADOS")
	print("========================================")
	var start_ms := Time.get_ticks_msec()
	await _run_all()
	_cleanup()
	var elapsed := Time.get_ticks_msec() - start_ms
	print("----------------------------------------")
	print(" Checks: %d | Falhas: %d | Tempo: %d ms" % [_checks, _failures, elapsed])
	print(" RESULTADO: " + ("PASSOU" if _failures == 0 else "FALHOU"))
	print("========================================")
	get_tree().quit(0 if _failures == 0 else 1)

func _run_all():
	_section("Novo jogo")
	_test_new_game()
	if _failures > 0:
		return

	_section("Copa do Brasil")
	_test_cup_phase()
	if _failures > 0:
		return

	_section("Campeonato e estatisticas")
	_test_league_round()

	_section("Save / Load")
	_test_save_load()

	_section("UI")
	await _test_ui()

	_section("Fim de temporada")
	_test_end_season()

func _section(title: String):
	print("\n-- " + title + " --")

func _check(condition: bool, message: String):
	_checks += 1
	if not condition:
		_failures += 1
		print("  [FALHA] " + message)

func _test_new_game():
	var manager = NewGameManager.new()
	var comps = manager.create_game_world()
	var ctx = GameManager.context

	_check(comps.size() == 3, "3 competicoes de liga criadas")
	_check(ctx.clubs.size() == 60, "60 clubes criados")
	_check(ctx.competitions.size() == 3, "3 competicoes antes da Copa")
	_check(ctx.seasons.size() == 3, "3 temporadas de liga")
	_check(ctx.leagues.size() == 3, "3 ligas")
	_check(ctx.players.size() >= 1200, "mundo com pelo menos 1200 jogadores")
	_check(ctx.matches.size() == 1140, "1140 partidas de liga geradas")

	var squads_ok := true
	var staff_ok := true
	for club in ctx.clubs:
		if club.PlayerIds.size() < 18:
			squads_ok = false
		if GameManager.get_club_staff(club.Id).size() != 5:
			staff_ok = false
	_check(squads_ok, "todos os clubes com elenco minimo")
	_check(staff_ok, "todas as 5 funcoes de staff por clube")
	_check(ctx.staff_members.size() == 300, "300 membros de comissao tecnica")

	var league_comp = null
	for c in ctx.competitions:
		if c.Format == GameEnums.CompetitionFormat.League and c.Tier == 1:
			league_comp = c
			break
	_check(league_comp != null, "Serie A encontrada")
	if league_comp == null:
		return

	var club = ctx.get_club(league_comp.ClubIds[0])
	var season = ctx.get_season(league_comp.CurrentSeasonId)
	_check(club != null, "clube inicial encontrado")
	_check(season != null, "temporada inicial encontrada")
	if club == null or season == null:
		return

	GameManager.start_new_game(club, league_comp, season, TEST_SLOT, TEST_SAVE_NAME)
	ctx = GameManager.context

	_check(GameManager.is_cup_active(), "novo jogo comeca na Copa do Brasil")
	_check(GameManager.get_current_round() == 0, "temporada comeca na rodada inicial")
	_check(ctx.competitions.size() == 4, "Copa adicionada as competicoes")
	_check(ctx.seasons.size() == 4, "temporada da Copa criada")
	_check(GameManager.cup_groups.size() == 15, "15 grupos da Copa")
	_check(GameManager.get_round_matches(0).size() == 30, "30 partidas na rodada 1 da Copa")
	_check(GameManager.get_club_squad(GameManager.player_club_id).size() >= 18, "elenco do jogador valido")

func _test_cup_phase():
	var total = GameManager.get_total_rounds()
	_check(total == 7, "Copa com 7 rodadas (3 grupos + 4 mata-mata)")

	for r in range(total):
		var matches = GameManager.simulate_next_round()
		_check(matches.size() > 0, "rodada %d da Copa gerou partidas" % (r + 1))
		if matches.size() == 0:
			return
		var played_ok := true
		var detail_ok := true
		for m in matches:
			if not m.IsPlayed:
				played_ok = false
			if m.ResultDetail == null:
				detail_ok = false
		_check(played_ok, "todas as partidas da rodada %d jogadas" % (r + 1))
		_check(detail_ok, "todas as partidas da rodada %d com ResultDetail" % (r + 1))

	var cup_season = GameManager.get_current_season()
	_check(cup_season != null and cup_season.is_complete(), "Copa concluida")
	_check(GameManager.get_current_round() == total, "rodada final da Copa alcancada")

	GameManager.finish_cup_and_start_league()
	_check(not GameManager.is_cup_active(), "fase de Copa encerrada")
	var league_season = GameManager.get_current_season()
	_check(league_season != null and league_season.CompetitionId != "copa_do_brasil", "temporada de liga ativa")
	_check(GameManager.get_current_round() == 0, "liga comeca na rodada inicial")
	_check(GameManager.context.champion_history.size() >= 1, "campeao da Copa registrado")

func _test_league_round():
	var matches = GameManager.simulate_next_round()
	_check(matches.size() == 30, "30 partidas simuladas nas 3 ligas")
	_check(GameManager.get_current_round() == 1, "rodada da liga avancou")

	var rows = GameManager.get_league_standings()
	_check(rows.size() == 20, "classificacao com 20 clubes")

	var total_points := 0
	var total_gf := 0
	var total_ga := 0
	for row in rows:
		total_points += row.points
		total_gf += row.goals_for
		total_ga += row.goals_against
	_check(total_points >= 20 and total_points <= 30, "pontos distribuidos na rodada")
	_check(total_gf == total_ga, "gols marcados iguais aos sofridos")

	var next = GameManager.get_player_next_match()
	_check(next != null, "proxima partida do jogador encontrada")
	_check(GameManager.get_round_matches(1).size() == 30, "rodada seguinte com 30 partidas")
	_check(GameManager.is_transfer_window_open(), "janela de transferencias aberta no inicio")

	var played := 0
	var with_detail := 0
	for m in GameManager.context.matches:
		if m.IsPlayed:
			played += 1
			if m.ResultDetail != null:
				with_detail += 1
	_expected_played = played
	_check(played > 0, "partidas jogadas no mundo")
	_check(played == with_detail, "todas as partidas jogadas possuem detalhe")

func _test_save_load():
	var ctx = GameManager.context
	var before := {
		"clubs": ctx.clubs.size(),
		"players": ctx.players.size(),
		"competitions": ctx.competitions.size(),
		"seasons": ctx.seasons.size(),
		"matches": ctx.matches.size(),
		"transfers": ctx.transfers.size(),
		"contracts": ctx.contracts.size(),
		"finances": ctx.finances.size(),
		"staff": ctx.staff_members.size(),
		"round": GameManager.get_current_round(),
		"club": GameManager.player_club_id,
		"played": _expected_played,
	}

	_check(GameManager.save_game(TEST_SLOT), "save no slot de teste")
	_check(FileAccess.file_exists("user://saves/slot_%d.json" % TEST_SLOT), "arquivo de save criado")

	var info = SaveSystem.new().get_save_info(TEST_SLOT)
	_check(info.get("exists", false), "metadados do save legiveis")
	_check(int(info.get("round", -1)) == before.round, "rodada persistida no metadados")

	_check(GameManager.load_game(TEST_SLOT), "load do slot de teste")
	ctx = GameManager.context

	_check(ctx.clubs.size() == before.clubs, "clubes preservados")
	_check(ctx.players.size() == before.players, "jogadores preservados")
	_check(ctx.competitions.size() == before.competitions, "competicoes preservadas")
	_check(ctx.seasons.size() == before.seasons, "temporadas preservadas")
	_check(ctx.matches.size() == before.matches, "partidas preservadas")
	_check(ctx.transfers.size() == before.transfers, "transferencias preservadas")
	_check(ctx.contracts.size() == before.contracts, "contratos preservados")
	_check(ctx.finances.size() == before.finances, "financas preservadas")
	_check(ctx.staff_members.size() == before.staff, "comissao tecnica preservada")
	_check(GameManager.get_current_round() == before.round, "rodada preservada")
	_check(GameManager.player_club_id == before.club, "clube do jogador preservado")
	_check(not GameManager.is_cup_active(), "fase da temporada preservada")

	var played := 0
	var with_detail := 0
	var sample = null
	for m in ctx.matches:
		if m.IsPlayed:
			played += 1
			if m.ResultDetail != null:
				with_detail += 1
				if sample == null and m.is_club_participant(before.club):
					sample = m
	_check(played == before.played, "partidas jogadas preservadas")
	_check(with_detail == played, "detalhes das partidas preservados apos load")
	_check(sample != null, "partida do jogador com detalhe encontrada")
	if sample != null:
		_check(sample.ResultDetail.home_stats != null and sample.ResultDetail.away_stats != null, "estatisticas da partida preservadas")
		_check(sample.ResultDetail.events is Array, "eventos da partida preservados")
		_check(sample.ResultDetail.man_of_the_match != null, "melhor em campo preservado")

func _test_ui():
	var dash = load("res://scenes/ui/dashboard.tscn").instantiate()
	add_child(dash)
	await get_tree().process_frame
	await get_tree().process_frame

	var total = GameManager.get_total_rounds()
	var expected_round = mini(GameManager.get_current_round() + 1, maxi(total, 1))
	_check(dash.round_label.text == "Rodada %d/%d" % [expected_round, total], "label da rodada em base 1")

	var popup = dash.match_detail_popup
	_check(popup != null and popup.has_method("show_match"), "popup de partida com script anexado")
	_check(popup != null and not popup.visible, "popup de partida inicia oculto")

	if popup != null:
		var sample = null
		for m in GameManager.context.matches:
			if m.IsPlayed and m.is_club_participant(GameManager.player_club_id):
				sample = m
				break
		_check(sample != null, "partida jogada para abrir detalhe")
		if sample != null:
			dash._show_match_detail(sample)
			await get_tree().process_frame
			_check(popup.visible, "popup de partida abre")
			_check(popup.score_label.text != "", "placar exibido no popup")
			popup._on_close()
			_check(not popup.visible, "popup de partida fecha")

	var sel = load("res://scenes/ui/club_selection.tscn").instantiate()
	add_child(sel)
	await get_tree().process_frame
	await get_tree().process_frame

	_check(sel.all_buttons.size() == 60, "selecao lista 60 clubes de liga")
	var ids := {}
	var duplicated := false
	for entry in sel.all_buttons:
		if ids.has(entry.club.Id):
			duplicated = true
		ids[entry.club.Id] = true
	_check(not duplicated, "selecao sem clubes duplicados")

	dash.queue_free()
	sel.queue_free()
	await get_tree().process_frame

func _test_end_season():
	var ctx = GameManager.context
	var old_season = GameManager.get_current_season()
	_check(old_season != null, "temporada antes da transicao")
	if old_season == null:
		return
	var old_year = old_season.Year

	GameManager.end_season()
	ctx = GameManager.context
	var new_season = GameManager.get_current_season()

	_check(new_season != null, "temporada criada apos transicao")
	if new_season == null:
		return
	_check(new_season.Year == old_year + 1, "ano da temporada incrementado")
	_check(GameManager.is_cup_active(), "nova temporada inicia na Copa")
	_check(GameManager.get_current_round() == 0, "nova temporada na rodada inicial")
	_check(ctx.clubs.size() == 60, "60 clubes apos transicao")
	_check(ctx.competitions.size() == 4, "competicoes mantidas apos transicao")
	_check(ctx.seasons.size() == 8, "temporadas acumuladas apos transicao")
	_check(ctx.champion_history.size() >= 4, "campeoes registrados")
	_check(GameManager.get_club_squad(GameManager.player_club_id).size() >= 18, "elenco do jogador saudavel")

	var contracts_ok := true
	for p in ctx.players:
		if p.ClubId == "":
			continue
		if p.ContractEnd == null or int(p.ContractEnd.get("year", 0)) < new_season.Year:
			contracts_ok = false
			break
	_check(contracts_ok, "contratos validos apos transicao")

	var staff_ok := true
	var squads_ok := true
	for club in ctx.clubs:
		if GameManager.get_club_staff(club.Id).size() != 5:
			staff_ok = false
		if club.PlayerIds.size() < 11:
			squads_ok = false
	_check(staff_ok, "staff completo apos transicao")
	_check(squads_ok, "clubes com elenco jogavel apos transicao")

func _cleanup():
	var path := "user://saves/slot_%d.json" % TEST_SLOT
	if FileAccess.file_exists(path):
		var dir = DirAccess.open("user://saves")
		if dir != null:
			dir.remove("slot_%d.json" % TEST_SLOT)
	_check(not FileAccess.file_exists(path), "save de teste removido")
