extends CanvasLayer

signal closed

const HudTheme: Theme = preload("res://ui/hud_theme.tres")
const GameSettings = preload("res://gameplay/game_settings.gd")
const TEXT_COLOR := Color(0.36, 0.19, 0.08)
const ACCENT_COLOR := Color(0.62, 0.34, 0.14)

var settings: GameSettings
var _columns: HBoxContainer
var _waiting_action := ""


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
	box.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", box)
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	column.add_child(_label("AYARLAR", 30, ACCENT_COLOR, HORIZONTAL_ALIGNMENT_CENTER))

	_columns = HBoxContainer.new()
	_columns.add_theme_constant_override("separation", 36)
	column.add_child(_columns)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 20)
	column.add_child(buttons)
	buttons.add_child(_button("VARSAYILAN", 200, _on_reset))
	buttons.add_child(_button("KAPAT", 200, close_panel))
	hide()


func open_panel(game_settings: GameSettings) -> void:
	settings = game_settings
	_waiting_action = ""
	_rebuild()
	show()


func close_panel() -> void:
	if not visible:
		return
	_waiting_action = ""
	hide()
	closed.emit()


func _input(event: InputEvent) -> void:
	if not visible or _waiting_action.is_empty():
		return
	var binding := settings.event_binding(event)
	if binding.is_empty() or binding in ["mouse:4", "mouse:5", "mouse:6", "mouse:7"]:
		return
	get_viewport().set_input_as_handled()
	if binding != "key:%d" % KEY_ESCAPE:
		settings.rebind(_waiting_action, binding)
		settings.save_settings()
	_waiting_action = ""
	_rebuild()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_panel()


func _rebuild() -> void:
	for child in _columns.get_children():
		_columns.remove_child(child)
		child.queue_free()
	var general := _section("Ses ve görüntü")
	general.add_child(_slider_row("Müzik sesi", settings.music_volume, func(value: float): settings.music_volume = value))
	general.add_child(_slider_row("Efekt sesi", settings.sfx_volume, func(value: float): settings.sfx_volume = value))
	general.add_child(_row("Ekran modu", _button("Tam ekran" if settings.fullscreen else "Pencere", 180, _on_toggle_fullscreen)))
	var size := _button("%d × %d" % [settings.resolution.x, settings.resolution.y], 180, _on_next_resolution)
	size.disabled = settings.fullscreen
	general.add_child(_row("Çözünürlük", size))
	general.add_child(_row("Ekran sarsıntısı", _button("Açık" if settings.screen_shake else "Kapalı", 180, _on_toggle_shake)))
	general.add_child(_row("Görsel efektler", _button("Açık" if GameSettings.effects_enabled else "Kapalı", 180, _on_toggle_effects)))
	if Engine.is_embedded_in_editor():
		general.add_child(_label("Editör içi oyunda pencere ayarı uygulanmaz.", 14, ACCENT_COLOR, HORIZONTAL_ALIGNMENT_LEFT))

	var controls := _section("Kontroller")
	for action in GameSettings.ACTIONS:
		var text := "Tuşa bas..." if action == _waiting_action else settings.binding_text(action)
		controls.add_child(_row(GameSettings.ACTION_NAMES[action], _button(text, 150, _on_wait_for.bind(action))))
	controls.add_child(_label("Uzayda ok tuşları her zaman çalışır.", 14, ACCENT_COLOR, HORIZONTAL_ALIGNMENT_LEFT))


func _section(title: String) -> VBoxContainer:
	var section := VBoxContainer.new()
	section.custom_minimum_size = Vector2(390, 0)
	section.add_theme_constant_override("separation", 8)
	section.add_child(_label(title, 21, ACCENT_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	_columns.add_child(section)
	return section


func _row(title: String, control: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	var name_label := _label(title, 18, TEXT_COLOR, HORIZONTAL_ALIGNMENT_LEFT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	row.add_child(control)
	return row


func _slider_row(title: String, value: float, apply: Callable) -> HBoxContainer:
	var slider := HSlider.new()
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(180, 32)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_NONE
	var row := _row("%s  %%%d" % [title, roundi(value * 100.0)], slider)
	slider.value_changed.connect(func(changed: float):
		apply.call(changed)
		(row.get_child(0) as Label).text = "%s  %%%d" % [title, roundi(changed * 100.0)]
		settings.apply_audio()
		settings.save_settings())
	return row


func _button(text: String, width: float, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(width, 40)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	button.pressed.connect(action)
	return button


func _label(text: String, size: int, color: Color, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = alignment
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 0)
	return label


func _on_wait_for(action: String) -> void:
	_waiting_action = action
	_rebuild()


func _on_toggle_fullscreen() -> void:
	settings.fullscreen = not settings.fullscreen
	_commit_window()


func _on_next_resolution() -> void:
	var index := GameSettings.RESOLUTIONS.find(settings.resolution)
	settings.resolution = GameSettings.RESOLUTIONS[(index + 1) % GameSettings.RESOLUTIONS.size()]
	_commit_window()


func _on_toggle_shake() -> void:
	settings.screen_shake = not settings.screen_shake
	settings.save_settings()
	_rebuild()


func _on_toggle_effects() -> void:
	GameSettings.effects_enabled = not GameSettings.effects_enabled
	settings.save_settings()
	_rebuild()


func _on_reset() -> void:
	settings.reset_defaults()
	settings.apply_audio()
	_waiting_action = ""
	_commit_window()


func _commit_window() -> void:
	settings.apply_window()
	settings.save_settings()
	_rebuild()
