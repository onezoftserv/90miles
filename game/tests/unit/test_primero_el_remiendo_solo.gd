extends GutTest
## primero-el-remiendo with exactly 1 player, offline, on the coast cay with a beached raft (escape-routes "Raft
## work comes before the launch", "A choice in the raft's list brings its materials"; inventory-hud "What a press
## put in is said"; player-movement "A long thing answers along its length"): a raft that will not take another
## trip answers with its list from any side; a job the lone player can go on with comes before the launch, and
## one they can do nothing for does not; what they carry goes in as they choose the job; and every press on a
## build says what went in, or that nothing they carry fits. The body, the prompt and the list are stepped by
## hand from the real input state.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const STEP_S: float = 0.1
const TILE: float = 16.0
const NOTHING: String = "No traes na' de lo que falta."
const REFUSED: String = "La balsa no aguanta otro viaje: primero el remiendo."

var island: SandbarIsland
var session: CoopSession
var hud: RunHud
var body: PlayerBody
var raft: Raft
var heard: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Letra.size = Letra.Size.NORMAL
	_listen()
	AudioManager.sfx_played.connect(_on_sfx)


func after_each() -> void:
	_key(KEY_E, false)
	AudioManager.sfx_played.disconnect(_on_sfx)
	Letra.size = Letra.Size.NORMAL
	WeatherManager.stop()
	NetManager.leave()


# Hears from here on; a sound asked for again a moment later is heard again (the repeat guard goes by the clock).
func _listen() -> void:
	heard.clear()
	AudioManager.reset_guard()


func _on_sfx(id: StringName) -> void:
	heard.append(id)


# The coast cay with a raft beached at `integrity`, or (0) its building site.
func _ashore(integrity: float) -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = COAST_CAY
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.beach_raft(integrity)
	raft = session.get_node_or_null("Raft") as Raft
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)


func _frame() -> void:
	body.intent = body.player_input.build_intent()
	body.advance(STEP_S)
	body.crafter.advance(STEP_S)
	hud.prompt.tick(STEP_S)
	hud.craft_list._process(STEP_S)


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap(keycode: Key) -> void:
	_key(keycode, true)
	_frame()
	_key(keycode, false)
	_frame()


func _hold(seconds: float) -> void:
	_key(KEY_E, true)
	for i: int in roundi(seconds / STEP_S):
		_frame()
	_key(KEY_E, false)
	_frame()


# Where a hand touches the raft (or its site) as she is drawn: every spot of her picture that has something on it,
# eight pixels apart, and half a tile past its edges.
func _all_over(lying: Node2D) -> Array[Vector2]:
	var look := lying.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
	look.step()
	var picture: Image = look.sprite.sprite_frames.get_frame_texture(look.sprite.animation, 0).get_image()
	if picture.is_compressed():
		picture.decompress()
	var drawn: Rect2i = picture.get_used_rect().grow(8)
	var spots: Array[Vector2] = []
	for y: int in range(drawn.position.y, drawn.end.y + 1, 8):
		for x: int in range(drawn.position.x, drawn.end.x + 1, 8):
			var round_it: Rect2i = Rect2i(x - 8, y - 8, 17, 17).intersection(Rect2i(Vector2i.ZERO, picture.get_size()))
			if round_it.has_area() and not picture.get_region(round_it).is_invisible():
				spots.append(lying.global_position + look.sprite.offset + Vector2(x, y))
	assert_gt(spots.size(), 70, "a raft six tiles long and three deep")
	return spots


# The raft's own points: what of hers has the button there, whatever else of the island stands about.
func _hers_at(at: Vector2, by: PlayerBody = body) -> Interactable:
	var hers: Array[Interactable] = [raft.interactable, raft.work_point]
	if raft.job != null:
		hers.append(raft.job.interactable)
	return InteractionPicker.pick(at, hers, by)


func _row(row_name: String) -> int:
	for index: int in hud.craft_list.recipe_count():
		if hud.craft_list._recipes[index].get_display_name("es") == row_name:
			return index
	return -1


func _left() -> bool:
	return (session.get_node("Routes") as IslandRoutes).has_left(CoopSession.HOST_ID)


