extends GutTest
## la-orilla-del-mapa with exactly 1 player, offline, through the game shell (player-movement "The edge of
## the map"): on the sandbar the lone player swims at each side of the map and stops where the picture
## does, still in sight, and swims back; the hurricane's wind does not carry them past it either; a
## captive in the soldiers' boat is not held; and on a crossing a rider in the water stays on the sea.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME_S: float = 1.0 / 60.0
const HALF_TILE_PX: float = 8.0
var settings_path: String = UserTmp.path("test_la_orilla_del_mapa_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _solo_shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 1
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	return shell


static func _move(body: PlayerBody, way: Vector2, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(way, false, false, false)
		body.advance(FRAME_S)


func test_solo_every_side_of_the_map_holds_the_swimmer_in_sight() -> void:
	var shell := _solo_shell()
	var body := shell.session.body(1)
	var bounds := Rect2(shell.island.bounds)
	for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		# One tile in from the middle of that side.
		var edge: Vector2 = bounds.get_center() + way * bounds.size * 0.5
		body.global_position = edge - way * PlayerBody.TILE_SIZE * 1.5
		body.meters.energy = 100.0
		_move(body, way, 6.0)
		var short: float = absf((edge - body.global_position).dot(way))
		assert_almost_eq(short, HALF_TILE_PX, 0.01, "%s: half a tile short of the edge, in the picture" % way)
		_move(body, -way, 2.0)
		assert_gt(absf((edge - body.global_position).dot(way)), PlayerBody.TILE_SIZE, "%s: and free to swim back" % way)


func test_solo_the_storms_wind_leaves_them_in_the_picture() -> void:
	var shell := _solo_shell()
	var body := shell.session.body(1)
	var bounds := Rect2(shell.island.bounds)
	WeatherManager.sky.weather.start_weather(&"huracan")
	WeatherManager.sky.advance(0.1)
	body.global_position = Vector2(bounds.position.x + 40.0, bounds.get_center().y)
	assert_ne(StormExposure.push(body.climate, body.terrain, body.cell(), body.storm_out_in_it()), Vector2.ZERO, "the wind is on them")
	body.meters.energy = 100.0
	_move(body, Vector2.LEFT, 12.0)
	assert_almost_eq(body.global_position.x, bounds.position.x + HALF_TILE_PX, 0.01, "blown to the edge and no farther")


func test_solo_a_captive_goes_where_the_boat_goes() -> void:
	var shell := _solo_shell()
	var body := shell.session.body(1)
	body.set_captive(true)
	var off := Vector2(-200.0, 300.0)
	body.seat_captive(off)
	_move(body, Vector2.RIGHT, 0.5)
	assert_eq(body.global_position, off, "the boat hauls them off the map")


func test_a_rider_in_the_water_stays_on_the_crossings_sea() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	var sea := crossing.sea_rect()
	body.global_position = Vector2(sea.position.x + 24.0, sea.get_center().y)
	_move(body, Vector2.LEFT, 6.0)
	assert_almost_eq(body.global_position.x, sea.position.x + HALF_TILE_PX, 0.01, "on the sea, in the picture")
