extends SceneTree

const PlayerStats = preload("res://gameplay/player_stats.gd")


func _init() -> void:
	var path := "user://tost_flip_stats_test.cfg"
	DirAccess.remove_absolute(path)
	var stats := PlayerStats.new()
	stats.path = path
	assert(stats.success_percent() == 0, "Empty stats should not divide by zero")
	stats.play_time = 3725.4
	stats.update_record(2, 300)
	stats.update_record(2, 100)
	stats.add_landing(true)
	stats.add_landing(true)
	stats.add_landing(false)
	var loaded := PlayerStats.new()
	loaded.path = path
	loaded.load_stats()
	assert(loaded.successes == 2 and loaded.failures == 1, "Landings should persist")
	assert(loaded.records[2] == 300 and loaded.highest_score() == 300, "Records should keep the best score")
	assert(loaded.success_percent() == 67, "Success ratio should be rounded")
	assert(loaded.play_time_text() == "1 sa 02 dk 05 sn", "Play time should be formatted")
	DirAccess.remove_absolute(path)
	print("PlayerStats passed")
	quit(0)
