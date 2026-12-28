extends Control

@onready var name_label = $VBoxContainer/TopBar/Margin/HBox/NameLabel
@onready var pos_age_label = $VBoxContainer/Margin/VBox/PosAgeOverall
@onready var stats_grid = $VBoxContainer/Margin/VBox/ScrollContainer/InnerVBox/StatsGrid
@onready var extra_grid = $VBoxContainer/Margin/VBox/ScrollContainer/InnerVBox/ExtraGrid
@onready var season_stats_grid = $VBoxContainer/Margin/VBox/ScrollContainer/InnerVBox/SeasonStatsGrid
@onready var close_btn = $VBoxContainer/TopBar/Margin/HBox/CloseBtn
@onready var renew_btn = $VBoxContainer/ButtonBar/Margin/HBox/RenewBtn
@onready var sell_btn = $VBoxContainer/ButtonBar/Margin/HBox/SellBtn

var current_player = null
var THEME = ThemePalette

func _ready():
	close_btn.pressed.connect(_on_close)
	renew_btn.pressed.connect(_on_renew)
	sell_btn.pressed.connect(_on_sell)
	THEME.style_danger_btn(close_btn)
	THEME.style_primary_btn(renew_btn)
	THEME.style_danger_btn(sell_btn)
	var s = StyleBoxFlat.new()
	s.bg_color = THEME.c("bg_primary")
	s.border_color = THEME.c("border")
	s.border_width_left = 1
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.corner_radius_top_left = 8
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_left = 8
	s.corner_radius_bottom_right = 8
	add_theme_stylebox_override("panel", s)

func show_player(p):
	for c in stats_grid.get_children():
		c.queue_free()
	for c in extra_grid.get_children():
		c.queue_free()
	for c in season_stats_grid.get_children():
		c.queue_free()

	current_player = p
	var pos_names = ["Goleiro", "Defensor", "Meia", "Atacante"]
	var pos_str = pos_names[p.Position] if p.Position >= 0 and p.Position < pos_names.size() else "?"
	name_label.text = p.display_name()
	pos_age_label.text = pos_str + " | " + str(p.Age) + " anos | Overall: " + str(p.overall())

	_stats_row(stats_grid, "Ritmo", str(p.Pace))
	_stats_row(stats_grid, "Finalizacao", str(p.Shooting))
	_stats_row(stats_grid, "Passe", str(p.Passing))
	_stats_row(stats_grid, "Drible", str(p.Dribbling))
	_stats_row(stats_grid, "Defesa", str(p.Defending))
	_stats_row(stats_grid, "Fisico", str(p.Physical))
	_stats_row(stats_grid, "Potencial", str(p.Potential))

	_stats_row(extra_grid, "Nacionalidade", p.Nationality if p.Nationality != "" else "Brasil")
	_stats_row(extra_grid, "Condicao", str(p.Condition) + "%", _value_color(p.Condition, 80, 50))
	_stats_row(extra_grid, "Forma", str(p.Form) + "%", _value_color(p.Form, 60, 40))
	_stats_row(extra_grid, "Moral", str(p.Morale) + "%", _value_color(p.Morale, 60, 40))
	if p.Injury > 0:
		_stats_row(extra_grid, "Lesao", str(p.InjuryDaysRemaining) + " dias", THEME.c("danger"))
	else:
		_stats_row(extra_grid, "Lesao", "Nenhuma", THEME.c("accent"))
	_stats_row(extra_grid, "Salario", THEME.format_money(p.Wage) + "/sem")
	_stats_row(extra_grid, "Valor Mercado", THEME.format_money(p.market_value()))
	var ts = TransferService.new()
	var min_fee = ts.calculate_minimum_fee(p, GameManager.get_player_club())
	_stats_row(extra_grid, "Valor Minimo Venda", THEME.format_money(min_fee))
	if p.ContractEnd != null:
		var ce = p.ContractEnd
		_stats_row(extra_grid, "Contrato ate", str(ce.get("day", 1)) + "/" + str(ce.get("month", 1)) + "/" + str(ce.get("year", 0)))
	else:
		_stats_row(extra_grid, "Contrato", "Sem contrato", THEME.c("warning"))

	_stats_row(season_stats_grid, "Jogos (temp)", str(p.AppearancesThisSeason))
	_stats_row(season_stats_grid, "Gols (temp)", str(p.GoalsThisSeason))
	_stats_row(season_stats_grid, "Assists (temp)", str(p.AssistsThisSeason))
	_stats_row(season_stats_grid, "Cartoes Amarelos", str(p.YellowCardsThisSeason))
	_stats_row(season_stats_grid, "Cartoes Vermelhos", str(p.RedCardsThisSeason))
	_stats_row(season_stats_grid, "Minutos Jogados", str(p.MinutesPlayedThisSeason))
	_stats_row(season_stats_grid, "Total Gols Carreira", str(p.TotalGoals))
	_stats_row(season_stats_grid, "Total Assists Carreira", str(p.TotalAssists))

	renew_btn.disabled = false
	renew_btn.text = "Renovar Contrato"
	sell_btn.disabled = false
	sell_btn.text = "Vender Jogador"
	show()

