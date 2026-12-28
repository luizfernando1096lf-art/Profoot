class_name ThemePalette
static func colors() -> Dictionary:
	return {
		"bg_primary": Color("#0d1117"),
		"bg_secondary": Color("#161b22"),
		"bg_tertiary": Color("#21262d"),
		"bg_hover": Color("#30363d"),
		"sidebar_bg": Color("#0a0e14"),
		"topbar_bg": Color("#161b22"),
		"accent": Color("#238636"),
		"accent_hover": Color("#2ea043"),
		"accent_text": Color("#f0f6fc"),
		"danger": Color("#da3633"),
		"danger_hover": Color("#f85149"),
		"warning": Color("#d29922"),
		"info": Color("#58a6ff"),
		"text_primary": Color("#f0f6fc"),
		"text_secondary": Color("#8b949e"),
		"text_muted": Color("#484f58"),
		"border": Color("#30363d"),
		"card_bg": Color("#161b22"),
		"card_border": Color("#30363d"),
		"table_header": Color("#21262d"),
		"table_row_even": Color("#161b22"),
		"table_row_odd": Color("#0d1117"),
		"table_highlight": Color("#1f3a2e"),
	}
static func c(name: String) -> Color:
	return colors()[name]

static func _card_style(border: bool = true) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = c("card_bg")
	if border:
		s.border_color = c("card_border")
		s.border_width_left = 1
		s.border_width_top = 1
		s.border_width_right = 1
		s.border_width_bottom = 1
	s.corner_radius_top_left = 6
	s.corner_radius_top_right = 6
	s.corner_radius_bottom_left = 6
	s.corner_radius_bottom_right = 6
	s.content_margin_left = 12
	s.content_margin_top = 8
	s.content_margin_right = 12
	s.content_margin_bottom = 8
	return s

static func _btn_style(bg: Color, bg_hover: Color) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = bg
	s.border_width_left = 1
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.corner_radius_top_left = 4
	s.corner_radius_top_right = 4
	s.corner_radius_bottom_left = 4
	s.corner_radius_bottom_right = 4
	s.content_margin_left = 8
	s.content_margin_top = 4
	s.content_margin_right = 8
	s.content_margin_bottom = 4
	return s

static func _table_header_style() -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = c("table_header")
	s.border_color = c("border")
	s.border_width_left = 0
	s.border_width_top = 0
	s.border_width_right = 0
	s.border_width_bottom = 1
	s.content_margin_left = 8
	s.content_margin_top = 4
	s.content_margin_right = 8
	s.content_margin_bottom = 4
	return s

static func _table_row_style(even: bool, highlight: bool) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	if highlight:
		s.bg_color = c("table_highlight")
	elif even:
		s.bg_color = c("table_row_even")
	else:
		s.bg_color = c("table_row_odd")
	s.content_margin_left = 8
	s.content_margin_top = 2
	s.content_margin_right = 8
	s.content_margin_bottom = 2
	return s

static func style_primary_btn(btn: Button):
	var normal = _btn_style(c("accent"), c("accent_hover"))
	var hover = _btn_style(c("accent_hover"), c("accent"))
	var pressed = _btn_style(Color("#1a6b2c"), Color("#1a6b2c"))
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", c("accent_text"))
	btn.add_theme_font_size_override("font_size", 13)
	btn.custom_minimum_size = Vector2(0, 36)

static func style_secondary_btn(btn: Button):
	var normal = _btn_style(c("bg_tertiary"), c("bg_hover"))
	var hover = _btn_style(c("bg_hover"), c("bg_tertiary"))
	var pressed = _btn_style(c("border"), c("border"))
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", c("text_primary"))
	btn.add_theme_font_size_override("font_size", 13)
	btn.custom_minimum_size = Vector2(0, 36)

