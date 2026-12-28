extends Control

@onready var novo_jogo_btn := $CenterContainer/VBox/NovoJogo
@onready var continuar_btn := $CenterContainer/VBox/Continuar
@onready var configuracoes_btn := $CenterContainer/VBox/Configuracoes
@onready var sair_btn := $CenterContainer/VBox/Sair
@onready var save_dialog := $SaveDialog
@onready var save_name_input := $SaveDialog/Margin/VBoxContainer/SaveNameInput
@onready var dialog_confirm := $SaveDialog/Margin/VBoxContainer/HBox/ConfirmBtn
@onready var dialog_cancel := $SaveDialog/Margin/VBoxContainer/HBox/CancelBtn
@onready var dialog_error := $SaveDialog/Margin/VBoxContainer/ErrorLabel
@onready var save_list := $SaveList
@onready var save_list_container := $SaveList/Margin/VBoxContainer/ScrollContainer/SaveListContainer
@onready var load_back_btn := $SaveList/Margin/VBoxContainer/BackBtn
@onready var loading_label := $LoadingLabel
@onready var config_dialog := $ConfigDialog
@onready var config_close_btn := $ConfigDialog/Margin/VBoxContainer/CloseConfigBtn

var THEME = ThemePalette

func _ready():
	_style_buttons()
	novo_jogo_btn.pressed.connect(_on_novo_jogo_pressed)
	continuar_btn.pressed.connect(_on_continuar_pressed)
	configuracoes_btn.pressed.connect(_on_configuracoes_pressed)
	sair_btn.pressed.connect(_on_sair_pressed)
	dialog_confirm.pressed.connect(_on_dialog_confirm)
	dialog_cancel.pressed.connect(_on_dialog_cancel)
	load_back_btn.pressed.connect(_on_load_back)
	config_close_btn.pressed.connect(_on_config_close)
	save_dialog.hide()
	config_dialog.hide()
	save_list.hide()
	loading_label.hide()

func _style_buttons():
	for btn in [novo_jogo_btn, continuar_btn, configuracoes_btn, sair_btn]:
		if btn == novo_jogo_btn:
			THEME.style_primary_btn(btn)
		else:
			THEME.style_secondary_btn(btn)
		btn.size_flags_horizontal = 3
	THEME.style_primary_btn(dialog_confirm)
	THEME.style_secondary_btn(dialog_cancel)
	THEME.style_secondary_btn(load_back_btn)
	THEME.style_secondary_btn(config_close_btn)
	THEME.style_input(save_name_input)

func _on_novo_jogo_pressed():
	save_name_input.text = ""
	dialog_error.text = ""
	save_dialog.show()

func _on_dialog_confirm():
	var name_text = save_name_input.text.strip_edges()
	if name_text.is_empty():
		dialog_error.text = "Digite um nome para o save!"
		return
	dialog_error.text = ""
	save_dialog.hide()
	loading_label.show()

	var manager = NewGameManager.new()
	GameManager.current_save_name = name_text
	manager.create_game_world()
	loading_label.hide()
	get_tree().change_scene_to_file("res://scenes/ui/club_selection.tscn")

func _on_dialog_cancel():
	save_dialog.hide()

func _on_continuar_pressed():
	_populate_save_list()
	save_list.show()

func _populate_save_list():
	for c in save_list_container.get_children():
		c.queue_free()
	var saves = GameManager.list_saves()
	if saves.size() == 0:
		var lbl = THEME.make_label("Nenhum save encontrado.", 12, THEME.c("text_muted"))
		save_list_container.add_child(lbl)
		return
	for info in saves:
		var row = HBoxContainer.new()
		var btn = Button.new()
		var name_str = info.get("save_name", "Jogo " + str(info.slot))
		var club_str = info.get("club_name", "?")
		var round_str = str(maxi(1, int(info.get("round", 0)) + 1))
		btn.text = name_str + " - " + club_str + " (Rodada " + round_str + ")"
		btn.custom_minimum_size = Vector2(400, 0)
		THEME.style_flat_btn(btn)
		btn.pressed.connect(_on_save_selected.bind(info.slot))
		var delete_btn = Button.new()
		delete_btn.text = "X"
		THEME.style_danger_btn(delete_btn)
		delete_btn.custom_minimum_size = Vector2(40, 32)
		delete_btn.pressed.connect(_on_delete_save.bind(info.slot, row.get_parent() if row.get_parent() != null else save_list_container))
		row.add_child(btn)
		row.add_child(delete_btn)
		save_list_container.add_child(row)

func _on_save_selected(slot: int):
	if GameManager.load_game(slot):
		get_tree().change_scene_to_file("res://scenes/ui/dashboard.tscn")

func _on_delete_save(slot: int, container):
	var path = "user://saves/slot_" + str(slot) + ".json"
	var dir = DirAccess.open("user://saves")
	if dir != null:
		dir.remove("slot_" + str(slot) + ".json")
	_populate_save_list()

func _on_load_back():
	save_list.hide()

func _on_configuracoes_pressed():
	config_dialog.show()

func _on_config_close():
	config_dialog.hide()

func _on_sair_pressed():
	get_tree().quit()