func _value_color(val: int, high: int, low: int) -> Color:
	if val >= high: return THEME.c("accent")
	if val >= low: return Color(1, 0.8, 0)
	return THEME.c("danger")

func _stats_row(grid: GridContainer, label: String, value: String, color: Variant = null):
	var lbl = THEME.make_label(label, 11, THEME.c("text_secondary"))
	lbl.custom_minimum_size = Vector2(140, 20)
	var val = THEME.make_label(value, 11, THEME.c("text_primary"), true)
	val.custom_minimum_size = Vector2(100, 20)
	if color != null:
		val.add_theme_color_override("font_color", color)
	grid.add_child(lbl)
	grid.add_child(val)

func _on_close():
	hide()

func _on_renew():
	if current_player == null:
		return
	var club = GameManager.get_player_club()
	if club == null:
		return
	var new_wage = current_player.Wage * (1.0 + (randf() - 0.3) * 0.5)
	new_wage = round(new_wage / 100.0) * 100.0
	if new_wage < 500.0:
		new_wage = 500.0
	var agent_fee = new_wage * 4
	if club.Budget < agent_fee:
		renew_btn.text = "Sem fundos!"
		renew_btn.disabled = true
		return
	var ts = TransferService.new()
	var season = GameManager.get_current_season()
	var year = season.Year if season != null else 2026
	if not ts.renew_contract(club, current_player, new_wage, 3, {"year": year, "month": 6, "day": 1}, GameManager.context, agent_fee):
		renew_btn.text = "Falha ao renovar"
		renew_btn.disabled = true
		return
	current_player.Morale = clampi(current_player.Morale + 15, 0, 100)
	name_label.text = current_player.display_name() + " (renovado)"
	renew_btn.text = "Renovado!"
	renew_btn.disabled = true

func _on_sell():
	if current_player == null:
		return
	var club = GameManager.get_player_club()
	if club == null:
		return
	if club.PlayerIds.size() <= TransferService.MIN_SQUAD_SIZE:
		name_label.text = current_player.display_name() + " (elenco minimo!)"
		return
	var ts = TransferService.new()
	var min_fee = ts.calculate_minimum_fee(current_player, club)
	var season = GameManager.get_current_season()
	var year = season.Year if season != null else 2026
	if not ts.release_player(club, current_player, min_fee, {"year": year, "month": 6, "day": 1}, GameManager.context, "Mercado"):
		name_label.text = current_player.display_name() + " (venda nao concluida!)"
		return
	GameManager.selected_starters.erase(current_player)
	GameManager.add_message(current_player.display_name() + " vendido por " + THEME.format_money(min_fee) + "! Saldo: " + THEME.format_money(club.Balance))
	current_player = null
	hide()
