extends Control

@onready var club_name_label = $TopBar/Margin/HBox/ClubName
@onready var competition_label = $TopBar/Margin/HBox/CompetitionLabel
@onready var round_label = $TopBar/Margin/HBox/RoundLabel
@onready var balance_label = $TopBar/Margin/HBox/BalanceLabel
@onready var nav_container = $MainHBox/Sidebar/Margin/VBox/NavContainer
@onready var page_container = $MainHBox/Content/Margin/ScrollContainer/PageContainer
@onready var match_detail_popup = $MatchDetailPopup
@onready var top_bar = $TopBar

var current_page: String = "dashboard"
var current_nav_key: String = ""
var _transfer_listing: Array = []
var _transfer_player_idx: int = -1
var _transfer_feedback: String = ""

const SIDEBAR_ITEMS = [
	{"key": "dashboard", "label": "Painel Principal", "icon": "📊"},
	{"key": "standings", "label": "Classificacao", "icon": "🏆"},
	{"key": "squad", "label": "Elenco / Tatica", "icon": "👥"},
	{"key": "staff", "label": "Comissao Tecnica", "icon": "👨‍🏫"},
	{"key": "youth", "label": "Categoria de Base", "icon": "🌱"},
	{"key": "matches", "label": "Partidas", "icon": "⚽"},
	{"key": "scorers", "label": "Artilheiros", "icon": "🎯"},
	{"key": "copa", "label": "Copa do Brasil", "icon": "🏆"},
	{"key": "champions", "label": "Campeoes", "icon": "🏆"},
	{"key": "transfers", "label": "Transferencias", "icon": "💰"},
	{"key": "sponsors", "label": "Patrocinadores", "icon": "🤝"},
	{"key": "finances", "label": "Financas", "icon": "📈"},
	{"key": "stadium", "label": "Estadio", "icon": "🏟️"},
	{"key": "training", "label": "Treinamento", "icon": "🏋️"},
	{"key": "injuries", "label": "Lesionados", "icon": "🏥"},
	{"key": "history", "label": "Historico", "icon": "📋"},
	{"key": "save", "label": "Salvar Jogo", "icon": "💾"},
	{"key": "resign", "label": "Pedir Demissao", "icon": "🚪"},
	{"key": "quit", "label": "Sair", "icon": "🚪"},
]

var THEME = ThemePalette

func _ready():
	_build_sidebar()
	_update_topbar()
	_show_dashboard()

func _build_sidebar():
	var parent = nav_container.get_parent()
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = 3
	scroll.size_flags_vertical = 3
	var idx = parent.get_children().find(nav_container)
	parent.remove_child(nav_container)
	scroll.add_child(nav_container)
	parent.add_child(scroll)
	parent.move_child(scroll, idx)
	var spacer = parent.find_child("Spacer", true, false)
	if spacer != null:
		spacer.size_flags_vertical = 0
	for c in nav_container.get_children():
		c.queue_free()
	for item in SIDEBAR_ITEMS:
		var btn = Button.new()
		btn.text = item.icon + "  " + item.label
		btn.pressed.connect(_on_nav.bind(item.key))
		THEME.style_sidebar_btn(btn, item.key == current_nav_key)
		btn.add_theme_color_override("font_hover_color", THEME.c("text_primary"))
		nav_container.add_child(btn)

func _highlight_sidebar(active_key: String):
	var children = nav_container.get_children()
	for i in range(children.size()):
		if children[i] is Button:
			var item = SIDEBAR_ITEMS[i]
			THEME.style_sidebar_btn(children[i], item.key == active_key)

func _on_nav(key: String):
	current_nav_key = key
	_highlight_sidebar(key)
	match key:
		"dashboard": _show_dashboard()
		"squad": get_tree().change_scene_to_file("res://scenes/ui/squad_screen.tscn")
		"standings": _show_standings()
		"staff": _show_staff()
		"youth": _show_youth()
		"matches": _show_matches()
		"scorers": _show_scorers()
		"copa": _show_copa()
		"champions": _show_champions()
		"transfers": _show_transfers()
		"sponsors": _show_sponsors()
		"finances": _show_finances()
		"stadium": _show_stadium()
		"training": _show_training()
		"injuries": _show_injuries()
		"history": _show_history()
		"save": _save_game()
		"resign": _resign()
		"quit": _quit_to_menu()

func _clear_page():
	for c in page_container.get_children():
		c.queue_free()

func _update_topbar():
	var club = GameManager.get_player_club()
	if club == null:
		return
	club_name_label.text = club.Name + " (" + club.ShortName + ")"

	var comp = GameManager.get_current_competition()
	if comp != null:
		competition_label.text = " | " + comp.display_name()

	var round = GameManager.get_current_round()
	var total = GameManager.get_total_rounds()
	if GameManager.is_cup_active():
		var group_round = mini(round, 3)
		if round < 3:
			round_label.text = "Grupo " + str(group_round + 1) + "/3"
		else:
			var ko_names = ["Oitavas", "Quartas", "Semi", "Final"]
			var ko_idx = round - 3
			var ko_name = ko_names[ko_idx] if ko_idx < ko_names.size() else "Mata-mata"
			round_label.text = ko_name + " (" + str(round + 1) + "/" + str(total) + ")"
	else:
		round_label.text = "Rodada " + str(mini(round + 1, maxi(total, 1))) + "/" + str(total)

	balance_label.text = THEME.format_money(club.Balance)
	var top_bg = $TopBar/TopBarBg
	if club.PrimaryColor != "":
		var pc = Color(club.PrimaryColor)
		top_bg.color = Color(pc.r * 0.15, pc.g * 0.15, pc.b * 0.15, 1)
		club_name_label.add_theme_color_override("font_color", pc)

func _page_title(text: String):
	var hb = HBoxContainer.new()
	var lbl = THEME.make_label(text, 20, THEME.c("text_primary"), true)
	hb.add_child(lbl)
	var spacer = Control.new()
	spacer.size_flags_horizontal = 3
	hb.add_child(spacer)
	page_container.add_child(hb)
	page_container.add_child(THEME.make_separator())

