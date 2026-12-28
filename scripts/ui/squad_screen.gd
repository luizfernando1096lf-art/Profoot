extends Control

@onready var title_label = $VBoxContainer/TopBar/Margin/HBox/TitleLabel
@onready var formacao_opt = $VBoxContainer/Content/VBox/ActionBar/FormacaoOpt
@onready var player_list = $VBoxContainer/Content/VBox/ScrollContainer/PlayerList
@onready var confirm_btn = $VBoxContainer/Content/VBox/ActionBar/ConfirmBtn
@onready var info_label = $VBoxContainer/TopBar/Margin/HBox/InfoLabel
@onready var info_label_bottom = $VBoxContainer/BottomBar/Margin/InfoLabelBottom
@onready var detail_popup = $PlayerDetailPopup

var selected_formation = GameManager.selected_formation
var selected_starters: Array = []
var all_player_rows: Array = []

const FORMATIONS = ["4-4-2", "4-3-3", "4-2-3-1", "3-5-2", "5-3-2", "4-1-4-1", "3-4-3"]
const FORMATION_SLOTS = {
	"4-4-2": [1, 4, 4, 2],
	"4-3-3": [1, 4, 3, 3],
	"4-2-3-1": [1, 4, 2, 4],
	"3-5-2": [1, 3, 5, 2],
	"5-3-2": [1, 5, 3, 2],
	"4-1-4-1": [1, 4, 5, 1],
	"3-4-3": [1, 3, 4, 3],
}
const POS_SHORT = ["GOL", "DEF", "MEI", "ATA"]
const POS_FULL = ["Goleiro", "Defensor", "Meio-Campo", "Atacante"]
const COL_WIDTHS = [36, 90, 180, 40, 40, 50, 50, 45, 35, 35, 50, 80, 60]

var THEME = ThemePalette

func _ready():
	confirm_btn.disabled = true
	THEME.style_primary_btn(confirm_btn)
	THEME.style_input(formacao_opt)
	confirm_btn.pressed.connect(_on_confirm)
	_build_formation_dropdown()
	_populate()
	info_label_bottom.text = "Clique em qualquer estatistica do jogador para detalhes"

func _build_formation_dropdown():
	for f in FORMATIONS:
		formacao_opt.add_item(f)
	var idx = FORMATIONS.find(selected_formation)
	if idx >= 0:
		formacao_opt.selected = idx
	formacao_opt.item_selected.connect(_on_formation_selected)

func _on_formation_selected(index: int):
	selected_formation = FORMATIONS[index]
	title_label.text = "Elenco do " + GameManager.get_player_club().Name + " | " + selected_formation
	_auto_select_starters()

