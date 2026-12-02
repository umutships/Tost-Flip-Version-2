extends RefCounted

const CATEGORIES: Array[String] = ["bread", "butter", "jam", "salami", "lettuce"]
const TITLES := {
	"bread": "Ekmek",
	"butter": "Tereyağı yerine",
	"jam": "Reçel yerine",
	"salami": "Salam yerine",
	"lettuce": "Marul yerine",
}
const OPTIONS := {
	"bread": ["white", "wheat", "rye"],
	"butter": ["butter", "triangle", "cheese"],
	"jam": ["strawberry", "blackberry", "peanut"],
	"salami": ["salami", "ham", "turkey"],
	"lettuce": ["lettuce", "cucumber", "parsley"],
}
const NAMES := {
	"white": "Beyaz Ekmek", "wheat": "Tam Buğday", "rye": "Çavdar",
	"butter": "Tereyağı", "triangle": "Üçgen Peynir", "cheese": "Peynir",
	"strawberry": "Çilek Reçeli", "blackberry": "Böğürtlen Reçeli", "peanut": "Fıstık Ezmesi",
	"salami": "Salam", "ham": "Jambon", "turkey": "Hindi Füme",
	"lettuce": "Marul", "cucumber": "Salatalık", "parsley": "Maydanoz",
}
const ICONS := {
	"butter": "res://assets/modes/space/collectibles/01_peynir.png",
	"triangle": "res://assets/custom/butter_triangle.png",
	"cheese": "res://assets/custom/butter_cheese.png",
	"strawberry": "res://assets/modes/space/collectibles/04_recel_kavanozu.png",
	"blackberry": "res://assets/custom/jam_blackberry.png",
	"peanut": "res://assets/custom/jam_peanut.png",
	"salami": "res://assets/modes/space/collectibles/02_salam.png",
	"ham": "res://assets/custom/salami_ham.png",
	"turkey": "res://assets/custom/salami_turkey.png",
	"lettuce": "res://assets/modes/space/collectibles/03_marul.png",
	"cucumber": "res://assets/custom/lettuce_cucumber.png",
	"parsley": "res://assets/custom/lettuce_parsley.png",
}
const GELS := {
	"butter": [Color(0.98, 0.82, 0.3, 0.92), Color(0.72, 0.5, 0.08, 0.9), Color(1.0, 0.92, 0.52, 0.85)],
	"triangle": [Color(0.97, 0.96, 0.9, 0.96), Color(0.68, 0.64, 0.52, 0.9), Color(1.0, 1.0, 0.97, 0.9)],
	"strawberry": [Color(0.82, 0.07, 0.2, 0.82), Color(0.5, 0.02, 0.1, 0.9), Color(0.93, 0.16, 0.28, 0.75)],
	"blackberry": [Color(0.33, 0.1, 0.45, 0.88), Color(0.16, 0.03, 0.24, 0.9), Color(0.46, 0.18, 0.6, 0.8)],
	"peanut": [Color(0.72, 0.47, 0.19, 0.96), Color(0.43, 0.25, 0.08, 0.9), Color(0.83, 0.59, 0.29, 0.9)],
}
const TINTS := {
	"butter": Color(1.0, 0.92, 0.62),
	"triangle": Color(1.0, 0.98, 0.9),
	"cheese": Color(1.0, 0.88, 0.55),
}
const DEFAULTS := {"bread": "white", "butter": "butter", "jam": "strawberry", "salami": "salami", "lettuce": "lettuce"}

static var choices: Dictionary = DEFAULTS.duplicate()
static var path := "user://tost_flip_custom.cfg"


static func load_choices() -> void:
	choices = DEFAULTS.duplicate()
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return
	for category in CATEGORIES:
		var option := String(file.get_value("custom", category, DEFAULTS[category]))
		if option in OPTIONS[category]:
			choices[category] = option


static func choose(category: String, option: String) -> void:
	if option not in OPTIONS[category]:
		return
	choices[category] = option
	var file := ConfigFile.new()
	for key in CATEGORIES:
		file.set_value("custom", key, choices[key])
	if file.save(path) != OK:
		push_warning("Kişiselleştirme kaydedilemedi.")


static func label(category: String) -> String:
	if category == "jam" and choices["jam"] == "strawberry":
		return "Reçel"
	return NAMES[choices[category]]


static func icon(category: String) -> Texture2D:
	return option_icon(category, choices[category])


static func option_icon(category: String, option: String) -> Texture2D:
	if category == "bread":
		return load(_toast_path(option, "plain")) as Texture2D
	return load(ICONS[option]) as Texture2D


static func toast_plain() -> Texture2D:
	return load(_toast_path(choices["bread"], "plain")) as Texture2D


static func toast_spread() -> Texture2D:
	return load(_toast_path(choices["bread"], choices["butter"])) as Texture2D


static func spread_tint() -> Color:
	return TINTS[choices["butter"]]


static func _toast_path(bread: String, face: String) -> String:
	if bread == "white" and face == "plain":
		return "res://assets/toast_plain.png"
	if bread == "white" and face == "butter":
		return "res://assets/toast_butter.png"
	return "res://assets/custom/toast_%s_%s.png" % [bread, face]
