extends Node2D
## Connects the rodent rule manager to the imported character scenes and animations.

const BirdScene: PackedScene = preload("res://modes/rodent/Bird.tscn")
const MouseScene: PackedScene = preload("res://modes/rodent/Mouse.tscn")
const CockroachScene: PackedScene = preload("res://modes/rodent/Cockroach.tscn")
const BackgroundScene: PackedScene = preload("res://modes/rodent/RodentBackground.tscn")
const Customization = preload("res://gameplay/customization.gd")
const MouseFrames: SpriteFrames = preload("res://scenes/rodent/mouse_frames.tres")
const BUTTER_SWAPS := {"triangle": Vector2(-412, 233.5), "cheese": Vector2(-412, 248.5)}
const JAM_SWAP_POSITION := Vector2(490, 300.5)
const KITCHEN_SIZE := Vector2(1672, 941)
const ROACH_HOME := Vector2(1530, 572)
const ROACH_SWITCH := Vector2(1575, 470)
const ROACH_WIDTH := 125.0
const NestRim: Texture2D = preload("res://assets/modes/rodent/processed/background/nest_rim.png")
const NEST_RIM_CENTER := Vector2(1454.0, 132.5)
const RETURN_LANDING_DISTANCE := 340.0

var mode: RodentMode
var _background: Node2D
var _bird: Node2D
var _bird_sprite: AnimatedSprite2D
var _mouse: Area2D
var _mouse_sprite: AnimatedSprite2D
var _cockroach: Sprite2D
var _nest_rim: Sprite2D
var _danger_line: Node2D
var _butter_swap: Sprite2D
var _jam_swap: Sprite2D


func _ready() -> void:
	z_index = 1
	_background = BackgroundScene.instantiate() as Node2D
	_background.name = "RodentBackground"
	add_child(_background)

	var art := _background.get_node("BackgroundArt")
	_jam_swap = Sprite2D.new()
	_jam_swap.name = "JamSwap"
	_jam_swap.position = JAM_SWAP_POSITION
	art.add_child(_jam_swap)
	_butter_swap = Sprite2D.new()
	_butter_swap.name = "ButterSwap"
	art.add_child(_butter_swap)

	_bird = BirdScene.instantiate() as Node2D
	_bird.name = "Bird"
	add_child(_bird)
	_bird_sprite = _bird.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_bird_sprite.animation_finished.connect(_on_bird_animation_finished)

	_nest_rim = Sprite2D.new()
	_nest_rim.name = "NestRim"
	_nest_rim.texture = NestRim
	add_child(_nest_rim)

	_danger_line = Node2D.new()
	_danger_line.name = "DangerLine"
	for x in range(300, 880, 46):
		var dash := Line2D.new()
		dash.points = PackedVector2Array([Vector2(x, RodentMode.BIRD_DANGER_Y), Vector2(x + 24, RodentMode.BIRD_DANGER_Y)])
		dash.width = 3.0
		dash.default_color = Color(0.98, 0.45, 0.45, 0.8)
		_danger_line.add_child(dash)
	var warning := Label.new()
	warning.text = "KUŞ SINIRI"
	warning.position = Vector2(730, RodentMode.BIRD_DANGER_Y - 30.0)
	warning.add_theme_font_size_override("font_size", 18)
	warning.add_theme_color_override("font_color", Color("#ffd0d0"))
	warning.add_theme_color_override("font_outline_color", Color("#4a1414"))
	warning.add_theme_constant_override("outline_size", 5)
	warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_danger_line.add_child(warning)
	add_child(_danger_line)

	_mouse = MouseScene.instantiate() as Area2D
	_mouse.name = "Mouse"
	add_child(_mouse)
	_mouse_sprite = _mouse.get_node("AnimatedSprite2D") as AnimatedSprite2D

	_cockroach = CockroachScene.instantiate() as Sprite2D
	_cockroach.name = "Cockroach"
	add_child(_cockroach)
	visible = false
	set_process(false)


func set_active(active: bool, manager: RodentMode = null) -> void:
	visible = active
	set_process(active)
	if manager != null:
		mode = manager
	if active:
		_apply_customization()
	if active and mode != null:
		_sync()