func _show_dashboard():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null:
		return

	_page_title("Painel do " + club.Name)

	var info_hb = HBoxContainer.new()
	info_hb.size_flags_horizontal = 3

	var pos = GameManager.get_player_league_position()
	if pos > 0:
		info_hb.add_child(THEME.make_info_card("CLASSIFICACAO", "#" + str(pos)))
	else:
		info_hb.add_child(THEME.make_info_card("CLASSIFICACAO", "N/A"))

	var next = GameManager.get_player_next_match()
	if next != null:
		var opp = GameManager.context.get_club(next.HomeClubId if next.AwayClubId == GameManager.player_club_id else next.AwayClubId)
		var venue = "Casa" if next.HomeClubId == GameManager.player_club_id else "Fora"
		info_hb.add_child(THEME.make_info_card("PROXIMO JOGO", opp.display_name()))
		info_hb.add_child(THEME.make_info_card("LOCAL", venue))
	else:
		info_hb.add_child(THEME.make_info_card("PROXIMO JOGO", "Sem jogos"))
		info_hb.add_child(THEME.make_info_card("LOCAL", "-"))

	info_hb.add_child(THEME.make_info_card("ELENCO", str(club.PlayerIds.size()) + " jog."))

	var mood_names = ["Euforico", "Feliz", "Neutro", "Insatisfeito", "Revoltado"]
	var pressure_names = ["Calmo", "Preocupado", "Perigo", "Queimado", "Demitido"]
	var fm = GameManager.calculate_fan_mood()
	var bp = GameManager.calculate_board_pressure()
	var fm_color = THEME.c("accent") if fm <= 1 else (THEME.c("warning") if fm <= 2 else THEME.c("danger"))
	var bp_color = THEME.c("accent") if bp <= 1 else (THEME.c("warning") if bp <= 2 else THEME.c("danger"))
	info_hb.add_child(THEME.make_info_card("TORCIDA", mood_names[fm], fm_color))
	info_hb.add_child(THEME.make_info_card("DIRETORIA", pressure_names[bp], bp_color))

	page_container.add_child(info_hb)

	var status_hb = HBoxContainer.new()
	var injured = GameManager.get_injured_players()
	var inj_str = str(injured.size()) + " lesionado(s)"
	if injured.size() > 0:
		inj_str += " - " + injured[0].display_name()
		if injured.size() > 1:
			inj_str += " +" + str(injured.size() - 1)
	var avg_morale = _calc_avg_morale()
	var morale_color = THEME.c("accent") if avg_morale >= 60 else (THEME.c("warning") if avg_morale >= 40 else THEME.c("danger"))
	var morale_lbl = THEME.make_label("Moral media: " + str(avg_morale) + "%", 12, morale_color)
	status_hb.add_child(THEME.make_label("🏥 " + inj_str, 12, THEME.c("danger") if injured.size() > 0 else THEME.c("text_secondary")))
	var spacer = Control.new()
	spacer.size_flags_horizontal = 3
	status_hb.add_child(spacer)
	status_hb.add_child(morale_lbl)
	page_container.add_child(status_hb)

	var cards_hb = HBoxContainer.new()
	cards_hb.size_flags_horizontal = 3

	var card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", THEME._card_style())
	card.size_flags_horizontal = 3

	var card_vb = VBoxContainer.new()
	var card_title = HBoxContainer.new()
	card_title.add_child(THEME.make_label("Proximas Partidas", 14, THEME.c("text_primary"), true))
	card_vb.add_child(card_title)
	card_vb.add_child(THEME.make_separator())

	var round = GameManager.get_current_round()
	var matches = GameManager.get_round_matches(round)
	if matches.size() == 0:
		matches = GameManager.get_round_matches(maxi(0, round - 1))
	var shown = 0
	for m in matches:
		if shown >= 5:
			break
		var is_player_match = m.is_club_participant(GameManager.player_club_id) if GameManager.player_club_id != "" else false
		if not is_player_match and shown >= 3:
			continue
		shown += 1
		var home = GameManager.context.get_club(m.HomeClubId)
		var away = GameManager.context.get_club(m.AwayClubId)
		var h = home.Name if home != null else "?"
		var a = away.Name if away != null else "?"
		var row = HBoxContainer.new()
		if is_player_match:
			var s = StyleBoxFlat.new()
			s.bg_color = THEME.c("table_highlight")
			s.content_margin_left = 4
			s.content_margin_top = 2
			s.content_margin_right = 4
			s.content_margin_bottom = 2
			row.add_theme_stylebox_override("panel", s)
		var mid_lbl = THEME.make_label(h + " vs " + a, 12)
		row.add_child(mid_lbl)
		if m.IsPlayed:
			var score_lbl = THEME.make_label(_score_display(m), 12, THEME.c("accent") if m.winner_club_id() == GameManager.player_club_id else (THEME.c("danger") if m.loser_club_id() == GameManager.player_club_id else THEME.c("text_primary")))
			row.add_child(score_lbl)
			var btn = Button.new()
			btn.text = "Ver"
			btn.flat = true
			btn.pressed.connect(_show_match_detail.bind(m))
			row.add_child(btn)
		else:
			var pend_lbl = THEME.make_label(" - pendente", 12, THEME.c("text_muted"))
			row.add_child(pend_lbl)
		var spacer2 = Control.new()
		spacer2.size_flags_horizontal = 3
		row.add_child(spacer2)
		card_vb.add_child(row)
	if shown == 0:
		card_vb.add_child(THEME.make_label("Nenhuma partida nesta rodada.", 11, THEME.c("text_muted")))

	card.add_child(card_vb)
	cards_hb.add_child(card)

	var news_card = PanelContainer.new()
	news_card.add_theme_stylebox_override("panel", THEME._card_style())
	news_card.size_flags_horizontal = 3
	var news_vb = VBoxContainer.new()
	var news_title = HBoxContainer.new()
	news_title.add_child(THEME.make_label("Mensagens", 14, THEME.c("text_primary"), true))
	news_vb.add_child(news_title)
	news_vb.add_child(THEME.make_separator())

	var msgs = GameManager.messages
	var start_idx = maxi(0, msgs.size() - 5)
	for i in range(start_idx, msgs.size()):
		var m = msgs[i]
		news_vb.add_child(THEME.make_label("[Rod. " + str(m.round + 1) + "] " + m.text, 11))

	if msgs.size() > 5:
		news_vb.add_child(THEME.make_label("... (" + str(msgs.size() - 5) + " mais)", 10, THEME.c("text_muted")))

	news_card.add_child(news_vb)
	cards_hb.add_child(news_card)

	page_container.add_child(cards_hb)

	var avanco = Button.new()
	avanco.text = "AVANCAR PARA PROXIMA PARTIDA"
	THEME.style_primary_btn(avanco)
	avanco.pressed.connect(_on_avancar)
	page_container.add_child(avanco)

func _show_sponsors():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null: return
	_page_title("Patrocinadores do " + club.Name)

	var spon_rev = GameManager.get_sponsor_annual_revenue()
	page_container.add_child(THEME.make_label("Receita anual de patrocinios: " + THEME.format_money(spon_rev), 14, THEME.c("accent")))

	var active = GameManager.get_active_sponsors()
	if active.size() > 0:
		page_container.add_child(THEME.make_label("Patrocinios Ativos:", 15, THEME.c("text_primary"), true))
		var cols = ["Empresa", "Tipo", "Valor/Mes", "Valor/Ano", "Inicio", "Fim", ""]
		var widths = [200, 100, 90, 90, 50, 50, 60]
		page_container.add_child(THEME.make_table_header(cols, widths))
		var season = GameManager.get_current_season()
		var cur_year = season.Year if season != null else 2026
		for i in range(active.size()):
			var d = active[i]
			var tipo = "Master" if d.Category == 0 else "Secundario"
			var even = i % 2 == 1
			var vals = [d.SponsorName, tipo, THEME.format_money(d.MonthlyValue), THEME.format_money(d.annual_value()), str(d.StartSeason), str(d.end_season())]
			var row = THEME.make_table_row(vals, widths, false, even)
			if d.is_expired(cur_year):
				var exp_lbl = THEME.make_label("Vencido", 11, THEME.c("danger"))
				row.add_child(exp_lbl)
			else:
				var cancel_btn = Button.new()
				cancel_btn.text = "Cancelar"
				cancel_btn.custom_minimum_size = Vector2(60, 28)
				THEME.style_danger_btn(cancel_btn)
				cancel_btn.pressed.connect(_cancel_sponsor.bind(d.Id))
				row.add_child(cancel_btn)
			page_container.add_child(row)
		page_container.add_child(THEME.make_separator())

	page_container.add_child(THEME.make_label("Ofertas Disponiveis:", 15, THEME.c("text_primary"), true))
	var offers = GameManager.get_sponsor_offers()
	if offers.size() == 0:
		page_container.add_child(THEME.make_label("Nenhuma oferta disponivel no momento.", 12, THEME.c("text_muted")))
	else:
		var ocols = ["Empresa", "Setor", "Tipo", "Valor/Mes", "Valor/Ano", "Duracao", ""]
		var owidths = [200, 120, 100, 90, 90, 60, 80]
		page_container.add_child(THEME.make_table_header(ocols, owidths))
		var current_master = 0
		var current_sec = 0
		for d in active:
			if d.Category == 0: current_master += 1
			else: current_sec += 1
		var max_master = 1
		var max_sec = 4
		for i in range(offers.size()):
			var o = offers[i]
			var s = o.sponsor
			var is_master = o.is_master
			var tipo = "Master" if is_master else "Secundario"
			var can_sign = (is_master and current_master < max_master) or (!is_master and current_sec < max_sec)
			var even = i % 2 == 1
			var vals = [s.Name, s.Industry, tipo, THEME.format_money(o.monthly_value), THEME.format_money(o.annual_value), str(o.duration) + " anos"]
			var row = THEME.make_table_row(vals, owidths, false, even)
			if can_sign:
				var sign_btn = Button.new()
				sign_btn.text = "Fechar Acordo"
				sign_btn.custom_minimum_size = Vector2(80, 28)
				THEME.style_primary_btn(sign_btn)
				sign_btn.pressed.connect(_accept_sponsor.bind(o))
				row.add_child(sign_btn)
			else:
				var limit_lbl = THEME.make_label("Limite atingido", 11, THEME.c("text_muted"))
				row.add_child(limit_lbl)
			page_container.add_child(row)

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _accept_sponsor(offer):
	GameManager.accept_sponsor(offer)
	_show_sponsors()

func _cancel_sponsor(deal_id: String):
	GameManager.cancel_sponsor(deal_id)
	_show_sponsors()

