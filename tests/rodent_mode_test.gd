extends SceneTree

const RodentScript = preload("res://modes/rodent_mode.gd")


func _init() -> void:
	var mode = RodentScript.new()
	mode.start()
	var bird_event: Dictionary = mode.update(0.016, Vector2(450, 100), true)
	assert(bird_event["bird_triggered"], "Bird should attack above the danger line")

	for _i in 20:
		mode.start()
		mode.on_launch()
		assert(not mode.update(0.016, Vector2(450, 200), true)["bird_triggered"], "Bird should ignore toast below the line")
		assert(mode.update(0.016, Vector2(450, 100), true)["bird_triggered"], "Bird should always attack above the line")
	mode.start()
	mode.on_launch()
	assert(mode.jumps_left == 2, "Launch should use the first of three jumps")
	assert(mode.use_air_jump() and mode.use_air_jump() and not mode.use_air_jump(), "Only two air jumps should remain")

	mode.start()
	mode.mouse_x = RodentScript.MOUSE_REACH_X
	var idle_event: Dictionary = mode.update(0.016, Vector2.ZERO, false)
	assert(not idle_event["mouse_stole_butter"], "Mouse should wait for the first launch")
	mode.mouse_active = true
	var mouse_event: Dictionary = mode.update(0.016, Vector2.ZERO, true)
	assert(mouse_event["mouse_stole_butter"], "Mouse should steal butter when it reaches the dish")
	assert(not mode.mouse_active, "Mouse should wait for the next launch after stealing")
	mode.update(0.7, Vector2.ZERO, false)
	mode.update(5.0, Vector2.ZERO, false)
	mode.on_launch()
	assert(mode.butter_stolen and not mode.mouse_active, "Stolen butter should stay gone")
	assert(mode.mouse_x == RodentScript.MOUSE_EXIT_X, "Mouse should leave with the butter")
	mode.restore_butter()
	assert(not mode.butter_stolen and mode.mouse_x == RodentScript.MOUSE_START_X, "Landing should restore butter and mouse")
	mode.on_launch()
	mode.update(0.5, Vector2.ZERO, false)
	assert(mode.mouse_x == RodentScript.MOUSE_START_X, "Mouse should wait while the toast is grounded")
	mode.update(0.5, Vector2.ZERO, true)
	assert(mode.mouse_x > RodentScript.MOUSE_START_X, "Mouse should move while the toast is airborne")
	mode.start()
	assert(not mode.butter_stolen, "A new game should restore the butter")
	mode.scare_mouse(1.0)
	var safe_event: Dictionary = mode.update(0.25, Vector2.ZERO, false)
	assert(not safe_event["mouse_stole_butter"], "Scared mouse should not steal butter")
	assert(mode.mouse_scared_timer > 0.0, "Fear timer should count down")

	mode.light_pending_timer = 0.01
	var light_event: Dictionary = mode.update(0.02, Vector2(500, 400), true)
	assert(light_event["blackout_started"], "Pending roach event should blackout during flight")
	assert(mode.light_blackout_timer >= 1.17 and mode.light_blackout_timer <= 2.0, "Blackout duration should be bounded")
	print("RodentMode rules passed")
	quit(0)