static func style_danger_btn(btn: Button):
	var normal = _btn_style(c("danger"), c("danger_hover"))
	var hover = _btn_style(c("danger_hover"), c("danger"))
	var pressed = _btn_style(Color("#b52b28"), Color("#b52b28"))
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_font_size_override("font_size", 13)
	btn.custom_minimum_size = Vector2(0, 36)

static func style_sidebar_btn(btn: Button, active: bool = false):
	var bg = c("accent") if active else Color.TRANSPARENT
	var bg_hover = Color(c("accent").r, c("accent").g, c("accent").b, 0.3)
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = Color.TRANSPARENT
	s.border_width_left = 3 if active else 0
	s.border_color = c("accent") if active else Color.TRANSPARENT
	s.content_margin_left = 12
	s.content_margin_top = 6
	s.content_margin_right = 12
	s.content_margin_bottom = 6
	btn.add_theme_stylebox_override("normal", s)
	var hs = StyleBoxFlat.new()
	hs.bg_color = bg_hover
	hs.border_color = Color.TRANSPARENT
	hs.content_margin_left = 12
	hs.content_margin_top = 6
	hs.content_margin_right = 12
	hs.content_margin_bottom = 6
	btn.add_theme_stylebox_override("hover", hs)
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(c("accent").r, c("accent").g, c("accent").b, 0.4)
	ps.content_margin_left = 12
	ps.content_margin_top = 6
	ps.content_margin_right = 12
	ps.content_margin_bottom = 6
	btn.add_theme_stylebox_override("pressed", ps)
	btn.add_theme_color_override("font_color", c("text_primary") if active else c("text_secondary"))
	btn.add_theme_color_override("font_hover_color", c("text_primary"))
	btn.add_theme_font_size_override("font_size", 13)
	btn.custom_minimum_size = Vector2(0, 36)
	btn.size_flags_horizontal = 3
	btn.size_flags_vertical = 0

static func make_label(text: String, size: int = 12, color = null, bold: bool = false) -> Label:
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	if bold and color == null:
		l.add_theme_color_override("font_color", c("text_primary"))
	elif color != null:
		l.add_theme_color_override("font_color", color)
	return l

static func make_separator() -> HSeparator:
	var sep = HSeparator.new()
	sep.add_theme_color_override("color", c("border"))
	return sep

static func make_card(title: String = "") -> PanelContainer:
	var p = PanelContainer.new()
	p.add_theme_stylebox_override("panel", _card_style())
	if title != "":
		var vb = VBoxContainer.new()
		var hb = HBoxContainer.new()
		var tl = make_label(title, 14, c("text_primary"), true)
		hb.add_child(tl)
		var spacer = Control.new()
		spacer.size_flags_horizontal = 3
		hb.add_child(spacer)
		vb.add_child(hb)
		vb.add_child(make_separator())
		p.add_child(vb)
	return p

static func make_table_header(cols: Array, widths: Array) -> HBoxContainer:
	var hb = HBoxContainer.new()
	hb.add_theme_stylebox_override("panel", _table_header_style())
	for i in range(cols.size()):
		var l = Label.new()
		l.text = cols[i]
		l.custom_minimum_size = Vector2(widths[i], 24)
		l.add_theme_font_size_override("font_size", 10)
		l.add_theme_color_override("font_color", c("text_secondary"))
		hb.add_child(l)
	return hb

static func make_table_row(vals: Array, widths: Array, highlight: bool = false, even: bool = false, font_color = null) -> HBoxContainer:
	var hb = HBoxContainer.new()
	hb.add_theme_stylebox_override("panel", _table_row_style(even, highlight))
	for i in range(vals.size()):
		var l = Label.new()
		l.text = str(vals[i])
		l.custom_minimum_size = Vector2(widths[i], 28)
		l.add_theme_font_size_override("font_size", 12)
		if font_color != null:
			l.add_theme_color_override("font_color", font_color)
		elif highlight:
			l.add_theme_color_override("font_color", c("accent_text"))
		else:
			l.add_theme_color_override("font_color", c("text_primary"))
		hb.add_child(l)
	return hb