func _show_finances():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null:
		return
	_page_title("Financas do " + club.Name)

	var spon_annual = GameManager.get_sponsor_annual_revenue()
	var card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", THEME._card_style())
	var grid = VBoxContainer.new()
	var cols = [
		["Orcamento", THEME.format_money(club.Budget)],
		["Saldo em Caixa", THEME.format_money(club.Balance)],
		["Folha Salarial (semana)", THEME.format_money(GameManager.get_weekly_wage_bill())],
		["Folha da Comissao (semana)", THEME.format_money(GameManager.get_weekly_staff_wage_bill())],
		["Receita de Publico (estimada)", THEME.format_money(int(club.get_stadium_total_seats() * 0.75 * 30))],
		["Receita de Patrocinios (ano)", THEME.format_money(spon_annual)],
		["Contratos vencendo", str(GameManager.get_expiring_contracts().size())],
		["Reputacao", str(club.Reputation)],
		["Torcida", str(club.FanBase)],
	]
	for row in cols:
		var hb = HBoxContainer.new()
		hb.add_child(THEME.make_label(row[0], 12, THEME.c("text_secondary")))
		var spacer = Control.new()
		spacer.size_flags_horizontal = 3
		hb.add_child(spacer)
		hb.add_child(THEME.make_label(row[1], 12, THEME.c("text_primary")))
		grid.add_child(hb)
	card.add_child(grid)
	page_container.add_child(card)

	var ledger = GameManager.get_recent_finances(12)
	if ledger.size() > 0:
		page_container.add_child(THEME.make_separator())
		page_container.add_child(THEME.make_label("Extrato Recente", 15, THEME.c("text_primary"), true))
		var lcols = ["Tipo", "Data", "Descricao", "Valor"]
		var lwidths = [160, 60, 300, 110]
		page_container.add_child(THEME.make_table_header(lcols, lwidths))
		var li = 0
		for rec in ledger:
			var amount_str = ("+" if rec.amount >= 0 else "") + THEME.format_money(rec.amount)
			var date_str = str(rec.date.get("day", 1)) + "/" + str(rec.date.get("month", 1))
			var lrow = THEME.make_table_row([GameManager.get_finance_type_name(rec.type), date_str, rec.description, amount_str], lwidths, false, li % 2 == 1)
			page_container.add_child(lrow)
			li += 1

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _show_stadium():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null: return
	_page_title("Estadio do " + club.Name)

	var info_card = PanelContainer.new()
	info_card.add_theme_stylebox_override("panel", THEME._card_style())
	var info_vb = VBoxContainer.new()
	info_vb.add_child(THEME.make_label("Nome: " + club.StadiumName, 14, THEME.c("text_primary")))
	info_vb.add_child(THEME.make_label("Capacidade Total: " + str(club.get_stadium_total_seats()) + " lugares", 12, THEME.c("text_secondary")))
	info_vb.add_child(THEME.make_label("Torcida: " + str(club.FanBase), 12, THEME.c("text_secondary")))
	info_card.add_child(info_vb)
	page_container.add_child(info_card)

	var base_rev = int(club.StadiumCapacity * 0.75 * 30)
	var general_add = club.StadiumGeneralLevel * 2000 * 0.75 * 30
	var vip_add = club.StadiumVipLevel * 200 * 0.75 * 80
	var suite_add = club.StadiumSuiteLevel * 20 * 0.75 * 500
	var parking_add = club.StadiumParkingLevel * 500 * 0.75 * 20
	var total_rev = base_rev + general_add + vip_add + suite_add + parking_add

	var rev_label = THEME.make_label("Receita de Publico Estimada por Partida: " + THEME.format_money(total_rev), 13, THEME.c("accent"))
	page_container.add_child(rev_label)

	page_container.add_child(THEME.make_separator())
	page_container.add_child(THEME.make_label("Melhorias do Estadio:", 15, THEME.c("text_primary"), true))

	var upgrades = [
		{"key": "general", "name": "Capacidade Geral", "desc": "+2.000 lugares"},
		{"key": "vip", "name": "Cadeiras Cativas (VIP)", "desc": "+200 cadeiras VIP"},
		{"key": "suite", "name": "Camarotes", "desc": "+20 camarotes"},
		{"key": "parking", "name": "Estacionamento", "desc": "+500 vagas"},
	]

	var cols = ["Melhoria", "Nivel", "Beneficio", "Custo", ""]
	var widths = [200, 80, 180, 120, 100]
	page_container.add_child(THEME.make_table_header(cols, widths))

	for i in range(upgrades.size()):
		var u = upgrades[i]
		var lvl = 0
		match u.key:
			"general": lvl = club.StadiumGeneralLevel
			"vip": lvl = club.StadiumVipLevel
			"suite": lvl = club.StadiumSuiteLevel
			"parking": lvl = club.StadiumParkingLevel
		var cost = club.get_stadium_upgrade_cost(u.key)
		var cost_str = THEME.format_money(cost) if cost >= 0 else "MAX"
		var lvl_str = str(lvl) + "/5"
		var even = i % 2 == 1
		var vals = [u.name, lvl_str, u.desc, cost_str]
		var row = THEME.make_table_row(vals, widths, false, even)

		if cost >= 0 and club.Budget >= cost:
			var btn = Button.new()
			btn.text = "Investir"
			btn.custom_minimum_size = Vector2(100, 28)
			THEME.style_primary_btn(btn)
			var captured_key = u.key
			btn.pressed.connect(_apply_stadium_upgrade.bind(captured_key))
			row.add_child(btn)
		elif lvl >= 5:
			var max_lbl = THEME.make_label("Maximo", 11, THEME.c("text_muted"))
			row.add_child(max_lbl)
		else:
			var no_funds = THEME.make_label("Sem orcamento", 11, THEME.c("danger"))
			row.add_child(no_funds)
		page_container.add_child(row)

	page_container.add_child(THEME.make_label("Orcamento: " + THEME.format_money(club.Budget), 12, THEME.c("text_secondary")))

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _apply_stadium_upgrade(upgrade_type: String):
	var club = GameManager.get_player_club()
	if club == null: return
	var cost = club.get_stadium_upgrade_cost(upgrade_type)
	if club.apply_stadium_upgrade(upgrade_type):
		var names = {"general": "Capacidade Geral", "vip": "Cadeiras VIP", "suite": "Camarotes", "parking": "Estacionamento"}
		GameManager.log_finance(GameEnums.FinanceType.StadiumCosts, -cost, "Melhoria: " + names.get(upgrade_type, upgrade_type))
		GameManager.add_message("Melhoria concluida: " + names.get(upgrade_type, upgrade_type) + "!")
	else:
		GameManager.add_message("Falha na melhoria: orcamento insuficiente.")
	_show_stadium()
	_update_topbar()

func _show_cup_group_standings():
	_page_title("Copa do Brasil - Grupos")
	var groups = GameManager.get_cup_group_standings()
	if groups.size() == 0:
		page_container.add_child(THEME.make_label("Nenhum dado disponivel.", 12, THEME.c("text_muted")))
		return

	var cols = ["#", "Clube", "P", "J", "V", "E", "D", "GP", "GC", "SG"]
	var widths = [30, 200, 35, 30, 30, 30, 30, 35, 35, 35]

	var grid = VBoxContainer.new()
	page_container.add_child(grid)

	for gd in groups:
		var gi = gd.group_index
		var rows = gd.standings
		if rows.size() == 0:
			continue

		var group_header = THEME.make_label("Grupo " + str(gi + 1), 14, THEME.c("accent"), true)
		grid.add_child(group_header)
		grid.add_child(THEME.make_table_header(cols, widths))

		for i in range(rows.size()):
			var r = rows[i]
			var is_player = r.club_id == GameManager.player_club_id
			var fc = THEME.c("accent_text") if is_player else THEME.c("text_primary")
			var gd_v = r.goals_for - r.goals_against
			var gd_str = "+" + str(gd_v) if gd_v > 0 else str(gd_v)
			var vals = [str(i + 1) + "º", r.club_name, r.points, r.played, r.wins, r.draws, r.losses, r.goals_for, r.goals_against, gd_str]
			var row = THEME.make_table_row(vals, widths, is_player, i % 2 == 1, fc)
			grid.add_child(row)

		grid.add_child(THEME.make_separator())

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	grid.add_child(back)

func _show_standings():
	_clear_page()
	_update_topbar()
	_page_title("Classificacao")

	var league_opts = OptionButton.new()
	league_opts.add_item("Selecione a divisao", -1)
	var selected_idx = -1
	var idx = 1
	for l in GameManager.context.leagues:
		league_opts.add_item(l.Name, idx - 1)
		if l.Id == GameManager.current_league_id:
			selected_idx = idx - 1
		idx += 1
	if selected_idx >= 0:
		league_opts.selected = selected_idx + 1
	league_opts.item_selected.connect(_on_league_selected)
	THEME.style_input(league_opts)
	page_container.add_child(league_opts)

	_render_standings(GameManager.current_league_id)

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _on_league_selected(index: int):
	var leagues = GameManager.context.leagues
	var league_idx = index - 1
	if league_idx < 0 or league_idx >= leagues.size():
		return
	var league_id = leagues[league_idx].Id
	_render_standings(league_id)

