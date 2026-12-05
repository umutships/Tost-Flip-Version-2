extends Node
## Autoload: tost çeşitleri, kilit durumu ve seçim. Project Settings > Autoload'da "ToastManager" adıyla tanımlı.

signal toast_unlocked(toast_id: String)
signal toast_selected(toast_id: String)

const SAVE_PATH := "user://toast_save.cfg"
## Test için true yap: tüm tostların kilidi açılır. Yayınlamadan önce false yap!
const DEBUG_UNLOCK_ALL := false

var toasts: Array[ToastData] = []
var unlocked: Dictionary = {"tereyagli": true}
var selected_id: String = "tereyagli"
var best_score: int = 0


func _ready() -> void:
	_build_toasts()
	load_data()


func _make(id: String, name: String, unlock: int, mult: float, rnd: bool, info: String, detail: String, art: String) -> ToastData:
	var t := ToastData.new()
	t.id = id
	t.display_name = name
	t.unlock_score = unlock
	t.spin_speed_mult = mult
	t.random_speed = rnd
	t.info = info
	t.detail = detail
	t.art_path = art
	return t


func _build_toasts() -> void:
	toasts = [
		_make("tereyagli", "Tereyağlı Tost", 0, 1.0, false, "Dengeli  •  Orta dönüş", "Klasik başlangıç!\nDengeli ve güvenilir.", "res://assets/toast_butter.png"),
		_make("receli", "Reçelli Tost", 5, 1.3, false, "Hızlı  •  Çabuk dönüş", "Daha hızlı!", "res://assets/collection_ui/toast_receli.png"),
		_make("sucuklu", "Sucuklu Tost", 10, 0.75, false, "Ağır  •  Yavaş dönüş", "Daha yavaş!", "res://assets/collection_ui/toast_sucuklu.png"),
		_make("bomba", "Bomba Tost", 15, 1.0, true, "Sürpriz  •  Rastgele dönüş", "Bazen hızlı, bazen yavaş!", "res://assets/collection_ui/toast_bomba.png"),
	]


func get_toast(id: String) -> ToastData:
	for t in toasts:
		if t.id == id:
			return t
	return toasts[0]


func get_selected() -> ToastData:
	return get_toast(selected_id)


func is_unlocked(id: String) -> bool:
	if DEBUG_UNLOCK_ALL:
		return true
	return bool(unlocked.get(id, false))


func report_score(score: int) -> void:
	if score <= best_score:
		return
	best_score = score
	for t in toasts:
		if not is_unlocked(t.id) and best_score >= t.unlock_score:
			unlocked[t.id] = true
			toast_unlocked.emit(t.id)
	save_data()


func select(id: String) -> void:
	if is_unlocked(id):
		selected_id = id
		toast_selected.emit(id)
		save_data()


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("toast", "unlocked", unlocked)
	cfg.set_value("toast", "selected", selected_id)
	cfg.set_value("toast", "best", best_score)
	cfg.save(SAVE_PATH)


func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	unlocked = cfg.get_value("toast", "unlocked", unlocked)
	unlocked["tereyagli"] = true
	selected_id = cfg.get_value("toast", "selected", "tereyagli")
	best_score = cfg.get_value("toast", "best", 0)
	# Açılan tostları kayıtlı rekora göre tamamla
	for t in toasts:
		if best_score >= t.unlock_score:
			unlocked[t.id] = true
	if not is_unlocked(selected_id):
		selected_id = "tereyagli"
