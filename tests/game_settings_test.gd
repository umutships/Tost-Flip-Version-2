extends SceneTree

const GameSettings = preload("res://gameplay/game_settings.gd")


func _init() -> void:
	var path := "user://tost_flip_settings_test.cfg"
	DirAccess.remove_absolute(path)
	var settings := GameSettings.new()
	settings.path = path
	assert(not settings.load_settings(), "Missing file should keep defaults")
	settings.music_volume = 0.35
	settings.resolution = Vector2i(1600, 900)
	settings.screen_shake = false
	settings.rebind("flip_left", "key:32")
	assert(settings.bindings["air_boost"] == "mouse:1", "Conflicting binding should be swapped")
	settings.save_settings()
	var loaded := GameSettings.new()
	loaded.path = path
	assert(loaded.load_settings(), "Saved settings should load")
	assert(is_equal_approx(loaded.music_volume, 0.35) and loaded.resolution == Vector2i(1600, 900), "Audio and video should persist")
	assert(not loaded.screen_shake and loaded.bindings["flip_left"] == "key:32", "Options and controls should persist")
	var press := InputEventKey.new()
	press.keycode = KEY_SPACE
	press.pressed = true
	assert(loaded.matches(press, "flip_left"), "Rebound key should trigger its action")
	loaded.apply_audio()
	var bus := AudioServer.get_bus_index("Music")
	assert(is_equal_approx(AudioServer.get_bus_volume_db(bus), linear_to_db(0.35)), "Music volume should reach the bus")
	loaded.reset_defaults()
	assert(loaded.bindings == GameSettings.DEFAULT_BINDINGS and loaded.screen_shake, "Reset should restore defaults")
	DirAccess.remove_absolute(path)
	print("GameSettings passed")
	quit(0)
