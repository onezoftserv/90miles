extends GutTest
## se-ve-al-preso with exactly 1 player, offline, through the game shell on the real sandbar (no hosting, no port, no
## second peer), stepped by hand:
## - art-pass "Captives are led on their feet": whichever way a soldier leads them, the captive is drawn off that
##   soldier, in whole pixels and even steps, with the rope from hand to hand of the two figures and the rope mark over
##   them.
## - art-pass "The launch comes from the open sea": from wherever it lies to wherever it lands, its dinghy
##   goes round the hull, in and out the same way, and one who first sees it half way sees it there too.
## - art-pass "Whoever is in a guard's boat sits in it": freed ashore, they get out over a dry side, stand beside the
##   hull and go round it once they walk, and no hull opens round them meanwhile.
## - art-pass "The squad comes ashore in its boat": with the tide over the landing its soldiers still get in one after
##   another, from where they stood.
## - art-pass "What is over a figure goes where the figure is" and ui-shell "Apuntes": the notebook's scrap, its marks and
##   a call are over the soldier as he is drawn, and clear of his cap.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0
const STEP_S: float = 0.05
const LONG_S: float = 0.2
## Half the width of a person's figure without its arms, and its height from the feet up.
const HALF_PX: float = 5.0
const TALL_PX: float = 26.0

var settings_path: String = UserTmp.path("test_se_ve_al_preso_solo_settings.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var look: PlayerLook
var patrol: PatrolData
var boat: Creature
var brain: PatrolRoute
var deck: PatrolLook
var squad: SquadLook


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The solo run on the sandbar, its one boat and its player moved by the test alone.
func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	look = body.get_node(^"Look") as PlayerLook
	await wait_physics_frames(2)
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	spawner.set_physics_process(false)
	for creature: Creature in spawner.creatures():
		creature.set_physics_process(false)
	boat = spawner.creatures(&"patrol_boat")[0]
	brain = boat.brain as PatrolRoute
	deck = boat.get_node(^"PatrolLook") as PatrolLook
	squad = boat.get_node(^"SquadLook") as SquadLook
	for drawing: Node in [look, deck, squad]:
		drawing.set_process(false)


# One step of the host's rules and of everybody's drawing.
func _tick(delta: float = STEP_S) -> void:
	boat.advance(delta)
	for soldier: Creature in _soldiers():
		soldier.set_physics_process(false)
		soldier.advance(delta)
	body.advance(delta)
	_draw(delta)


func _draw(delta: float = STEP_S) -> void:
	look.step(delta)
	look.acts.place(look)
	deck.step(delta)
	squad.step(delta)
	for soldier: Creature in _soldiers():
		_look_of(soldier).set_process(false)
		_look_of(soldier).step(delta)


func _soldiers() -> Array[Creature]:
	var found: Array[Creature] = []
	for soldier: Creature in brain.soldiers:
		if is_instance_valid(soldier) and not soldier.is_queued_for_deletion():
			found.append(soldier)
	return found


func _look_of(soldier: Creature) -> SquadLook:
	return soldier.get_node(^"SquadLook") as SquadLook


func _tick_until(done: Callable, most_s: float, each: Callable = Callable()) -> bool:
	for i: int in roundi(most_s / STEP_S):
		if done.call():
			return true
		_tick()
		if each.is_valid():
			each.call()
	return done.call()


# The boat on its lap, off the beach, and its squad ashore for somebody it saw on land.
func _land_squad() -> void:
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	_tick(0.0)
	brain.spot(body, &"sight")
	body.stealth_state = MovementStep.Stealth.SUBMERGED
	assert_true(_tick_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE, 20.0), "they land")
	body.stealth_state = MovementStep.Stealth.VISIBLE


func _landing() -> Vector2:
	return IslandLayout.cell_center(boat.landing)


# Dry sand everywhere, or `all` of another ground.
func _all_ground(all: DataEnums.Terrain) -> GridTerrain:
	var ground := GridTerrain.new()
	ground.default_terrain = all
	session.terrain = ground
	body.terrain = ground
	return ground


