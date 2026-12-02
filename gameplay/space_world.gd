extends Node2D
## Visual presentation for SpaceMode. SpaceMode remains the sole gameplay authority.

const GameSettings = preload("res://gameplay/game_settings.gd")
const Customization = preload("res://gameplay/customization.gd")
const PlanetScene = preload("res://scenes/space/planet.tscn")
const CollectibleScene = preload("res://scenes/space/space_collectible.tscn")
const AsteroidScene = preload("res://scenes/space/asteroid.tscn")
const PlayerScene = preload("res://scenes/space/space_player.tscn")
const StumpTexture: Texture2D = preload("res://assets/modes/space/landing/stump_table.png")
const TreeTexture: Texture2D = preload("res://assets/modes/space/landing/tree.png")
var _sky_offsets := PackedFloat32Array([0.0, 0.35, 0.65, 1.0])
var _sky_colors := PackedColorArray([Color(0.063, 0.098, 0.18), Color(0.33, 0.27, 0.52), Color(0.98, 0.76, 0.64), Color(0.6, 0.83, 0.98)])
const GROUND_Y := 430.0
const TREES: Array[Vector3] = [Vector3(90, 34, 1.25), Vector3(270, 22, 0.95), Vector3(880, 26, 1.05), Vector3(1060, 36, 1.3), Vector3(420, 14, 0.7), Vector3(740, 16, 0.75)]
const PLANET_TEXTURES := {
	"moon": "res://assets/modes/space/planets/01_ay.png",
	"mars": "res://assets/modes/space/planets/02_mars.png",
	"jupiter": "res://assets/modes/space/planets/03_jupiter.png",
	"saturn": "res://assets/modes/space/planets/04_saturn.png",
}
const POWERUP_TEXTURES := {
	"roadster": "res://assets/modes/space/powerups/roadster.png",
	"jam_cat": "res://assets/modes/space/powerups/jam_cat.png",
}

var mode: SpaceMode
var _size := Vector2(1152, 648)
var _last_altitude := SpaceMode.START_ALTITUDE
var _stars: Array[ColorRect] = []
var _planet_nodes: Array[Node2D] = []
var _object_nodes: Array[Node2D] = []
var _player: Node2D
var _ground: Node2D
var _shield: Node2D
var _sky := Gradient.new()

func _ready() -> void:
	_size = get_viewport_rect().size
	_sky.offsets = _sky_offsets
	_sky.colors = _sky_colors
	_build_stars()
	_build_landing_area()
	_player = PlayerScene.instantiate()
	$PlayerContainer.add_child(_player)
	_build_shield()
	visible = false
	get_node("../Toast/Sprite2D").visible = true

func present(manager: SpaceMode) -> void:
	mode = manager
	(_player.get_node("SpaceToast") as Sprite2D).texture = Customization.toast_plain()
	(_player.get_node("Toppings") as ToastToppings).set_items([])
	get_node("../Toast/Sprite2D").visible = false
	visible = true
	_last_altitude = manager.altitude
	_sync_world()

func clear() -> void:
	visible = false
	get_node("../Toast/Sprite2D").visible = true
	_clear_nodes(_object_nodes)
	_clear_nodes(_planet_nodes)

func sync_player(position: Vector2, toppings: Array[String], shield_active: bool = false) -> void:
	if not is_instance_valid(_player):
		return
	_player.position = position
	_player.rotation = PI + (sin(Time.get_ticks_msec() * 0.006) * 0.12 if shield_active else 0.0)
	_shield.visible = shield_active
	_shield.scale = Vector2.ONE * (1.0 + (sin(Time.get_ticks_msec() * 0.008) * 0.05 if GameSettings.effects_enabled else 0.0))
	(_player.get_node("Toppings") as ToastToppings).set_items(toppings)

func _build_shield() -> void:
	_shield = Node2D.new()
	_shield.name = "Shield"
	_shield.visible = false
	var points := PackedVector2Array()
	for i in 48:
		points.append(Vector2.from_angle(TAU * i / 48.0) * 92.0)
	var bubble := Polygon2D.new()
	bubble.polygon = points
	bubble.color = Color(0.35, 0.8, 1.0, 0.22)
	_shield.add_child(bubble)
	var edge := Line2D.new()
	edge.points = points
	edge.closed = true
	edge.width = 5.0
	edge.default_color = Color(0.6, 0.93, 1.0, 0.95)
	_shield.add_child(edge)
	_player.add_child(_shield)

