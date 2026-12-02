extends Area2D
class_name IngredientStation
## Mutfaktaki tıklanabilir malzeme istasyonu. Çarpışma ile malzeme vermez.

const PLATE_TEX := preload("res://assets/gameplay/plate.png")
const Customization = preload("res://gameplay/customization.gd")
const CUCUMBER_ON_PLATE := preload("res://assets/custom/lettuce_cucumber_flat.png")
const RADIUS := 56.0

@export var ingredient_id := "butter"
@export var display_name := "Tereyağı"

var _label: Label
var _enabled := true


func _ready() -> void:
	input_pickable = true
	monitoring = false
	monitorable = false

	if ingredient_id == "lettuce" or ingredient_id == "salami":
		var plate := Sprite2D.new()
		plate.texture = PLATE_TEX
		plate.scale = Vector2.ONE * 120.0 / PLATE_TEX.get_width()
		plate.position = Vector2(0, 14)
		add_child(plate)
		if ingredient_id == "lettuce":
			match Customization.choices["lettuce"]:
				"cucumber":
					_add_food(CUCUMBER_ON_PLATE, Vector2(0, 6), 72.0, 0.0)
				"parsley":
					_add_food(Customization.icon("lettuce"), Vector2(0, -2), 70.0, 0.0)
				_:
					_add_food(Customization.icon("lettuce"), Vector2(0, -2), 62.0, -0.5)
		else:
			var food := Customization.icon("salami")
			_add_food(food, Vector2(-16, 6), 50.0, -0.2)
			_add_food(food, Vector2(2, 1), 50.0, 0.1)
			_add_food(food, Vector2(18, 7), 50.0, 0.35)

	_label = Label.new()
	_label.text = display_name
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.position = Vector2(-95 if ingredient_id == "jam" else -60, -62 if ingredient_id == "lettuce" or ingredient_id == "salami" else 28)
	_label.size = Vector2(120, 28)
	_label.add_theme_font_size_override("font_size", 16)
	_label.add_theme_color_override("font_color", Color("fff3d6"))
	_label.add_theme_color_override("font_outline_color", Color("4a220c"))
	_label.add_theme_constant_override("outline_size", 6)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = RADIUS
	shape.shape = circle
	add_child(shape)

	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))


func _add_food(texture: Texture2D, offset: Vector2, width: float, angle: float) -> void:
	var food := Sprite2D.new()
	food.texture = texture
	food.scale = Vector2.ONE * width / texture.get_width()
	food.position = offset
	food.rotation = angle
	add_child(food)


func set_label_x(x: float) -> void:
	_label.position.x = x


func set_enabled(on: bool) -> void:
	_enabled = on
	input_pickable = on
	modulate = Color.WHITE if on else Color(0.75, 0.75, 0.75, 0.85)


func _on_hover(entered: bool) -> void:
	if not _enabled:
		return
	modulate = Color(1.12, 1.08, 0.95) if entered else Color.WHITE