func _render_standings(league_id: String):
	var existing = page_container.find_child("StandingsContent", true, false)
	if existing != null:
		existing.queue_free()

	if league_id == "" or not GameManager.is_game_active():
		var lbl = THEME.make_label("Nenhum jogo ativo. Inicie ou carregue um jogo primeiro.", 12, THEME.c("text_muted"))
		lbl.name = "StandingsContent"
		page_container.add_child(lbl)
		return

	var rows = GameManager.get_standings_for_league(league_id)
	if rows.size() == 0:
		var lbl = THEME.make_label("Nenhum dado disponivel para esta divisao.", 12, THEME.c("text_muted"))
		lbl.name = "StandingsContent"
		page_container.add_child(lbl)
		return

	if rows.size() > 0 and rows[0].played == 0 and rows[0].points == 0:
		var lbl = THEME.make_label("Nenhuma partida da liga foi disputada ainda. Conclua a Copa do Brasil primeiro.", 12, THEME.c("text_muted"))
		lbl.name = "StandingsContent"
		page_container.add_child(lbl)
		return

	var container = VBoxContainer.new()
	container.name = "StandingsContent"
	container.size_flags_horizontal = 3
	container.size_flags_vertical = 3
	page_container.add_child(container)

	var cols = ["#", "Clube", "P", "J", "V", "E", "D", "GP", "GC", "SG"]
	var widths = [30, 250, 35, 30, 30, 30, 30, 35, 35, 35]

	var header = THEME.make_table_header(cols, widths)
	container.add_child(header)

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = 3
	container.add_child(scroll)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = 3
	scroll.add_child(list)

	var total = rows.size()
	var green_color = Color("#1a5a30")
	var yellow_color = Color("#4a3f20")
	var red_color = Color("#4a2020")

	for i in range(rows.size()):
		var r = rows[i]
		var is_player = r.club_id == GameManager.player_club_id
		var bg = Color.TRANSPARENT
		var font_color = THEME.c("text_primary")
		if is_player:
			bg = THEME.c("table_highlight")
			font_color = THEME.c("accent_text")
		elif r.position == 1:
			bg = green_color
		elif r.position >= total - 3:
			bg = red_color
		elif r.position <= 8:
			bg = yellow_color

		var vals = [str(r.position) + "º", r.club_name, r.points, r.played, r.wins, r.draws, r.losses, r.goals_for, r.goals_against, r.goal_difference()]
		var row
		if bg.a > 0:
			row = THEME.make_table_row_status(vals, widths, bg, is_player, font_color)
		else:
			row = THEME.make_table_row(vals, widths, is_player, i % 2 == 1, font_color)
		list.add_child(row)

func _show_matches():
	_clear_page()
	_update_topbar()
	_page_title("Partidas")

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = 3
	page_container.add_child(scroll)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = 3
	scroll.add_child(list)

	var all_matches = GameManager.context.matches.duplicate()
	all_matches.sort_custom(func(a, b): return b.Round - a.Round)
	var shown = 0
	for m in all_matches:
		if m.SeasonId != GameManager.current_season_id:
			continue
		if !m.is_club_participant(GameManager.player_club_id):
			continue
		if shown >= 30:
			break
		shown += 1
		var home = GameManager.context.get_club(m.HomeClubId)
		var away = GameManager.context.get_club(m.AwayClubId)
		var h = home.Name if home != null else "?"
		var a = away.Name if away != null else "?"
		var txt = "Rod." + str(m.Round + 1) + ": " + h + " " + _score_display(m) + " " + a
		if m.IsPlayed:
			if m.winner_club_id() == GameManager.player_club_id: txt += " ✓"
			elif m.loser_club_id() == GameManager.player_club_id: txt += " ✗"
			else: txt += " ="
		else:
			txt += " (pendente)"
		var ml = THEME.make_label(txt, 12)
		if m.is_club_participant(GameManager.player_club_id):
			var s = StyleBoxFlat.new()
			s.bg_color = THEME.c("table_highlight")
			s.content_margin_left = 4
			s.content_margin_top = 2
			s.content_margin_right = 4
			s.content_margin_bottom = 2
			ml.add_theme_stylebox_override("normal", s)
		list.add_child(ml)

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _show_transfers():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null:
		return
	_page_title("Mercado de Transferencias")

	var max_squad = 35
	var budget_lbl = THEME.make_label("Orcamento: " + THEME.format_money(club.Budget) + " | Saldo: " + THEME.format_money(club.Balance) + " | Elenco: " + str(club.PlayerIds.size()) + "/" + str(max_squad), 12, THEME.c("text_secondary"))
	page_container.add_child(budget_lbl)
	if GameManager.is_transfer_window_open():
		page_container.add_child(THEME.make_label("Janela de transferencias aberta.", 12, THEME.c("accent")))
	else:
		page_container.add_child(THEME.make_label("Janela de transferencias fechada. Apenas agentes livres podem ser contratados.", 12, THEME.c("warning")))

	if _transfer_feedback != "":
		var fb = THEME.make_label(_transfer_feedback, 12, THEME.c("accent"))
		page_container.add_child(fb)
		_transfer_feedback = ""

	var filter_row = HBoxContainer.new()
	var pos_filter = OptionButton.new()
	pos_filter.add_item("Todas posicoes", -1)
	pos_filter.add_item("Goleiro", 0)
	pos_filter.add_item("Defensor", 1)
	pos_filter.add_item("Meia", 2)
	pos_filter.add_item("Atacante", 3)
	THEME.style_input(pos_filter)
	filter_row.add_child(pos_filter)

	var min_ovr = SpinBox.new()
	min_ovr.min_value = 1
	min_ovr.max_value = 99
	min_ovr.value = 1
	min_ovr.custom_minimum_size = Vector2(70, 0)
	filter_row.add_child(THEME.make_label("Ovr:", 12, THEME.c("text_secondary")))
	filter_row.add_child(min_ovr)

	var max_ovr = SpinBox.new()
	max_ovr.min_value = 1
	max_ovr.max_value = 99
	max_ovr.value = 99
	max_ovr.custom_minimum_size = Vector2(70, 0)
	filter_row.add_child(THEME.make_label("-", 12, THEME.c("text_secondary")))
	filter_row.add_child(max_ovr)

	var free_ck = CheckBox.new()
	free_ck.text = "Agentes Livres"
	free_ck.button_pressed = true
	filter_row.add_child(free_ck)

	var search_btn = Button.new()
	search_btn.text = "Buscar"
	THEME.style_secondary_btn(search_btn)
	filter_row.add_child(search_btn)
	page_container.add_child(filter_row)

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = 3
	page_container.add_child(scroll)
	var list = VBoxContainer.new()
	list.name = "TransferList"
	list.size_flags_horizontal = 3
	scroll.add_child(list)

	var cols = ["Nome", "Nac", "Pos", "Ovr", "Idade", "Salario", "Valor", ""]
	var widths = [150, 35, 45, 35, 40, 80, 80, 80]
	list.add_child(THEME.make_table_header(cols, widths))

	search_btn.pressed.connect(_do_transfer_search.bind(pos_filter, min_ovr, max_ovr, free_ck))
	_do_transfer_search(pos_filter, min_ovr, max_ovr, free_ck)

func _render_transfer_list(container: VBoxContainer):
	for c in container.get_children():
		if container.get_children().find(c) > 0:
			c.queue_free()
	var idx = 0
	var pos_names = ["GOL", "DEF", "MEI", "ATA"]
	for entry in _transfer_listing:
		var p = entry.player
		var even = idx % 2 == 1
		var nat = p.Nationality if p.Nationality != "" else "BRA"
		if nat.length() > 4:
			nat = nat.left(4) + "."
		var vals = [p.display_name(), nat, pos_names[p.Position] if p.Position >= 0 and p.Position < pos_names.size() else "?", str(p.overall()), str(p.Age), THEME.format_money(p.Wage), THEME.format_money(entry.fee)]
		var widths = [150, 35, 45, 35, 40, 80, 80]
		var row = THEME.make_table_row(vals, widths, false, even)

		var buy_btn = Button.new()
		buy_btn.text = "Contratar" if entry.free else "Comprar"
		buy_btn.custom_minimum_size = Vector2(80, 28)
		var captured_idx = idx
		buy_btn.pressed.connect(_attempt_buy.bind(captured_idx))
		THEME.style_primary_btn(buy_btn)
		buy_btn.custom_minimum_size = Vector2(80, 30)
		if not entry.free and not GameManager.is_transfer_window_open():
			buy_btn.disabled = true
			buy_btn.text = "Fechada"
		row.add_child(buy_btn)
		container.add_child(row)
		idx += 1

	if _transfer_listing.size() == 0:
		container.add_child(THEME.make_label("Nenhum jogador encontrado.", 12, THEME.c("text_muted")))

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	container.add_child(back)

