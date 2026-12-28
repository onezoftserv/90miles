extends GutTest
## vale-la-pena (npcs-dialogue "What a companion gives"): each companion gives the party something it can
## feel, with exactly 1 player, offline (no hosting, no port, no second peer). The pure rules read from
## the companions' own data; then the real shell: one who finds things tosses one to the lone player as
## an island begins and again on a long stay, only while it is well and never the same one twice; a nurse
## beside a hurt player gives health back while they are up; and at sea Papo plugs a leak by himself and
## beaches the raft with less harm.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME_S: float = 1.0 / 60.0
const EVERYONE: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"yusnavy", &"marisol", &"tania", &"alfredo", &"tomas", &"yunior", &"ramon"]
const PLANK_S: float = 60.0

var settings_path: String = UserTmp.path("test_vale_la_pena_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _block(id: StringName) -> CompanionData:
	return (GameState.content.get_entry(&"npcs", id) as NpcData).companion


# A solo run on the sandbar, empty-handed.
func _run() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	await wait_process_frames(2)
	return body


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


# `id` joins beside the lone player; its record.
func _along(id: StringName, body: PlayerBody) -> CompanionKeeper.Member:
	_keeper().call(&"_join", id, body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0))
	var member: CompanionKeeper.Member = _keeper().members[id]
	# Only the keeper's own steps count.
	_keeper().set_physics_process(false)
	return member


func _step(seconds: float) -> void:
	var left: float = seconds
	while left > 0.0:
		_keeper()._physics_process(minf(left, 0.25))
		left -= 0.25


# Fed and watered, so its badge asks for nothing.
func _well(member: CompanionKeeper.Member) -> void:
	member.flask = member.npc.companion.flask_max
	member.state.thirst = CompanionState.FULL
	member.state.hunger = CompanionState.FULL


# The pick-ups of `item_id` lying on the island now.
func _lying(item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion():
			found.append(item)
	return found


# --- the data --------------------------------------------------------------------------------------

func test_every_companion_gives_something() -> void:
	for id: StringName in EVERYONE:
		var block := _block(id)
		var gives: bool = not block.brings.is_empty() or block.tends_health_per_s > 0.0 or block.plugs_leak_s > 0.0 \
				or block.landing_wear_factor < 1.0 or not block.modifiers.is_empty() or not block.abilities.is_empty()
		assert_true(gives, "%s gives the party something" % id)
		for item: StringName in block.brings:
			assert_true(GameState.content.has_entry(&"items", item), "%s brings %s, an item" % [id, item])
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("brings"), line)


# --- what one finds ---------------------------------------------------------------------------------

func test_solo_a_find_tossed_to_the_player_and_more_on_a_long_stay() -> void:
	var body := await _run()
	var member := _along(&"yusnavy", body)
	var find: StringName = member.npc.companion.brings[0]
	var before: int = _lying(find).size()
	_step(member.npc.companion.brings_after_s - 1.0)
	assert_eq(_lying(find).size(), before, "not before its time")
	_step(2.0)
	var lying := _lying(find)
	assert_eq(lying.size(), before + 1, "one, tossed to the lone player")
	var tossed: WorldItem = lying.back()
	assert_lte(tossed.global_position.distance_to(body.global_position), 2.0 * PlayerBody.TILE_SIZE, "at their feet")
	assert_true(tossed.fly_from.is_finite(), "it is seen flying")
	_step(member.npc.companion.brings_every_s - 5.0)
	assert_eq(_lying(find).size(), before + 1, "the next takes minutes")
	_well(member)
	_step(10.0)
	assert_eq(_lying(find).size(), before + 2, "a long stay gives another")
	# An island begun again, or a run gone on with, gives the same ones no second time: the run's claims
	# remember them, and it ends with as many as the island has.
	for turn: int in member.npc.companion.brings_most + 2:
		member.brought = 0
		member.bring_s = 0.0
		_well(member)
		_step(member.npc.companion.brings_after_s + 1.0)
	assert_eq(_lying(find).size(), before + member.npc.companion.brings_most, "no more than the island has")


func test_one_that_lacks_something_finds_nothing_until_it_is_seen_to() -> void:
	var body := await _run()
	var member := _along(&"yusnavy", body)
	var find: StringName = member.npc.companion.brings[0]
	var before: int = _lying(find).size()
	member.flask = 0.0
	member.state.thirst = 20.0
	_step(member.npc.companion.brings_after_s + 5.0)
	assert_eq(_lying(find).size(), before, "thirsty, it finds nothing")
	member.flask = member.npc.companion.flask_max
	member.state.thirst = 90.0
	_step(member.npc.companion.brings_after_s + 5.0)
	assert_eq(_lying(find).size(), before + 1, "watered, it does")
	member.flask = 0.0
	member.state.thirst = 90.0
	_step(100.0)
	member.state.thirst = 90.0
	_step(member.npc.companion.brings_every_s - 100.0 + 5.0)
	assert_eq(_lying(find).size(), before + 2, "a dry flask alone does not stop it")