# What a person's figure whose place is `at` covers.
static func _figure(at: Vector2) -> Rect2:
	return Rect2(at + Vector2(-HALF_PX, PlayerLook.FEET_PX - TALL_PX), Vector2(HALF_PX * 2.0, TALL_PX))


# How much of the player's figure the one of `soldier` covers, 0 to 1.
func _hidden_by(soldier: Creature) -> float:
	var own: Rect2 = _figure(look.sprite.global_position)
	return own.intersection(_figure(_look_of(soldier).global_position)).get_area() / own.get_area()


# --- the captive is seen all the way (find 1) -------------------------------------------------------

func test_solo_whichever_way_they_lead_you_you_are_seen_and_so_is_the_rope() -> void:
	await _start()
	_land_squad()
	_all_ground(DataEnums.Terrain.BEACH)
	var soldier: Creature = brain.soldiers[0]
	for one: Creature in _soldiers():
		one.global_position = session.to_global(Vector2(-60.0, -60.0) * TILE)
	soldier.global_position = session.to_global(_landing() + Vector2(0.0, -40.0) * TILE)
	body.global_position = soldier.global_position + Vector2(0.0, -8.0)
	soldier.state_id = SearchCapture.State.ESCORT
	body.captive = true
	body.movement_state = MovementStep.Move.DRAGGED
	_draw()
	var marks: BodyMarks = shell.hud.marks
	for step_s: float in [STEP_S, LONG_S]:
		for way: Vector2 in [Vector2.DOWN, Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT, Vector2.UP, Vector2(1.0, 1.0).normalized(), Vector2.DOWN] as Array[Vector2]:
			var last: Vector2 = look.position
			for i: int in roundi(1.8 / step_s):
				# As the host leads them: the soldier at a walk, the body half a tile behind.
				soldier.global_position += way * MovementModel.DRAG_SPEED * TILE * step_s
				var gap: Vector2 = body.global_position - soldier.global_position
				body.global_position = soldier.global_position + gap.limit_length(8.0)
				_draw(step_s)
				assert_lte(look.position.distance_to(last), CaptiveLook.FALLS_BACK_PX_S * step_s + 1.5, "no jump, led %s" % way)
				assert_eq(look.position, look.position.round(), "whole pixels")
				last = look.position
			assert_lt(_hidden_by(soldier), 0.12 if way.y >= 0.0 else 1.0, "led %s, the soldier does not hide them" % way)
			var own: Rect2 = _figure(_look_of(soldier).global_position)
			assert_lt(own.intersection(_figure(look.sprite.global_position)).get_area() / own.get_area(), 0.35, "led %s, nor they the soldier" % way)
			var hands: Vector2 = look.sprite.global_position + CaptiveLook.TIED_HANDS
			assert_almost_eq(_look_of(soldier).global_position + _look_of(soldier).rope_to, hands, Vector2(1.5, 1.5), "the rope ends in the figure's hands")
			assert_gt(_look_of(soldier).rope_to.distance_to(CaptiveLook.HAND), 14.0, "and there is some of it to see")
			assert_eq(PlayerLook.off_of(body), look.position, "what is written over them goes with the figure")
	marks.tick()
	assert_true(marks.has_rope(body))
	var over: Vector2 = marks.to_hud.call(body.get_global_transform_with_canvas() * PlayerLook.off_of(body))
	assert_almost_eq(marks.rope_rect(body).get_center().x, over.x, 1.0, "the mark is over the figure")
	assert_gt(absf(look.position.x), 8.0, "which is not where the body is")
	# Let go, the figure walks back to its body.
	CaptureRules.release(body)
	soldier.state_id = SearchCapture.State.SEARCH
	var left: float = look.position.length()
	for i: int in 20:
		_draw()
		assert_lte(look.position.length(), left)
		assert_gt(look.position.length(), left - CaptiveLook.COMES_BACK_PX_S * STEP_S - 1.5)
		left = look.position.length()
	assert_eq(look.position, Vector2.ZERO)


# --- the dinghy goes round the launch (find 2) ------------------------------------------------------

