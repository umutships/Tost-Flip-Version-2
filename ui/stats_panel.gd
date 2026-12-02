extends CanvasLayer

signal closed

const HudTheme: Theme = preload("res://ui/hud_theme.tres")
const PlayerStats = preload("res://gameplay/player_stats.gd")
const TEXT_COLOR := Color(0.36, 0.19, 0.08)
const ACCENT_COLOR := Color(0.62, 0.34, 0.14)

var _rows: VBoxContainer


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.theme = HudTheme
	add_child(center)

	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.99, 0.93, 0.78)
	box.border_color = Color(0.54, 0.29, 0.13)
	box.set_border_width_all(6)
	box.set_corner_radius_all(22)
	box.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", box)
	panel.custom_minimum_size = Vector2(500, 0)
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	column.add_child(_label("İSTATİSTİKLER", 30, ACCENT_COLOR, HORIZONTAL_ALIGNMENT_CENTER))

	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 2)
	column.add_child(_rows)

	var close := Button.new()
	close.text = "KAPAT"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.custom_minimum_size = Vector2(180, 48)
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(close_panel)
	column.add_child(close)
	hide()


func open_panel(stats: PlayerStats, best_score: int) -> void:
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	_add_row("Toplam oynama süresi", stats.play_time_text())
	_add_row("Toplam başarılı atış", str(stats.successes))
	_add_row("En yüksek skor", str(maxi(best_score, stats.highest_score())))
	var failed_percent := 100 - stats.success_percent() if stats.successes + stats.failures > 0 else 0
	_add_row("Başarılı iniş", "%d  (%%%d)" % [stats.successes, stats.success_percent()])
	_add_row("Başarısız iniş", "%d  (%%%d)" % [stats.failures, failed_percent])
	_rows.add_child(_label("Modlara göre kişisel rekorlar", 21, ACCENT_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	for i in PlayerStats.MODE_NAMES.size():
		_add_row(PlayerStats.MODE_NAMES[i], str(stats.records[i]))
	show()


func close_panel() -> void:
	if not visible:
		return
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_panel()


func _add_row(title: String, value: String) -> void:
	var row := HBoxContainer.new()
	var name_label := _label(title, 19, TEXT_COLOR, HORIZONTAL_ALIGNMENT_LEFT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	row.add_child(_label(value, 19, TEXT_COLOR, HORIZONTAL_ALIGNMENT_RIGHT))
	_rows.add_child(row)


func _label(text: String, size: int, color: Color, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = alignment
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 0)
	return label