func test_solo_marisol_gives_for_two() -> void:
	var body := await _run()
	var member := _along(&"marisol", body)
	var before: int = 0
	for item: WorldItem in _lying(&"coco"):
		before += item.count
	_step(member.npc.companion.brings_after_s + 1.0)
	var after: int = 0
	for item: WorldItem in _lying(&"coco"):
		after += item.count
	assert_eq(after - before, 2, "one from her and one from the stowaway")


# la-otra-mitad: "the nearest living player standing on dry ground", so a friend in the water nearer by keeps nobody waiting.
func test_a_friend_who_swims_nearer_does_not_hold_the_gift_back() -> void:
	var body := await _run()
	var built: IslandLayout = shell.island.built
	var wet := Vector2i(-1, -1)
	var dry := Vector2i(-1, -1)
	for cell: Vector2i in built.terrain.cells:
		if not TerrainQuery.is_water(built.terrain.terrain_at(cell)):
			continue
		if not TerrainQuery.is_water(built.terrain.terrain_at(cell + Vector2i.UP)) and not TerrainQuery.is_water(built.terrain.terrain_at(cell + Vector2i.UP * 3)):
			wet = cell
			dry = cell + Vector2i.UP * 3
			break
	assert_gt(wet.x, -1, "a shore with sand north of it")
	body.global_position = IslandLayout.cell_center(wet)
	var member := _along(&"yusnavy", body)
	member.body.global_position = IslandLayout.cell_center(wet + Vector2i.UP)
	var find: StringName = member.npc.companion.brings[0]
	var before: int = _lying(find).size()
	member.bring_s = member.npc.companion.brings_after_s
	_keeper()._bring(member, 0.1)
	assert_eq(_lying(find).size(), before, "alone in the water, it waits for them to come out")
	shell.session._add_player(2)
	var friend: PlayerBody = shell.session.body(2)
	friend.player_input.enabled = false
	friend.global_position = IslandLayout.cell_center(dry)
	member.bring_s = member.npc.companion.brings_after_s
	_keeper()._bring(member, 0.1)
	var lying := _lying(find)
	assert_eq(lying.size(), before + 1, "the one on the sand gets it")
	assert_lt(lying.back().global_position.distance_to(friend.global_position), 2.0 * PlayerBody.TILE_SIZE)


# --- the nurse and the doctor ----------------------------------------------------------------------

func test_solo_dayana_tends_whoever_is_up_beside_her() -> void:
	var body := await _run()
	var member := _along(&"dayana", body)
	body.meters.health = 50.0
	_step(20.0)
	assert_almost_eq(body.meters.health, 50.0 + 20.0 * member.npc.companion.tends_health_per_s, 0.05, "health comes back beside her")
	body.rest_state = PlayerBody.REST_SLEEP
	var asleep: float = body.meters.health
	_step(5.0)
	assert_eq(body.meters.health, asleep, "asleep, the night's rest does it, never both")
	body.rest_state = 0
	member.body.global_position = body.global_position + Vector2(40.0 * PlayerBody.TILE_SIZE, 0.0)
	member.follow = CompanionFollow.new()
	_step(1.0)
	assert_eq(body.meters.health, asleep, "far from her nothing comes back")
	assert_gt(_block(&"alfredo").tends_health_per_s, member.npc.companion.tends_health_per_s, "the doctor does it better")


# --- Papo aboard ----------------------------------------------------------------------------------

func test_solo_papo_plugs_a_leak_by_himself() -> void:
	var body := await _run()
	var member := _along(&"papo", body)
	var wait_s: float = member.npc.companion.plugs_leak_s
	assert_gt(wait_s, 0.0)
	var crossing := CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, PLANK_S, [CrossingBeat.create(5.0, CrossingBeat.Kind.DEBRIS, 1)] as Array[RefCounted])
	CrossingRig.run(crossing, 6.0)
	assert_eq(crossing.leaks.list.size(), 1, "a leak opens")
	CrossingRig.run(crossing, wait_s + 1.0)
	assert_eq(crossing.leaks.list.size(), 1, "with him ashore it stays open")
	member.where = CompanionKeeper.Where.ABOARD
	member.riders = [1] as Array[int]
	CrossingRig.run(crossing, wait_s - 0.5)
	assert_eq(crossing.leaks.list.size(), 1, "he is at it")
	CrossingRig.run(crossing, 1.0)
	assert_eq(crossing.leaks.list.size(), 0, "and it is plugged, nobody pressing")
	assert_true(crossing._plug_points.is_empty(), "with nothing left there to press")


func test_solo_the_raft_lands_better_with_papo() -> void:
	var body := await _run()
	var member := _along(&"papo", body)
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 80.0
	result.launched = 50.0
	result.maximum = 100.0
	result.riders = {1: {"health": 100.0, "energy": 100.0, "aboard": true, "dead": false}}
	shell.travel._results = [result] as Array[CrossingResult]
	assert_eq(shell.travel.arrival_integrity(), 50.0, "without him the sandbar's landing takes 30")
	member.where = CompanionKeeper.Where.ABOARD
	member.riders = [1] as Array[int]
	assert_almost_eq(shell.travel.arrival_integrity(), 80.0 - 30.0 * member.npc.companion.landing_wear_factor, 0.001, "with him, less")
