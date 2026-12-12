extends Node
## Manual check for art-carriers, run windowed (it needs a real renderer, so never headless and never
## in CI). A solo run through the game shell; it puts the three route sightings and a raft's locker
## and stove beside the player and saves the beach, then launches one carrier's crossing:
##   godot --path game res://tests/manual/capture_carriers.tscn -- --out=<dir> [--route=turtle]
## Writes <dir>/carriers_beach_0.png and _1.png (a moment apart), carriers_freed.png (Vieja out of
## the net, the locker full, the stove out), then carriers_<route>_crossing.png for --route (turtle,
## fishing_boat or dolphins; default turtle) and carriers_<route>_worn.png after a knock. Each sighting
## gets its own clock that holds its window, so the colours are the day's.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SETTINGS_PATH: String = "user://capture_carriers.cfg"
const SETTLE_FRAMES: int = 30

var _out_dir: String = ""
var _route_id: StringName = &"turtle"


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--route="):
			_route_id = StringName(arg.trim_prefix("--route="))
	if _out_dir.is_empty():
		push_error("capture_carriers: pass --out=<dir>")
		get_tree().quit(1)
		return
	WeatherManager.stop()
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", 2)
	config.set_value("display", "pixel_filter", 0)
	config.save(SETTINGS_PATH)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = SETTINGS_PATH
	add_child(shell)
	await _frames(5)
	shell.start_solo()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 60.0)
	var session := shell.session
	var body := session.body(1)
	body.player_input.enabled = false
	for boat: Creature in LaunchSight.boats_of(session):
		boat.get_parent().remove_child(boat)
		boat.queue_free()
	var sea: Vector2 = _water_near(shell.island.terrain, body.global_position)
	var turtle := _sighting(session, &"turtle", sea + Vector2(-40, 0), _clock(DataEnums.DayPhase.DAY, 200.0))
	_sighting(session, &"fishing_boat", sea + Vector2(40, 30), _clock(DataEnums.DayPhase.NIGHT, DayClock.NIGHT_START_S + 10.0))
	_sighting(session, &"dolphins", sea + Vector2(10, -34), _clock(DataEnums.DayPhase.DAWN, 10.0))
	var locker := RaftLocker.new()
	session.add_child(locker)
	locker.global_position = body.global_position + Vector2(-20, 6)
	locker.set_slots(6)
	locker.contents.add(&"fish_raw", 2)
	var stove := RaftStove.new()
	session.add_child(stove)
	stove.global_position = body.global_position + Vector2(20, 6)
	stove.lit = true
	stove.burn_left_s = 600.0
	await _frames(SETTLE_FRAMES)
	_save("carriers_beach_0")
	await get_tree().create_timer(0.4).timeout
	_save("carriers_beach_1")
	turtle.set_care(true, 0, false)
	for id: StringName in [&"coco", &"rope", &"cloth", &"knife"]:
		locker.contents.add(id, 1)
	locker.contents.add(&"driftwood", 1)
	stove.lit = false
	stove.burn_left_s = 0.0
	await _frames(SETTLE_FRAMES)
	_save("carriers_freed")
	var route := GameState.content.get_entry(&"routes", _route_id) as RouteData
	var crossing := Crossing.launch(session, route, [1] as Array[int], float(route.vessel_integrity), DataEnums.DistanceBand.COAST, RandomNumberGenerator.new())
	crossing.plan = CrossingPlan.create(600.0)
	await _frames(SETTLE_FRAMES * 2)
	_save("carriers_%s_crossing" % _route_id)
	if crossing.integrity.intact():
		crossing.hit_vessel(float(route.vessel_integrity) * 0.7)
		await _frames(SETTLE_FRAMES)
		_save("carriers_%s_worn" % _route_id)
	get_tree().quit(0)


func _clock(phase: DataEnums.DayPhase, at_s: float) -> ClimateState:
	var climate := ClimateState.new()
	climate.phase = phase
	climate.time_of_day_s = at_s
	climate.weather_id = &"calm"
	return climate


func _sighting(session: CoopSession, id: StringName, at: Vector2, climate: ClimateState) -> RouteSighting:
	var sighting := RouteSighting.new()
	sighting.route = GameState.content.get_entry(&"routes", id) as RouteData
	sighting.climate = climate
	session.add_child(sighting)
	sighting.global_position = at
	return sighting


# The nearest open water to `from`, searching outward a tile at a time.
func _water_near(terrain: TerrainQuery, from: Vector2) -> Vector2:
	var start := Vector2i((from / PlayerBody.TILE_SIZE).floor())
	for radius: int in range(1, 30):
		for dy: int in range(-radius, radius + 1):
			for dx: int in range(-radius, radius + 1):
				var cell := start + Vector2i(dx, dy)
				var all_water: bool = true
				for cell_off: int in range(21):
					var ox: int = cell_off % 7 - 3
					var dy_band: int = cell_off / 7 - 1
					if not TerrainQuery.is_water(terrain.terrain_at(cell + Vector2i(ox, dy_band))):
						all_water = false
						break
				if all_water:
					return (Vector2(cell) + Vector2(0.5, 0.5)) * PlayerBody.TILE_SIZE
	return from + Vector2(0, 48)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _save(capture: String) -> void:
	var path := _out_dir.path_join(capture + ".png")
	print("capture_carriers: %s (%s)" % [path, error_string(get_viewport().get_texture().get_image().save_png(path))])
