extends GutTest
## hud-clarity, ui-shell "Objective row", "Objective while building the raft", "Objective at launch
## and at sea", "Objective waits for the dark" and "The objective keeps secrets", with exactly 1
## player, offline: a solo sandbar run through the game shell, every step in order, in Spanish and in
## English, and every line within the row.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const ROW_PX: float = 216.0
## weather-daynight: 90 s after dawn is 09:00 (day, the patrol's light off) and 450 s is 21:00 (night).
const MORNING_S: float = 90.0
const NIGHT_S: float = 450.0

var settings_path: String = UserTmp.path("test_objective_settings.cfg")
var text: HudText = HudText.load_default()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _shell(at_s: float = MORNING_S) -> GameShell:
	NetManager.start_solo()
	WeatherManager.stop()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(at_s)
	return shell


func _goal(shell: GameShell, locale: String = "es") -> Objective.Goal:
	return Objective.from(shell.session, CoopSession.HOST_ID, shell.island.layout, text, locale)


func _site(shell: GameShell) -> BuildSite:
	return shell.session.get_node_or_null(^"RaftSite") as BuildSite


func _bag(shell: GameShell) -> Inventory:
	return shell.session.body(CoopSession.HOST_ID).inventory


# Fills the raft site with every input and works it to `fraction` (1 builds the raft).
func _fill(site: BuildSite, fraction: float = 0.0) -> void:
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	if fraction > 0.0:
		site.work(fraction)


func _boats(shell: GameShell) -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in shell.session.entities.get_children():
		if node is Creature and (node as Creature).is_patrol():
			found.append(node as Creature)
	return found


# Re-pinned 2026-12-12 (primera-hora): the row follows the raft's first stage, which takes the tubes
# and a rope, as the site's prompt does; it read "0/6 madera" while the site asked for tubes.
func test_a_solo_players_first_frame() -> void:
	var shell := _shell()
	var goal := _goal(shell)
	assert_eq(goal.step, Objective.Step.GATHER)
	assert_eq(goal.line, "Arma la balsa: 0/2 cámaras")
	assert_eq(_goal(shell, "en").line, "Build the raft: 0/2 tubes")


func test_counting_what_is_carried_and_what_is_in() -> void:
	var shell := _shell()
	_bag(shell).add(&"driftwood", 4)
	_site(shell).deposited[&"driftwood"] = 2
	assert_eq(_goal(shell).line, "Arma la balsa: 0/2 cámaras")
	_bag(shell).add(&"inner_tube", 2)
	assert_eq(_goal(shell).line, "Arma la balsa: 0/1 sogas", "the first stage takes one rope")
	assert_eq(_goal(shell, "en").line, "Build the raft: 0/1 ropes")


func test_more_than_needed_counts_as_needed() -> void:
	var shell := _shell()
	_bag(shell).add(&"driftwood", 9)
	assert_eq(_goal(shell).line, "Arma la balsa: 0/2 cámaras", "9 driftwood cover the 6")


func test_everything_in_hand_then_building() -> void:
	var shell := _shell()
	_bag(shell).add(&"driftwood", 6)
	_bag(shell).add(&"inner_tube", 2)
	_bag(shell).add(&"rope", 3)
	assert_eq(_goal(shell).step, Objective.Step.DELIVER)
	assert_eq(_goal(shell).line, "Lleva to' pa' la balsa")
	assert_eq(_goal(shell, "en").line, "Take it all to the raft")
	var site := _site(shell)
	_fill(site, 0.4)
	assert_eq(_goal(shell).step, Objective.Step.WORK)
	assert_eq(_goal(shell).line, "Dale a la balsa: 40%")
	assert_eq(_goal(shell, "en").line, "Put the raft together: 40%")


