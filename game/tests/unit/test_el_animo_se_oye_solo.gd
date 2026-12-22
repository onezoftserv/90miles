extends GutTest
## el-animo-se-oye: animals bolting before a threat are heard near them, and Ánimo is heard going down
## and up. Every run here is one offline player.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME: float = 1.0 / 60.0
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_el_animo_se_oye_solo.cfg")
var shell: GameShell
var body: PlayerBody
var hud: MetersHud
var view: WildlifeView
var cued: Array[StringName] = []
# Each placed sound: [id, pan].
var placed: Array[Array] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	placed.clear()
	cued.clear()
	AudioManager.sfx_placed.connect(_on_placed)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	hud = shell.hud.meters
	hud.set_process(false)
	hud.hurt_cued.connect(func(id: StringName) -> void: cued.append(id))
	view = shell.island.get_node(^"Wildlife") as WildlifeView
	view.set_process(false)
	view.threat_override = PackedVector3Array()
	view.step(0.0)
	hud.step(FRAME)
	placed.clear()
	cued.clear()


func after_each() -> void:
	if AudioManager.sfx_placed.is_connected(_on_placed):
		AudioManager.sfx_placed.disconnect(_on_placed)
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_placed(id: StringName, _db: float, pan: float, _pitch: float) -> void:
	if id == &"wings_up" or id == &"crab_scurry":
		placed.append([id, pan])


# Stands every animal of `kind_id` at `offset` from the player, puts a threat on them and steps 0.6 s.
func _scare(kind_id: StringName, offset: Vector2) -> int:
	var at: Vector2 = view.to_local(body.global_position + offset)
	var count: int = 0
	for node: Node2D in view.critters:
		var critter := node as WildlifeCritter
		if critter.kind.id == kind_id:
			critter.home = at
			critter.position = at
			critter.state = WildlifeCritter.State.IDLE
			count += 1
	view.threat_override = PackedVector3Array([Vector3(at.x, at.y - 4.0, TILE)])
	for i: int in 36:
		view.step(FRAME)
	view.threat_override = PackedVector3Array()
	return count


func test_solo_a_flock_going_up_is_one_sound_from_its_side() -> void:
	WeatherManager.sky.start_at(0.0)
	await wait_process_frames(2)
	assert_gt(_scare(&"shore_gull", Vector2(-10.0 * TILE, 0.0)), 1, "a flock")
	assert_eq(placed.size(), 1, "one sound for them all")
	assert_eq(placed[0][0], &"wings_up")
	assert_lt(float(placed[0][1]), 0.0, "from the left")


func test_solo_a_crab_digs_in_within_earshot_and_not_across_the_island() -> void:
	await wait_process_frames(2)
	assert_gt(_scare(&"sand_crab", Vector2(0.0, 30.0 * TILE)), 0)
	assert_eq(placed, [] as Array[Array], "too far to hear")
	for node: Node2D in view.critters:
		(node as WildlifeCritter)._enter(WildlifeCritter.State.IDLE)
	_scare(&"sand_crab", Vector2(3.0 * TILE, 0.0))
	assert_eq(placed.size(), 1)
	assert_eq(placed[0][0], &"crab_scurry")


func test_solo_animo_is_heard_falling_at_once_and_reaching_a_lower_tier_slowly() -> void:
	var meters: SurvivalMeters = body.meters
	meters.morale = 90.0
	hud.step(FRAME)
	cued.clear()
	meters.morale = 80.0
	hud.step(FRAME)
	assert_eq(cued, [&"morale_down"] as Array[StringName], "ten at once")
	cued.clear()
	# A slow fall sounds once, where the tier changes.
	meters.morale = 50.5
	hud.step(FRAME)
	cued.clear()
	var rest := MeterContext.new()
	for i: int in 60:
		meters.morale -= 0.025
		meters.tick(0.0, rest)
		hud.step(FRAME)
	assert_gt(meters.animo_tier, 0, "in the lower tier now")
	assert_eq(cued, [&"morale_down"] as Array[StringName], "once")


func test_solo_a_lift_is_heard_and_a_drink_that_cheers_keeps_its_own_sound() -> void:
	var meters: SurvivalMeters = body.meters
	meters.morale = 60.0
	meters.thirst = 40.0
	hud.step(FRAME)
	cued.clear()
	meters.morale = 70.0
	hud.step(FRAME)
	assert_eq(cued, [&"morale_up"] as Array[StringName])
	cued.clear()
	meters.morale = 80.0
	meters.thirst = 60.0
	hud.step(FRAME)
	assert_eq(cued, [&"use_done"] as Array[StringName], "one cue for one drink")
