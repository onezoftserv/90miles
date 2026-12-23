extends GutTest
## animo-tiers with exactly 1 player, offline, through a real session and body: the beach mushroom
## and the second swig of rum start visions through the host's use path; the lone player's own HUD
## shows the tier's word and veil; los aparecidos show for them, are dispelled by walking up, go when
## Ánimo recovers by a fire, and never change the body or its meters; and there is no teammate mark.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const HALLUCINATING := DataEnums.Status.HALLUCINATING
const STEP_S: float = 0.25
const RUN_SEED: int = 4242

var session: CoopSession
var me: PlayerBody
var rest: MeterContext
var view: AparecidosView
var now_s: float = 0.0
var _roll: Callable


func before_each() -> void:
	NetManager.start_solo()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.world_state["run_seed"] = RUN_SEED
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	rest = MeterContext.new()
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	view = AparecidosView.new()
	add_child_autofree(view)
	view.bind(session, CoopSession.HOST_ID)
	view.clock = func() -> float: return now_s
	view.set_process(false)
	now_s = 0.0
	_roll = EffectApplier.roll


func after_each() -> void:
	EffectApplier.roll = _roll
	NetManager.leave()


func _use(item_id: StringName, use_index: int = 0) -> bool:
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			return session.use_for(CoopSession.HOST_ID, i, use_index, 0)
	return false


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		me.meters.tick(STEP_S, rest)


# The first slot from `from` whose phantom is of `kind`.
func _slot_of(kind: Aparecidos.Kind, from: int = 0) -> Aparecidos.Phantom:
	for slot: int in range(from, from + 400):
		var phantom := Aparecidos.in_slot(RUN_SEED, CoopSession.HOST_ID, slot, view.tuning)
		if phantom != null and phantom.kind == kind:
			return phantom
	return null


# Steps the view through `seconds` of its clock.
func _watch(seconds: float) -> void:
	for i: int in roundi(seconds / 0.1):
		now_s += 0.1
		view.step(0.1)


func test_solo_is_one_offline_player() -> void:
	assert_eq(session.peer_ids(), [CoopSession.HOST_ID] as Array[int])
	assert_true(view.tells().is_empty(), "nobody else to mark")


func test_solo_the_mushroom_brings_visions_when_the_dice_say_so() -> void:
	me.meters.hunger = 50.0
	me.inventory.add(&"hongo_playa", 2)
	# Re-pinned 2026-12-12 (todo-aparece): eating the mushroom is its second use; its first makes the
	# sleepy bait from a raw fish in the bag.
	EffectApplier.roll = func() -> float: return 0.9
	assert_true(_use(&"hongo_playa", 1))
	assert_false(me.meters.hallucinating, "0.9 is over the 40 %")
	EffectApplier.roll = func() -> float: return 0.1
	assert_true(_use(&"hongo_playa", 1))
	assert_true(me.meters.hallucinating, "at morale 100")
	assert_true(me.meters.has_status(HALLUCINATING))
	_run(119.75)
	assert_true(me.meters.hallucinating, "the mushroom's own 120 s")
	_run(0.25)
	assert_false(me.meters.hallucinating)


func test_solo_the_second_swig_of_rum_brings_visions() -> void:
	me.meters.thirst = 50.0
	me.meters.morale = 60.0
	me.inventory.add(&"rum", 1)
	assert_true(_use(&"rum"))
	assert_false(me.meters.hallucinating, "one swig is only a swig")
	_run(10.0)
	assert_true(_use(&"rum"))
	assert_true(me.meters.hallucinating, "two inside two minutes")
	_run(60.0)
	assert_false(me.meters.hallucinating, "60 s")


func test_solo_two_swigs_far_apart_bring_none() -> void:
	me.meters.thirst = 50.0
	me.meters.morale = 40.0
	me.inventory.add(&"rum", 1)
	assert_true(_use(&"rum"))
	_run(121.0)
	me.meters.thirst = 50.0
	assert_true(_use(&"rum"))
	assert_false(me.meters.hallucinating)