func test_built_by_day_with_a_boat_out_waits_for_the_dark() -> void:
	var shell := _shell(MORNING_S)
	await wait_process_frames(2)
	assert_gt(_boats(shell).size(), 0, "the sandbar's patrol boat is out")
	_fill(_site(shell), 1.0)
	await wait_process_frames(1)
	assert_not_null(shell.session.get_node_or_null(^"Raft"), "the raft is built")
	assert_true(Objective.launch_waits(shell.session))
	assert_eq(_goal(shell).step, Objective.Step.WAIT_DARK)
	assert_eq(_goal(shell).line, "Espera la noche pa' zarpar")
	assert_eq(_goal(shell, "en").line, "Wait for dark to set off")


func test_night_opens_the_window() -> void:
	var shell := _shell(MORNING_S)
	await wait_process_frames(2)
	_fill(_site(shell), 1.0)
	WeatherManager.sky.start_at(NIGHT_S)
	await wait_process_frames(1)
	assert_false(Objective.launch_waits(shell.session), "at night only the light sees")
	assert_eq(_goal(shell).step, Objective.Step.LAUNCH)
	assert_eq(_goal(shell).line, "Zarpa pa'l próximo cayo")
	assert_eq(_goal(shell, "en").line, "Set off for the next cay")


func test_a_squall_opens_the_window_by_day() -> void:
	var shell := _shell(MORNING_S)
	await wait_process_frames(2)
	_fill(_site(shell), 1.0)
	WeatherManager.sky.weather.start_weather(&"squall")
	WeatherManager.sky.advance(0.01)
	assert_true(shell.session.climate.weather_id == &"squall", "a squall falls")
	assert_eq(_goal(shell).line, "Zarpa pa'l próximo cayo", "the patrol stays in port")


func test_no_boat_no_wait() -> void:
	var shell := _shell(MORNING_S)
	await wait_process_frames(2)
	for boat: Creature in _boats(shell):
		boat.get_parent().remove_child(boat)
		boat.free()
	_fill(_site(shell), 1.0)
	assert_eq(_goal(shell).line, "Zarpa pa'l próximo cayo")


func test_at_sea() -> void:
	var shell := _shell(NIGHT_S)
	await wait_process_frames(2)
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	routes.departed[CoopSession.HOST_ID] = &"raft"
	assert_eq(_goal(shell).step, Objective.Step.AT_SEA)
	assert_eq(_goal(shell).line, "Aguanta hasta tierra")
	assert_eq(_goal(shell, "en").line, "Make it to land")


func test_the_coast_cay_uses_the_default_line_at_night() -> void:
	var shell := _shell(NIGHT_S)
	shell.travel.travel(COAST)
	await wait_process_frames(3)
	assert_eq(shell.island.layout.id, COAST)
	var site := _site(shell)
	assert_not_null(site, "the coast cay has a raft site")
	if site == null:
		return
	_fill(site, 1.0)
	await wait_process_frames(1)
	WeatherManager.sky.start_at(NIGHT_S)
	assert_eq(_goal(shell).line, "Zarpa pa'l norte")
	assert_eq(_goal(shell, "en").line, "Set off north")


func test_a_bench_placed_build_site_is_ignored() -> void:
	var shell := _shell()
	var other := (load("res://scenes/structures/build_site.tscn") as PackedScene).instantiate() as BuildSite
	other.recipe = GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	other.name = &"FireSite"
	shell.session.add_child(other)
	assert_eq(_goal(shell).line, "Arma la balsa: 0/2 cámaras", "only the level's raft site counts")


func test_no_raft_site_hides_the_goal() -> void:
	var shell := _shell()
	var site := _site(shell)
	shell.session.remove_child(site)
	site.free()
	assert_eq(_goal(shell).step, Objective.Step.NONE)
	assert_eq(_goal(shell).line, "")


