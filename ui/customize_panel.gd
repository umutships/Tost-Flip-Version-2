extends CanvasLayer

const HudTheme: Theme = preload("res://ui/hud_theme.tres")
const Customization = preload("res://gameplay/customization.gd")
const TEXT_COLOR := Color(0.36, 0.19, 0.08)
const ACCENT_COLOR := Color(0.62, 0.34, 0.14)

var _rows: VBoxContainer


func _ready() -> void:
	layer = 20
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.theme = HudTheme
	add_child(center)

	var panel := PanelContainer.new()
	var box := _box(Color(0.99, 0.93, 0.78), Color(0.54, 0.29, 0.13), 6, 22)
	box.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", box)
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	panel.add_child(column)
	column.add_child(_label("KİŞİSELLEŞTİRME", 28, ACCENT_COLOR, HORIZONTAL_ALIGNMENT_CENTER))

	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 7)
	column.add_child(_rows)

	var close := Button.new()
	close.text = "KAPAT"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.custom_minimum_size = Vector2(200, 44)
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(hide)
	column.add_child(close)
	hide()


func open_panel() -> void:
	_rebuild()
	show()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		hide()


func _rebuild() -> void:
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	for category in Customization.CATEGORIES:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var title := _label(Customization.TITLES[category], 19, TEXT_COLOR, HORIZONTAL_ALIGNMENT_LEFT)
		title.custom_minimum_size = Vector2(175, 0)
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(title)
		for option in Customization.OPTIONS[category]:
			row.add_child(_card(category, option))
		_rows.add_child(row)


func _card(category: String, option: String) -> Button:
	var selected: bool = Customization.choices[category] == option
	var card := Button.new()
	card.name = "%s_%s" % [category, option]
	card.text = Customization.NAMES[option]
	card.icon = Customization.option_icon(category, option)
	card.expand_icon = true
	card.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.custom_minimum_size = Vector2(228, 76)
	card.focus_mode = Control.FOCUS_NONE
	card.add_theme_font_size_override("font_size", 16)
	card.add_theme_constant_override("outline_size", 0)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color"]:
		card.add_theme_color_override(color_name, TEXT_COLOR)
	var fill := Color(0.78, 0.93, 0.62) if selected else Color(1.0, 0.98, 0.9)
	var edge := Color(0.24, 0.55, 0.16) if selected else Color(0.75, 0.55, 0.35)
	var style := _box(fill, edge, 5 if selected else 3, 14)
	style.set_content_margin_all(8)
	for state in ["normal", "hover", "pressed"]:
		card.add_theme_stylebox_override(state, style)
	card.pressed.connect(func():
		Customization.choose(category, option)
		_rebuild())
	return card


func _box(fill: Color, edge: Color, border: int, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(border)
	box.set_corner_radius_all(radius)
	return box


func _label(text: String, size: int, color: Color, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = alignment
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 0)
	return label
