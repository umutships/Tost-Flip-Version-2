class_name ToastToppings
extends Node2D

const SliceTexture: Texture2D = preload("res://assets/custom/butter_cheese_slice.png")
const GameSettings = preload("res://gameplay/game_settings.gd")
const Customization = preload("res://gameplay/customization.gd")
const LAYERS: Array[String] = ["butter", "jam", "lettuce", "salami"]
const SALAMI_SPOTS: Array[Vector2] = [Vector2(-26, -8), Vector2(24, 2), Vector2(-4, 16), Vector2(6, -20)]

var _counts := {}


func set_items(items: Array[String]) -> void:
	var counts := {}
	for item in items:
		counts[item] = int(counts.get(item, 0)) + 1
	for kind in LAYERS:
		var count := int(counts.get(kind, 0))
		var before := int(_counts.get(kind, 0))
		if count == before:
			continue
		var old := get_node_or_null(kind)
		if old != null:
			remove_child(old)
			old.queue_free()
		if count == 0:
			continue
		var layer := _build(kind, count)
		layer.name = kind
		add_child(layer)
		move_child(layer, _layer_index(kind))
		if count > before and GameSettings.effects_enabled:
			var target := layer.scale
			layer.scale = target * Vector2(1.5, 0.4)
			create_tween().tween_property(layer, "scale", target, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_counts = counts


func _layer_index(kind: String) -> int:
	var index := 0
	for other in LAYERS:
		if other == kind:
			return index
		if has_node(other):
			index += 1
	return index


func _build(kind: String, count: int) -> Node2D:
	match kind:
		"butter":
			if Customization.choices["butter"] == "cheese":
				return _cheese(count)
			return _gel(Customization.GELS[Customization.choices["butter"]], Vector2(52, 40), minf(1.15, 1.0 + (count - 1) * 0.05), 1.3)
		"jam":
			var jam := _gel(Customization.GELS[Customization.choices["jam"]], Vector2(32, 24), minf(1.35, 1.0 + (count - 1) * 0.12), 0.7)
			jam.position = Vector2(-12, 8)
			return jam
		"lettuce":
			return _lettuce(count)
	return _salami(count)


func _gel(colors: Array, radius: Vector2, size: float, phase: float) -> Node2D:
	var root := Node2D.new()
	var blob := _ring(radius, 0.11, phase)
	var gel := Polygon2D.new()
	gel.polygon = blob
	gel.color = colors[0]
	root.add_child(gel)
	var edge := Line2D.new()
	edge.points = blob
	edge.closed = true
	edge.width = 3.0
	edge.default_color = colors[1]
	edge.joint_mode = Line2D.LINE_JOINT_ROUND
	root.add_child(edge)
	var core := Polygon2D.new()
	core.polygon = _ring(radius * 0.65, 0.1, phase + 1.0)
	core.position = Vector2(3, 2)
	core.color = colors[2]
	root.add_child(core)
	var shine := Polygon2D.new()
	shine.polygon = _ring(Vector2(8, 4), 0.05, phase)
	shine.position = Vector2(radius.x * 0.35, radius.y * 0.35)
	shine.color = Color(1, 0.95, 0.88, 0.85)
	root.add_child(shine)
	root.scale = Vector2.ONE * size
	return root


func _cheese(count: int) -> Node2D:
	var root := Node2D.new()
	var slice := Sprite2D.new()
	slice.texture = SliceTexture
	slice.scale = Vector2.ONE * 96.0 / SliceTexture.get_width()
	root.add_child(slice)
	root.scale = Vector2.ONE * minf(1.15, 1.0 + (count - 1) * 0.05)
	return root


func _lettuce(count: int) -> Node2D:
	var root := Node2D.new()
	for i in count:
		var leaf := Sprite2D.new()
		leaf.texture = Customization.icon("lettuce")
		leaf.scale = Vector2.ONE * 70.0 / leaf.texture.get_width()
		leaf.position = Vector2((i - (count - 1) * 0.5) * 18.0, sin(i * 2.1) * 5.0)
		leaf.rotation = -0.35 + i * 0.5
		root.add_child(leaf)
	return root


func _salami(count: int) -> Node2D:
	var root := Node2D.new()
	for i in count:
		var spot: Vector2 = SALAMI_SPOTS[i % SALAMI_SPOTS.size()] * (0.6 if count == 1 else 1.0)
		var rot := 0.4 * i - 0.3
		var shadow := Sprite2D.new()
		shadow.texture = Customization.icon("salami")
		shadow.scale = Vector2.ONE * 40.0 / shadow.texture.get_width()
		shadow.position = spot + Vector2(2, 3)
		shadow.rotation = rot
		shadow.modulate = Color(0.25, 0.05, 0.05, 0.35)
		root.add_child(shadow)
		var slice := Sprite2D.new()
		slice.texture = shadow.texture
		slice.scale = shadow.scale
		slice.position = spot
		slice.rotation = rot
		slice.modulate = Color(1.05, 0.92, 0.92)
		root.add_child(slice)
	return root


func _ring(radius: Vector2, wobble: float, phase: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 28:
		var angle := TAU * i / 28.0
		var k := 1.0 + wobble * sin(angle * 5.0 + phase) + wobble * 0.6 * sin(angle * 3.0 + phase * 3.0)
		points.append(Vector2(cos(angle) * radius.x, sin(angle) * radius.y) * k)
	return points
