extends GutTest
## la-gente-tambien: the parts of how the people who are no player are drawn, each by itself, stepped by hand:
## a body that breathes, notices, speaks, walks and rests (PersonLife, art-pass "Everybody's body lives"); the
## party that keeps apart (CompanionSpread); the soldier who shows what it does (SoldierLife); the crew of the
## dinghy (DinghyCrew); the crowd's manners (CrowdManners); the quick-chat gestures (ChatGesture); a heavy find
## that hangs and drops (HeavyLook); the dominoes' table (DominoTable); and the smugglers' trip (LanchaTrip).
## One offline player at most: what a run shows is in test_la_gente_tambien_solo.gd, what a client sees in
## test_la_gente_tambien_net.gd.

const STEP_S: float = 1.0 / 60.0
const TILE: float = 16.0


func _frames() -> SpriteFrames:
	return NpcLookData.frames_of(&"papo")


# A player's body in the tree that a figure can notice.
func _player(at: Vector2) -> PlayerBody:
	var body := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as PlayerBody
	add_child_autofree(body)
	body.set_physics_process(false)
	body.auto_advance = false
	body.global_position = at
	(body.get_node(^"Look") as PlayerLook).set_process(false)
	return body


func _live(life: PersonLife, seconds: float, at: Vector2, watcher: Node = null) -> void:
	for i: int in roundi(seconds / STEP_S):
		life.step(STEP_S, at, watcher)


# --- a body that lives -----------------------------------------------------------------------------

func test_one_who_stands_breathes_in_its_own_time() -> void:
	var one := PersonLife.new(11, _frames())
	var other := PersonLife.new(4242, _frames())
	var together: int = 0
	var rose: bool = false
	for i: int in 400:
		one.step(STEP_S, Vector2.ZERO)
		other.step(STEP_S, Vector2.ZERO)
		rose = rose or one.scale != Vector2.ONE
		together += 1 if one.scale.is_equal_approx(other.scale) else 0
	assert_true(rose, "the chest rises and falls")
	assert_lt(together, 400, "two of them are not one breath")
	assert_eq(one.rise.x, 0.0)
	assert_eq(one.rise, one.rise.round(), "whole pixels")


func test_it_looks_at_a_player_who_comes_near_and_turns_back_when_they_go() -> void:
	var life := PersonLife.new(5, _frames())
	var player := _player(Vector2(-20.0 * TILE, 0.0))
	_live(life, 1.0, Vector2.ZERO, self)
	assert_null(life.seen, "nobody near")
	assert_eq(life.facing.dir, Facing.Dir.DOWN)
	player.global_position = Vector2(-2.0 * TILE, 0.0)
	_live(life, 1.0, Vector2.ZERO, self)
	assert_same(life.seen, player)
	assert_eq(life.facing.dir, Facing.Dir.LEFT, "turned to them")
	assert_true(life.mirror)
	player.stealth_state = MovementStep.Stealth.HIDDEN
	_live(life, 2.0, Vector2.ZERO, self)
	assert_null(life.seen, "one who hides is not given away")
	player.stealth_state = MovementStep.Stealth.VISIBLE
	_live(life, 1.0, Vector2.ZERO, self)
	player.global_position = Vector2(-20.0 * TILE, 0.0)
	_live(life, 2.5, Vector2.ZERO, self)
	assert_null(life.seen)
	assert_eq(life.facing.dir, Facing.Dir.DOWN, "back to how it stood")


func test_whoever_speaks_moves_their_hands_for_as_long_as_the_words() -> void:
	var life := PersonLife.new(5, _frames())
	life.speak("¡Oye, ven acá, que esto se pone bueno!")
	_live(life, 0.2, Vector2.ZERO)
	assert_true(life.talking())
	assert_true(String(life.animation).begins_with("talk"), "%s" % life.animation)
	_live(life, life.tuning.talk_most_s, Vector2.ZERO)
	assert_false(life.talking(), "and then they rest")


