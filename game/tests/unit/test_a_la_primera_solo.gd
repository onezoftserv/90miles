extends GutTest
## a-la-primera with exactly 1 player, offline: the ordinary things of the first half hour answer the first
## press, and what the hands are doing is seen. One test for each fault found by playing it by hand.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/small_fire.tscn")
const STEP_S: float = 0.05
const AWAY: Vector2 = Vector2(4000.0, 4000.0)

var session: CoopSession
var body: PlayerBody
var hud: RunHud


func before_each() -> void:
	NetManager.start_solo()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.global_position = AWAY
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)


func after_each() -> void:
	Input.action_release(InventoryStrip.CARD_ACTION)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	NetManager.leave()


func _bench(at: Vector2) -> Workbench:
	var bench := Workbench.new()
	bench.name = "Bench"
	session.add_child(bench)
	bench.global_position = at
	return bench


func _raft(integrity: float) -> Raft:
	var raft := RAFT_SCENE.instantiate() as Raft
	session.add_child(raft)
	raft.global_position = AWAY + Vector2(0.0, 400.0)
	raft.max_integrity = 100.0
	raft.integrity = integrity
	return raft


func _strip_frames(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		hud.strip._process(STEP_S)


func _tap(action: StringName, seconds: float) -> void:
	Input.action_press(action)
	_strip_frames(seconds)
	Input.action_release(action)
	_strip_frames(STEP_S)


# --- the bench ---

func test_what_the_bench_makes_is_seen_and_walking_off_is_said() -> void:
	var bench := _bench(AWAY)
	var recipe := GameState.content.get_entry(&"recipes", &"rope_twist") as RecipeData
	for id: StringName in recipe.inputs:
		body.inventory.add(id, recipe.inputs[id])
	assert_true(body.crafter.start(recipe, bench))
	hud.craft_work.tick()
	assert_true(hud.craft_work.visible)
	assert_eq(hud.craft_work.making(), recipe)
	body.crafter.advance(body.crafter.recipe_time(recipe) / 2.0)
	hud.craft_work.tick()
	var halfway: float = hud.craft_work.share()
	assert_between(halfway, 0.4, 0.6, "half its time done, half the bar full")
	# Chosen again, it goes on where it was.
	assert_true(body.crafter.start(recipe, bench))
	hud.craft_work.tick()
	assert_almost_eq(hud.craft_work.share(), halfway, 0.01)
	# Walking off drops it, and says so.
	body.global_position = AWAY + Vector2(0.0, 80.0)
	body.crafter.advance(STEP_S)
	hud.craft_work.tick()
	assert_false(hud.craft_work.visible)
	assert_eq(hud.notice.shown_text(), "Te fuiste del banco: eso se empieza de nuevo.")


func test_a_finished_craft_says_nothing_of_leaving() -> void:
	var bench := _bench(AWAY)
	var recipe := GameState.content.get_entry(&"recipes", &"rope_twist") as RecipeData
	for id: StringName in recipe.inputs:
		body.inventory.add(id, recipe.inputs[id])
	body.crafter.start(recipe, bench)
	hud.craft_work.tick()
	body.meters.energy = SurvivalMeters.MAX_ENERGY
	body.crafter.advance(body.crafter.recipe_time(recipe) + 1.0)
	hud.craft_work.tick()
	assert_false(hud.craft_work.visible)
	assert_eq(body.inventory.count_id(recipe.output_item_id), recipe.output_count)
	assert_ne(hud.notice.shown_text(), "Te fuiste del banco: eso se empieza de nuevo.")


func test_the_bench_answers_along_its_width_and_a_sign_beside_it_yields() -> void:
	var bench := _bench(AWAY)
	var end: Vector2 = AWAY + Vector2(Workbench.HALF_WIDTH_PX + PlayerBody.HOLD_REACH_PX - 1.0, 0.0)
	assert_true(bench.in_reach(end), "a step from its end")
	assert_false(bench.in_reach(end + Vector2(2.0, 0.0)))
	assert_eq(bench.in_reach(end), Workbench.reaches(bench.global_position, end))
	var board := IslandSign.new()
	session.add_child(board)
	board.global_position = AWAY + Vector2(0.0, 32.0)
	# Halfway between the two, a little nearer the sign.
	var nearby: Array[Interactable] = [bench.interactable, board]
	assert_eq(InteractionPicker.pick(AWAY + Vector2(0.0, 18.0), nearby, body), bench.interactable)
	assert_eq(InteractionPicker.pick(AWAY + Vector2(0.0, 30.0), nearby, body), board, "at its foot it is read")


func test_a_site_is_never_laid_behind_the_bench() -> void:
	var fire := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var bench_cell := Vector2i(10, 10)
	var none: Array[Vector2] = []
	var terrain := TerrainQuery.new()
	for cell: Vector2i in [Vector2i(10, 9), Vector2i(9, 10), Vector2i(11, 9), Vector2i(10, 11)]:
		var laid: Array[Vector2i] = SitePlacer.free_cell(IslandLayout.cell_center(cell), bench_cell, fire, terrain, none)
		assert_eq(laid.size(), 1)
		assert_false(SitePlacer.hidden_by(bench_cell, laid[0]), "from %s it goes to %s" % [cell, laid[0]])


# --- the bag ---

func test_a_tap_that_puts_nothing_down_says_to_hold() -> void:
	body.inventory.add(&"coco", 1)
	_strip_frames(STEP_S)
	_tap(InventoryStrip.GIVE_ACTION, 0.1)
	assert_eq(body.inventory.count_id(&"coco"), 1)
	assert_string_contains(hud.notice.shown_text(), "apretá")


func test_a_thing_with_no_use_points_at_its_card() -> void:
	body.inventory.add(&"driftwood", 1)
	_strip_frames(STEP_S)
	assert_eq(hud.strip.refusal_line(ItemUser.Reason.NO_USE, 0, 0, null), "Eso no se usa así: mira su ficha, [V].")


# --- the hands ---

func test_every_timed_hold_fills_a_ring() -> void:
	var prompt: InteractPrompt = hud.prompt
	var work: HandWork = body.crafter.hand_work
	body.inventory.add(&"net_tangled", 1)
	body.held_slot = 0
	assert_eq(work.verb_for(body), HandWork.Verb.UNTANGLE)
	assert_eq(work.hold_time_s, 0.0, "the point itself has no time; what is in the hand sets it")
	assert_true(prompt._has_ring(work))
	body.inventory.from_net([])
	assert_false(prompt._has_ring(work), "nothing in hand, nothing to fill")


func test_a_fire_at_the_players_feet_is_drawn_over_them() -> void:
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.global_position = AWAY
	fire.lit = true
	var look := fire.get_node(^"Look") as StructureLook
	body.global_position = AWAY + Vector2(2.0, 4.0)
	look.step()
	assert_true(DrawOrder.drawn_after(look, body))
	body.global_position = AWAY + Vector2(2.0, 14.0)
	look.step()
	assert_true(DrawOrder.drawn_after(body, look), "in front of it, they cover it as they should")


# --- the raft ---

func test_a_whole_raft_is_not_offered_for_mending() -> void:
	var raft := _raft(100.0)
	assert_eq(InteractPrompt.head_text(raft.work_point, body, "E", hud.prompt.text, "es"), "[E] Ponerle algo a la balsa")
	raft.integrity = 40.0
	assert_eq(InteractPrompt.head_text(raft.work_point, body, "E", hud.prompt.text, "es"), "[E] Arreglar la balsa")


## lo-dicho-dicho: one with a name keeps the "a": it read "Ponerle algo La Ya Casi".
func test_a_whole_raft_with_a_name_reads_as_a_sentence() -> void:
	var called: String = ""
	for ware: RaftWare in LaBalsa.wares().names:
		session.run_record.set_flag(StringName(LaBalsa.NAMED_FLAG % ware.id))
		called = LaBalsa.name_in(session.run_record)
		if not called.is_empty():
			break
	assert_false(called.is_empty())
	var raft := _raft(100.0)
	assert_eq(InteractPrompt.head_text(raft.work_point, body, "E", hud.prompt.text, "es"), "[E] Ponerle algo a %s" % called)
	assert_eq(InteractPrompt.head_text(raft.work_point, body, "E", hud.prompt.text, "en"), "[E] Fit something to %s" % called)
	raft.integrity = 40.0
	assert_eq(InteractPrompt.head_text(raft.work_point, body, "E", hud.prompt.text, "es"), "[E] Arreglar %s" % called)


func test_the_rafts_list_opens_on_something_it_can_take() -> void:
	var raft := _raft(100.0)
	body.global_position = raft.work_point.global_position
	hud.craft_list.open_raft(raft)
	var first: RecipeData = hud.craft_list._recipes[hud.craft_list.highlighted]
	assert_eq(raft.refusal(first), &"")
	hud.craft_list.close()
	raft.fittings.append(first.id)
	hud.craft_list.open_raft(raft)
	assert_ne(hud.craft_list._recipes[hud.craft_list.highlighted], first, "not on what it already has")
	assert_eq(raft.refusal(hud.craft_list._recipes[hud.craft_list.highlighted]), &"")


# --- the menus ---

func test_a_press_on_the_volume_bar_picks_the_level() -> void:
	var bar := LevelBar.new()
	add_child_autofree(bar)
	bar.level = 8
	watch_signals(bar)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(LevelBar.GAP + (LevelBar.CELL.x + LevelBar.GAP) * 2.5, 4.0)
	bar._gui_input(press)
	assert_signal_emitted_with_parameters(bar, "picked", [3])
	assert_eq(bar.level_at(0.0), 0)
	assert_eq(bar.level_at(1000.0), bar.most)
