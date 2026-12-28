extends Control

const GameEnums = preload("res://scripts/game/enums.gd")

@onready var title_label = $VBoxContainer/TopBar/Margin/HBox/TitleLabel
@onready var club_grid = $VBoxContainer/Content/VBox/ScrollContainer/ClubGrid
@onready var confirm_btn = $VBoxContainer/BottomBar/Margin/HBox/ConfirmBtn
@onready var info_label = $VBoxContainer/TopBar/Margin/HBox/InfoLabel
@onready var info_bottom = $VBoxContainer/BottomBar/Margin/HBox/InfoLabelBottom

var selected_club: Club = null
var all_buttons: Array = []
var THEME = ThemePalette

func _ready():
	THEME.style_primary_btn(confirm_btn)
	confirm_btn.pressed.connect(_on_confirm)
	if GameManager.resign_mode:
		title_label.text = "Escolher Novo Clube"
		info_label.text = "Selecione um clube para gerenciar"
		var back_btn = Button.new()
		back_btn.text = "Voltar"
		THEME.style_danger_btn(back_btn)
		back_btn.pressed.connect(_on_back)
		confirm_btn.get_parent().add_child(back_btn)
		confirm_btn.get_parent().move_child(back_btn, 0)
	_populate()

func _populate():
	for c in club_grid.get_children():
		c.queue_free()
	all_buttons.clear()

	var ctx = GameManager.context
	var comps = []
	for c in ctx.competitions:
		# A Copa repete os clubes das ligas; listar competições de liga
		# evita clubes duplicados na escolha.
		if c.Format == GameEnums.CompetitionFormat.League:
			comps.append(c)
	comps.sort_custom(func(a, b): return a.Tier < b.Tier)

	var seen_clubs = {}
	for comp in comps:
		var header_card = PanelContainer.new()
		header_card.size_flags_horizontal = 3
		header_card.custom_minimum_size = Vector2(0, 36)
		var h_s = StyleBoxFlat.new()
		h_s.bg_color = THEME.c("bg_tertiary")
		h_s.border_color = THEME.c("border")
		h_s.border_width_left = 1
		h_s.border_width_top = 1
		h_s.border_width_right = 1
		h_s.border_width_bottom = 1
		h_s.corner_radius_top_left = 4
		h_s.corner_radius_top_right = 4
		h_s.corner_radius_bottom_left = 4
		h_s.corner_radius_bottom_right = 4
		h_s.content_margin_left = 12
		h_s.content_margin_top = 6
		h_s.content_margin_right = 12
		h_s.content_margin_bottom = 6
		header_card.add_theme_stylebox_override("panel", h_s)
		var h_label = THEME.make_label(comp.Name, 14, THEME.c("accent"), true)
		header_card.add_child(h_label)
		club_grid.add_child(header_card)

		var comp_club_ids = comp.ClubIds.duplicate()
		comp_club_ids.sort()

		for cid in comp_club_ids:
			if seen_clubs.has(cid):
				continue
			var club = ctx.get_club(cid)
			if club == null:
				continue
			seen_clubs[cid] = true

			var card = PanelContainer.new()
			card.custom_minimum_size = Vector2(240, 100)
			card.size_flags_horizontal = 3
			var card_s = StyleBoxFlat.new()
			card_s.bg_color = THEME.c("bg_secondary")
			card_s.border_color = THEME.c("border")
			card_s.border_width_left = 1
			card_s.border_width_top = 1
			card_s.border_width_right = 1
			card_s.border_width_bottom = 1
			card_s.corner_radius_top_left = 6
			card_s.corner_radius_top_right = 6
			card_s.corner_radius_bottom_left = 6
			card_s.corner_radius_bottom_right = 6
			card_s.content_margin_left = 10
			card_s.content_margin_top = 8
			card_s.content_margin_right = 10
			card_s.content_margin_bottom = 8
			card.add_theme_stylebox_override("panel", card_s)

			var card_vb = VBoxContainer.new()
			card_vb.alignment = BoxContainer.ALIGNMENT_CENTER

			var color_bar = ColorRect.new()
			color_bar.custom_minimum_size = Vector2(0, 4)
			color_bar.size_flags_horizontal = 3
			if club.PrimaryColor != "":
				color_bar.color = Color(club.PrimaryColor)
			else:
				color_bar.color = THEME.c("border")
			color_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_vb.add_child(color_bar)

			var name_lbl = THEME.make_label(club.Name, 14, THEME.c("text_primary"), true)
			name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			card_vb.add_child(name_lbl)

			var rep_lbl = THEME.make_label("Rep: " + str(club.Reputation) + " | Cap: " + str(clampi(club.StadiumCapacity / 1000, 0, 999)) + "k", 10, THEME.c("text_secondary"))
			rep_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			card_vb.add_child(rep_lbl)

			var stadium_lbl = THEME.make_label(club.StadiumName if club.StadiumName != "" else "Estadio", 9, THEME.c("text_muted"))
			stadium_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			card_vb.add_child(stadium_lbl)

			card.add_child(card_vb)
			card.gui_input.connect(_on_card_input.bind(club, card, card_s))
			card.mouse_entered.connect(_on_card_hover.bind(card, card_s, true))
			card.mouse_exited.connect(_on_card_hover.bind(card, card_s, false))
			club_grid.add_child(card)
			all_buttons.append({"card": card, "club": club, "style": card_s})

	if all_buttons.size() == 0:
		club_grid.add_child(THEME.make_label("Nenhum clube disponivel.", 12, THEME.c("text_muted")))