func _do_transfer_search(pos_filter: OptionButton, min_ovr: SpinBox, max_ovr: SpinBox, free_ck: CheckBox):
	var club = GameManager.get_player_club()
	if club == null: return
	var pos = pos_filter.get_selected_id()
	var min_o = int(min_ovr.value)
	var max_o = int(max_ovr.value)
	var show_free = free_ck.button_pressed
	var max_squad = 35
	_transfer_listing.clear()
	for p in GameManager.context.players:
		if p.ClubId == GameManager.player_club_id: continue
		var ovr = p.overall()
		if ovr < min_o or ovr > max_o: continue
		if pos >= 0 and p.Position != pos: continue
		if club.PlayerIds.size() >= max_squad: continue
		if p.ClubId == "":
			if not show_free: continue
			var fee = 0.0
			_transfer_listing.append({"player": p, "fee": fee, "free": true})
		else:
			var seller = GameManager.context.get_club(p.ClubId)
			if seller == null or seller.PlayerIds.size() <= 16: continue
			var fee = TransferService.new().calculate_minimum_fee(p, seller)
			if fee > club.Budget: continue
			_transfer_listing.append({"player": p, "fee": fee, "free": false})
	_transfer_listing.sort_custom(func(a, b): return a.player.overall() > b.player.overall())
	_transfer_listing = _transfer_listing.slice(0, 40)
	var scroll = page_container.find_child("TransferList", true, false)
	if scroll != null:
		_render_transfer_list(scroll)

func _attempt_buy(idx: int):
	if idx < 0 or idx >= _transfer_listing.size():
		_transfer_feedback = "Erro: lista desatualizada. Busque novamente."
		GameManager.add_message(_transfer_feedback)
		_show_transfers()
		return
	var entry = _transfer_listing[idx]
	var player = entry.player
	var buyer = GameManager.get_player_club()
	if buyer == null:
		_transfer_feedback = "Erro: clube do jogador nao encontrado."
		GameManager.add_message(_transfer_feedback)
		_show_transfers()
		return
	var ts = TransferService.new()
	var cur_year = GameManager.get_current_season().Year if GameManager.get_current_season() != null else 2026

	if entry.free:
		if buyer.PlayerIds.size() >= 35:
			_transfer_feedback = "Elenco cheio! (" + str(buyer.PlayerIds.size()) + "/35)"
			GameManager.add_message(_transfer_feedback)
		elif player.ClubId != "":
			_transfer_feedback = player.display_name() + " nao esta mais disponivel como agente livre."
			GameManager.add_message(_transfer_feedback)
		else:
			var new_wage = maxf(500.0, round(player.Wage * 1.2 / 100.0) * 100.0)
			var signing_fee = new_wage * 4.0
			if buyer.Budget < signing_fee:
				signing_fee = 0.0
			if ts.sign_free_agent(buyer, player, new_wage, 3, {"year": cur_year, "month": 6, "day": 1}, GameManager.context, signing_fee):
				_transfer_feedback = player.display_name() + " contratado como agente livre! Salario: " + THEME.format_money(new_wage) + "/sem"
				GameManager.add_message(_transfer_feedback)
			else:
				_transfer_feedback = "Nao foi possivel contratar " + player.display_name() + " como agente livre."
				GameManager.add_message(_transfer_feedback)
		_show_transfers()
		_update_topbar()
		return

	if not GameManager.is_transfer_window_open():
		_transfer_feedback = "Janela de transferencias fechada. Contrate apenas agentes livres."
		GameManager.add_message(_transfer_feedback)
		_show_transfers()
		return

	if player.ClubId == "":
		_transfer_feedback = player.display_name() + " agora e agente livre! Busque na aba de Agentes Livres."
		GameManager.add_message(_transfer_feedback)
		_show_transfers()
		return

	var seller = GameManager.context.get_club(player.ClubId)
	if seller == null:
		_transfer_feedback = "Erro: clube vendedor de " + player.display_name() + " nao encontrado."
		GameManager.add_message(_transfer_feedback)
		_show_transfers()
		return
	if seller.PlayerIds.size() <= 16:
		_transfer_feedback = player.display_name() + " nao pode ser transferido: elenco do vendedor muito reduzido."
		GameManager.add_message(_transfer_feedback)
		_show_transfers()
		return

	var offer = {"fee": entry.fee, "wage": player.Wage * 1.1, "contract_years": 3}
	var result = ts.make_offer(buyer, seller, player, offer, GameManager.is_transfer_window_open())
	match result.outcome:
		"accepted":
			var ok = ts.complete_transfer(offer, buyer, seller, player, {"year": cur_year, "month": 6, "day": 1}, GameManager.context)
			if ok:
				_transfer_feedback = player.display_name() + " contratado por " + THEME.format_money(entry.fee) + "! Saldo: " + THEME.format_money(buyer.Budget)
			else:
				_transfer_feedback = "Transferencia de " + player.display_name() + " nao foi concluida (orcamento ou elenco)."
			GameManager.add_message(_transfer_feedback)
		"counter":
			var counter = result.counter_offer
			if counter != null and buyer.Budget >= counter.fee:
				var co = {"fee": counter.fee, "wage": counter.wage, "contract_years": 3}
				var cr = ts.make_offer(buyer, seller, player, co, GameManager.is_transfer_window_open())
				if cr.outcome == "accepted":
					var ok2 = ts.complete_transfer(co, buyer, seller, player, {"year": cur_year, "month": 6, "day": 1}, GameManager.context)
					if ok2:
						_transfer_feedback = player.display_name() + " contratado por " + THEME.format_money(counter.fee) + "! Saldo: " + THEME.format_money(buyer.Budget)
					else:
						_transfer_feedback = "Transferencia de " + player.display_name() + " nao foi concluida (orcamento ou elenco)."
					GameManager.add_message(_transfer_feedback)
				else:
					_transfer_feedback = "Negociacao por " + player.display_name() + " falhou: " + cr.get("message", "oferta recusada")
					GameManager.add_message(_transfer_feedback)
			else:
				_transfer_feedback = "Contra-proposta de " + THEME.format_money(counter.fee if counter != null else 0) + " acima do orcamento"
				GameManager.add_message(_transfer_feedback)
		"player_rejected":
			_transfer_feedback = player.display_name() + " recusou a transferencia (nao quer jogar no seu clube)"
			GameManager.add_message(_transfer_feedback)
		"budget_insufficient":
			_transfer_feedback = "Orcamento insuficiente para " + player.display_name() + " (custa " + THEME.format_money(entry.fee) + ")"
			GameManager.add_message(_transfer_feedback)
		_:
			var msg = result.get("message", "Oferta recusada")
			_transfer_feedback = player.display_name() + ": " + msg
			GameManager.add_message(_transfer_feedback)
	_show_transfers()
	_update_topbar()

func _show_injuries():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null: return
	_page_title("Lesionados")

	var injured = GameManager.get_injured_players()
	if injured.size() == 0:
		page_container.add_child(THEME.make_label("Nenhum jogador lesionado. ✅", 13, THEME.c("accent")))
	else:
		var cols = ["Jogador", "Pos", "Ovr", "Dias Restantes"]
		var widths = [200, 50, 40, 100]
		page_container.add_child(THEME.make_table_header(cols, widths))
		var pos_names = ["GOL", "DEF", "MEI", "ATA"]
		for i in range(injured.size()):
			var p = injured[i]
			var pos = pos_names[p.Position] if p.Position >= 0 and p.Position < pos_names.size() else "?"
			var row = THEME.make_table_row([p.display_name(), pos, str(p.overall()), str(p.InjuryDaysRemaining) + " dias"], widths, false, i % 2 == 1)
			page_container.add_child(row)

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _show_history():
	_clear_page()
	_update_topbar()
	_page_title("Historico de Resultados")

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = 3
	page_container.add_child(scroll)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = 3
	scroll.add_child(list)

	var max_round = GameManager.get_current_round()
	var shown = 0
	for r in range(max_round, -1, -1):
		if shown >= 20: break
		var matches = GameManager.get_round_matches(r)
		for m in matches:
			if !m.is_club_participant(GameManager.player_club_id): continue
			var home = GameManager.context.get_club(m.HomeClubId)
			var away = GameManager.context.get_club(m.AwayClubId)
			var h = home.Name if home != null else "?"
			var a = away.Name if away != null else "?"
			var txt = "Rod." + str(m.Round + 1) + ": " + h + " " + _score_display(m) + " " + a
			if m.winner_club_id() == GameManager.player_club_id: txt += " V"
			elif m.loser_club_id() == GameManager.player_club_id: txt += " D"
			else: txt += " E"
			var hl = THEME.make_label(txt, 12)
			if m.is_club_participant(GameManager.player_club_id):
				var s = StyleBoxFlat.new()
				s.bg_color = THEME.c("table_highlight")
				s.content_margin_left = 4
				s.content_margin_top = 2
				s.content_margin_right = 4
				s.content_margin_bottom = 2
				hl.add_theme_stylebox_override("normal", s)
			list.add_child(hl)
			shown += 1
	if shown == 0:
		list.add_child(THEME.make_label("Nenhum resultado ainda.", 12, THEME.c("text_muted")))

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

var _staff_candidates: Array = []
var _staff_filter_role: int = -1