# ui-shell "Objective row": every line, filled to its longest (each vessel build-site recipe's
# inputs at their real need, 100%), fits the row in both languages.
func test_every_line_fits_the_row() -> void:
	var lines: Array[String] = []
	for locale: String in ["es", "en"]:
		for key: StringName in [&"deliver", &"wait_dark", &"launch_default", &"at_sea"]:
			lines.append(text.objective_line(key, locale))
		lines.append(text.objective_line(&"work", locale) % 100)
		lines.append(text.objective_line(&"mend", locale) % [49, 130])
		for recipe: RecipeData in _vessel_site_recipes():
			for id: StringName in recipe.inputs:
				var item := GameState.content.get_entry(&"items", id) as ItemData
				lines.append(text.objective_line(&"gather", locale) % [recipe.inputs[id], recipe.inputs[id], item.count_name(locale)])
		for layout: IslandLayoutData in _layouts():
			lines.append(layout.launch_line(locale))
	assert_gt(lines.size(), 12)
	for line: String in lines:
		assert_lte(HudStyle.text_px(line), ROW_PX, "\"%s\" fits" % line)


# ui-shell "The objective keeps secrets": on the hidden cay, carrying the map and the compass, the
# row counts driftwood and names nothing secret.
func test_nothing_secret() -> void:
	var shell := _shell()
	var cay := _secret_layout()
	assert_not_null(cay, "a secret island exists")
	_bag(shell).add(&"mapa_sin_norte", 1)
	_bag(shell).add(&"brujula_rota", 1)
	var goal := Objective.from(shell.session, CoopSession.HOST_ID, cay, text, "es")
	assert_eq(goal.line, "Arma la balsa: 0/2 cámaras")
	for word: String in [cay.name_es, "cofre", "mapa", "brújula", "cayo"]:
		assert_false(goal.line.to_lower().contains(word.to_lower()), "names no %s" % word)
	_fill(_site(shell), 1.0)
	WeatherManager.sky.start_at(NIGHT_S)
	var launch := Objective.from(shell.session, CoopSession.HOST_ID, cay, text, "es")
	assert_false(launch.line.to_lower().contains(cay.name_es.to_lower()), "the launch line names no secret island")


func _vessel_site_recipes() -> Array[RecipeData]:
	var found: Array[RecipeData] = []
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		if recipe.build_site and recipe.output_kind == RecipeData.OutputKind.VESSEL:
			found.append(recipe)
	return found


func _layouts() -> Array[IslandLayoutData]:
	var found: Array[IslandLayoutData] = []
	for id: StringName in GameState.content.list_ids(&"islands"):
		found.append(GameState.content.get_entry(&"islands", id) as IslandLayoutData)
	return found


func _secret_layout() -> IslandLayoutData:
	for layout: IslandLayoutData in _layouts():
		if layout.secret:
			return layout
	return null


# primero-remienda: a raft that will not take the trip (or will, badly) is mended before it sets off,
# by day and by night alike.
func test_a_worn_raft_is_mended_first() -> void:
	var shell := _shell(NIGHT_S)
	_fill(_site(shell), 1.0)
	await wait_process_frames(1)
	var raft := shell.session.get_node_or_null(^"Raft") as Raft
	assert_not_null(raft)
	if raft == null:
		return
	assert_eq(_goal(shell).step, Objective.Step.LAUNCH, "whole: off it goes")
	raft.integrity = 18.0
	assert_eq(_goal(shell).step, Objective.Step.MEND)
	assert_eq(_goal(shell).line, "Remienda la balsa: 18/100")
	assert_eq(_goal(shell, "en").line, "Mend the raft: 18/100")
	WeatherManager.sky.start_at(MORNING_S)
	assert_eq(_goal(shell).step, Objective.Step.MEND, "before the wait for the dark")
	raft.integrity = CrossingTuning.standard().launch_warn_below
	assert_ne(_goal(shell).step, Objective.Step.MEND, "good enough to go")


