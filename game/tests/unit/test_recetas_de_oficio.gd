extends GutTest
## recetas-de-oficio: the six backgrounds as data, the recipes only some of them know, the manía of
## each, and the gate on a bare player (exactly 1 player, offline: no session, no second peer). Every
## recipe a run needs to be won stays open to every background, and the run teaches a locked recipe
## through an NPC's favour and a found page. The shell and menu cases are in test_recetas_de_oficio_solo.gd,
## host and client in test_recetas_de_oficio_net.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const BACKGROUNDS: Array[StringName] = [&"ex_militar", &"maestro", &"mecanico", &"medico", &"musico", &"pescador"]
## What a run needs to be won, whoever plays it: the raft, its mend, fire, water and the refining
## that feeds them.
const NEEDED_TO_WIN: Array[StringName] = [
	&"raft", &"raft_mend", &"fire", &"small_fire", &"rain_catcher", &"rope_twist", &"rope_braid", &"wood_split",
]
## Background -> the recipe only it knows.
const OWN: Dictionary[StringName, StringName] = {
	&"ex_militar": &"pala_de_campana",
	&"maestro": &"agua_de_sereno",
	&"mecanico": &"raft_calafateo",
	&"medico": &"suero_casero",
	&"musico": &"maracas",
	&"pescador": &"pescado_salao",
}

var body: PlayerBody
var bench: Workbench
var settings_path: String = UserTmp.path("test_recetas_de_oficio_settings.cfg")


func before_each() -> void:
	_forget()
	body = PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	bench = Workbench.new()
	bench.position = Vector2(8, 0)
	add_child_autofree(bench)


func after_each() -> void:
	_forget()


func _forget() -> void:
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _recipe(id: StringName) -> RecipeData:
	return GameState.content.get_entry(&"recipes", id) as RecipeData


func _recipes() -> Array[RecipeData]:
	var found: Array[RecipeData] = []
	for id: StringName in GameState.content.list_ids(&"recipes"):
		found.append(_recipe(id))
	return found


func _known_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for recipe: RecipeData in body.crafter.known_recipes():
		ids.append(String(recipe.id))
	ids.sort()
	return ids


# --- data ----------------------------------------------------------------------------------------

func test_the_six_backgrounds_ship_with_their_text_and_a_mania() -> void:
	var ids := PackedStringArray()
	for id: StringName in GameState.content.list_ids(&"backgrounds"):
		ids.append(String(id))
	ids.sort()
	# Re-pinned 2026-12-10 (el-recomendado): a seventh file, the hard background a landed run opens;
	# it has no skill and several drawbacks on purpose, so the six below are still checked alone.
	assert_eq(ids, PackedStringArray(["el_recomendado", "ex_militar", "maestro", "mecanico", "medico", "musico", "pescador"]))
	for id: StringName in BACKGROUNDS:
		var data := GameState.content.get_entry(&"backgrounds", id) as BackgroundData
		assert_not_null(data, String(id))
		if data == null:
			continue
		for text: String in [data.name_es, data.name_en, data.description_es, data.description_en, data.skill_summary_es, data.skill_summary_en, data.mania_es, data.mania_en]:
			assert_false(text.is_empty(), "%s has every line in both languages" % id)
		assert_false(data.skills.is_empty(), "%s has a skill" % id)
		var slows: bool = data.factor(ModifierData.Stat.BUILD_SPEED) < 1.0 or data.factor(ModifierData.Stat.REPAIR_SPEED) < 1.0
		assert_true(slows or not data.meter_drain_per_min.is_empty(), "%s has one drawback in its data" % id)
		assert_false(slows and not data.meter_drain_per_min.is_empty(), "%s has one drawback, not two" % id)
		for meter: DataEnums.Meter in data.meter_drain_per_min:
			assert_between(data.meter_drain_per_min[meter], 0.1, 1.0, "%s: a mild wear, a point a minute at most" % id)
		for stat: ModifierData.Stat in [ModifierData.Stat.BUILD_SPEED, ModifierData.Stat.REPAIR_SPEED]:
			assert_between(data.factor(stat), 0.7, 1.0, "%s: a mild slow-down" % id)