func _populate():
	for c in player_list.get_children():
		c.queue_free()
	all_player_rows.clear()
	selected_starters.clear()

	var club = GameManager.get_player_club()
	if club == null:
		title_label.text = "Erro: clube nao encontrado"
		return
	title_label.text = "Elenco do " + club.Name + " | " + selected_formation

	if club.PrimaryColor != "":
		var pc = Color(club.PrimaryColor)
		$VBoxContainer/TopBar/TopBarBg.color = Color(pc.r * 0.15, pc.g * 0.15, pc.b * 0.15, 1)

	var players = GameManager.get_club_squad(club.Id)
	if players.size() == 0:
		player_list.add_child(THEME.make_label("Nenhum jogador no elenco.", 13, THEME.c("text_muted")))
		return

	players.sort_custom(func(a, b):
		if a.Position != b.Position: return a.Position < b.Position
		return a.overall() > b.overall()
	)

	var prev_starter_ids = []
	for p in GameManager.selected_starters:
		prev_starter_ids.append(p.Id)
	var has_prev_selection = prev_starter_ids.size() > 0

	var current_pos = -1

	var header = THEME.make_table_header(
		["", "Pos", "Jogador", "Ovr", "Idade", "Cond", "Moral", "Forma", "Gols", "Nac", "Lesao", "Salario", ""],
		COL_WIDTHS
	)
	player_list.add_child(header)

	var idx = 0
	for p in players:
		if p.Position != current_pos:
			current_pos = p.Position
			var sep = PanelContainer.new()
			var sep_s = StyleBoxFlat.new()
			sep_s.bg_color = THEME.c("bg_tertiary")
			sep_s.content_margin_left = 8
			sep_s.content_margin_top = 2
			sep_s.content_margin_right = 8
			sep_s.content_margin_bottom = 2
			sep.add_theme_stylebox_override("panel", sep_s)
			sep.size_flags_horizontal = 3
			sep.add_child(THEME.make_label("-- " + POS_FULL[current_pos] + " --", 12, THEME.c("text_secondary")))
			player_list.add_child(sep)

		var even = idx % 2 == 1
		var highlight = prev_starter_ids.has(p.Id)
		var suspended = p.SuspensionMatches > 0
		var injured = p.Injury > 0 or suspended

		var row = HBoxContainer.new()
		var row_style = THEME._table_row_style(even, highlight)
		row.add_theme_stylebox_override("panel", row_style)

		var check = CheckBox.new()
		check.custom_minimum_size = Vector2(COL_WIDTHS[0], 28)
		check.flat = true
		check.disabled = injured
		if injured:
			check.set_pressed_no_signal(false)
		elif has_prev_selection:
			var was_starter = prev_starter_ids.has(p.Id)
			check.set_pressed_no_signal(was_starter)
			if was_starter:
				selected_starters.append(p)
		check.toggled.connect(_on_starter_toggle.bind(p))

		var row_font = THEME.c("warning") if injured else THEME.c("text_primary")

		var pos_lbl = THEME.make_label(POS_FULL[p.Position], 11, row_font, true)
		pos_lbl.custom_minimum_size = Vector2(COL_WIDTHS[1], 28)

		var status_tag = " (LESIONADO)" if p.Injury > 0 else (" (SUSPENSO)" if suspended else "")
		var name_text = p.display_name() + status_tag
		var name_lbl = THEME.make_label(name_text, 12, row_font)
		name_lbl.custom_minimum_size = Vector2(COL_WIDTHS[2], 28)
		name_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
		if not injured:
			name_lbl.mouse_entered.connect(_on_name_hover.bind(name_lbl, true))
			name_lbl.mouse_exited.connect(_on_name_hover.bind(name_lbl, false))
			name_lbl.gui_input.connect(_on_name_input.bind(p, name_lbl))

		row.add_child(check)
		row.add_child(pos_lbl)
		row.add_child(name_lbl)

		var nat = p.Nationality if p.Nationality != "" else "BRA"
		if nat.length() > 4:
			nat = nat.left(3)
		var stat_cols = [COL_WIDTHS[3], COL_WIDTHS[4], COL_WIDTHS[5], COL_WIDTHS[6], COL_WIDTHS[7], COL_WIDTHS[8], COL_WIDTHS[9], COL_WIDTHS[10], COL_WIDTHS[11]]
		var stat_vals = [str(p.overall()), str(p.Age),
			str(p.Condition) + "%", str(p.Morale) + "%", str(p.Form) + "%",
			str(p.GoalsThisSeason),
			nat,
			str(p.InjuryDaysRemaining) + "d" if p.Injury > 0 else ("SUSP" if suspended else "-"),
			THEME.format_money(p.Wage)]
		for i in range(stat_vals.size()):
			var lbl = THEME.make_label(stat_vals[i], 11, THEME.c("warning") if injured else (THEME.c("accent_text") if highlight else THEME.c("text_primary")), highlight)
			lbl.custom_minimum_size = Vector2(stat_cols[i], 28)
			lbl.mouse_filter = Control.MOUSE_FILTER_STOP
			if not injured:
				lbl.gui_input.connect(_on_name_input.bind(p, lbl))
			row.add_child(lbl)

		var sell_btn = Button.new()
		sell_btn.text = "Vender"
		sell_btn.custom_minimum_size = Vector2(COL_WIDTHS[12], 28)
		THEME.style_danger_btn(sell_btn)
		sell_btn.pressed.connect(_sell_player.bind(p))
		row.add_child(sell_btn)

		player_list.add_child(row)
		all_player_rows.append({"player": p, "check": check})
		idx += 1

	if not has_prev_selection:
		_auto_select_starters()
	else:
		_update_confirm_btn()
		info_label.text = str(selected_starters.size()) + "/11 titulares | " + str(players.size()) + " jogadores"