func _process(delta: float) -> void:
	if not visible or mode == null:
		return
	var travel := maxf(0.0, _last_altitude - mode.altitude)
	_last_altitude = mode.altitude
	var turbo := mode.turbo_timer > 0.0 and GameSettings.effects_enabled
	var speed := 18.0 if turbo else 0.6
	for star in _stars:
		star.scale.y = 9.0 if turbo else 1.0
		star.position.y -= delta * 24.0 * speed
		if star.position.y < -30.0:
			star.position.y = _size.y + 3.0
	if travel > 0.0:
		_sync_world()
	_sync_nodes(_planet_nodes, mode.planets, true)
	_sync_nodes(_object_nodes, mode.objects, false)

func _build_stars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in 72:
		var star := ColorRect.new()
		star.name = "Star%02d" % i
		var d := rng.randf_range(1.0, 3.0)
		star.position = Vector2(rng.randf_range(8.0, _size.x - 8.0), rng.randf_range(8.0, _size.y - 8.0))
		star.size = Vector2.ONE * d
		star.color = Color(0.88, 0.93, 1.0, rng.randf_range(0.35, 0.9))
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$Starfield.add_child(star)
		_stars.append(star)

func _build_landing_area() -> void:
	_ground = $LandingArea
	move_child(_ground, $PlayerContainer.get_index())
	_ground.visible = false
	var grass := ColorRect.new()
	grass.name = "GroundFallback"
	grass.size = Vector2(_size.x, _size.y + 180)
	grass.color = Color("#5aa84f")
	_ground.add_child(grass)
	for spec in TREES:
		var tree := Sprite2D.new()
		tree.texture = TreeTexture
		tree.scale = Vector2.ONE * spec.z
		tree.position = Vector2(spec.x, spec.y - TreeTexture.get_height() * spec.z * 0.5)
		tree.modulate = Color(0.85, 0.92, 0.85) if spec.z < 0.9 else Color.WHITE
		_ground.add_child(tree)
	var stump := Sprite2D.new()
	stump.name = "LandingStump"
	stump.texture = StumpTexture
	stump.scale = Vector2.ONE * 2.0
	stump.position = Vector2(_size.x * 0.5, 200.0 - StumpTexture.get_height())
	_ground.add_child(stump)

func _sync_world() -> void:
	if mode == null:
		return
	var day := 1.0 - smoothstep(300.0, 1600.0, mode.altitude)
	$SpaceBackground.color = _sky.sample(day)
	$Starfield.modulate.a = 1.0 - day
	$PlanetContainer.modulate.a = 1.0 - day
	_ground.visible = mode.altitude < 520.0 or mode.landing_timer > 0.0
	if _ground.visible:
		var progress := 1.0 - clampf(mode.altitude / 520.0, 0.0, 1.0)
		_ground.position.y = lerpf(_size.y + 360.0, GROUND_Y, progress)
	_sync_nodes(_planet_nodes, mode.planets, true)
	_sync_nodes(_object_nodes, mode.objects, false)

func _sync_nodes(nodes: Array[Node2D], values: Array[Dictionary], planets: bool) -> void:
	while nodes.size() > values.size():
		var old: Node2D = nodes.pop_back()
		old.queue_free()
	while nodes.size() < values.size():
		var value: Dictionary = values[nodes.size()]
		var node := _make_entity(String(value.type), planets)
		$PlanetContainer.add_child(node) if planets else $SpaceObjectContainer.add_child(node)
		nodes.append(node)
	for i in values.size():
		var value := values[i]
		var node := nodes[i]
		if node.get_meta("kind", "") != String(value.type):
			node.queue_free()
			node = _make_entity(String(value.type), planets)
			$PlanetContainer.add_child(node) if planets else $SpaceObjectContainer.add_child(node)
			nodes[i] = node
		node.position = value.position
		node.rotation = float(value.get("rotation", 0.0))
		if planets:
			node.call("configure", load(PLANET_TEXTURES.get(String(value.type), "")), float(value.get("radius", 50.0)) * 2.0)

func _make_entity(kind: String, planet: bool) -> Node2D:
	var scene: PackedScene
	if planet:
		scene = PlanetScene
	elif kind == "asteroid":
		scene = AsteroidScene
	else:
		scene = CollectibleScene
	var node := scene.instantiate() as Node2D
	node.set_meta("kind", kind)
	if scene == CollectibleScene:
		var sprite := node.get_node("CollectibleSprite") as Sprite2D
		var ingredient := kind in SpaceMode.INGREDIENTS
		sprite.texture = Customization.icon(kind) if ingredient else load(POWERUP_TEXTURES[kind]) as Texture2D
		var longest := maxf(sprite.texture.get_width(), sprite.texture.get_height())
		sprite.scale = Vector2.ONE * (45.0 if ingredient else 84.0) / longest
	return node

func _clear_nodes(nodes: Array[Node2D]) -> void:
	for node in nodes:
		node.queue_free()
	nodes.clear()