func _show_staff():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null: return
	_page_title("Comissao Tecnica do " + club.Name)

	GameManager.generate_initial_staff(club.Id)
	var staff = GameManager.get_club_staff(club.Id)

	var bonus = GameManager.get_club_staff_bonus(club.Id)
	var bonus_pct = str(snapped((bonus - 1.0) * 100.0, 0.1)) + "%"
	var bonus_color = THEME.c("accent") if bonus > 1.05 else (THEME.c("warning") if bonus > 1.0 else THEME.c("text_muted"))
	page_container.add_child(THEME.make_label("Bonus da Comissao: +" + bonus_pct, 12, bonus_color))

	page_container.add_child(THEME.make_label("Elenco Tecnico Atual:", 13, THEME.c("accent")))
	if staff.size() > 0:
		var cols = ["Nome", "Funcao", "Habilidade", "Salario", ""]
		var widths = [180, 140, 70, 80, 80]
		page_container.add_child(THEME.make_table_header(cols, widths))
		for i in range(staff.size()):
			var s = staff[i]
			var row = THEME.make_table_row([s.Name, s.get_role_name(), str(s.Ability), THEME.format_money(s.Wage)], widths, false, i % 2 == 1)
			if s.Role == 0:
				var coach_lbl = THEME.make_label("*Tecnico*", 10, THEME.c("warning"))
				row.add_child(coach_lbl)
			else:
				var fire_btn = Button.new()
				fire_btn.text = "Demitir"
				fire_btn.pressed.connect(_fire_staff.bind(s.Id))
				THEME.style_danger_btn(fire_btn)
				fire_btn.custom_minimum_size = Vector2(80, 28)
				row.add_child(fire_btn)
			page_container.add_child(row)
	else:
		page_container.add_child(THEME.make_label("Nenhum membro na comissao tecnica.", 12, THEME.c("text_muted")))

	page_container.add_child(THEME.make_separator())
	page_container.add_child(THEME.make_label("Mercado de Profissionais:", 13, THEME.c("accent")))

	var filter_row = HBoxContainer.new()
	var role_opts = OptionButton.new()
	role_opts.add_item("Todas as funcoes", -1)
	role_opts.add_item("Tecnico", 0)
	role_opts.add_item("Assistente", 1)
	role_opts.add_item("Olheiro", 2)
	role_opts.add_item("Fisioterapeuta", 3)
	role_opts.add_item("Preparador Fisico", 4)
	THEME.style_input(role_opts)
	filter_row.add_child(role_opts)

	var filter_btn = Button.new()
	filter_btn.text = "Filtrar"
	THEME.style_secondary_btn(filter_btn)
	filter_row.add_child(filter_btn)
	page_container.add_child(filter_row)

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = 3
	page_container.add_child(scroll)
	var list = VBoxContainer.new()
	list.name = "StaffCandidateList"
	list.size_flags_horizontal = 3
	scroll.add_child(list)

	var cols2 = ["Nome", "Funcao", "Habilidade", "Salario", ""]
	var widths2 = [180, 140, 70, 80, 80]
	list.add_child(THEME.make_table_header(cols2, widths2))

	_staff_candidates = GameManager.generate_staff_market(club.Id)
	_staff_filter_role = -1
	filter_btn.pressed.connect(_filter_staff_candidates.bind(role_opts, list))
	_render_staff_candidates(list)

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	list.add_child(back)

func _render_staff_candidates(container: VBoxContainer):
	for c in container.get_children():
		if container.get_children().find(c) > 0:
			c.queue_free()
	var club = GameManager.get_player_club()
	if club == null: return
	var filtered = _staff_candidates
	if _staff_filter_role >= 0:
		filtered = []
		for c in _staff_candidates:
			if c.Role == _staff_filter_role:
				filtered.append(c)
	var idx = 0
	for s in filtered:
		var even = idx % 2 == 1
		var row = THEME.make_table_row([s.Name, s.get_role_name(), str(s.Ability), THEME.format_money(s.Wage)], [180, 140, 70, 80], false, even)
		var hire_btn = Button.new()
		var captured = s
		hire_btn.pressed.connect(_hire_staff_candidate.bind(captured))
		THEME.style_primary_btn(hire_btn)
		hire_btn.custom_minimum_size = Vector2(80, 28)
		if s.Role == 0:
			var current = GameManager.get_staff_by_role(club.Id, 0)
			if current != null:
				hire_btn.text = "Substituir"
			else:
				hire_btn.text = "Contratar"
		else:
			hire_btn.text = "Contratar"
		if club.Budget < s.Wage * 4:
			hire_btn.disabled = true
			hire_btn.text = "Sem Fundos"
		row.add_child(hire_btn)
		container.add_child(row)
		idx += 1
	if filtered.size() == 0:
		container.add_child(THEME.make_label("Nenhum profissional disponivel para este filtro.", 12, THEME.c("text_muted")))

	container.add_child(THEME.make_separator())

func _filter_staff_candidates(role_opts: OptionButton, list: VBoxContainer):
	_staff_filter_role = role_opts.get_selected_id()
	_render_staff_candidates(list)

func _hire_staff_candidate(candidate: StaffMember):
	var club = GameManager.get_player_club()
	if club == null: return
	if GameManager.context.staff_members.find(candidate) >= 0:
		GameManager.add_message(candidate.Name + " ja foi contratado anteriormente.")
		_show_staff()
		return
	var cost = candidate.Wage * 4
	if club.Budget < cost:
		GameManager.add_message("Orcamento insuficiente para contratar " + candidate.Name + " (custa " + THEME.format_money(cost) + ")")
		return
	if candidate.Role == 0:
		var current = GameManager.get_staff_by_role(club.Id, 0)
		if current != null:
			GameManager.fire_staff(current.Id)
			GameManager.add_message(current.Name + " demitido para abrir vaga de tecnico.")
	club.Budget -= cost
	club.Balance -= cost * 0.5
	GameManager.hire_staff_from_market(candidate, club.Id)
	GameManager.log_finance(GameEnums.FinanceType.StaffSalary, -cost, "Contratacao de " + candidate.Name)
	_show_staff()

func _fire_staff(staff_id: String):
	var club = GameManager.get_player_club()
	var s = GameManager.get_staff_by_role(club.Id, 0)
	if s != null and s.Id == staff_id:
		GameManager.add_message(s.Name + " demitido! Contrate um novo tecnico.")
	GameManager.fire_staff(staff_id)
	_show_staff()

func _show_youth():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null: return
	_page_title("Categoria de Base")
	var youth = GameManager.get_youth_players()
	var youth_count = youth.size()
	page_container.add_child(THEME.make_label("Jogadores na Base: " + str(youth_count) + "/20", 12, THEME.c("text_secondary")))
	page_container.add_child(THEME.make_label("Elenco Principal: " + str(club.PlayerIds.size()) + "/35", 12, THEME.c("text_secondary")))

	if youth.size() > 0:
		var cols = ["Nome", "Pos", "Ovr", "Pot", "Idade", "Moral", "Forma", "", ""]
		var widths = [180, 40, 35, 35, 40, 45, 45, 70, 60]
		page_container.add_child(THEME.make_table_header(cols, widths))
		var pos_names = ["GOL", "DEF", "MEI", "ATA"]
		for i in range(youth.size()):
			var p = youth[i]
			var pos = pos_names[p.Position] if p.Position >= 0 and p.Position < pos_names.size() else "?"
			var pot_str = str(p.Potential)
			var pot_color = THEME.c("accent") if p.Potential >= 80 else (THEME.c("warning") if p.Potential >= 60 else THEME.c("text_muted"))
			var row = THEME.make_table_row([p.display_name(), pos, str(p.overall()), pot_str, str(p.Age), str(p.Morale) + "%", str(p.Form) + "%"], widths, false, i % 2 == 1)
			var can_promote = club.PlayerIds.size() < 35
			if can_promote:
				var promote_btn = Button.new()
				promote_btn.text = "Promover"
				promote_btn.custom_minimum_size = Vector2(70, 28)
				THEME.style_primary_btn(promote_btn)
				promote_btn.pressed.connect(_promote_youth.bind(p.Id))
				row.add_child(promote_btn)
			else:
				var full_lbl = THEME.make_label("Cheio", 10, THEME.c("text_muted"))
				row.add_child(full_lbl)
			var sell_btn = Button.new()
			sell_btn.text = "Vender"
			sell_btn.custom_minimum_size = Vector2(60, 28)
			THEME.style_danger_btn(sell_btn)
			sell_btn.pressed.connect(_sell_youth.bind(p.Id))
			row.add_child(sell_btn)
			page_container.add_child(row)
	else:
		page_container.add_child(THEME.make_label("Nenhum jogador na categoria de base. Revele novos talentos abaixo!", 12, THEME.c("text_muted")))

	page_container.add_child(THEME.make_separator())
	var reveal_btn = Button.new()
	reveal_btn.text = "Revelar Jovem da Base (R$ 5.000)"
	THEME.style_primary_btn(reveal_btn)
	reveal_btn.pressed.connect(_reveal_youth)
	page_container.add_child(reveal_btn)

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _reveal_youth():
	var club = GameManager.get_player_club()
	if club == null: return
	var youth = GameManager.get_youth_players()
	if youth.size() >= 20:
		page_container.add_child(THEME.make_label("Base cheia (20/20)!", 12, THEME.c("warning")))
		return
	var cost = 5000
	if club.Budget < cost:
		page_container.add_child(THEME.make_label("Sem orcamento (custa " + THEME.format_money(cost) + ")", 12, THEME.c("danger")))
		return
	club.Budget -= cost
	GameManager.log_finance(GameEnums.FinanceType.StadiumCosts, -cost, "Revelacao de jovem na base")
	var p = GameManager.generate_youth_player(club.Id)
	if p != null:
		var pos_names = ["Goleiro", "Defensor", "Meia", "Atacante"]
		GameManager.add_message("Jovem " + p.display_name() + " (" + pos_names[p.Position] + ", Ovr " + str(p.overall()) + ", Pot " + str(p.Potential) + ") chega a base!")
	_show_youth()