static func make_table_row_status(vals: Array, widths: Array, bg_color: Color, is_player: bool = false, font_color = null) -> HBoxContainer:
	var hb = HBoxContainer.new()
	var s = StyleBoxFlat.new()
	s.bg_color = bg_color
	s.content_margin_left = 8
	s.content_margin_top = 2
	s.content_margin_right = 8
	s.content_margin_bottom = 2
	hb.add_theme_stylebox_override("panel", s)
	for i in range(vals.size()):
		var l = Label.new()
		l.text = str(vals[i])
		l.custom_minimum_size = Vector2(widths[i], 28)
		l.add_theme_font_size_override("font_size", 12)
		if font_color != null:
			l.add_theme_color_override("font_color", font_color)
		elif is_player:
			l.add_theme_color_override("font_color", c("accent_text"))
		else:
			l.add_theme_color_override("font_color", c("text_primary"))
		hb.add_child(l)
	return hb

static func make_info_card(title: String, value: String, accent = null) -> PanelContainer:
	var card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _card_style(true))
	card.custom_minimum_size = Vector2(200, 80)
	card.size_flags_horizontal = 3
	var vb = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	var title_lbl = make_label(title, 10, c("text_secondary"))
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var val_lbl = make_label(value, 18, accent if accent != null else c("text_primary"), true)
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title_lbl)
	vb.add_child(val_lbl)
	card.add_child(vb)
	return card

static func style_input(input: Control):
	if input is LineEdit:
		var le = input as LineEdit
		var s = StyleBoxFlat.new()
		s.bg_color = c("bg_tertiary")
		s.border_color = c("border")
		s.border_width_left = 1
		s.border_width_top = 1
		s.border_width_right = 1
		s.border_width_bottom = 1
		s.corner_radius_top_left = 4
		s.corner_radius_top_right = 4
		s.corner_radius_bottom_left = 4
		s.corner_radius_bottom_right = 4
		s.content_margin_left = 8
		s.content_margin_top = 4
		s.content_margin_right = 8
		s.content_margin_bottom = 4
		le.add_theme_stylebox_override("normal", s)
		le.add_theme_color_override("font_color", c("text_primary"))
		le.add_theme_color_override("cursor_color", c("accent"))
		le.custom_minimum_size = Vector2(0, 32)
	if input is OptionButton:
		var ob = input as OptionButton
		var s = StyleBoxFlat.new()
		s.bg_color = c("bg_tertiary")
		s.border_color = c("border")
		s.border_width_left = 1
		s.border_width_top = 1
		s.border_width_right = 1
		s.border_width_bottom = 1
		s.corner_radius_top_left = 4
		s.corner_radius_top_right = 4
		s.corner_radius_bottom_left = 4
		s.corner_radius_bottom_right = 4
		s.content_margin_left = 8
		s.content_margin_top = 4
		s.content_margin_right = 8
		s.content_margin_bottom = 4
		ob.add_theme_stylebox_override("normal", s)
		ob.add_theme_color_override("font_color", c("text_primary"))
		ob.add_theme_color_override("button_color", c("accent"))
		ob.add_theme_font_size_override("font_size", 13)
		ob.custom_minimum_size = Vector2(0, 36)

static func make_depth() -> int:
	return 0

static func format_money(value: float) -> String:
	var abs_val = abs(value)
	var int_part = int(abs_val)
	var dec_part = int(round((abs_val - int_part) * 100))
	var int_str = str(int_part)
	var result = ""
	var count = 0
	for i in range(int_str.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			result = "." + result
		result = int_str[i] + result
		count += 1
	var dec_str = str(dec_part)
	if dec_part < 10:
		dec_str = "0" + dec_str
	var prefix = "-" if value < 0 else ""
	return prefix + "R$ " + result + "," + dec_str