func _auto_select_starters():
	var slots = FORMATION_SLOTS.get(selected_formation, [1, 4, 4, 2])
	selected_starters.clear()
	for entry in all_player_rows:
		entry.check.set_pressed_no_signal(false)

	var pos_counts = [0, 0, 0, 0]
	for entry in all_player_rows:
		if entry.player.Injury > 0 or entry.player.SuspensionMatches > 0:
			continue
		var pos = entry.player.Position
		if pos_counts[pos] < slots[pos]:
			entry.check.set_pressed_no_signal(true)
			selected_starters.append(entry.player)
			pos_counts[pos] += 1

	_update_confirm_btn()
	var club = GameManager.get_player_club()
	var total = club.PlayerIds.size() if club != null else 0
	info_label.text = str(selected_starters.size()) + "/11 titulares | " + str(total) + " jogadores"

func _update_confirm_btn():
	var ready = selected_starters.size() == 11
	confirm_btn.disabled = not ready
	if not ready:
		confirm_btn.text = "Selecione 11 titulares (" + str(selected_starters.size()) + "/11)"
	else:
		confirm_btn.text = "Confirmar Elenco"

func _on_name_hover(lbl: Label, entering: bool):
	lbl.add_theme_color_override("font_color", THEME.c("accent") if entering else THEME.c("text_primary"))

func _on_name_input(event: InputEvent, player, _ctl: Control):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_open_player_detail(player)
		get_viewport().set_input_as_handled()

func _open_player_detail(player):
	if detail_popup == null:
		return
	detail_popup.show_player(player)

func _on_starter_toggle(checked: bool, player):
	if checked:
		if player.Injury > 0 or player.SuspensionMatches > 0:
			for entry in all_player_rows:
				if entry.player == player:
					entry.check.set_pressed_no_signal(false)
					break
			info_label.text = "Jogador indisponivel (lesao/suspensao)!"
			return
		if selected_starters.size() >= 11:
			for entry in all_player_rows:
				if entry.player == player:
					entry.check.set_pressed_no_signal(false)
					break
			info_label.text = "Maximo de 11 titulares!"
			return
		selected_starters.append(player)
	else:
		selected_starters.erase(player)
	_update_confirm_btn()
	info_label.text = str(selected_starters.size()) + "/11 titulares selecionados"

func _sell_player(player):
	var club = GameManager.get_player_club()
	if club == null: return
	if club.PlayerIds.size() <= TransferService.MIN_SQUAD_SIZE:
		info_label.text = "Elenco minimo de " + str(TransferService.MIN_SQUAD_SIZE) + " jogadores!"
		return
	var ts = TransferService.new()
	var fee = ts.calculate_minimum_fee(player, club)
	var season = GameManager.get_current_season()
	var year = season.Year if season != null else 2026
	if not ts.release_player(club, player, fee, {"year": year, "month": 6, "day": 1}, GameManager.context, "Mercado"):
		info_label.text = "Venda nao concluida!"
		return
	GameManager.selected_starters.erase(player)
	GameManager.add_message(player.display_name() + " vendido por " + THEME.format_money(fee))
	_populate()

func _on_confirm():
	if selected_starters.size() < 11:
		return
	var gk_count = 0
	var injured_found = false
	var suspended_found = false
	for p in selected_starters:
		if p.Injury > 0:
			injured_found = true
		if p.SuspensionMatches > 0:
			suspended_found = true
		if p.Position == 0:
			gk_count += 1
	if injured_found:
		info_label.text = "Jogador lesionado nao pode ser titular!"
		return
	if suspended_found:
		info_label.text = "Jogador suspenso nao pode ser titular!"
		return
	if gk_count < 1:
		info_label.text = "Precisa de pelo menos 1 goleiro titular!"
		return
	GameManager.selected_starters = selected_starters
	GameManager.selected_formation = selected_formation
	GameManager.save_game()
	get_tree().change_scene_to_file("res://scenes/ui/dashboard.tscn")