# al-caido-lo-suyo: whoever died reads how the party's raft does, as news: nothing sends them anywhere.
func test_whoever_died_reads_of_the_raft_and_is_sent_nowhere() -> void:
	var shell := _shell(NIGHT_S)
	var session := shell.session
	session._add_player(2)
	session.body(2).player_input.enabled = false
	for peer: int in [1, 2]:
		_empty(session.body(peer).inventory)
	var gone := session.body(1).meters
	gone.set_block_signals(true)
	gone.dead = true
	gone.set_block_signals(false)
	session.watched = session.body(2)
	assert_eq(_goal(shell).step, Objective.Step.GATHER)
	assert_true(_goal(shell).line.begins_with("Pa' la balsa: 0/"), _goal(shell).line)
	_fill(_site(shell), 1.0)
	await wait_process_frames(1)
	var raft := session.get_node_or_null(^"Raft") as Raft
	assert_not_null(raft)
	if raft == null:
		return
	session.watched = session.body(2)
	assert_eq(_goal(shell).line, "La balsa 'tá lista pa' zarpar")
	assert_eq(_goal(shell, "en").line, "The raft is ready to go")
	assert_eq(Objective.from(session, 2, shell.island.layout, text, "es").line, "Zarpa pa'l próximo cayo", "whoever is alive is told to")
	raft.integrity = 18.0
	assert_eq(_goal(shell).line, "La balsa 'tá floja: 18/100")
	raft.integrity = raft.max_integrity
	WeatherManager.sky.start_at(MORNING_S)
	assert_eq(_goal(shell).line, "Se espera la noche pa' zarpar")


# Every goal of whoever looks on is another goal's news: the same slots, other words, and room for them in the row.
func test_the_lines_of_whoever_looks_on_say_the_same_goals_in_other_words() -> void:
	var seen: HudText = text.for_watcher()
	assert_same(seen, text.for_watcher(), "made once")
	assert_gt(text.watcher_lines.size(), 0)
	for key: StringName in text.watcher_lines:
		assert_true(text.objective_lines.has(key), "%s is a goal" % key)
		for locale: String in ["es", "en"]:
			var line: String = seen.objective_line(key, locale)
			assert_ne(line, text.objective_line(key, locale), "%s, %s" % [key, locale])
			assert_eq(line.count("%d"), text.objective_line(key, locale).count("%d"), line)
			assert_eq(line.count("%s"), text.objective_line(key, locale).count("%s"), line)
			assert_lte(HudStyle.text_px(line), ROW_PX, line)
	assert_eq(seen.objective_line(&"awaited_one", "es"), text.objective_line(&"awaited_one", "es"), "the rest reads the same")


func _empty(bag: Inventory) -> void:
	for i: int in bag.slots.size():
		bag.take_whole(i)


# sin-soga-pero-zarpa: the last bar keeps a rope only for a raft too worn to leave. One that may leave with a
# warning is told to go, not to mend with what nobody has; with a rope, or the cloth for one, it is mended.
func test_solo_on_the_last_bar_a_raft_that_may_leave_is_not_told_to_mend_with_nothing() -> void:
	var shell := _shell(NIGHT_S)
	_fill(_site(shell), 1.0)
	await wait_process_frames(1)
	var raft := shell.session.get_node_or_null(^"Raft") as Raft
	assert_not_null(raft)
	if raft == null:
		return
	_empty(_bag(shell))
	var bar := shell.island.layout.duplicate() as IslandLayoutData
	bar.set_meta(IslandLayoutWriter.CHAIN_META, &"final_sandbar")
	var step: Callable = func(layout: IslandLayoutData) -> Objective.Step:
		return Objective.from(shell.session, CoopSession.HOST_ID, layout, text, "es").step
	raft.integrity = 40.0
	assert_eq(step.call(bar), Objective.Step.LAUNCH, "no rope on the bar, and she can leave")
	assert_eq(step.call(shell.island.layout), Objective.Step.MEND, "anywhere else there is rope to find")
	_bag(shell).add(&"rope", 1)
	assert_eq(step.call(bar), Objective.Step.MEND, "with a rope in the bag")
	_empty(_bag(shell))
	_bag(shell).add(&"cloth", 1)
	assert_eq(step.call(bar), Objective.Step.LAUNCH, "one cloth braids nothing")
	_bag(shell).add(&"cloth", 1)
	assert_eq(step.call(bar), Objective.Step.MEND, "two cloths are a rope")
	_empty(_bag(shell))
	raft.integrity = 20.0
	assert_eq(step.call(bar), Objective.Step.MEND, "too worn to leave: the bar has laid a rope")