func test_solo_a_raft_too_loose_answers_with_her_list_from_any_side() -> void:
	_ashore(10.0)
	for at: Vector2 in _all_over(raft):
		assert_same(_hers_at(at), raft.work_point, "at %s" % (at - raft.global_position))
	# At her cell, where the launch answered and did nothing.
	body.global_position = raft.global_position
	_frame()
	assert_same(hud.prompt.target, raft.work_point)
	assert_eq(hud.prompt.lines().slice(0, 2), PackedStringArray(["[E] Arreglar la balsa", "Balsa 10/100"]))
	assert_eq(" ".join(hud.prompt.lines().slice(2)), REFUSED, "and the reason stays readable")
	_tap(KEY_E)
	assert_true(hud.craft_list.is_open(), "her list")
	_frame()
	assert_true(hud.craft_list.is_open(), "which stays open there")
	assert_false(_left())


# The run `run_seed` on its island `index`, as a run deals it.
func _dealt(rig: PeopleRig, run_seed: int, index: int) -> GameShell:
	rig.before()
	ChainVariants.unpin_all()
	SetPieceSites.unpin_all()
	NpcPlacement.unpin_all()
	var shell: GameShell = rig.shell(run_seed)
	await rig.go_to(shell, index)
	WeatherManager.stop()
	session = shell.session
	return shell


# The coast cay's raft leans west on her own row. This reef's leans east and lies two rows south of her cell.
func test_solo_the_same_on_a_raft_that_leans_east_and_lies_lower() -> void:
	var rig := PeopleRig.new(self, "test_primero_el_remiendo_solo")
	var shell: GameShell = await _dealt(rig, 15, 3)
	var built: IslandLayout = shell.travel.island.built
	var way: int = StructureArt.land_side(built.terrain, built.raft_site)
	assert_eq([way, StructureArt.land_drop(built.terrain, built.raft_site, way)], [1, 2.0 * TILE])
	var lone: PlayerBody = session.body(1)
	var site := session.get_node_or_null(NodePath(Objective.RAFT_SITE_NAME)) as BuildSite
	assert_not_null(site)
	for at: Vector2 in _all_over(site):
		assert_same(InteractionPicker.pick(at, [site.interactable] as Array[Interactable], lone), site.interactable, "her site at %s" % (at - site.global_position))
	shell.travel.island.beach_raft(10.0)
	raft = session.get_node_or_null("Raft") as Raft
	for at: Vector2 in _all_over(raft):
		assert_same(_hers_at(at, lone), raft.work_point, "at %s" % (at - raft.global_position))
	rig.after()


# A page of the manual and its stand wait behind every other thing: under the raft nobody could take one.
func test_solo_no_page_of_the_manual_lies_where_the_raft_answers() -> void:
	var rig := PeopleRig.new(self, "test_primero_el_remiendo_solo")
	for run_seed: int in [8, 16]:
		var shell: GameShell = await _dealt(rig, run_seed, 2)
		var built: IslandLayout = shell.travel.island.built
		var hers: Array[Vector2i] = RaftBed.under(built.terrain, built.raft_site)
		var drawn: Array[Vector2i] = ManualPuzzle.spots(built, ManualTuning.standard(), ManualPuzzle.layout_seed(shell.travel.island.layout, 2))
		assert_true(drawn.any(func(cell: Vector2i) -> bool: return hers.has(cell)), "seed %d draws one under her" % run_seed)
		var site := session.get_node(NodePath(Objective.RAFT_SITE_NAME)) as BuildSite
		var manual := ManualPuzzle.of(session)
		var laid: Array[Interactable] = [manual.stand]
		laid.append_array(manual.pages)
		assert_eq(laid.size(), drawn.size())
		for thing: Interactable in laid:
			assert_same(InteractionPicker.pick(thing.global_position, [site.interactable, thing] as Array[Interactable], session.body(1)), thing, "seed %d: %s" % [run_seed, thing.name])
		remove_child(shell)
		shell.free()
		rig.after()