func test_the_legs_go_with_the_ground_and_run_when_it_is_fast() -> void:
	var life := PersonLife.new(5, _frames())
	var at := Vector2.ZERO
	for i: int in 30:
		at.x += 3.0 * TILE * STEP_S
		life.step(STEP_S, at)
	assert_eq(life.animation, &"walk_side")
	assert_false(life.running())
	var shown: Dictionary[int, bool] = {}
	for i: int in 60:
		at.x += 6.0 * TILE * STEP_S
		life.step(STEP_S, at)
		shown[life.frame] = true
	assert_true(life.running())
	assert_eq(life.animation, &"run_side")
	assert_gte(shown.size(), 5, "every step is drawn")
	life.loaded = true
	life.step(STEP_S, at + Vector2(1.6, 0.0))
	assert_eq(life.animation, &"carry_side", "with full hands it walks")


func test_two_on_one_spot_are_drawn_beside_each_other() -> void:
	var here := Vector2(100.0, 100.0)
	var both := PackedVector2Array([here])
	var one := CompanionSpread.new()
	var other := CompanionSpread.new()
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	for i: int in 120:
		a = one.step(STEP_S, 0, here, both, Callable())
		b = other.step(STEP_S, 1, here, both, Callable())
	assert_gte(a.distance_to(b), 10.0, "each beside the other")
	assert_eq(a, a.round())
	# Where one side is water it takes the other, and with all of it water it stays.
	var dry := func(at: Vector2) -> bool: return at.x <= here.x
	for i: int in 120:
		a = one.step(STEP_S, 0, here, both, dry)
		b = other.step(STEP_S, 1, here, both, dry)
	assert_lte(maxf(a.x, b.x), 0.0)
	var none := func(_at: Vector2) -> bool: return false
	for i: int in 120:
		a = one.step(STEP_S, 0, here, both, none)
	assert_eq(a, Vector2.ZERO)
	for i: int in 120:
		b = other.step(STEP_S, 1, here, PackedVector2Array(), Callable())
	assert_eq(b, Vector2.ZERO, "alone it is where it is")


# --- soldiers --------------------------------------------------------------------------------------

func _soldier() -> Creature:
	var soldier := Creature.make(GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData)
	add_child_autofree(soldier)
	soldier.set_physics_process(false)
	return soldier


func test_a_soldier_who_sees_you_starts_and_runs() -> void:
	var soldier := _soldier()
	var life := SoldierLife.new(3, _frames())
	soldier.state_id = SearchCapture.State.SEARCH
	life.step(STEP_S, soldier, Vector2.ZERO)
	soldier.state_id = SearchCapture.State.CHASE
	life.step(STEP_S, soldier, Vector2.ZERO)
	assert_true(life.noticed)
	assert_gt(life.mark_s, 0.0, "a mark over the cap")
	var hopped: float = 0.0
	for i: int in 12:
		life.step(STEP_S, soldier, Vector2.ZERO)
		hopped = maxf(hopped, life.life.bounce.hop_px())
	assert_false(life.noticed, "told once")
	assert_gt(hopped, 1.0, "off its feet for a moment")
	var at := Vector2.ZERO
	for i: int in 60:
		at.x += 5.6 * TILE * STEP_S
		life.step(STEP_S, soldier, at)
	assert_eq(life.life.animation, &"run_side")
	assert_eq(life.mark_s, 0.0, "the mark goes")


func test_a_chase_already_on_when_first_seen_starts_nothing() -> void:
	var soldier := _soldier()
	var life := SoldierLife.new(3, _frames())
	soldier.state_id = SearchCapture.State.CHASE
	life.step(STEP_S, soldier, Vector2.ZERO)
	assert_false(life.noticed)
	assert_eq(life.mark_s, 0.0)