# The whole content is checked in test_data_classes.gd; here, that no error names this change's files.
func test_the_oficio_content_validates() -> void:
	var own: Array[String] = ["backgrounds/", "npcs/ramon", "items/suero_casero", "items/pescado_salao", "items/maracas", "items/receta_calafateo"]
	for id: StringName in OWN.values():
		own.append("recipes/%s" % id)
	var errors := PackedStringArray()
	for error: String in ContentValidator.new().validate(GameState.content):
		for mine: String in own:
			if error.contains(mine):
				errors.append(error)
	assert_eq(errors, PackedStringArray())


func test_every_background_knows_a_recipe_the_others_do_not() -> void:
	for id: StringName in BACKGROUNDS:
		var recipe := _recipe(OWN[id])
		assert_not_null(recipe, "%s's recipe file" % id)
		if recipe == null:
			continue
		assert_eq(recipe.backgrounds, [id] as Array[StringName], "%s is %s's alone" % [recipe.id, id])
		assert_eq(recipe.availability, RecipeData.Availability.KNOWN, "it is listed for who knows it")
		assert_false(recipe.name_es.is_empty() or recipe.name_en.is_empty() or recipe.description_es.is_empty() or recipe.description_en.is_empty())
		for other: StringName in BACKGROUNDS:
			assert_eq(recipe.open_to(other), other == id)
		assert_false(recipe.open_to(&""), "nobody without a background")


func test_every_recipe_needed_to_win_is_open_to_every_background() -> void:
	for id: StringName in NEEDED_TO_WIN:
		var recipe := _recipe(id)
		assert_not_null(recipe, String(id))
		if recipe != null:
			assert_false(recipe.is_oficio(), "%s is everyone's" % id)
	var open_mends: int = 0
	for recipe: RecipeData in _recipes():
		if recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR and not recipe.is_oficio():
			open_mends += 1
		if not recipe.is_oficio():
			continue
		# A background's own recipe is an extra: an item at the bench, or another way to mend.
		assert_has([RecipeData.OutputKind.ITEM, RecipeData.OutputKind.VESSEL_REPAIR], recipe.output_kind, "%s: never the raft, a fitting or a structure" % recipe.id)
		assert_false(recipe.ground_craft or recipe.build_site, "%s: never the fire or a build site" % recipe.id)
	assert_gt(open_mends, 0, "anyone can mend the raft")
	for background: StringName in BACKGROUNDS + ([&""] as Array[StringName]):
		body.background_id = background
		var known := _known_ids()
		for id: StringName in NEEDED_TO_WIN:
			assert_has(known, String(id), "a %s can make %s" % [background, id])
			assert_not_null(body.crafter.recipe_for(id), "and the host lets a %s start %s" % [background, id])


func test_the_run_can_teach_a_locked_recipe_two_ways() -> void:
	var by_npc: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		for quest: QuestData in npc.quests:
			for effect: EffectData in quest.rewards:
				if effect.kind == EffectData.Kind.TEACH_RECIPE:
					by_npc.append(effect.ref_id)
	var by_text: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		for use: ItemUseData in item.uses:
			for effect: EffectData in use.effects:
				if effect.kind == EffectData.Kind.TEACH_RECIPE:
					by_text.append(effect.ref_id)
					assert_has(item.tags, DataEnums.ItemTag.TEXT, "%s is a found text" % id)
					assert_false(use.spends_use, "%s can be handed on after reading" % id)
	assert_has(by_npc, &"pescado_salao", "Ramón's favour teaches the fisherman's recipe")
	assert_has(by_text, &"raft_calafateo", "the mechanic's page teaches the caulking")
	for taught: StringName in by_npc + by_text:
		assert_true(_recipe(taught) != null and _recipe(taught).is_oficio(), "%s is a background's recipe" % taught)
	var found: bool = false
	var table := FoundPageTable.standard()
	for page: FoundPage in table.pages:
		if page.item_id == &"receta_calafateo":
			found = true
			# el-ciclon: the storm key has no empty raft, and lays the page at its wreck field.
			assert_true(page.poi_id in [&"balsa_vacia", &"campo_de_restos"], "the page lies beside the empty raft, or the storm key's wreck field: %s" % page.poi_id)
			assert_true(GameState.content.has_entry(&"pois", page.poi_id))
			assert_eq(page.islands_per_run, 1, "once a run")
	assert_true(found, "the run lays the mechanic's page out")