# A palm or a balsero nearer to her cell than her work point is did not take the launch's press, and does not take
# the press of the work that stands in for it either.
func test_solo_what_stands_beside_her_keeps_only_its_own_spot() -> void:
	_ashore(10.0)
	var beside := Interactable.new()
	add_child_autofree(beside)
	beside.global_position = raft.global_position - raft.work_point.position.normalized() * TILE * 0.75
	var near: Array[Interactable] = [beside, raft.interactable, raft.work_point]
	assert_same(InteractionPicker.pick(raft.global_position, near, body), raft.work_point, "at her cell")
	assert_same(InteractionPicker.pick(beside.global_position, near, body), beside, "at the other thing's")


func test_solo_the_list_stays_open_at_her_far_end() -> void:
	_ashore(10.0)
	body.global_position = raft.global_position + Raft.length_from(session.terrain, Vector2i((raft.position / TILE).floor())) + Vector2(0.0, -TILE)
	hud.craft_list.open_raft(raft)
	_frame()
	assert_true(hud.craft_list.is_open(), "within a hand of her drawing")
	body.global_position += Vector2(0.0, -6.0 * TILE)
	_frame()
	assert_false(hud.craft_list.is_open(), "and it closes when they walk off")


func test_solo_a_raft_that_can_go_launches_from_her_cell_as_before() -> void:
	_ashore(40.0)
	assert_same(_hers_at(raft.global_position), raft.interactable)
	assert_same(_hers_at(raft.work_point.global_position), raft.work_point)
	var far: Vector2 = Raft.length_from(session.terrain, Vector2i((raft.position / TILE).floor()))
	assert_same(_hers_at(raft.global_position + far + Vector2(0.0, -TILE)), raft.work_point, "her work along the rest of her")


func test_solo_choosing_the_mend_puts_in_what_they_carry() -> void:
	_ashore(40.0)
	body.inventory.add(&"driftwood", 2)
	body.inventory.add(&"rope", 6)
	body.global_position = raft.work_point.global_position
	_frame()
	_tap(KEY_E)
	assert_true(hud.craft_list.choose(_row("Remiendo")))
	assert_not_null(raft.job)
	assert_true(raft.job.inputs_complete(), "the wood and the rope went in with the choice")
	assert_eq([body.inventory.count_id(&"driftwood"), body.inventory.count_id(&"rope")], [1, 5], "and no more than it takes")
	assert_eq(hud.notice.shown_text(), "Pusiste: Madera de la costa x1, Soga x1")
	_frame()
	# The very next hold works it to the end.
	_hold(10.5)
	assert_eq(raft.integrity, 75.0)


func test_solo_choosing_with_nothing_lays_the_job_and_says_what_to_bring() -> void:
	_ashore(40.0)
	body.global_position = raft.work_point.global_position
	_frame()
	_tap(KEY_E)
	assert_true(hud.craft_list.row_dimmed(_row("Remiendo")), "dimmed, as at the bench")
	assert_true(hud.craft_list.choose(_row("Remiendo")), "and still a job to lay down")
	assert_eq(hud.notice.shown_text(), "", "nothing went in, nothing is said")
	_frame()
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Trabajar en Remiendo", "Falta: Madera de la costa x1", "Soga x1"]))


