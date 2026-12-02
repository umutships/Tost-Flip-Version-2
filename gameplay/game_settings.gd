extends RefCounted

const RESOLUTIONS: Array[Vector2i] = [Vector2i(1152, 648), Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080)]
const ACTIONS: Array[String] = ["flip_left", "flip_right", "move_left", "move_right", "air_boost"]
const ACTION_NAMES := {
	"flip_left": "Fırlat / Sola döndür",
	"flip_right": "Sağa döndür",
	"move_left": "Uzayda sola git",
	"move_right": "Uzayda sağa git",
	"air_boost": "Hava takviyesi",
}
const DEFAULT_BINDINGS := {
	"flip_left": "mouse:1",
	"flip_right": "mouse:2",
	"move_left": "key:65",
	"move_right": "key:68",
	"air_boost": "key:32",
}

static var effects_enabled := true

var path := "user://tost_flip_settings.cfg"
var music_volume := 1.0
var sfx_volume := 1.0
var fullscreen := false
var resolution := RESOLUTIONS[0]
var screen_shake := true
var bindings: Dictionary = DEFAULT_BINDINGS.duplicate()


func load_settings() -> bool:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return false
	music_volume = clampf(float(file.get_value("audio", "music", 1.0)), 0.0, 1.0)
	sfx_volume = clampf(float(file.get_value("audio", "sfx", 1.0)), 0.0, 1.0)
	fullscreen = bool(file.get_value("video", "fullscreen", false))
	var saved: Variant = file.get_value("video", "resolution", RESOLUTIONS[0])
	if saved is Vector2i and saved in RESOLUTIONS:
		resolution = saved
	screen_shake = bool(file.get_value("video", "screen_shake", true))
	effects_enabled = bool(file.get_value("video", "effects", true))
	for action in ACTIONS:
		var binding := String(file.get_value("controls", action, DEFAULT_BINDINGS[action]))
		if binding.begins_with("key:") or binding.begins_with("mouse:"):
			bindings[action] = binding
	return true


func save_settings() -> void:
	var file := ConfigFile.new()
	file.set_value("audio", "music", music_volume)
	file.set_value("audio", "sfx", sfx_volume)
	file.set_value("video", "fullscreen", fullscreen)
	file.set_value("video", "resolution", resolution)
	file.set_value("video", "screen_shake", screen_shake)
	file.set_value("video", "effects", effects_enabled)
	for action in ACTIONS:
		file.set_value("controls", action, bindings[action])
	if file.save(path) != OK:
		push_warning("Ayarlar kaydedilemedi.")


func reset_defaults() -> void:
	music_volume = 1.0
	sfx_volume = 1.0
	fullscreen = false
	resolution = RESOLUTIONS[0]
	screen_shake = true
	effects_enabled = true
	bindings = DEFAULT_BINDINGS.duplicate()


func apply_audio() -> void:
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("SFX", sfx_volume)


func apply_window() -> void:
	if DisplayServer.get_name() == "headless" or Engine.is_embedded_in_editor():
		return
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(resolution)
	var screen := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var offset := (screen.size - resolution) / 2
	DisplayServer.window_set_position(screen.position + Vector2i(maxi(0, offset.x), maxi(0, offset.y)))


static func ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)


func event_binding(event: InputEvent) -> String:
	if event is InputEventKey and event.pressed and not event.echo:
		return "key:%d" % event.keycode
	if event is InputEventMouseButton and event.pressed:
		return "mouse:%d" % event.button_index
	return ""


func matches(event: InputEvent, action: String) -> bool:
	return event_binding(event) == bindings[action]


func is_held(action: String) -> bool:
	var parts: PackedStringArray = String(bindings[action]).split(":")
	if parts[0] == "key":
		return Input.is_key_pressed(int(parts[1]) as Key)
	return Input.is_mouse_button_pressed(int(parts[1]) as MouseButton)


func is_bound(binding: String) -> bool:
	return binding in bindings.values()


func rebind(action: String, binding: String) -> void:
	for other in ACTIONS:
		if other != action and bindings[other] == binding:
			bindings[other] = bindings[action]
	bindings[action] = binding


func binding_text(action: String) -> String:
	var parts: PackedStringArray = String(bindings[action]).split(":")
	var code := int(parts[1])
	if parts[0] == "mouse":
		return {1: "Sol tık", 2: "Sağ tık", 3: "Orta tık"}.get(code, "Fare %d" % code)
	if code == KEY_SPACE:
		return "Boşluk"
	return OS.get_keycode_string(code as Key)


func _set_bus_volume(bus_name: String, volume: float) -> void:
	ensure_bus(bus_name)
	var index := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(index, volume <= 0.0)