func _promote_youth(player_id: String):
	if GameManager.promote_youth(player_id):
		_show_youth()

func _sell_youth(player_id: String):
	if GameManager.sell_youth(player_id):
		_show_youth()

func _show_training():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null: return
	_page_title("Treinamento do Elenco")

	page_container.add_child(THEME.make_label("Treinar melhora a forma e condicao dos jogadores.", 12, THEME.c("text_secondary")))

	var intensity_row = HBoxContainer.new()
	var intensity_opts = OptionButton.new()
	intensity_opts.add_item("Leve (+8 Forma, +15 Cond)", 0)
	intensity_opts.add_item("Moderado (+15 Forma, +10 Cond)", 1)
	intensity_opts.add_item("Intenso (+20 Forma, -5 Cond)", 2)
	intensity_opts.selected = 1
	THEME.style_input(intensity_opts)
	intensity_row.add_child(intensity_opts)
	var train_btn = Button.new()
	train_btn.text = "TREINAR ELENCO"
	THEME.style_primary_btn(train_btn)
	train_btn.pressed.connect(_do_training.bind(intensity_opts))
	intensity_row.add_child(train_btn)
	page_container.add_child(intensity_row)

	page_container.add_child(THEME.make_separator())
	page_container.add_child(THEME.make_label("Elenco Atual:", 14, THEME.c("text_primary"), true))

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = 3
	page_container.add_child(scroll)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = 3
	scroll.add_child(list)

	var cols = ["Nome", "Pos", "Forma", "Cond"]
	var widths = [200, 50, 80, 80]
	list.add_child(THEME.make_table_header(cols, widths))

	var pos_names = ["GOL", "DEF", "MEI", "ATA"]
	var idx = 0
	for pid in club.PlayerIds:
		var p = GameManager.context.get_player(pid)
		if p == null: continue
		var pos = pos_names[p.Position] if p.Position >= 0 and p.Position < pos_names.size() else "?"
		var row = THEME.make_table_row([p.display_name(), pos, str(p.Form) + "%", str(p.Condition) + "%"], widths, false, idx % 2 == 1)
		list.add_child(row)
		idx += 1

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _do_training(intensity_opts: OptionButton):
	var choice = intensity_opts.get_selected_id()
	var club = GameManager.get_player_club()
	if club == null: return
	var form_gain = [8, 15, 20][choice]
	var cond_gain = [15, 10, -5][choice]
	var count = 0
	for pid in club.PlayerIds:
		var p = GameManager.context.get_player(pid)
		if p != null:
			if p.Injury > 0 and choice == 2: continue
			p.apply_form_change(form_gain)
			p.Condition = clampi(p.Condition + cond_gain, 0, 100)
			count += 1
	GameManager.add_message("Treino realizado: +" + str(form_gain) + " forma, " + ("+" + str(cond_gain) if cond_gain >= 0 else str(cond_gain)) + " cond (" + str(count) + " jog.)")
	_update_topbar()
	var intensity_names = ["Leve", "Moderado", "Intenso"]
	var result_lbl = THEME.make_label("Treino " + intensity_names[choice] + " concluido para " + str(count) + " jogadores!", 12, THEME.c("accent"))
	result_lbl.name = "TrainingResult"
	var old = page_container.find_child("TrainingResult", true, false)
	if old != null:
		old.queue_free()
	page_container.add_child(result_lbl)

func _show_match_detail(m):
	if match_detail_popup == null: return
	match_detail_popup.show_match(m)

func _score_display(m) -> String:
	var txt = str(m.HomeScore) + "-" + str(m.AwayScore)
	if m.IsPlayed and m.HasPenalties:
		txt += " (pen " + str(m.HomePenalties) + "-" + str(m.AwayPenalties) + ")"
	return txt

func _calc_avg_morale() -> int:
	var club = GameManager.get_player_club()
	if club == null or club.PlayerIds.size() == 0: return 50
	var total = 0
	for pid in club.PlayerIds:
		var p = GameManager.context.get_player(pid)
		if p != null: total += p.Morale
	return int(float(total) / club.PlayerIds.size())

func _on_avancar():
	if GameManager.is_cup_active():
		var season = GameManager.get_current_season()
		var any = false
		for m in GameManager.get_round_matches(GameManager.get_current_round()):
			if !m.IsPlayed:
				any = true
				break
		if any:
			GameManager.simulate_next_round()
		elif season != null and season.is_complete():
			GameManager.finish_cup_and_start_league()
		else:
			GameManager.simulate_next_round()
		_show_dashboard()
		return

	var any = false
	for m in GameManager.get_round_matches(GameManager.get_current_round()):
		if !m.IsPlayed:
			any = true
			break
	if any:
		GameManager.simulate_next_round()
	else:
		var season = GameManager.get_current_season()
		if season != null and season.is_complete():
			GameManager.end_season()
			_show_dashboard()
			return
		GameManager.simulate_next_round()
	_show_dashboard()

func _save_game():
	_clear_page()
	_update_topbar()
	_page_title("Salvar Jogo")

	var name_edit = LineEdit.new()
	name_edit.text = GameManager.current_save_name
	THEME.style_input(name_edit)
	page_container.add_child(name_edit)

	var slot_row = HBoxContainer.new()
	var slot_box = SpinBox.new()
	slot_box.min_value = 0
	slot_box.max_value = 9
	slot_box.value = GameManager.current_save_slot if GameManager.current_save_slot >= 0 else 0
	slot_row.add_child(THEME.make_label("Slot:", 12, THEME.c("text_secondary")))
	slot_row.add_child(slot_box)
	page_container.add_child(slot_row)

	var saves_list = GameManager.list_saves()
	if saves_list.size() > 0:
		page_container.add_child(THEME.make_label("Saves existentes:", 14, THEME.c("text_primary")))
		for s in saves_list:
			var txt = "Slot " + str(s.slot) + ": " + s.save_name + " (Rod. " + str(s.round + 1) + ")"
			page_container.add_child(THEME.make_label(txt, 11, THEME.c("text_secondary")))

	var save_btn = Button.new()
	save_btn.text = "SALVAR"
	THEME.style_primary_btn(save_btn)
	save_btn.pressed.connect(_do_save.bind(name_edit, slot_box))
	page_container.add_child(save_btn)

	var back = Button.new()
	back.text = "Voltar"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _do_save(name_edit: LineEdit, slot_box: SpinBox):
	var slot = int(slot_box.value)
	var name = name_edit.text.strip_edges()
	if name == "": name = "Save " + str(slot)
	GameManager.current_save_name = name
	GameManager.current_save_slot = slot
	if GameManager.save_game(slot):
		page_container.add_child(THEME.make_label("Jogo salvo com sucesso no slot " + str(slot) + "!", 12, THEME.c("accent")))
	else:
		page_container.add_child(THEME.make_label("Erro ao salvar!", 12, THEME.c("danger")))

func _quit_to_menu():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _resign():
	var club = GameManager.get_player_club()
	if club == null:
		return
	GameManager.resign()
	GameManager.add_message("Voce pediu demissao do " + club.Name + "!")
	hide()
	get_tree().change_scene_to_file("res://scenes/ui/club_selection.tscn")