# There no launch takes a job off her, so one laid for nothing kept the mend out for good.
func test_solo_a_raft_too_loose_takes_nothing_but_the_mend_for_nothing() -> void:
	_ashore(10.0)
	var toldo := GameState.content.get_entry(&"recipes", &"raft_toldo") as RecipeData
	body.global_position = raft.global_position
	_frame()
	_tap(KEY_E)
	_listen()
	assert_true(hud.craft_list.row_dimmed(_row("Toldo")))
	assert_false(hud.craft_list.choose(_row("Toldo")), "as at the bench")
	assert_eq(hud.notice.shown_text(), "Te faltan materiales.")
	assert_has(heard, InventoryStrip.REFUSE_SOUND)
	assert_true(hud.craft_list.is_open())
	assert_false(raft.open_job_for(body, toldo), "and the host refuses it, whoever asks")
	assert_null(raft.job)
	# One they can fill goes in whole, is worked, and leaves her free for the mend.
	body.inventory.add(&"driftwood", 2)
	body.inventory.add(&"tarp", 1)
	_frame()
	assert_true(hud.craft_list.choose(_row("Toldo")))
	assert_true(raft.job.inputs_complete())
	_frame()
	_hold(15.5)
	assert_true(raft.fittings.has(&"raft_toldo"))
	assert_true(raft.wont_sail())
	_tap(KEY_E)
	assert_true(hud.craft_list.is_open(), "her list again")
	assert_true(hud.craft_list.choose(_row("Remiendo")), "the mend can always be laid")
	_frame()
	assert_eq(" ".join(hud.prompt.lines()), "[E] Trabajar en Remiendo %s Falta: Madera de la costa x1 Soga x1" % REFUSED, "and the reason stays on show")
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"rope", 1)
	_hold(10.5)
	assert_eq(raft.integrity, 45.0)
	assert_true(raft.refusal_for(body, GameState.content.get_entry(&"recipes", &"raft_clavazon") as RecipeData).is_empty(), "on one that sails a dimmed row can be laid")


# The storm key's hurricane may leave her under 30 with something laid on her.
func test_solo_a_storm_that_leaves_her_too_loose_takes_the_job_off() -> void:
	_ashore(40.0)
	body.global_position = raft.work_point.global_position
	body.inventory.add(&"driftwood", 2)
	assert_true(raft.open_job_for(body, GameState.content.get_entry(&"recipes", &"raft_toldo") as RecipeData))
	raft.storm_damage(5.0, 5.0)
	assert_not_null(raft.job, "at 35 she still sails with it")
	raft.storm_damage(20.0, 5.0)
	assert_null(raft.job)
	assert_eq(body.inventory.count_id(&"driftwood"), 2, "its wood back")
	assert_true(raft.open_job_for(body, GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData))
	raft.storm_damage(5.0, 5.0)
	assert_not_null(raft.job, "the mend stays")


func test_solo_the_job_they_can_go_on_with_comes_before_the_launch() -> void:
	_ashore(40.0)
	body.global_position = raft.work_point.global_position
	assert_true(raft.open_job_for(body, GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData))
	body.inventory.add(&"rope", 1)
	for at: Vector2 in _all_over(raft):
		assert_same(_hers_at(at), raft.job.interactable, "with its rope in the bag, at %s" % (at - raft.global_position))
	# The hold the how-to teaches, at the launch's own cell.
	body.global_position = raft.global_position
	_frame()
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Trabajar en Remiendo", "Falta: Madera de la costa x1", "Soga x1 (traes 1)"]))
	_hold(1.5)
	assert_false(_left(), "it no longer throws the mend away")
	assert_eq(body.inventory.count_id(&"rope"), 0, "it puts the rope in")
	body.inventory.add(&"driftwood", 1)
	_hold(3.0)
	assert_false(_left())
	assert_gt(raft.job.progress(), 0.0)
	for at: Vector2 in _all_over(raft):
		assert_same(_hers_at(at), raft.job.interactable, "and with all of it in, at %s" % (at - raft.global_position))
	_hold(10.0)
	assert_eq(raft.integrity, 75.0, "the mend is done from there")
	_frame()
	assert_same(hud.prompt.target, raft.interactable, "and the launch has its cell again")


func test_solo_a_job_they_can_do_nothing_for_leaves_the_launch() -> void:
	_ashore(40.0)
	body.global_position = raft.work_point.global_position
	body.inventory.add(&"driftwood", 1)
	assert_true(raft.open_job_for(body, GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData))
	assert_eq(body.inventory.count_id(&"driftwood"), 0)
	assert_false(raft.job.takes_from(body), "no rope in the bag")
	assert_same(_hers_at(raft.global_position), raft.interactable)
	body.global_position = raft.global_position
	_frame()
	_hold(1.2)
	assert_true(_left(), "it launches as it did")
	assert_eq(body.inventory.count_id(&"driftwood"), 1, "and the wood comes back")