func test_a_soldier_looks_where_its_cone_looks_and_bends_to_search() -> void:
	var soldier := _soldier()
	var life := SoldierLife.new(3, _frames())
	soldier.state_id = SearchCapture.State.SEARCH
	soldier.facing = Vector2.LEFT
	for i: int in 60:
		life.step(STEP_S, soldier, Vector2.ZERO)
	assert_eq(life.life.facing.dir, Facing.Dir.LEFT)
	soldier.facing = Vector2.UP
	soldier.state_id = SearchCapture.State.POINT_SEARCH
	var seen: Dictionary[StringName, bool] = {}
	for i: int in 180:
		life.step(STEP_S, soldier, Vector2.ZERO)
		seen[life.life.animation] = true
	assert_true(seen.has(&"crouch_up"), "bent over the place: %s" % [seen.keys()])
	assert_true(seen.has(&"idle_up"), "and up again")


func test_the_crew_rows_on_the_water_and_hauls_on_the_sand() -> void:
	var holder := Node2D.new()
	add_child_autofree(holder)
	var hull := Node2D.new()
	holder.add_child(hull)
	var crew := DinghyCrew.new()
	hull.add_child(crew)
	crew.muster(3, GuardacostasArt.standard(), false)
	assert_eq(crew.figures.size(), 3, "a figure a soldier")
	for i: int in 30:
		crew.step(STEP_S, Vector2(i * 0.5, 0.0), false, false, i / 8)
	for life: PersonLife in crew.lives:
		assert_eq(life.animation, &"sit_side", "sitting at the oars")
	for i: int in 90:
		crew.step(STEP_S, Vector2(15.0 + i * 0.5, 0.0), false, true, 0)
	assert_true(crew.hauling)
	for index: int in 3:
		assert_eq(crew.lives[index].animation, &"carry_side", "out of it, their hands on it")
		assert_eq(crew.figures[index].position.round(), DinghyCrew.HAULS[index] + crew.lives[index].rise)


# --- a crowd, a phrase -----------------------------------------------------------------------------

func test_a_couple_goes_round_and_guests_clap_in_turn() -> void:
	var spots: Dictionary[Vector2, bool] = {}
	for i: int in 200:
		var clock_s: float = i * 0.05
		var lead: Vector2 = CrowdManners.dance(CrowdManners.LEADS, clock_s)
		var follow: Vector2 = CrowdManners.dance(CrowdManners.FOLLOWS, clock_s)
		assert_eq(lead, lead.round())
		assert_almost_eq((lead + follow).length(), 0.0, 2.1, "across from each other")
		spots[lead] = true
	assert_gt(spots.size(), 6, "round each other")
	var clapped: bool = false
	for i: int in 400:
		clapped = clapped or CrowdManners.claps(0, i * 0.05)
	assert_true(clapped)


func test_every_phrase_of_the_quick_chat_has_a_gesture() -> void:
	NetManager.start_solo()
	var session := _session()
	var body := session.body(1)
	var look := body.get_node(^"Look") as PlayerLook
	var told: Dictionary[StringName, bool] = {}
	for slot: int in session.phrases.size():
		var id: StringName = PlayerActs.phrase_id(session, slot)
		if id == &"":
			continue
		told[id] = true
		assert_true(ChatGesture.ACTS.has(id), "%s has one" % id)
	assert_gte(told.size(), 6)
	look.step(STEP_S)
	look.acts.chat.begin(&"quick_chat_ayuda", look)
	look.step(STEP_S)
	assert_eq(look.sprite.animation, &"cheer_down", "both arms up")
	body.meters.harm(1000.0, &"land_crab")
	for i: int in 60:
		look.step(STEP_S)
	var before: Vector2 = look.bounce.scale(28.0)
	look.acts.chat.begin(&"quick_chat_dale", look)
	assert_eq(look.bounce.scale(28.0), before, "down, nobody hops")
	NetManager.leave()