func test_solo_the_dinghy_never_goes_through_the_launch() -> void:
	await _start()
	_land_squad()
	brain.to_port()
	for soldier: Creature in brain.soldiers:
		soldier.queue_free()
	brain.soldiers.clear()
	_all_ground(DataEnums.Terrain.DEEP)
	boat.state_id = PatrolRoute.State.DOCKED
	var tried: int = 0
	for lies: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN] as Array[Vector2]:
		boat.facing = lies
		for turn: int in 16:
			for tiles: float in [4.0, 7.0]:
				boat.landing = Vector2i(((boat.position + Vector2.RIGHT.rotated(turn * TAU / 16.0) * tiles * TILE) / TILE).floor())
				# No launch lies on the very beach it lands its squad on.
				if deck.lies_in(boat).grow(TILE / 2.0).has_point(_landing() - boat.position):
					continue
				tried += 1
				_row_in_and_out("lying %s, landing %s" % [lies, boat.landing - Vector2i((boat.position / TILE).floor())])
	assert_gt(tried, 100, "all round it")


# hasta-la-lancha: the tide on the ground of this moment is no reason to row another way than whoever saw it before.
func test_solo_the_tide_does_not_turn_the_dinghys_way() -> void:
	await _start()
	_land_squad()
	brain.to_port()
	var built := _all_ground(DataEnums.Terrain.DEEP)
	boat.facing = Vector2.RIGHT
	boat.landing = Vector2i(((boat.position + Vector2.UP * 7.0 * TILE) / TILE).floor())
	squad._way_of = Rect2()
	squad._find_way(boat)
	var way: Array = Array(squad._way)
	var side: float = signf(squad._beside.x + squad._way[1].x - boat.global_position.x)
	assert_ne(side, 0.0, "round an end of it")
	var now := GridTerrain.new()
	now.default_terrain = DataEnums.Terrain.DEEP
	now.built = built
	for x: int in range(1, 12):
		for y: int in range(-12, 13):
			now.set_cell(Vector2i((boat.position / TILE).floor()) + Vector2i(x * int(side), y), DataEnums.Terrain.BEACH)
	session.terrain = now
	squad._way_of = Rect2()
	squad._find_way(boat)
	assert_eq(Array(squad._way), way, "the same way for whoever comes at low tide")


# The dinghy let down, rowed to the landing and back again: never through the hull, and from no frame to the next jumping.
func _row_in_and_out(what: String) -> void:
	boat.squad_state = PatrolRoute.Squad.NONE
	boat.dinghy_t = 0.0
	deck.step(1.0)
	squad.step(1.0)
	var hull: Rect2 = Rect2(deck.hull.global_position + deck.hull.offset, deck.hull.sprite_frames.get_frame_texture(deck.hull.animation, 0).get_size())
	hull.end.y = deck.hull.global_position.y + PatrolLook.AFLOAT_PX
	var there: Array[Vector2] = []
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	for i: int in 101:
		boat.dinghy_t = i / 100.0
		squad.step(0.02)
		there.append(squad.dinghy_px)
	assert_eq(there[100], _landing(), "there when the rule has it there, %s" % what)
	var within: int = 0
	var most_px: float = 0.0
	for i: int in 101:
		within += 1 if hull.has_point(there[i]) else 0
		most_px = maxf(most_px, there[i].distance_to(there[maxi(i - 1, 0)]))
	assert_eq(within, 0, "never through the launch, %s" % what)
	assert_lt(most_px, 9.0, "nor ahead of itself, %s" % what)
	boat.squad_state = PatrolRoute.Squad.ASHORE
	squad.step(0.02)
	boat.squad_state = PatrolRoute.Squad.ROWING_OUT
	var strays: float = 0.0
	for i: int in range(100, -1, -1):
		boat.dinghy_t = i / 100.0
		squad.step(0.02)
		strays = maxf(strays, squad.dinghy_px.distance_to(there[i]))
	assert_eq(strays, 0.0, "out the way it came, %s" % what)
	# Whoever first sees it half way.
	squad.dinghy.hide_dinghy()
	squad.dinghy_visible = false
	squad._seen_whole = false
	squad._beside = Vector2.INF
	squad._way_of = Rect2()
	boat.dinghy_t = 0.5
	squad.step(0.02)
	assert_eq(squad.dinghy_px, there[50], "and there for whoever sees it only then, %s" % what)