func _show_scorers():
	_clear_page()
	_update_topbar()
	var club = GameManager.get_player_club()
	if club == null: return
	_page_title("Artilheiros - " + (str(GameManager.get_current_season().Year) if GameManager.get_current_season() != null else "Temporada"))

	var season = GameManager.get_current_season()
	var player_goals = {}
	var career_goals = {}
	for p in GameManager.context.players:
		var pid = p.Id
		if not player_goals.has(pid):
			player_goals[pid] = {"name": p.display_name(), "pos": p.Position, "club": "", "season": 0, "career": p.TotalGoals}
		player_goals[pid]["club"] = p.ClubId
		player_goals[pid]["career"] = p.TotalGoals

	if season != null:
		for m in GameManager.context.matches:
			if m.SeasonId != season.Id or not m.IsPlayed or m.ResultDetail == null:
				continue
			for e in m.ResultDetail.events:
				if e.type == GameEnums.MatchEventType.Goal:
					var pid = e.player_id
					if player_goals.has(pid):
						player_goals[pid]["season"] += 1

	var sorted = []
	for pid in player_goals:
		var d = player_goals[pid]
		if d.season > 0 or d.career > 0:
			sorted.append(d)
		elif d.club == club.Id:
			sorted.append(d)
	sorted.sort_custom(func(a, b):
		if a.season != b.season:
			return a.season > b.season
		return a.career > b.career
	)

	page_container.add_child(THEME.make_label("Jogadores do " + club.Name + " em destaque. Total na liga: " + str(sorted.size()) + " jogadores com gols.", 11, THEME.c("text_muted")))

	var cols = ["#", "Nome", "Clube", "Pos", "Gols (Temp)", "Gols (Carreira)"]
	var widths = [30, 180, 120, 40, 90, 110]
	page_container.add_child(THEME.make_table_header(cols, widths))

	var pos_names = ["GOL", "DEF", "MEI", "ATA"]
	var display_count = mini(sorted.size(), 50)
	for i in range(display_count):
		var d = sorted[i]
		var club_name = ""
		var c = GameManager.context.get_club(d.club) if d.club != "" else null
		if c != null:
			club_name = c.ShortName
		elif d.club == "":
			club_name = "Livre"
		var pos_str = pos_names[d.pos] if d.pos >= 0 and d.pos < pos_names.size() else "?"
		var vals = [str(i + 1), d.name, club_name, pos_str, str(d.season), str(d.career)]
		var even = i % 2 == 1
		var row = THEME.make_table_row(vals, widths, false, even)
		if d.club == club.Id:
			row.modulate = THEME.c("accent")
		page_container.add_child(row)

	if sorted.size() == 0:
		page_container.add_child(THEME.make_label("Nenhum gol marcado na temporada.", 12, THEME.c("text_muted")))

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)

func _show_copa():
	_clear_page()
	_update_topbar()

	if not GameManager.is_cup_active():
		_page_title("Copa do Brasil")
		page_container.add_child(THEME.make_label("A Copa do Brasil nao esta em disputa no momento.", 12, THEME.c("text_muted")))
		var back = Button.new()
		back.text = "Voltar ao Painel"
		THEME.style_secondary_btn(back)
		back.pressed.connect(_show_dashboard)
		page_container.add_child(back)
		return

	var season = GameManager.get_current_season()
	_page_title("Copa do Brasil - " + str(season.Year if season != null else "?"))

	var round = GameManager.get_current_round()
	var total = GameManager.get_total_rounds()
	var ko_rounds = ["Oitavas de Final", "Quartas de Final", "Semifinal", "Final"]

	if round < 3:
		page_container.add_child(THEME.make_label("Fase de Grupos (Rodada " + str(round + 1) + "/3)", 13, THEME.c("accent")))
	else:
		var ko_idx = round - 3
		var ko_name = ko_rounds[ko_idx] if ko_idx < ko_rounds.size() else "Mata-mata"
		page_container.add_child(THEME.make_label("Fase: " + ko_name, 13, THEME.c("accent")))

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = 3
	page_container.add_child(scroll)
	var list = VBoxContainer.new()
	list.size_flags_horizontal = 3
	scroll.add_child(list)

	var cols = ["Casa", "Resultado", "Fora"]
	var widths = [200, 80, 200]

	for r in range(total + 1):
		var matches = GameManager.get_round_matches(r)
		if matches.size() == 0:
			continue
		var any_ko = false
		for m in matches:
			if m.CompetitionId == GameManager.cup_competition_id or m.CompetitionId == GameManager.current_competition_id:
				any_ko = true
				break
		if not any_ko:
			continue

		if r < 3:
			var gh = THEME.make_label("Grupo - Rodada " + str(r + 1) + "/3", 12, THEME.c("accent"), true)
			list.add_child(gh)
		else:
			var koi = r - 3
			var kr = ko_rounds[koi] if koi < ko_rounds.size() else "Mata-mata"
			var gh = THEME.make_label(kr, 12, THEME.c("warning"), true)
			list.add_child(gh)

		list.add_child(THEME.make_table_header(cols, widths))
		for m in matches:
			if m.CompetitionId != GameManager.cup_competition_id and m.CompetitionId != GameManager.current_competition_id:
				continue
			var home = GameManager.context.get_club(m.HomeClubId)
			var away = GameManager.context.get_club(m.AwayClubId)
			var h = home.Name if home != null else "?"
			var a = away.Name if away != null else "?"
			var score = "x"
			if m.IsPlayed:
				score = _score_display(m)
			var is_player = m.is_club_participant(GameManager.player_club_id)
			var row = THEME.make_table_row([h, score, a], widths, is_player, matches.find(m) % 2 == 1)
			list.add_child(row)
		list.add_child(THEME.make_separator())

	if round < 3:
		_show_cup_group_standings_inline()

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	list.add_child(back)

func _cup_phase_name(round: int, total: int) -> String:
	if round < 3:
		return "Fase de Grupos (Rodada " + str(round + 1) + "/3)"
	var ko_names = ["Oitavas de Final", "Quartas de Final", "Semifinal", "Final"]
	var ko_idx = round - 3
	if ko_idx < ko_names.size():
		return ko_names[ko_idx]
	return "Mata-mata"

func _show_cup_group_standings_inline():
	var groups = GameManager.get_cup_group_standings()
	if groups.size() == 0:
		return

	page_container.add_child(THEME.make_separator())
	page_container.add_child(THEME.make_label("Classificacao dos Grupos:", 14, THEME.c("accent"), true))

	var cols = ["#", "Clube", "P", "J", "V", "E", "D", "GP", "GC", "SG"]
	var widths = [30, 200, 35, 30, 30, 30, 30, 35, 35, 35]

	for gd in groups:
		var gi = gd.group_index
		var rows = gd.standings
		if rows.size() == 0:
			continue

		var gh = THEME.make_label("Grupo " + str(gi + 1), 12, THEME.c("text_primary"), true)
		page_container.add_child(gh)
		page_container.add_child(THEME.make_table_header(cols, widths))

		for i in range(rows.size()):
			var r = rows[i]
			var is_player = r.club_id == GameManager.player_club_id
			var fc = THEME.c("accent_text") if is_player else THEME.c("text_primary")
			var gd_v = r.goals_for - r.goals_against
			var gd_str = "+" + str(gd_v) if gd_v > 0 else str(gd_v)
			var vals = [str(i + 1) + "º", r.club_name, r.points, r.played, r.wins, r.draws, r.losses, r.goals_for, r.goals_against, gd_str]
			var row = THEME.make_table_row(vals, widths, is_player, i % 2 == 1, fc)
			page_container.add_child(row)

func _show_champions():
	_clear_page()
	_update_topbar()
	_page_title("Campeoes Historicos")

	var history = GameManager.context.champion_history
	if history.size() == 0:
		page_container.add_child(THEME.make_label("Nenhum campeao registrado ainda.", 12, THEME.c("text_muted")))
		var back = Button.new()
		back.text = "Voltar ao Painel"
		THEME.style_secondary_btn(back)
		back.pressed.connect(_show_dashboard)
		page_container.add_child(back)
		return

	var comps = {}
	for rec in history:
		var cn = rec.comp_name
		if not comps.has(cn):
			comps[cn] = []
		comps[cn].append(rec)

	var comp_names = comps.keys()
	comp_names.sort()

	for cn in comp_names:
		var entries = comps[cn]
		entries.sort_custom(func(a, b): return a.year > b.year)

		var section = VBoxContainer.new()
		page_container.add_child(section)

		var header = THEME.make_label(cn, 15, THEME.c("accent"), true)
		section.add_child(header)

		var cols = ["Ano", "Campeao", "Pts", "J", "V", "E", "D", "GP", "GC"]
		var widths = [50, 200, 40, 30, 30, 30, 30, 35, 35]
		section.add_child(THEME.make_table_header(cols, widths))

		for i in range(entries.size()):
			var e = entries[i]
			var vals = [str(e.year), e.club_name, str(e.points), str(e.played), str(e.wins), str(e.draws), str(e.losses), str(e.goals_for), str(e.goals_against)]
			var row = THEME.make_table_row(vals, widths, false, i % 2 == 1)
			if e.club_id == GameManager.player_club_id:
				row.modulate = THEME.c("accent")
			section.add_child(row)
		page_container.add_child(THEME.make_separator())

	var back = Button.new()
	back.text = "Voltar ao Painel"
	THEME.style_secondary_btn(back)
	back.pressed.connect(_show_dashboard)
	page_container.add_child(back)
