extends SceneTree

const Customization = preload("res://gameplay/customization.gd")


func _init() -> void:
	Customization.path = "user://tost_flip_custom_test.cfg"
	DirAccess.remove_absolute(Customization.path)
	Customization.load_choices()
	assert(Customization.choices == Customization.DEFAULTS, "Missing file should keep defaults")
	for category in Customization.CATEGORIES:
		for option in Customization.OPTIONS[category]:
			assert(Customization.option_icon(category, option) != null, "Every option needs art: %s" % option)
	for bread in Customization.OPTIONS["bread"]:
		for butter in Customization.OPTIONS["butter"]:
			Customization.choices["bread"] = bread
			Customization.choices["butter"] = butter
			assert(Customization.toast_plain() != null and Customization.toast_spread() != null, "Every bread and spread needs a toast")
	Customization.choose("bread", "rye")
	Customization.choose("butter", "triangle")
	Customization.choose("jam", "peanut")
	Customization.choose("salami", "turkey")
	Customization.choose("lettuce", "parsley")
	Customization.choose("jam", "invalid")
	Customization.load_choices()
	assert(Customization.choices["bread"] == "rye" and Customization.choices["jam"] == "peanut", "Choices should persist")
	assert(Customization.label("salami") == "Hindi Füme", "Labels should follow the choice")
	for kind in ["triangle", "cheese"]:
		for i in 6:
			assert(load("res://assets/custom/steal_%s_%02d.png" % [kind, i + 1]) != null, "Mouse needs steal frames")
	DirAccess.remove_absolute(Customization.path)
	print("Customization passed")
	quit(0)