func _on_card_input(event: InputEvent, club: Club, card: PanelContainer, card_s: StyleBoxFlat):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		for entry in all_buttons:
			var s = entry.style
			s.border_color = THEME.c("accent") if entry.club == club else THEME.c("border")
			s.border_width_left = 2 if entry.club == club else 1
			s.border_width_top = 2 if entry.club == club else 1
			s.border_width_right = 2 if entry.club == club else 1
			s.border_width_bottom = 2 if entry.club == club else 1
			entry.card.add_theme_stylebox_override("panel", s)
		selected_club = club
		info_bottom.text = "Selecionado: " + club.Name + " | Elenco: " + str(club.PlayerIds.size()) + " jogadores"

func _on_card_hover(card: PanelContainer, card_s: StyleBoxFlat, entering: bool):
	if selected_club != null:
		for entry in all_buttons:
			if entry.card == card and entry.club == selected_club:
				return
	if entering:
		card_s.border_color = THEME.c("accent_hover")
	else:
		var is_selected = false
		for entry in all_buttons:
			if entry.card == card and entry.club == selected_club:
				is_selected = true
				break
		card_s.border_color = THEME.c("accent") if is_selected else THEME.c("border")
	card.add_theme_stylebox_override("panel", card_s)

func _on_confirm():
	if selected_club == null:
		info_bottom.text = "Selecione um clube primeiro!"
		return
	if GameManager.resign_mode:
		GameManager.resign_mode = false
		if GameManager.player_club_id == selected_club.Id:
			get_tree().change_scene_to_file("res://scenes/ui/dashboard.tscn")
			return
		GameManager.player_club_id = ""
		GameManager.switch_club(selected_club.Id)
		get_tree().change_scene_to_file("res://scenes/ui/dashboard.tscn")
		return
	var ctx = GameManager.context
	var comp = null
	for c in ctx.competitions:
		if c.Format == GameEnums.CompetitionFormat.League and selected_club.Id in c.ClubIds:
			comp = c
			break
	if comp == null:
		for c in ctx.competitions:
			if selected_club.Id in c.ClubIds:
				comp = c
				break
	if comp == null:
		info_bottom.text = "Erro: clube sem competicao"
		return
	var season = null
	if comp.CurrentSeasonId != "":
		season = ctx.get_season(comp.CurrentSeasonId)
	if season == null:
		for s in ctx.seasons:
			if s.CompetitionId == comp.Id and (season == null or s.Year > season.Year):
				season = s
	if season == null:
		info_bottom.text = "Erro: clube sem temporada"
		return
	var slot = GameManager.find_free_save_slot()
	if slot < 0:
		info_bottom.text = "Erro: nenhum slot de save disponivel"
		return
	GameManager.start_new_game(selected_club, comp, season, slot, GameManager.current_save_name)
	get_tree().change_scene_to_file("res://scenes/ui/squad_screen.tscn")

func _on_back():
	GameManager.resign_mode = false
	get_tree().change_scene_to_file("res://scenes/ui/dashboard.tscn")