# --- the gate ------------------------------------------------------------------------------------

func test_a_player_knows_only_their_own_backgrounds_recipes() -> void:
	var open_only := _known_ids()
	for id: StringName in OWN.values():
		assert_does_not_have(open_only, String(id), "no background: %s is not known" % id)
	for background: StringName in BACKGROUNDS:
		body.background_id = background
		var known := _known_ids()
		for other: StringName in BACKGROUNDS:
			if other == background:
				assert_has(known, String(OWN[other]), "a %s knows their own" % background)
			else:
				assert_does_not_have(known, String(OWN[other]), "a %s does not know %s" % [background, OWN[other]])
		assert_eq(known.size(), open_only.size() + 1, "everything open, and one more")


func test_a_locked_recipe_is_refused_even_with_its_inputs() -> void:
	body.background_id = &"maestro"
	body.inventory.add(&"coco", 2)
	body.inventory.add(&"driftwood", 1)
	var maracas := _recipe(&"maracas")
	assert_true(body.crafter.can_craft(maracas), "the inputs are there")
	assert_false(body.crafter.knows(maracas))
	assert_null(body.crafter.recipe_for(&"maracas"), "the host's lookup finds nothing to start")
	assert_not_null(body.crafter.recipe_for(&"maracas", false))
	assert_false(body.crafter.start(maracas, bench), "and a direct start is refused")
	assert_false(body.crafter.is_crafting())
	assert_eq(body.inventory.count_id(&"coco"), 2, "nothing is spent")


func test_their_own_recipe_is_made_at_the_bench() -> void:
	body.background_id = &"musico"
	body.inventory.add(&"coco", 2)
	body.inventory.add(&"driftwood", 1)
	var maracas := body.crafter.recipe_for(&"maracas")
	assert_not_null(maracas)
	assert_true(body.crafter.start(maracas, bench))
	body.crafter.advance(body.crafter.recipe_time(maracas) + 0.1)
	assert_eq(body.inventory.count_id(&"maracas"), 1)
	assert_eq(body.inventory.count_id(&"coco"), 0)


func test_learning_opens_a_recipe_for_this_run() -> void:
	body.background_id = &"maestro"
	var oficio := Oficio.of(body)
	watch_signals(oficio)
	assert_false(oficio.learn(&"no_such_recipe"), "not a recipe")
	assert_false(oficio.learn(&"raft_mend"), "already everyone's")
	assert_false(oficio.learn(&"agua_de_sereno"), "already theirs")
	assert_signal_not_emitted(oficio, "learned")
	assert_true(oficio.learn(&"raft_calafateo"))
	assert_signal_emitted_with_parameters(oficio, "learned", [&"raft_calafateo"])
	assert_true(oficio.has_learned(&"raft_calafateo"))
	assert_has(_known_ids(), "raft_calafateo")
	assert_not_null(body.crafter.recipe_for(&"raft_calafateo"))
	assert_false(oficio.learn(&"raft_calafateo"), "once")
	assert_eq(oficio.learned_ids(), PackedStringArray(["raft_calafateo"]))


func test_the_first_background_of_a_run_is_kept() -> void:
	var oficio := Oficio.of(body)
	assert_false(oficio.set_background(&"no_such_background"))
	assert_eq(body.background_id, &"")
	oficio.choose(&"pescador")
	assert_eq(body.background_id, &"pescador", "offline the choice is set at once")
	assert_false(oficio.set_background(&"medico"), "one background a run")
	assert_eq(body.background_id, &"pescador")


