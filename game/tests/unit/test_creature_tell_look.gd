extends GutTest
## creature-tells "Drawn windups" and the give-up tell as every peer draws them (CreatureTell), from
## the synced `windup` and `state_id` alone. The rig has no session: exactly the offline case.

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)


func after_each() -> void:
	NetManager.leave()


func _tell(creature: Creature) -> CreatureTell:
	return creature.get_node(^"Tell") as CreatureTell


func _state(creature: Creature, state: StringName) -> void:
	creature.state_id = creature.brain.names().find(state)


func test_every_creature_has_a_tell_that_is_drawing_only() -> void:
	var crab := rig.creature(&"land_crab", Vector2i(3, 10))
	var tell := _tell(crab)
	assert_not_null(tell)
	assert_true(tell.is_in_group(&"art_view"))
	tell.step(0.1)
	assert_eq(tell.windup_shown, 0.0)
	assert_false(tell.giving_up)
	assert_eq(tell.dots(), 0)


func test_a_land_creatures_windup_is_drawn_as_claws_from_the_synced_number() -> void:
	var crab := rig.creature(&"raid_crab", Vector2i(3, 10))
	var tell := _tell(crab)
	var at: Vector2 = crab.position
	crab.windup = 0.5
	tell.step(0.1)
	assert_eq(tell.windup_shown, 0.5)
	assert_false(tell.fin, "a crab raises claws")
	assert_false(tell.blinking(), "not yet in the last part")
	crab.windup = 0.9
	var blinked: bool = false
	for frame: int in 8:
		tell.step(0.04)
		blinked = blinked or tell.blinking()
	assert_true(blinked, "it blinks just before the bite")
	crab.windup = 0.0
	tell.step(0.1)
	assert_eq(tell.windup_shown, 0.0)
	assert_eq((crab.get_node(^"Look") as CreatureLook).sprite.modulate, Color.WHITE, "the sprite is itself again")
	assert_eq(crab.position, at, "drawing never moves the creature")
	assert_eq(crab.windup, 0.0)


func test_a_sharks_windup_is_a_fin_that_rises_and_dips() -> void:
	var shark := rig.creature(&"reef_shark", Vector2i(20, 10))
	var tell := _tell(shark)
	var heights: Array[float] = []
	for value: float in [0.2, 0.5, 0.7, 1.0]:
		shark.windup = value
		tell.step(0.1)
		heights.append(tell.fin_height())
	assert_true(tell.fin)
	assert_lt(heights[0], heights[1])
	assert_lt(heights[1], heights[2], "it rises")
	assert_lt(heights[3], heights[2], "and dips as it lunges")


func test_the_give_up_tell_shows_three_dots_in_turn_and_sounds_once() -> void:
	var crab := rig.creature(&"land_crab", Vector2i(3, 10))
	var tell := _tell(crab)
	watch_signals(AudioManager)
	assert_eq(crab.data.give_up_s, 1.0)
	_state(crab, &"GIVE_UP")
	tell.step(0.05)
	assert_true(tell.giving_up)
	assert_eq(tell.dots(), 1)
	tell.step(0.4)
	assert_eq(tell.dots(), 2)
	tell.step(0.4)
	assert_eq(tell.dots(), 3)
	assert_eq(tell.give_ups, 1)
	assert_eq(tell.sounds_played, 1, "once for the whole tell")
	assert_signal_emitted_with_parameters(AudioManager, "sfx_played", [crab.data.give_up_sound_id])
	assert_ne((crab.get_node(^"Look") as CreatureLook).sprite.modulate, Color.WHITE, "it pales while it gives up")
	_state(crab, &"HOME")
	tell.step(0.1)
	assert_false(tell.giving_up)
	assert_eq(tell.dots(), 0)


func test_a_creature_with_no_give_up_sound_tells_in_silence() -> void:
	var shark := rig.creature(&"reef_shark", Vector2i(20, 10))
	var tell := _tell(shark)
	_state(shark, &"GIVE_UP")
	tell.step(0.1)
	assert_true(tell.giving_up)
	assert_eq(tell.sounds_played, 0)


