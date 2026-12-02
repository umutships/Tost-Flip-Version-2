extends RefCounted

const MODE_KEYS: Array[String] = ["classic", "skilled", "sandwich", "rodent", "space"]
const MODE_NAMES: Array[String] = ["Klasik", "Usta Şef", "Sandviç Ustası", "Kemirgen", "Uzay Sandviçi"]

var path := "user://tost_flip_stats.cfg"
var play_time := 0.0
var successes := 0
var failures := 0
var records: Array[int] = [0, 0, 0, 0, 0]


func load_stats() -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return
	play_time = maxf(0.0, float(file.get_value("stats", "play_time", 0.0)))
	successes = maxi(0, int(file.get_value("stats", "successes", 0)))
	failures = maxi(0, int(file.get_value("stats", "failures", 0)))
	for i in MODE_KEYS.size():
		records[i] = maxi(0, int(file.get_value("records", MODE_KEYS[i], 0)))


func save_stats() -> void:
	var file := ConfigFile.new()
	file.set_value("stats", "play_time", play_time)
	file.set_value("stats", "successes", successes)
	file.set_value("stats", "failures", failures)
	for i in MODE_KEYS.size():
		file.set_value("records", MODE_KEYS[i], records[i])
	if file.save(path) != OK:
		push_warning("İstatistikler kaydedilemedi.")


func add_landing(success: bool) -> void:
	if success:
		successes += 1
	else:
		failures += 1
	save_stats()


func update_record(mode: int, score: int) -> void:
	if score > records[mode]:
		records[mode] = score


func highest_score() -> int:
	return records.max()


func success_percent() -> int:
	var total := successes + failures
	return roundi(100.0 * successes / total) if total > 0 else 0


func play_time_text() -> String:
	var seconds := int(play_time)
	return "%d sa %02d dk %02d sn" % [seconds / 3600, seconds / 60 % 60, seconds % 60]