func test_whoever_crouches_makes_no_gesture_with_a_phrase() -> void:
	NetManager.start_solo()
	var session := _session()
	var look := session.body(1).get_node(^"Look") as PlayerLook
	look.step(STEP_S)
	look.pose = PlayerPose.Pose.CROUCH
	var before: Vector2 = look.bounce.scale(28.0)
	for id: StringName in ChatGesture.ACTS:
		look.acts.chat.begin(id, look)
		assert_eq(look.bounce.hop_px(), 0.0, "%s: no hop out of the brush" % id)
		assert_eq(look.acts.chat.step(STEP_S), 0.0, "%s: no shake" % id)
	assert_eq(look.bounce.scale(28.0), before)
	NetManager.leave()


func test_one_who_waits_hidden_turns_to_nobody() -> void:
	var hides := (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate() as NpcBody
	hides.setup(GameState.content.get_entry(&"npcs", &"el_chino") as NpcData, null)
	add_child_autofree(hides)
	hides.set_process(false)
	_player(hides.global_position + Vector2(-20.0, 0.0))
	for i: int in 120:
		hides.step(STEP_S)
	assert_eq(hides.life.animation, &"crouch_down", "he gives nobody away")


# --- things that weigh -----------------------------------------------------------------------------

func _session() -> CoopSession:
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	_still(session.body(1))
	return session


func _still(body: PlayerBody) -> void:
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	(body.get_node(^"Look") as PlayerLook).set_process(false)


func test_a_find_is_hauled_alone_carried_by_two_and_drops() -> void:
	NetManager.start_solo()
	var session := _session()
	var drum := HeavyLoad.create(&"wreck_drum", Vector2(120.0, 120.0), null)
	session.add_child(drum)
	drum.look.set_process(false)
	watch_signals(drum.look)
	drum.look.step(STEP_S)
	assert_eq(drum.icon.position, HeavyLoad.ICON_OFFSET, "lying there")
	drum.carriers = [1] as Array[int]
	session.body(1).global_position = Vector2(138.0, 120.0)
	var low: float = -INF
	for i: int in 60:
		drum.position.x += 0.5
		drum.look.step(STEP_S)
		low = maxf(low, drum.icon.position.y)
		assert_eq(drum.icon.position, drum.icon.position.round())
	assert_gt(low, HeavyLoad.ICON_OFFSET.y, "alone, it is dragged over the ground")
	assert_not_null(drum.look.trail)
	assert_gt(drum.look.trail.marks.size(), 0, "and leaves a furrow")
	drum.carriers = [1, 2] as Array[int]
	drum.look.step(STEP_S)
	assert_lt(drum.icon.position.y, HeavyLoad.ICON_OFFSET.y, "two hold it up")
	drum.carriers = [] as Array[int]
	for i: int in 20:
		drum.look.step(STEP_S)
	assert_signal_emit_count(drum.look, "set_down", 1)
	assert_eq(drum.icon.position, HeavyLoad.ICON_OFFSET, "on the ground again")
	var cask := HeavyLoad.create(&"wreck_drum", Vector2(180.0, 120.0), null)
	session.add_child(cask)
	cask.look.set_process(false)
	watch_signals(cask.look)
	cask.carriers = [1, 2] as Array[int]
	cask.look.step(1.0 / 25.0)
	cask.carriers = [] as Array[int]
	for i: int in 12:
		cask.look.step(1.0 / 25.0)
	assert_signal_emit_count(cask.look, "set_down", 1, "two who let go set it down too, and once")
	assert_eq(cask.icon.position, HeavyLoad.ICON_OFFSET, "not a pixel over the sand")
	NetManager.leave()


func test_a_find_one_let_go_of_only_settles() -> void:
	NetManager.start_solo()
	var session := _session()
	var drum := HeavyLoad.create(&"wreck_drum", Vector2(120.0, 120.0), null)
	session.add_child(drum)
	drum.look.set_process(false)
	drum.carriers = [1] as Array[int]
	drum.look.step(STEP_S)
	var from: float = drum.icon.position.y
	assert_gt(from, HeavyLoad.ICON_OFFSET.y, "hauled alone it is on the ground")
	drum.carriers = [] as Array[int]
	for i: int in 20:
		drum.look.step(STEP_S)
		assert_between(drum.icon.position.y, HeavyLoad.ICON_OFFSET.y, from, "it never jumps up out of a lone carrier's hands")
	assert_eq(drum.icon.position, HeavyLoad.ICON_OFFSET)
	NetManager.leave()


func test_the_rope_stays_while_whoever_pulls_stands_and_is_never_a_captives() -> void:
	NetManager.start_solo()
	var session := _session()
	session.call(&"_add_player", 2)
	var hurt := session.body(1)
	var mate := session.body(2)
	_still(mate)
	hurt.global_position = Vector2(100.0, 100.0)
	mate.global_position = Vector2(112.0, 100.0)
	var look := hurt.get_node(^"Look") as PlayerLook
	hurt.downed = true
	hurt.movement_state = MovementStep.Move.DRAGGED
	hurt.drag_handle.dragger = mate
	for i: int in 20:
		hurt.global_position.x += 0.5
		mate.global_position.x += 0.5
		look.step(STEP_S)
	assert_eq(look.pose, PlayerPose.Pose.DRAGGED)
	assert_same(look.acts.drag.puller, mate)
	for i: int in 40:
		look.step(STEP_S)
	assert_same(look.acts.drag.puller, mate, "they stand a moment, still holding on")
	assert_eq(look.acts.drag.tug, Vector2.ZERO, "and nothing comes on")
	# A captive who is down is the soldier's to drag, whoever stands that way.
	hurt.drag_handle.dragger = null
	hurt.captive = true
	for i: int in 20:
		hurt.global_position.x += 0.5
		look.step(STEP_S)
	assert_null(look.acts.drag.puller, "no teammate has that rope")
	hurt.captive = false
	hurt.movement_state = MovementStep.Move.WALK
	look.step(STEP_S)
	assert_null(look.acts.drag.puller, "let go")
	NetManager.leave()


func test_a_soldier_who_leaves_with_a_captive_keeps_the_rope() -> void:
	NetManager.start_solo()
	var session := _session()
	var caught := session.body(1)
	caught.global_position = Vector2(100.0, 100.0)
	caught.captive = true
	caught.movement_state = MovementStep.Move.DRAGGED
	var soldiers: Array[Creature] = []
	for i: int in 2:
		var soldier := Creature.make(GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData)
		session.add_child(soldier)
		soldier.set_physics_process(false)
		soldier.position = Vector2(112.0, 100.0 + 8.0 * i)
		soldiers.append(soldier)
	var looks: Array[SquadLook] = []
	for soldier: Creature in soldiers:
		looks.append(soldier.get_node(^"SquadLook") as SquadLook)
		looks[looks.size() - 1].set_process(false)
	soldiers[0].state_id = SearchCapture.State.ESCORT
	soldiers[1].state_id = SearchCapture.State.SEARCH
	for look: SquadLook in looks:
		look.step(STEP_S)
	assert_ne(looks[0].rope_to, Vector2.INF)
	# The squad calls it a day with the captive still on their feet.
	for index: int in 2:
		soldiers[index].state_id = SearchCapture.State.RETURN
		looks[index].step(STEP_S)
	assert_ne(looks[0].rope_to, Vector2.INF, "the one who led them still does")
	assert_eq(looks[1].rope_to, Vector2.INF, "and nobody else")
	caught.movement_state = MovementStep.Move.WALK
	looks[0].step(STEP_S)
	assert_eq(looks[0].rope_to, Vector2.INF, "in the boat, no rope")
	NetManager.leave()


func test_the_party_aboard_cheers_whoever_comes_back_and_nobody_the_sea_keeps() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	var spot: Vector2 = crossing.deck_center()
	for back: bool in [true, false]:
		var mate := AboardLife.new(&"papo", _frames())
		crossing._states[2] = Crossing.Rider.IN_WATER
		mate.step(STEP_S, crossing, 0, spot, true)
		assert_eq(mate.life.asked, BodyGesture.USE, "an arm out to them")
		crossing._states[2] = Crossing.Rider.ABOARD if back else Crossing.Rider.DEAD
		mate.step(STEP_S, crossing, 0, spot, true)
		assert_eq(mate.life.asked, BodyGesture.CHEER if back else &"", "back: %s" % back)


# --- the dominoes' table ---------------------------------------------------------------------------

func test_players_at_the_dominoes_sit_round_a_board_and_slap_tiles() -> void:
	NetManager.start_solo()
	var session := _session()
	session.call(&"_add_player", 2)
	var one := session.body(1)
	var other := session.body(2)
	_still(other)
	one.global_position = Vector2(100.0, 100.0)
	other.global_position = Vector2(140.0, 102.0)
	var table := DominoTable.furnish(session)
	assert_same(DominoTable.furnish(session), table, "one a session")
	table.set_process(false)
	watch_signals(table)
	table.step(0.3)
	assert_false(table.visible, "no table while nobody plays")
	assert_null(DominoTable.of(one))
	one.rest_state = PlayerBody.REST_TABLE
	other.rest_state = PlayerBody.REST_TABLE
	var most: int = 0
	var washed: bool = false
	for i: int in roundi(50.0 / STEP_S):
		table.step(STEP_S)
		most = maxi(most, table.laid)
		washed = washed or table.washing()
		assert_eq(table.seat_px(one), table.seat_px(one).round())
		if washed:
			break
	assert_same(DominoTable.of(one), table)
	assert_true(table.visible)
	assert_eq(table.global_position, Vector2(120.0, 101.0), "between them")
	assert_eq(table.facing_of(one), Vector2.RIGHT)
	assert_eq(table.facing_of(other), Vector2.LEFT, "face to face")
	assert_eq(most, DominoTable.LINE.size(), "tile after tile")
	assert_signal_emit_count(table, "slapped", DominoTable.LINE.size())
	assert_true(washed, "and then they wash them")
	var look := one.get_node(^"Look") as PlayerLook
	for i: int in 30:
		look.step(STEP_S)
		look.acts.place(look)
	assert_eq(look.sprite.animation, &"sit_side", "sitting at it")
	assert_lte(look.sprite.position.length(), DominoTable.DRAWN_OFF_PX + DominoTable.LEAN_PX + 1.0)
	assert_eq(one.global_position, Vector2(100.0, 100.0), "the body is where it was")
	one.rest_state = 0
	other.rest_state = 0
	for i: int in 60:
		table.step(STEP_S)
	assert_false(table.visible, "the game over, no table")
	NetManager.leave()


# --- the smugglers' trip ---------------------------------------------------------------------------

func test_the_smugglers_step_off_their_boat_and_leave_in_it() -> void:
	NetManager.start_solo()
	var session := _session()
	var terrain := GridTerrain.new()
	terrain.default_terrain = DataEnums.Terrain.DEEP
	for y: int in range(0, 20):
		for x: int in range(0, 12):
			terrain.set_cell(Vector2i(x, y), DataEnums.Terrain.BEACH)
	session.terrain = terrain
	var crew := (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate() as NpcBody
	crew.setup(GameState.content.get_entry(&"npcs", &"lancheros") as NpcData, null)
	crew.position = Vector2(10.5, 8.5) * TILE
	session.add_child(crew)
	crew.set_process(false)
	var built := IslandLayout.new()
	built.terrain = terrain
	var boat := LanchaLook.beside(crew, built)
	assert_eq(boat.side, 1, "the water is east")
	var trip := LanchaTrip.go(crew, true)
	assert_not_null(trip)
	trip.set_process(false)
	watch_signals(trip)
	assert_false(crew.sprite.visible, "the trip draws them until they are ashore")
	var seen: Array[float] = []
	for i: int in 200:
		if trip.is_queued_for_deletion():
			break
		seen.append(trip._boat.position.x)
		trip.step(STEP_S)
	assert_true(trip.is_queued_for_deletion(), "and is over in a moment")
	assert_lte(get_signal_emit_count(trip, "child_order_changed"), 2, "the near side is before them or behind them, not both by turns")
	assert_signal_emit_count(trip, "beached", 1)
	assert_gt(seen[0], 40.0, "from the sea")
	assert_eq(seen[seen.size() - 1], 0.0, "up on the sand")
	assert_true(crew.sprite.visible)
	assert_true(boat.visible, "their own figure and boat again")
	var away := LanchaTrip.go(crew, false)
	assert_not_null(away)
	away.set_process(false)
	watch_signals(away)
	session.remove_child(crew)
	crew.free()
	for i: int in 300:
		if away.is_queued_for_deletion():
			break
		away.step(STEP_S)
	assert_true(away.is_queued_for_deletion(), "gone with the crew's own body gone")
	assert_signal_emit_count(away, "shoved_off", 1)
	NetManager.leave()


# --- throws and what the session tells --------------------------------------------------------------

func _beast(at: Vector2, parent: Node) -> Creature:
	var creature := Creature.make(GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData)
	parent.add_child(creature)
	creature.set_physics_process(false)
	creature.global_position = at
	return creature


func test_a_stone_goes_where_it_hit_and_is_put_right_on_its_way() -> void:
	var session := _session()
	var thrower := (load(CompanionBody.SCENE_PATH) as PackedScene).instantiate() as CompanionBody
	thrower.npc_id = &"yusnavy"
	thrower.data = GameState.content.get_entry(&"npcs", &"yusnavy") as NpcData
	session.add_child(thrower)
	var from := Vector2(400.0, 400.0)
	thrower.global_position = from
	assert_almost_eq(absf(ThrowLook.struck_at(thrower, from).x - from.x), ThrowLook.LOST_PX, 0.01, "nobody there: to the side")
	var calm := _beast(from + Vector2(20.0, 0.0), session)
	var angry := _beast(from + Vector2(0.0, 50.0), session)
	angry.windup = 1.0
	assert_eq(ThrowLook.struck_at(thrower, from).y, angry.global_position.y - 4.0, "the one on to somebody, not the nearest")
	var stone := ThrowLook.make(thrower, CompanionLook.STONE, from)
	stone.set_process(false)
	stone.step(STEP_S)
	# What a joined copy sees: the hit comes after the call, and on another one.
	calm.hit_serial += 1
	stone.step(STEP_S)
	assert_eq(stone._to, calm.global_position + Vector2(0.0, -4.0), "to the one that was hit")
	calm.free()
	stone.step(STEP_S)
	assert_true(is_instance_valid(stone), "one that is gone keeps the stone's way")
	NetManager.leave()


func test_solo_a_look_that_is_gone_is_called_no_more() -> void:
	var session := _session()
	var body := session.body(1)
	var look := body.get_node(^"Look") as PlayerLook
	var told: Array[Signal] = [session.quick_chat_shown, session.item_tossed, SinGasolina.of(session).set_ashore, Suertes.of(session).told, Suertes.of(session).hands_shown, Suertes.of(session).ended]
	var count := func() -> Array: return told.map(func(one: Signal) -> int: return one.get_connections().size())
	look.step(STEP_S)
	var heard: Array = count.call()
	look.step(STEP_S)
	assert_eq(count.call(), heard, "it listens once")
	body.remove_child(look)
	assert_eq(count.call(), heard.map(func(one: int) -> int: return one - 1), "and no more once it is gone")
	body.add_child(look)
	look.step(STEP_S)
	assert_eq(count.call(), heard, "one that comes back listens again")
	NetManager.leave()