func test_the_give_up_sound_is_a_one_shot_the_sound_bank_has() -> void:
	for id: StringName in [&"land_crab", &"raid_crab", &"reef_shark"]:
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if data.give_up_sound_id.is_empty():
			continue
		var sound: SoundData = AudioManager.bank.entry(data.give_up_sound_id)
		assert_not_null(sound, "%s gives up with a sound the bank lists" % id)
		assert_false(sound.loop)


func test_solo_the_hosts_own_windup_and_give_up_reach_the_drawing() -> void:
	rig.world.phase = DataEnums.DayPhase.NIGHT
	var body := rig.player(Vector2i(4, 15))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	var tell := _tell(crab)
	var drawn: float = 0.0
	for step: int in 9:
		rig.run(CreatureRig.STEP_S)
		tell.step(CreatureRig.STEP_S)
		drawn = maxf(drawn, tell.windup_shown)
	assert_gt(drawn, 0.7, "the claws were up")
	assert_eq(body.meters.health, 100.0, "before the pinch landed")
	rig.run(0.2)
	assert_eq(body.meters.health, 95.0)
	body.global_position = CreatureRig.center(Vector2i(6, 15))
	rig.run(0.2)
	tell.step(0.1)
	assert_true(tell.giving_up, "the player reached the water: it tells that it gives up")


func test_solo_the_crossings_fin_rises_in_the_last_second_before_its_pass() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(20.0, CrossingBeat.Kind.SHARK_PASS)])
	var shark: Creature = null
	var seen: Dictionary[int, float] = {}
	for step: int in 199:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		if shark == null:
			for child: Node in (crossing.get_parent() as CoopSession).entities.get_children():
				shark = child as Creature
		if shark != null:
			seen[step] = shark.windup
	assert_not_null(shark, "the warned shark circles its fin spot")
	assert_eq(shark.data.windup_s, 1.0)
	assert_eq(seen[180], 0.0, "1.9 s before the pass: nothing yet")
	assert_almost_eq(seen[193], 0.4, 0.06, "0.6 s before: the fin is on its way up")
	assert_gt(seen[198], 0.85)
	assert_true(crossing.integrity.intact())
	var tell := shark.get_node(^"Tell") as CreatureTell
	tell.step(0.1)
	assert_true(tell.fin)
	assert_gt(tell.windup_shown, 0.85, "drawn from the host's own clock")
	CrossingRig.run(crossing, 0.3)
	assert_eq(shark.windup, 0.0, "down with the strike")


# lo-esquivaste: at 1 the strike is on its way, though its harm may wait for a friend's line.
func test_a_full_windup_is_drawn_as_the_strike() -> void:
	var crab := rig.creature(&"raid_crab", Vector2i(3, 10))
	var tell := _tell(crab)
	crab.windup = 0.95
	tell.step(0.1)
	assert_gt(tell.windup_shown, 0.9)
	crab.windup = 1.0
	tell.step(0.1)
	assert_eq(tell.windup_shown, 0.0, "the claws have come down")
	assert_eq(crab.windup, 1.0, "read, never written")


# One that runs in to bite has let go of nothing until it runs.
func test_a_dog_that_waits_to_spring_stays_at_the_end_of_its_warning() -> void:
	var crab := rig.creature(&"raid_crab", Vector2i(3, 10))
	var entry := CreatureArtEntry.new()
	crab.windup = 1.0
	assert_eq(CreatureTell.shown_of(crab, entry), 0.0)
	entry.bite_states = PackedStringArray(["back"])
	assert_eq(CreatureTell.shown_of(crab, entry), 1.0)
	crab.windup = 0.4
	assert_eq(CreatureTell.shown_of(crab, entry), 0.4)
	crab.windup = 0.0
	assert_eq(CreatureTell.shown_of(crab, entry), 0.0)


# A bird that has watched the line long enough takes the fish when one bites: its warning lasts until then.
func test_a_bird_ready_to_take_the_fish_keeps_its_warning() -> void:
	for id: StringName in [&"pelican", &"rabihorcado"]:
		var bird := rig.creature(id, Vector2i(3, 10))
		var tell := _tell(bird)
		bird.state_id = bird.brain.names().find(&"WATCH")
		bird.windup = 1.0
		(bird.get_node(^"Look") as CreatureLook).step(0.1)
		tell.step(0.1)
		assert_eq(tell.windup_shown, 1.0, "%s" % id)
		assert_true(tell.marked, "%s: the red mark stays" % id)