func test_a_taught_recipe_reaches_the_player_through_its_effect() -> void:
	body.background_id = &"pescador"
	var teach := EffectData.new()
	teach.kind = EffectData.Kind.TEACH_RECIPE
	teach.ref_id = &"raft_calafateo"
	EffectApplier.apply(teach, body, null)
	assert_true(Oficio.of(body).has_learned(&"raft_calafateo"))
	var use := ItemUseData.new()
	use.action = ItemUseData.UseAction.READ
	use.effects = [teach] as Array[EffectData]
	assert_eq(EffectLine.text(use, body, null, HudText.load_default(), "es"), "Enseña: Calafateo")
	assert_eq(EffectLine.text(use, body, null, HudText.load_default(), "en"), "Teaches: Caulking")


# --- the manía -----------------------------------------------------------------------------------

func test_a_meter_mania_wears_that_meter_on_the_island() -> void:
	body.background_id = &"mecanico"
	var before: float = body.meters.thirst
	body.crafter.advance(60.0)
	assert_almost_eq(before - body.meters.thirst, 0.6, 0.001, "a Mecánico loses 0.6 more thirst a minute")
	body.background_id = &"pescador"
	var morale: float = body.meters.morale
	body.crafter.advance(120.0)
	assert_almost_eq(morale - body.meters.morale, 1.0, 0.001, "a Pescador ashore loses 0.5 morale a minute")
	body.background_id = &"maestro"
	var hunger: float = body.meters.hunger
	body.crafter.advance(60.0)
	assert_almost_eq(hunger - body.meters.hunger, 0.5, 0.001, "a Maestro loses 0.5 more hunger a minute")
	body.background_id = &"ex_militar"
	var energy: float = body.meters.energy
	body.crafter.advance(60.0)
	assert_almost_eq(energy - body.meters.energy, 1.0, 0.001, "an Ex-militar loses 1 energy a minute")
	body.background_id = &""
	var thirst: float = body.meters.thirst
	body.crafter.advance(600.0)
	assert_eq(body.meters.thirst, thirst, "no background, no manía")


func test_a_downed_player_pays_no_mania() -> void:
	body.background_id = &"mecanico"
	body.downed = true
	var before: float = body.meters.thirst
	body.crafter.advance(60.0)
	assert_eq(body.meters.thirst, before)


func test_a_work_mania_slows_that_kind_of_work_only() -> void:
	var mend := _recipe(&"raft_mend")
	var twist := _recipe(&"rope_twist")
	assert_eq(body.crafter.recipe_time(mend), 10.0)
	assert_eq(body.crafter.recipe_time(twist), 20.0)
	body.background_id = &"medico"
	assert_almost_eq(body.crafter.recipe_time(mend), 10.0 / 0.75, 0.001, "a Médico mends slower")
	assert_eq(body.crafter.recipe_time(twist), 20.0, "and twists rope like anyone")
	body.background_id = &"musico"
	assert_almost_eq(body.crafter.recipe_time(twist), 20.0 / 0.9, 0.001, "a Músico is slower at the bench")
	assert_eq(body.crafter.recipe_time(mend), 10.0, "and mends like anyone")
	body.background_id = &"mecanico"
	assert_eq(body.crafter.recipe_time(mend), 5.0, "a Mecánico has the Building skill: twice as fast")
	assert_eq(body.crafter.recipe_time(_recipe(&"raft_calafateo")), 5.0)


# --- choosing ------------------------------------------------------------------------------------

func test_the_install_keeps_its_background() -> void:
	var fresh := GameSettings.load_from(settings_path)
	assert_eq(fresh.background_id, &"pescador", "a fresh install plays the Pescador")
	fresh.background_id = &"medico"
	assert_eq(fresh.save(), OK)
	assert_eq(GameSettings.load_from(settings_path).background_id, &"medico")
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("player", "background", "../../etc/passwd")
	config.save(settings_path)
	assert_eq(GameSettings.load_from(settings_path).background_id, &"pescador", "a malformed value falls back")
	config.set_value("player", "background", 7)
	config.save(settings_path)
	assert_eq(GameSettings.load_from(settings_path).background_id, &"pescador")