func test_solo_hud_names_the_tier_and_veils_the_screen() -> void:
	var hud := HUD_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.set_process(false)
	hud.bind(me.meters)
	var veil := hud.animo_veil()
	assert_eq(veil.mark_text(), "")
	assert_eq(veil.desaturation(), 0.0)
	me.meters.morale = 40.0
	hud.step(0.1)
	assert_eq(veil.mark_text(), "Bajón")
	var row := hud.bar_for(DataEnums.Meter.MORALE)
	# en-la-mala: the row keeps its name; the mark is said on the notice row (RunHud).
	assert_eq(row.label.text, "Ánimo", "the Ánimo row keeps its name")
	assert_true(row.visible)
	assert_between(veil.desaturation(), 0.01, 0.1, "the colour goes slowly, never in one frame")
	hud.step(10.0)
	assert_almost_eq(veil.desaturation(), 0.35, 0.001)
	me.meters.morale = 10.0
	_run(STEP_S)
	hud.step(10.0)
	assert_eq(veil.mark_text(), "Hundío")
	assert_almost_eq(veil.desaturation(), 0.7, 0.001)
	assert_almost_eq(veil.vignette(), 0.4, 0.001)
	me.meters.morale = 100.0
	_run(STEP_S)
	hud.step(10.0)
	assert_eq(veil.mark_text(), "")
	assert_eq(row.label.text, "Ánimo")
	assert_false(veil.visible, "clear again")
	hud.step(MeterTrend.WINDOW_S + 1.0)
	# Changed 2026-12-23 (por-que-se-mueve): the row leaves a moment after it has nothing left to show.
	hud.step(MetersHud.MORALE_LINGER_S)
	hud.step(0.1)
	assert_false(row.visible, "at rest the row hides, as before")
	var rows: int = hud.shown_bars().size()
	me.meters.force_vision()
	hud.step(0.1)
	assert_true(row.visible, "forced visions bring the row back")
	assert_eq(veil.mark_text(), "Visiones", "and name themselves at full Ánimo")
	assert_eq(row.label.text, "Ánimo", "on the notice row, not in the row's name")
	assert_eq(hud.shown_bars().size(), rows + 1, "the Ánimo row itself, no new row")
	# lo-dicho-dicho: another language gives the mark another word, and that is no news.
	watch_signals(veil)
	veil.locale = "en"
	hud.step(0.1)
	assert_eq(veil.mark_text(), "Visions")
	assert_signal_not_emitted(veil, "mark_changed")
	me.meters.morale = 10.0
	_run(STEP_S)
	hud.step(0.1)
	assert_eq(veil.mark_text(), "Sunk")
	assert_signal_emitted(veil, "mark_changed", "another mark is")


func test_solo_nothing_shows_while_steady() -> void:
	_watch(80.0)
	assert_null(view.shown())
	assert_false(view.seeing())


func test_solo_a_figure_stands_at_the_edge_then_its_time_is_up() -> void:
	me.meters.morale = 10.0
	_run(STEP_S)
	var figure := _slot_of(Aparecidos.Kind.WORLD)
	assert_not_null(figure)
	now_s = figure.start_s
	_watch(0.1)
	assert_not_null(view.shown())
	assert_eq(view.shown().slot, figure.slot)
	assert_eq(view.anchor(), me.global_position + figure.offset)
	assert_between(view.alpha(), 0.01, 0.5, "it fades in")
	_watch(1.0)
	assert_eq(view.alpha(), 1.0)
	now_s = figure.end_s
	_watch(1.0)
	assert_true(view.shown() == null or view.shown().slot != figure.slot, "gone when its time is up")


func test_solo_walking_up_to_a_figure_dispels_it() -> void:
	me.meters.morale = 10.0
	_run(STEP_S)
	var figure := _slot_of(Aparecidos.Kind.WORLD)
	now_s = figure.start_s
	_watch(1.0)
	assert_eq(view.alpha(), 1.0)
	var morale: float = me.meters.morale
	me.global_position = view.anchor() - Vector2(view.tuning.dispel_px - 1.0, 0.0)
	_watch(0.3)
	assert_eq(view.dispelled_count(), 1)
	assert_lt(view.alpha(), 1.0, "fading out")
	_watch(1.0)
	assert_null(view.shown(), "gone before its time, and it does not come back in its slot")
	assert_eq(me.meters.morale, morale, "the host never hears of it: no meter moved")


func test_solo_a_fire_brings_animo_back_and_the_figure_goes() -> void:
	me.meters.morale = 15.0
	_run(STEP_S)
	var figure := _slot_of(Aparecidos.Kind.WORLD)
	now_s = figure.start_s
	_watch(1.0)
	assert_not_null(view.shown())
	me.meters.morale_event(SurvivalMeters.MoraleEvent.FIRE_LIT)
	assert_true(me.meters.hallucinating, "20 is still inside the band")
	me.meters.morale_event(SurvivalMeters.MoraleEvent.FIRE_LIT)
	assert_false(me.meters.hallucinating, "25: out")
	_watch(1.0)
	assert_null(view.shown())