func test_solo_a_press_with_nothing_it_needs_says_so() -> void:
	_ashore(40.0)
	body.global_position = raft.work_point.global_position
	assert_true(raft.open_job_for(body, GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData))
	_frame()
	_listen()
	_tap(KEY_E)
	assert_eq(hud.notice.shown_text(), NOTHING)
	assert_has(heard, InventoryStrip.REFUSE_SOUND)


func test_solo_the_rafts_site_says_what_went_in() -> void:
	_ashore(0.0)
	assert_null(raft)
	var site := session.get_node(Objective.RAFT_SITE_NAME) as BuildSite
	var hands := HandSounds.new()
	add_child_autofree(hands)
	hands.set_process(false)
	hands.bind(session, CoopSession.HOST_ID)
	body.inventory.add(&"inner_tube", 1)
	body.inventory.add(&"rope", 1)
	body.inventory.add(&"driftwood", 4)
	body.global_position = site.global_position
	_frame()
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Construir Balsa", "Etapa 1/4: Amarrar las cámaras", "Falta: Cámara x2 (traes 1)", "Soga x1 (traes 1)"]), "the lines count what is carried")
	_listen()
	_tap(KEY_E)
	assert_eq(hud.notice.shown_text(), "Pusiste: Madera de la costa x4, Cámara x1, Soga x1", "in the recipe's order")
	assert_has(heard, HandSoundTuning.standard().set_down_id, "set down, and heard")
	assert_does_not_have(heard, InventoryStrip.REFUSE_SOUND)
	_frame()
	assert_eq(hud.prompt.lines().slice(2), PackedStringArray(["Falta: Cámara x1"]), "nothing carried, nothing counted")
	_listen()
	_tap(KEY_E)
	assert_eq(hud.notice.shown_text(), NOTHING, "the second press is answered too")
	assert_has(heard, InventoryStrip.REFUSE_SOUND)
	# The tap that brings the last of the stage says what went in, and then that the work is held.
	body.inventory.add(&"inner_tube", 1)
	_tap(KEY_E)
	assert_eq(hud.notice.shown_text(), "Pusiste: Cámara x1")
	assert_eq(hud.notice.waiting_text(), "Mantén [E] apretá.")
	hud.notice.clear()
	assert_eq(hud.notice.shown_text(), "Mantén [E] apretá.")
	# With the stage's materials in, a press is work and says nothing.
	hud.notice.clear()
	_hold(0.8)
	assert_eq(hud.notice.shown_text(), "")
	assert_gt(site.progress(), 0.0)


func test_solo_in_english() -> void:
	_ashore(0.0)
	var site := session.get_node(Objective.RAFT_SITE_NAME) as BuildSite
	body.inventory.add(&"inner_tube", 1)
	var words := HudText.load_default()
	assert_eq(InteractPrompt.rows_of(InteractPrompt.site_lines(site, words, "en", body), InteractPrompt.TEXT_PX), PackedStringArray(["Needs: Inner tube x2 (you have 1)", "Rope x1"]))
	assert_eq(PutInLine.text({&"inner_tube": 1, &"rope": 3, &"driftwood": 4} as Dictionary[StringName, int], words, "en"), "Put in: Inner tube x1, Rope x3, Driftwood x4")
	assert_eq(words.refusal(&"nothing_for_it", "en"), "You have nothing it needs.")


# "(traes" on one row and "12)" on the next was what the large letters made of it.
func test_solo_what_they_carry_is_never_broken_in_two() -> void:
	_ashore(40.0)
	var words := HudText.load_default()
	var broken: int = 0
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		for locale: String in ["es", "en"]:
			for id: StringName in GameState.content.list_ids(&"recipes"):
				var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
				if not recipe.build_site and not Raft.is_job_recipe(recipe):
					continue
				for input: StringName in recipe.inputs:
					var line: String = "%s %s" % [words.line(&"missing", locale), InteractPrompt._with_carried(words.line(&"count", locale) % [HudText.item_name(input, locale), recipe.inputs[input]], 12, words, locale)]
					var rows: PackedStringArray = InteractPrompt.rows_of(PackedStringArray([line]), InteractPrompt.TEXT_PX)
					broken += int(rows.size() > 1)
					for row: String in rows:
						assert_eq(row.count("("), row.count(")"), " / ".join(rows))
						assert_false(row.contains(InteractPrompt.KEPT_SPACE), "drawn as any space")
						assert_lte(Letra.width_px(row), InteractPrompt.TEXT_PX, row)
	assert_gt(broken, 0, "the large letters do need a second row")