func test_solo_from_the_far_side_you_climb_aboard_in_plain_sight() -> void:
	await _start()
	_land_squad()
	for soldier: Creature in _soldiers():
		soldier.free()
	brain.soldiers.clear()
	_all_ground(DataEnums.Terrain.DEEP)
	boat.facing = Vector2.RIGHT
	boat.landing = Vector2i((boat.position / TILE).floor()) + Vector2i(1, -6)
	squad.step(STEP_S)
	body.global_position = session.to_global(_landing())
	CaptureRules.capture(body, boat, patrol)
	body.seat_captive(_landing())
	for i: int in 20:
		_draw()
	assert_not_null(BoatRider.of(body), "in the dinghy")
	boat.squad_state = PatrolRoute.Squad.ROWING_OUT
	var aboard: int = 0
	var last: Vector2 = Vector2.INF
	for i: int in 90:
		boat.dinghy_t = maxf(1.0 - i / 60.0, 0.0)
		if i > 60:
			boat.squad_state = PatrolRoute.Squad.NONE
		_draw(0.03)
		var rider := BoatRider.of(body)
		assert_not_null(rider)
		if rider == null:
			return
		if rider.get_parent() != deck:
			continue
		aboard += 1
		# The first frame they are still where the dinghy had them.
		if aboard > 1:
			assert_gt(rider.global_position.y, deck.hull.global_position.y, "drawn over the hull, never behind it")
		var at: Vector2 = rider.global_position - Vector2(0.0, rider.lift_px)
		if last.is_finite():
			assert_lt(at.distance_to(last), 12.0, "and in steps")
		last = at
	assert_gt(aboard, 12)
	assert_eq(BoatRider.of(body).over, 1.0)


# --- out of the hull over the side (find 3) ---------------------------------------------------------

# The lone player seated in the beached dinghy, on a beach that is `dry` on one side of it alone.
func _seat_in_the_dinghy(dry: Vector2i) -> void:
	for one: Creature in _soldiers():
		one.global_position = session.to_global(_landing() + Vector2(0.0, -20.0) * TILE)
		one.state_id = SearchCapture.State.SEARCH
	var ground := _all_ground(DataEnums.Terrain.SHALLOWS)
	ground.set_cell(boat.landing, DataEnums.Terrain.BEACH)
	for x: int in range(-3, 4):
		for y: int in range(-3, 4):
			if (dry.x != 0 and signi(x) == dry.x) or (dry.y != 0 and signi(y) == dry.y):
				ground.set_cell(boat.landing + Vector2i(x, y), DataEnums.Terrain.BEACH)
	body.global_position = session.to_global(_landing())
	CaptureRules.capture(body, boat, patrol)
	body.seat_captive(_landing())
	for i: int in 20:
		_draw()
	assert_not_null(BoatRider.of(body), "seated in it")


func test_solo_freed_in_the_dinghy_you_get_out_over_a_dry_side_and_stand_beside_it() -> void:
	await _start()
	_land_squad()
	for dry: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.RIGHT] as Array[Vector2i]:
		_seat_in_the_dinghy(dry)
		var hull: DinghyLook = squad.dinghy
		var through := hull.sprite.get_node(NodePath(SeeThrough.NODE)) as SeeThrough
		CaptureRules.release(body)
		var climbing: int = 0
		var from: Vector2 = BoatRider.of(body).global_position - Vector2(0.0, BoatRider.of(body).lift_px)
		for i: int in 30:
			_draw(0.03)
			var rider := BoatRider.of(body)
			climbing += 1 if rider != null else 0
			assert_eq(look.visible, rider == null, "one picture of one person")
			var now: Vector2 = look.sprite.global_position if rider == null else rider.global_position - Vector2(0.0, rider.lift_px)
			assert_lt(now.distance_to(from), 8.0, "no jump, dry %s, frame %d" % [dry, i])
			from = now
			assert_eq(through.points_behind().size(), 0, "no hole in the hull")
		assert_gt(climbing, 5, "over the side in steps")
		var at: Vector2 = look.sprite.global_position - hull.global_position
		assert_false(DinghyLook.BLOCKS.has_point(at), "out of it, at %s" % at)
		assert_true(GroundLook.is_dry(hull, hull.global_position + at), "on the dry side %s, at %s" % [dry, at])
		# Off to the other side of it: round the hull, not through it.
		var go: Vector2 = Vector2(dry) * -1.0
		for i: int in 60:
			if i < 24:
				body.global_position += go * 3.0
			_draw()
			var before: Vector2 = at
			at = look.sprite.global_position - hull.global_position
			assert_false(DinghyLook.BLOCKS.grow(-1.0).has_point(at), "round the hull, at %s" % at)
			assert_lt(at.distance_to(before), 10.0, "in steps")
			assert_eq(through.points_behind().size(), 0, "nor does it open as they go, at %s" % at)
		assert_eq(look.position, Vector2.ZERO, "and they are where their body is")
		assert_false(body.is_in_group(BoatAfloat.RIDES), "nobody's rider any more")
		assert_eq(look.z_index, 0)