func test_solo_false_marks_flicker_on_the_hud() -> void:
	me.meters.force_vision()
	var arrow := _slot_of(Aparecidos.Kind.FALSE_ARROW)
	now_s = arrow.start_s
	_watch(0.1)
	assert_eq(view.shown().kind, Aparecidos.Kind.FALSE_ARROW)
	assert_eq(view.arrow_rect().size, SiteArrow.ARROW_SIZE)
	assert_true(SiteArrow.FRAME.encloses(view.arrow_rect()), "where the real arrow would sit")
	me.meters.set_status(HALLUCINATING, false)
	_run(STEP_S)
	_watch(0.1)
	assert_null(view.shown(), "a false mark is gone the frame the visions end")
	me.meters.force_vision()
	var chip := _slot_of(Aparecidos.Kind.FALSE_PATROL, arrow.slot + 1)
	now_s = chip.start_s
	_watch(0.1)
	assert_eq(view.shown().kind, Aparecidos.Kind.FALSE_PATROL)
	assert_eq(view.chip_rect().size, PatrolHorizon.CHIP_SIZE)
	assert_true(Rect2(0.0, 0.0, PatrolHorizon.BAND_WIDTH, PatrolHorizon.BAND_HEIGHT).encloses(view.chip_rect()), "on the horizon band")
	var clock := Rect2(view.chip_rect().position - Vector2(20.0, 0.0), Vector2(60.0, 24.0))
	view.avoid = func() -> Array[Rect2]: return [clock] as Array[Rect2]
	assert_false(view.chip_rect().grow(PatrolHorizon.FRAME_PX).intersects(clock), "clear of the windows, as a true one")


func test_solo_phantoms_never_touch_the_body_or_the_run() -> void:
	me.meters.force_vision()
	var before: Array = [me.global_position, me.meters.health, me.meters.energy, me.meters.thirst, me.meters.status_flags, session.get_child_count()]
	_watch(120.0)
	var after: Array = [me.global_position, me.meters.health, me.meters.energy, me.meters.thirst, me.meters.status_flags, session.get_child_count()]
	assert_eq(after, before, "the view only draws")


func test_solo_a_screen_over_the_run_hides_them() -> void:
	me.meters.force_vision()
	var figure := _slot_of(Aparecidos.Kind.WORLD)
	view.screen_shown = true
	now_s = figure.start_s
	_watch(1.0)
	assert_null(view.shown())


func test_solo_the_dead_and_the_downed_see_nothing() -> void:
	me.meters.morale = 10.0
	_run(STEP_S)
	assert_true(view.seeing())
	me.meters.dead = true
	assert_false(view.seeing())


# lo-chiquito: the figure is a person of the crowd, never one with a name, and it is a node of the HUD.
func test_solo_the_figure_is_a_person_nobody_knows() -> void:
	me.meters.morale = 10.0
	_run(STEP_S)
	var figure := _slot_of(Aparecidos.Kind.WORLD)
	now_s = figure.start_s
	_watch(1.0)
	assert_true(view.figure.visible)
	assert_eq(view.figure.texture, view.figure_of(figure.slot))
	assert_lt(view.figure.z_index, 0, "it stands in the world: every window of the HUD lies over it")
	var feet: Vector2 = view.figure.position + Vector2(16.0, AparecidosView.WATER_ROW if view.on_water() else AparecidosView.FEET_ROW)
	assert_eq(feet, view._hud_point(me, view.anchor()), "it stands at its anchor")
	now_s = figure.end_s
	_watch(1.0)
	if view.shown() == null:
		assert_false(view.figure.visible, "and goes with it")
	assert_gt(view.tuning.figure_looks.size(), 1)
	for id: StringName in view.tuning.figure_looks:
		assert_not_null(NpcLookData.frame_of(id), "%s is a look" % id)
		assert_false(GameState.content.has_entry(&"npcs", id), "%s is nobody with a name" % id)
	for tones: PackedColorArray in [view.tuning.figure_tones, view.tuning.water_tones]:
		assert_eq(tones.size(), AparecidosView.TONES.size())
