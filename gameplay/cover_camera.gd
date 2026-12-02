extends Camera2D
## Dünya sahnesini (mutfak + masa) her en-boy oranında ekranı boşluksuz kaplayacak şekilde yakınlaştırır.
## 16:9'da etkisizdir (zoom = 1). Daha geniş ekranda üstten (tavan/HUD bölgesi) kırpar,
## daha uzun ekranda yanlardan kırpar; masa ve tabak her zaman görünür kalır.
## HUD ayrı CanvasLayer'da olduğu için kameradan etkilenmez, anchor'larıyla kenarlara yapışır.

@export var design_size := Vector2(1152, 648)

const SHAKE_TIME := 0.3
const SHAKE_STRENGTH := 7.0

var _base_zoom := Vector2.ONE
var _shake_left := 0.0


func _ready() -> void:
	get_viewport().size_changed.connect(_fit)
	_fit()


func shake() -> void:
	_shake_left = SHAKE_TIME


func _process(delta: float) -> void:
	if _shake_left <= 0.0:
		return
	_shake_left -= delta / maxf(Engine.time_scale, 0.05)
	if _shake_left <= 0.0:
		offset = Vector2.ZERO
		zoom = _base_zoom
		return
	var power := SHAKE_STRENGTH * _shake_left / SHAKE_TIME
	offset = Vector2(randf_range(-power, power), randf_range(-power, power))
	zoom = _base_zoom * 1.03


func _fit() -> void:
	var vp := get_viewport_rect().size
	var z := maxf(vp.x / design_size.x, vp.y / design_size.y)
	_base_zoom = Vector2(z, z)
	zoom = _base_zoom
	var visible_size := vp / z
	position = Vector2(design_size.x * 0.5, design_size.y - visible_size.y * 0.5)