# hasta-la-lancha.
func test_solo_freed_while_down_you_are_lifted_out_as_you_sat() -> void:
	await _start()
	_land_squad()
	_seat_in_the_dinghy(Vector2i.DOWN)
	var head := body.get_node(^"BodyLook") as BodyLook
	for down: bool in [false, true] as Array[bool]:
		body.downed = down
		_draw()
		var sits := BoatRider.of(body)
		var over_it: float = body.global_position.y + sits.off().y + head.head_anchor_y()
		assert_almost_eq(over_it, sits.global_position.y - sits.lift_px + look.composed.head_anchor(&"crouch"), 0.01, "what is written is over their head, down: %s" % down)
	CaptureRules.release(body)
	var climbing: int = 0
	for i: int in 30:
		_draw(0.03)
		var rider := BoatRider.of(body)
		if rider == null:
			break
		climbing += 1
		assert_eq(String(rider.life.animation), "sit_down", "nobody who is down gets up")
		assert_eq(rider.life.frame, 1, "nor opens their eyes")
	assert_gt(climbing, 5, "over the side in steps")
	body.downed = false


func test_solo_freed_in_long_frames_and_with_the_boat_gone_half_way() -> void:
	await _start()
	_land_squad()
	_seat_in_the_dinghy(Vector2i.UP)
	CaptureRules.release(body)
	for i: int in 3:
		_draw(LONG_S)
	assert_null(BoatRider.of(body), "out in two long frames")
	assert_false(DinghyLook.BLOCKS.has_point(look.sprite.global_position - squad.dinghy.global_position))
	assert_true(body.is_in_group(BoatAfloat.RIDES))
	# The dinghy is stolen under them: nothing to stand beside.
	boat.dinghy_stolen = true
	for i: int in 3:
		_draw(LONG_S)
	assert_eq(look.position, Vector2.ZERO)
	assert_false(body.is_in_group(BoatAfloat.RIDES))
	# And half way over the side.
	boat.dinghy_stolen = false
	_draw()
	CaptureRules.capture(body, boat, patrol)
	body.seat_captive(_landing())
	for i: int in 20:
		_draw()
	CaptureRules.release(body)
	_draw(0.1)
	assert_not_null(BoatRider.of(body), "on the way out")
	boat.dinghy_stolen = true
	for i: int in 10:
		_draw()
	assert_null(BoatRider.of(body))
	assert_true(look.visible)
	assert_eq(look.position, Vector2.ZERO)
	assert_false(body.is_in_group(BoatAfloat.RIDES))


# Where the player's one figure is drawn: the one in the dinghy, or their own.
func _drawn_at() -> Vector2:
	var rider := BoatRider.of(body)
	return look.sprite.global_position if rider == null else rider.global_position - Vector2(0.0, rider.lift_px)


