class_name ToastData
extends Resource

@export var id: String
@export var display_name: String
@export var unlock_score: int = 0
@export var spin_speed_mult: float = 1.0
@export var random_speed: bool = false
@export var speed_min: float = 0.6
@export var speed_max: float = 1.6
@export var info: String = ""      # kart üzerindeki kısa özellik satırı
@export var detail: String = ""    # kart üzerindeki açıklama
@export var art_path: String = ""  # koleksiyon kartı görseli


func get_spin_multiplier() -> float:
	if random_speed:
		return randf_range(speed_min, speed_max)
	return spin_speed_mult