func _apply_customization() -> void:
	var butter: String = Customization.choices["butter"]
	var jam: String = Customization.choices["jam"]
	_butter_swap.texture = null
	if BUTTER_SWAPS.has(butter):
		_butter_swap.texture = load("res://assets/custom/rodent_butter_%s.png" % butter) as Texture2D
		_butter_swap.position = BUTTER_SWAPS[butter]
	_jam_swap.texture = null if jam == "strawberry" else load("res://assets/custom/rodent_jam_%s.png" % jam) as Texture2D
	var frames := MouseFrames
	if BUTTER_SWAPS.has(butter):
		frames = MouseFrames.duplicate(true) as SpriteFrames
		for i in frames.get_frame_count("steal"):
			var texture := load("res://assets/custom/steal_%s_%02d.png" % [butter, i + 1]) as Texture2D
			frames.set_frame("steal", i, texture, frames.get_frame_duration("steal", i))
	if _mouse_sprite.sprite_frames != frames:
		_mouse_sprite.sprite_frames = frames
		_mouse_sprite.play("idle")


func _process(_delta: float) -> void:
	if not visible or mode == null:
		return
	_sync()


func _sync() -> void:
	var heading := mode.bird_position.x - _bird.position.x
	_bird.position = mode.bird_position
	match mode.bird_state:
		RodentMode.BirdState.PERCHED:
			_play_bird("idle")
			_bird_sprite.flip_h = false
		RodentMode.BirdState.SWOOPING:
			if _bird_sprite.animation != "swoop" and _bird_sprite.animation != "fly":
				_play_bird("swoop")
			if absf(heading) > 0.01:
				_bird_sprite.flip_h = heading < 0.0
		RodentMode.BirdState.RETURNING:
			_play_bird("return" if mode.bird_position.distance_to(mode.bird_home) < RETURN_LANDING_DISTANCE else "fly")
			_bird_sprite.flip_h = mode.bird_home.x < mode.bird_position.x

	_nest_rim.visible = mode.bird_state == RodentMode.BirdState.PERCHED
	_nest_rim.position = _kitchen_point(NEST_RIM_CENTER)
	_nest_rim.scale = Vector2.ONE * _kitchen_scale()

	_mouse.position = Vector2(mode.mouse_x, RodentMode.BUTTER_Y)
	_mouse.visible = mode.mouse_x > RodentMode.MOUSE_EXIT_X
	var fleeing := mode.mouse_scared_timer > 0.0 and mode.mouse_x > RodentMode.MOUSE_START_X + 1.0
	if mode.mouse_steal_timer > 0.0 or mode.butter_stolen:
		_play_mouse("steal")
	elif fleeing:
		_play_mouse("run")
	elif mode.mouse_scared_timer > 0.0:
		_play_mouse("scared")
	elif mode.mouse_active:
		_play_mouse("walk")
	else:
		_play_mouse("idle")
	_mouse_sprite.flip_h = fleeing or (mode.butter_stolen and mode.mouse_steal_timer <= 0.0)

	_cockroach.position = _kitchen_point(ROACH_HOME).lerp(_kitchen_point(ROACH_SWITCH), mode.roach_progress)
	_cockroach.rotation = -0.7 * mode.roach_progress
	_cockroach.scale = Vector2.ONE * ROACH_WIDTH / _cockroach.texture.get_width() * _kitchen_scale()
	_background.call("set_blackout", mode.light_blackout_timer)
	_background.get_node("BackgroundArt/EmptyDish").visible = mode.butter_stolen
	_butter_swap.visible = not mode.butter_stolen


func _play_bird(animation_name: StringName) -> void:
	if _bird_sprite.animation != animation_name:
		_bird_sprite.play(animation_name)


func _play_mouse(animation_name: StringName) -> void:
	if _mouse_sprite.animation != animation_name:
		_mouse_sprite.play(animation_name)


func _on_bird_animation_finished() -> void:
	if mode != null and mode.bird_state == RodentMode.BirdState.SWOOPING and _bird_sprite.animation == "swoop":
		_bird_sprite.play("fly")


func _kitchen_scale() -> float:
	var view := get_viewport_rect().size
	return maxf(view.x / KITCHEN_SIZE.x, view.y / KITCHEN_SIZE.y)


func _kitchen_point(art_point: Vector2) -> Vector2:
	return get_viewport_rect().size * 0.5 + (art_point - KITCHEN_SIZE * 0.5) * _kitchen_scale()