func test_solo_freed_in_the_dinghy_and_off_at_once_you_never_jump() -> void:
	await _start()
	_land_squad()
	var frame_s: float = 1.0 / 60.0
	for dry: Vector2i in [Vector2i.DOWN, Vector2i.UP] as Array[Vector2i]:
		for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2(1.0, -1.0).normalized()] as Array[Vector2]:
			for tiles_s: float in [MovementModel.WALK_SPEED, MovementModel.RUN_SPEED]:
				_seat_in_the_dinghy(dry)
				CaptureRules.release(body)
				var from: Vector2 = _drawn_at()
				var most_px: float = 0.0
				var within: int = 0
				for i: int in 90:
					# The key is held from the frame they are freed.
					body.global_position += way * tiles_s * TILE * frame_s
					_draw(frame_s)
					var at: Vector2 = _drawn_at()
					most_px = maxf(most_px, at.distance_to(from))
					if not look.visible:
						assert_eq(at, at.round(), "whole pixels on the way out")
					from = at
					if look.visible and DinghyLook.BLOCKS.grow(-1.0).has_point(at - squad.dinghy.global_position):
						within += 1
				var what: String = "dry %s, off %s at %.1f tiles a second" % [dry, way, tiles_s]
				assert_lt(most_px, 6.0, "no jump, %s" % what)
				assert_eq(within, 0, "nor through the hull, %s" % what)
				assert_eq(look.position, Vector2.ZERO, "and soon they are where their body is, %s" % what)
				assert_false(body.is_in_group(BoatAfloat.RIDES))
	# And with long frames.
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT] as Array[Vector2]:
		_seat_in_the_dinghy(Vector2i.DOWN)
		CaptureRules.release(body)
		for i: int in 10:
			body.global_position += way * MovementModel.RUN_SPEED * TILE * LONG_S
			_draw(LONG_S)
			if look.visible:
				assert_false(DinghyLook.BLOCKS.grow(-1.0).has_point(_drawn_at() - squad.dinghy.global_position), "never in the hull, off %s" % way)
		assert_eq(look.position, Vector2.ZERO, "where their body is, off %s" % way)


func test_solo_caught_again_beside_the_dinghy_you_get_in_from_there() -> void:
	await _start()
	_land_squad()
	for dry: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.RIGHT] as Array[Vector2i]:
		for down: bool in [false, true]:
			_seat_in_the_dinghy(dry)
			CaptureRules.release(body)
			for i: int in 30:
				_draw(0.03)
			assert_null(BoatRider.of(body), "beside it, dry %s" % dry)
			body.downed = down
			_draw(0.03)
			var from: Vector2 = _drawn_at()
			CaptureRules.capture(body, boat, patrol)
			for i: int in 20:
				_draw(0.03)
				var at: Vector2 = _drawn_at()
				assert_not_null(BoatRider.of(body), "in it again")
				assert_eq(at, at.round(), "whole pixels")
				if BoatRider.of(body).over >= 0.5:
					assert_gt(BoatRider.of(body).global_position.y, squad.dinghy.global_position.y, "seen in it, not behind it")
				assert_lt(at.distance_to(from), 8.0, "no jump, dry %s, down %s, frame %d" % [dry, down, i])
				from = at
			assert_null(look.acts.captive.out_of, "they are beside it no more")
			assert_eq(squad.dinghy.riders.size(), 1)
			body.downed = false


# --- in one after another over water (find 4) -------------------------------------------------------

func test_solo_with_the_tide_over_the_landing_they_get_in_one_by_one() -> void:
	await _start()
	_land_squad()
	_all_ground(DataEnums.Terrain.SHALLOWS)
	for soldier: Creature in _soldiers():
		soldier.state_id = SearchCapture.State.RETURN
	for i: int in 200:
		for soldier: Creature in _soldiers():
			soldier.global_position = soldier.global_position.move_toward(session.to_global(_landing()), 2.0)
		_draw()
	var stood: Array[Vector2] = []
	for soldier: Creature in _soldiers():
		stood.append(_look_of(soldier).global_position - squad.dinghy.global_position)
	assert_eq(stood.size(), 3)
	for soldier: Creature in _soldiers():
		soldier.free()
	brain.soldiers.clear()
	boat.squad_state = PatrolRoute.Squad.ROWING_OUT
	var row_s: float = SquadPlan.row_time_s(boat.position / TILE, boat.landing, patrol.landing_speed_tiles_s)
	var last: Array[Vector2] = []
	var sat: Array[int] = []
	for i: int in 24:
		boat.dinghy_t = 1.0 - i * STEP_S / row_s
		squad.step(STEP_S)
		var crew: DinghyCrew = squad.dinghy.crew
		var now: int = 0
		last.resize(crew.figures.size())
		for index: int in crew.figures.size():
			# Without the depth it stands in.
			var at: Vector2 = crew.figures[index].position - crew.lives[index].rise + Vector2(0.0, crew.figures[index].offset.y - PlayerPose.OFFSET.y)
			if i == 0:
				var near: float = INF
				for place: Vector2 in stood:
					near = minf(near, place.distance_to(at))
				assert_lt(near, 9.0, "from where they stood")
			else:
				assert_lt(at.distance_to(last[index]), 9.0, "and none jumps, step %d" % i)
			last[index] = at
			now += 1 if String(crew.lives[index].animation).begins_with("sit") else 0
		if sat.is_empty() or sat[-1] != now:
			sat.append(now)
	assert_eq(sat, [0, 1, 2, 3] as Array[int], "one after another")