# Every build and raft job of the content, with all it asks for, at both sizes of letters.
func test_what_went_in_fits_the_notice_row() -> void:
	var words := HudText.load_default()
	var seen: int = 0
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		for locale: String in ["es", "en"]:
			for id: StringName in GameState.content.list_ids(&"recipes"):
				var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
				if not recipe.build_site and not Raft.is_job_recipe(recipe):
					continue
				seen += 1
				var line: String = PutInLine.text(recipe.inputs, words, locale)
				assert_lte(Letra.width_px(line), HudNotice.TEXT_PX, line)
				assert_false(line.ends_with("…"), line)
	assert_gt(seen, 40)
	Letra.size = Letra.Size.NORMAL
	# More than fits: the short names first, then how many more kinds.
	var many: Dictionary[StringName, int] = {&"inner_tube": 2, &"rope": 3, &"driftwood": 4, &"tarp": 1, &"nails": 4, &"cloth": 2, &"bottle": 1, &"dry_grass": 3, &"nylon_line": 2, &"scrap_metal": 2}
	for id: StringName in many.keys():
		if not GameState.content.has_entry(&"items", id):
			many.erase(id)
	assert_gt(many.size(), 6)
	var short: String = PutInLine.text(many, words, "es")
	assert_lte(HudStyle.text_px(short), EffectLine.MAX_PX, short)
	assert_string_contains(short, "Pusiste: cámaras x2, sogas x3, madera x4")
	assert_true(RegEx.create_from_string(" y \\d+ más$").search(short) != null, short)


func test_solo_the_rafts_rows_are_lit_by_what_is_carried() -> void:
	_ashore(40.0)
	body.global_position = raft.work_point.global_position
	hud.craft_list.open_raft(raft)
	for index: int in hud.craft_list.recipe_count():
		assert_true(hud.craft_list.row_dimmed(index), "empty hands: %s" % hud.craft_list._recipes[index].id)
	body.inventory.add(&"nails", 4)
	assert_false(hud.craft_list.row_dimmed(_row("Clavazón")))
	assert_true(hud.craft_list.row_dimmed(_row("Remiendo")))
	body.inventory.add(&"driftwood", 1)
	assert_true(hud.craft_list.row_dimmed(_row("Remiendo")), "half of it is not enough")
	body.inventory.add(&"rope", 1)
	assert_false(hud.craft_list.row_dimmed(_row("Remiendo")))
	raft.integrity = 100.0
	assert_true(hud.craft_list.row_dimmed(_row("Remiendo")), "a whole raft takes none")


# A heavy find is never in the bag: lying by any part of the raft it counts, and goes in from there.
func test_solo_a_motor_at_her_far_end_counts() -> void:
	_ashore(40.0)
	var keeper := HeavyLoads.of(session)
	var end: Vector2 = raft.global_position + Raft.length_from(session.terrain, Vector2i((raft.position / TILE).floor()))
	body.global_position = end
	body.inventory.add(&"rope", 2)
	hud.craft_list.open_raft(raft)
	var row: int = _row("Motor en la popa")
	assert_true(hud.craft_list.row_dimmed(row))
	var motor := keeper.lay(&"wreck_motor", keeper.to_local(end + Vector2(0.0, TILE)))
	assert_false(hud.craft_list.row_dimmed(row), "it lies at their feet")
	hud.craft_list.highlight(row)
	assert_true(Array(hud.craft_list.detail_texts()).any(func(line: String) -> bool: return line.begins_with("1/1 ")), "%s" % hud.craft_list.detail_texts())
	assert_true(raft.open_job_for(body, GameState.content.get_entry(&"recipes", &"raft_fuera_borda") as RecipeData))
	assert_true(motor.consumed)
	assert_true(raft.job.inputs_complete())
