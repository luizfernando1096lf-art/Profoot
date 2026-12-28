extends Control

@onready var score_label = $VBoxContainer/ScoreLabel
@onready var events_container = $VBoxContainer/Margin/ScrollContainer/VBox/EventsContainer
@onready var stats_container = $VBoxContainer/Margin/ScrollContainer/VBox/StatsContainer
@onready var motm_label = $VBoxContainer/MOTMLabel
@onready var close_btn = $VBoxContainer/TopBar/Margin/HBox/CloseBtn

var match_data: Match = null
var THEME = ThemePalette

func _ready():
	hide()
	close_btn.pressed.connect(_on_close)
	THEME.style_danger_btn(close_btn)

func show_match(m: Match):
	match_data = m
	var detail = m.ResultDetail
	var home_name = _club_name(m.HomeClubId)
	var away_name = _club_name(m.AwayClubId)
	if detail == null:
		# Partidas antigas (ou saves antigos) nao possuem ResultDetail.
		# Mostra o placar mesmo assim, em vez de nao abrir o popup.
		score_label.text = home_name + " " + _score_display(m) + " " + away_name + " (sem detalhes)"
		for c in events_container.get_children():
			c.queue_free()
		for c in stats_container.get_children():
			c.queue_free()
		events_container.add_child(THEME.make_label("Detalhes nao disponiveis para esta partida.", 11, THEME.c("text_muted")))
		motm_label.text = ""
		show()
		return
	score_label.text = home_name + " " + _score_text(detail) + " " + away_name
	_populate_events(detail)
	_populate_stats(detail)
	_populate_motm(detail)
	show()

func _club_name(club_id: String) -> String:
	var club = GameManager.context.get_club(club_id)
	return club.ShortName if club else club_id

func _score_text(detail) -> String:
	var txt = str(detail.home_score) + "-" + str(detail.away_score)
	if detail.has_penalties:
		txt += " (pen " + str(detail.home_penalties) + "-" + str(detail.away_penalties) + ")"
	return txt

func _score_display(m) -> String:
	var txt = str(m.HomeScore) + "-" + str(m.AwayScore)
	if m.IsPlayed and m.HasPenalties:
		txt += " (pen " + str(m.HomePenalties) + "-" + str(m.AwayPenalties) + ")"
	return txt

func _populate_events(detail):
	for c in events_container.get_children():
		c.queue_free()

	var header = THEME.make_label("--- Eventos ---", 12, THEME.c("accent"), true)
	events_container.add_child(header)

	if detail.events.size() == 0:
		events_container.add_child(THEME.make_label("Nenhum evento registrado.", 11, THEME.c("text_muted")))
		return
	var sorted = detail.events.duplicate()
	sorted.sort_custom(func(a, b):
		if a.minute != b.minute: return a.minute < b.minute
		return a.added_time < b.added_time
	)
	for e in sorted:
		var icon = ""
		var e_type = e.type
		if e_type == 0: icon = "[GOL]"
		elif e_type == 1: icon = "[GCT]"
		elif e_type == 2: icon = "[PEN]"
		elif e_type == 3: icon = "[AMR]"
		elif e_type == 4: icon = "[2AM]"
		elif e_type == 5: icon = "[VER]"
		elif e_type == 6: icon = "[LES]"
		elif e_type == 7: icon = "[SUB]"
		elif e_type == 8: icon = "[DFP]"
		elif e_type == 9: icon = "[TRA]"
		var card = PanelContainer.new()
		var card_s = StyleBoxFlat.new()
		card_s.bg_color = THEME.c("bg_tertiary")
		card_s.border_color = THEME.c("border")
		card_s.border_width_left = 1
		card_s.border_width_top = 1
		card_s.border_width_right = 1
		card_s.border_width_bottom = 1
		card_s.corner_radius_top_left = 4
		card_s.corner_radius_top_right = 4
		card_s.corner_radius_bottom_left = 4
		card_s.corner_radius_bottom_right = 4
		card_s.content_margin_left = 8
		card_s.content_margin_top = 4
		card_s.content_margin_right = 8
		card_s.content_margin_bottom = 4
		card.add_theme_stylebox_override("panel", card_s)
		var hbox = HBoxContainer.new()
		var min_lbl = THEME.make_label(e.minute_display(), 11, THEME.c("text_secondary"), true)
		min_lbl.custom_minimum_size = Vector2(50, 0)
		var desc_lbl = THEME.make_label(icon + " " + e.description, 11, THEME.c("text_primary"))
		hbox.add_child(min_lbl)
		hbox.add_child(desc_lbl)
		card.add_child(hbox)
		events_container.add_child(card)

func _populate_stats(detail):
	for c in stats_container.get_children():
		c.queue_free()

	var header = THEME.make_label("--- Estatisticas ---", 12, THEME.c("accent"), true)
	stats_container.add_child(header)

	if detail.home_stats == null or detail.away_stats == null or match_data == null:
		stats_container.add_child(THEME.make_label("Estatisticas indisponiveis.", 11, THEME.c("text_muted")))
		return
	var hs = detail.home_stats
	var as_detail = detail.away_stats
	var home_name = _club_name(match_data.HomeClubId)
	var away_name = _club_name(match_data.AwayClubId)

	var rows = [
		["Posse", str(hs.possession) + "%", str(as_detail.possession) + "%"],
		["Finalizacoes", str(hs.shots), str(as_detail.shots)],
		["No alvo", str(hs.shots_on_target), str(as_detail.shots_on_target)],
		["Escanteios", str(hs.corners), str(as_detail.corners)],
		["Faltas", str(hs.fouls), str(as_detail.fouls)],
		["Cartoes amarelos", str(hs.yellow_cards), str(as_detail.yellow_cards)],
		["Cartoes vermelhos", str(hs.red_cards), str(as_detail.red_cards)],
		["Impedimentos", str(hs.offsides), str(as_detail.offsides)],
		["Defesas", str(hs.saves), str(as_detail.saves)],
	]

	var widths = [120, 60, 40, 60]
	var header_row = THEME.make_table_header(
		["", home_name, "vs", away_name],
		widths
	)
	stats_container.add_child(header_row)

	var idx = 0
	for row in rows:
		var even = idx % 2 == 1
		var r = THEME.make_table_row(
			[row[0], row[1], "", row[2]],
			widths, false, even
		)
		var vals = r.get_children()
		if vals.size() >= 3:
			var sep_lbl = vals[2] if vals[2] is Label else null
			if sep_lbl != null:
				sep_lbl.text = "vs"
				sep_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats_container.add_child(r)
		idx += 1

func _populate_motm(detail):
	if detail.man_of_the_match == null:
		motm_label.text = ""
		return
	var m = detail.man_of_the_match
	motm_label.text = "Melhor em campo: " + m.player_name + " (" + str(m.rating) + ")"

func _on_close():
	hide()