# --- over the figure, and over its cap (finds 5 and 6) ----------------------------------------------

func test_solo_the_notes_and_the_calls_are_over_the_soldier_as_he_is_drawn() -> void:
	await _start()
	_land_squad()
	var notes: ApuntesKeeper = ApuntesKeeper.of(session)
	notes.set_process(false)
	var soldier: Creature = brain.soldiers[0]
	# Back at the boat: by the rule in the middle of it, drawn at its side.
	soldier.state_id = SearchCapture.State.RETURN
	soldier.global_position = session.to_global(_landing()) + Vector2(30.0, -30.0)
	for i: int in 60:
		soldier.global_position = soldier.global_position.move_toward(session.to_global(_landing()), 2.0)
		_draw()
	var figure: Vector2 = _look_of(soldier).global_position
	assert_gt(figure.distance_to(soldier.global_position), 12.0, "at the hull's side")
	body.global_position = figure + Vector2(100.0, 0.0)
	var paper := Rect2(notes.scrap_at(soldier), notes.table.scrap.get_size())
	assert_almost_eq(paper.get_center().x, figure.x, 1.0, "the scrap is over him, not over the boat")
	var cap: float = figure.y + SquadLook.soldier_top_y()
	assert_lte(paper.end.y, cap, "clear of his cap")
	assert_gt(paper.end.y, cap - 6.0, "and no farther than that")
	# The mark of a note in use.
	notes.apuntes.observe([&"shore_soldier"] as Array[StringName], notes.table.watch_s)
	soldier.state_id = SearchCapture.State.SEARCH
	notes.step(STEP_S)
	var found: bool = false
	for mark: Vector2 in notes.marks():
		found = found or (absf(mark.x - figure.x) <= 1.0 and mark.y + notes.table.mark_px < cap)
	assert_true(found, "the mark over him too: %s, he at %s" % [notes.marks(), figure])
	# What he calls.
	var windows: CallWindows = shell.hud.call_windows
	windows.show_call(soldier, "¡Alto!")
	windows.tick(0.0)
	for index: int in windows.count():
		if windows.speaker_of(index) == soldier:
			assert_almost_eq(windows._calls[index].anchor, ((windows.to_hud.call(soldier.get_global_transform_with_canvas() * (figure - soldier.global_position + Vector2(0.0, SquadLook.soldier_top_y()))) as Vector2)).round(), Vector2.ONE, "and his words come from him")


func test_solo_the_scrap_is_clear_of_every_kinds_head() -> void:
	await _start()
	var notes: ApuntesKeeper = ApuntesKeeper.of(session)
	notes.set_process(false)
	for id: StringName in [&"land_crab", &"boa", &"stray_dog", &"iguana"] as Array[StringName]:
		var beast := session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, body.position + Vector2(90.0, 0.0))
		beast.set_physics_process(false)
		(beast.get_node(^"Look") as CreatureLook).set_process(false)
		var paper := Rect2(notes.scrap_at(beast), notes.table.scrap.get_size())
		assert_lte(paper.end.y, beast.global_position.y - CreatureLook.top_of(beast), "over the head of %s" % id)
		assert_almost_eq(paper.get_center().x, beast.global_position.x, 1.0)
