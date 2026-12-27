extends GutTest
## cada-oficio-cumple: what the oficios, the tools, the keepsakes and the notes promise is what the
## run does. Rules on a bare session or on a CreatureRig, with exactly 1 player, offline, unless the
## promise is about a teammate (then a second body stands in the same session). What needs a whole run
## is in test_cada_oficio_cumple_solo.gd, what needs a second peer in test_cada_oficio_cumple_net.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const RECUERDOS_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const M := DataEnums.Meter
const STEP_S: float = 0.1
const TILE: float = 16.0

var session: CoopSession
var me: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(100.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# An offline session with its lone player, input off, stepped by hand and with an empty bag.
func _start() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = _ready_body(session.body(CoopSession.HOST_ID))


# One more player in the session, as peer `peer`, `tiles` east of the first.
func _mate(peer: int, tiles: float) -> PlayerBody:
	var body := session._spawn_player({"peer": peer, "position": me.global_position + Vector2(tiles * TILE, 0.0)}) as PlayerBody
	session.players.add_child(body)
	return _ready_body(body)


func _ready_body(body: PlayerBody) -> PlayerBody:
	body.player_input.enabled = false
	body.auto_advance = false
	PeopleRig.empty_hands(body)
	return body


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _recipe(id: StringName) -> RecipeData:
	return GameState.content.get_entry(&"recipes", id) as RecipeData


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


func _uses(body: PlayerBody, id: StringName) -> int:
	var slot: int = _slot_of(body, id)
	return body.inventory.slots[slot].uses_left if slot >= 0 else -1


# --- the Ex-militar's steps ----------------------------------------------------------------------

# Seconds until `id` swarms with one player of `background` moving beside it, or `limit_s`.
func _until_swarm(id: StringName, background: StringName, move: MovementStep.Move, limit_s: float = 60.0) -> float:
	var rig := CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	var nest := rig.creature(id, Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	body.background_id = background
	body.movement_state = move
	var home: Vector2 = body.global_position
	var spent: float = 0.0
	while spent < limit_s and nest.stir_level != Stir.Level.SWARM:
		body.global_position = home + Vector2(0.0, 4.0 if roundi(spent / STEP_S) % 2 == 0 else 0.0)
		rig.run(STEP_S)
		spent += STEP_S
	return spent


func test_solo_the_ex_militar_s_steps_stir_animals_less() -> void:
	for id: StringName in [&"gull_colony", &"crab_nest", &"fisherman_dog"]:
		var anyone: float = _until_swarm(id, &"pescador", MovementStep.Move.RUN)
		var soldier: float = _until_swarm(id, &"ex_militar", MovementStep.Move.RUN)
		assert_lt(anyone, 10.0, "%s swarms at anyone who runs beside it" % id)
		assert_gte(soldier, anyone * 2.0, "%s takes at least twice as long to swarm at the Ex-militar" % id)
	assert_lt(_until_swarm(&"fisherman_dog", &"pescador", MovementStep.Move.WALK), 10.0)
	assert_gt(_until_swarm(&"fisherman_dog", &"ex_militar", MovementStep.Move.WALK), 20.0, "walking too")


# --- the Músico's maracas ------------------------------------------------------------------------

func _play_maracas(body: PlayerBody) -> void:
	body.inventory.add(&"maracas", 1)
	assert_true(session.use_for(session.peer_of(body), _slot_of(body, &"maracas"), 0, 0))


func test_the_maracas_lift_whoever_stands_near() -> void:
	_start()
	me.background_id = &"musico"
	var near := _mate(2, 4.0)
	var far := _mate(3, 7.0)
	for body: PlayerBody in [me, near, far]:
		body.meters.morale = 40.0
	_play_maracas(me)
	assert_almost_eq(me.meters.morale, 48.0, 0.01, "the one who plays")
	assert_almost_eq(near.meters.morale, 48.0, 0.01, "the teammate beside him")
	assert_almost_eq(far.meters.morale, 40.0, 0.01, "past the botija's reach, nothing")
	assert_true(Sabor.of(me).song_id.is_empty(), "with no sabor it is no song")
	var plain: EffectData = _item(&"maracas").uses[0].effects[0]
	assert_eq(plain.radius_tiles, _item(&"botija").uses[0].effects[0].radius_tiles, "the same reach as the botija's")


func test_solo_the_maracas_lift_the_one_who_plays() -> void:
	_start()
	me.meters.morale = 40.0
	_play_maracas(me)
	assert_almost_eq(me.meters.morale, 48.0, 0.01)
	assert_eq(_uses(me, &"maracas"), _item(&"maracas").durability - 1)


# The card teaches how a whole song comes out, and says the sticks the recipe asks for.
func test_the_maracas_card_says_how_a_song_comes_out() -> void:
	var item := _item(&"maracas")
	assert_eq(_recipe(&"maracas").inputs.get(&"driftwood", 0), 1)
	assert_false(item.description_es.contains("cada uno"), item.description_es)
	assert_false(item.description_en.contains("each"), item.description_en)
	assert_string_contains(item.description_es, "con sabor te sale una canción")
	assert_string_contains(item.description_en, "in the groove, and from there a whole song comes out")


# --- repairs ------------------------------------------------------------------------------------

func _broken_well() -> Well:
	var well := Well.new()
	session.add_child(well)
	well.setup(session, GameState.content.get_entry(&"pois", &"lighthouse_well") as PoiData, true)
	return well


func _cut_generator() -> Generator:
	var generator := Generator.new()
	session.add_child(generator)
	generator.setup(session, GameState.content.get_entry(&"pois", &"planta_electrica") as PoiData)
	generator.state = Generator.State.CUT
	return generator


func _carrier(route_id: StringName) -> RouteSighting:
	var copy := (GameState.content.get_entry(&"routes", route_id) as RouteData).duplicate() as RouteData
	copy.requirements = [] as Array[ConditionData]
	var sighting := RouteSighting.new()
	sighting.name = RouteSighting.node_name(copy.id)
	sighting.route = copy
	sighting.climate = ClimateState.new()
	session.add_child(sighting)
	return sighting


# How many times as fast as a player with no trade `body` mends the raft and holds each repair.
func _speeds(body: PlayerBody, places: Array[Interactable]) -> Array[float]:
	var speeds: Array[float] = [_recipe(&"raft_mend").time_s / body.crafter.recipe_time(_recipe(&"raft_mend"))]
	var nobody := Node2D.new()
	add_child_autofree(nobody)
	for place: Interactable in places:
		var plain: float = place.hold_time_for(nobody) if not place is Well else (place as Well).poi.fix_hold_s
		speeds.append(plain / place.hold_time_for(body))
	return speeds


func test_solo_every_repair_goes_at_the_pace_of_the_raft_s_mend() -> void:
	_start()
	me.inventory.add(&"rope", 1)
	var places: Array[Interactable] = [_broken_well(), _cut_generator()]
	for route: RouteData in _repair_routes():
		var carrier := _carrier(route.id)
		if carrier.stage() == RouteSighting.Stage.FREE:
			places.append(carrier)
	assert_gte(places.size(), 5, "the well, the generator and the stranded boats")
	assert_eq(_speeds(me, places).all(func(speed: float) -> bool: return is_equal_approx(speed, 1.0)), true, "no trade, bare hands: the data's own time")
	var expected: Dictionary[StringName, float] = {&"mecanico": 2.0, &"medico": 0.75, &"el_recomendado": 0.85, &"pescador": 1.0}
	for background: StringName in expected:
		me.background_id = background
		for speed: float in _speeds(me, places):
			assert_almost_eq(speed, expected[background], 0.001, "%s" % background)
	# Construcción counts as at the raft: 7% a level.
	me.background_id = &"mecanico"
	Practica.of(me).teach(DataEnums.Skill.BUILDING, 5, true)
	assert_eq(Practica.of(me).level(DataEnums.Skill.BUILDING), 5)
	for speed: float in _speeds(me, places):
		assert_almost_eq(speed, 2.0 * 1.35, 0.001, "a Mecánico at Construcción 5")


# Every route whose carrier is a repair, from the data.
func _repair_routes() -> Array[RouteData]:
	var found: Array[RouteData] = []
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		if route.care_is_repair:
			found.append(route)
	return found


func test_solo_the_pliers_in_hand_halve_a_mend_once() -> void:
	_start()
	for id: StringName in [&"raft_mend", &"raft_calafateo", &"raft_amarre"]:
		assert_almost_eq(me.crafter.recipe_time(_recipe(id)), 10.0, 0.001, "%s with bare hands" % id)
	me.inventory.add(&"pliers", 1)
	me.held_slot = -1
	assert_almost_eq(me.crafter.recipe_time(_recipe(&"raft_mend")), 10.0, 0.001, "in the bag they mend nothing")
	me.held_slot = _slot_of(me, &"pliers")
	for id: StringName in [&"raft_mend", &"raft_calafateo", &"raft_amarre"]:
		assert_almost_eq(me.crafter.recipe_time(_recipe(id)), 10.0 * ToolVerbs.repair_share(me), 0.001, "%s with the pliers in hand" % id)
	assert_almost_eq(me.crafter.recipe_time(_recipe(&"raft_clavazon")), 20.0 / 1.5, 0.001, "a fitting keeps their building speed and no more")
	# A stage whose own verb is the pliers' (the almendrón's shaft) is not halved a second time.
	var car := _carrier(&"almendron")
	assert_almost_eq(car.hold_time_for(me), car.route.free_hold_s * 0.5, 0.001)


# Papo beside a Mecánico: each shortens it, multiplied, on the raft and on a hold alike.
func test_solo_papo_and_the_mecanico_multiply() -> void:
	_start()
	var generator := _cut_generator()
	generator.global_position = me.global_position
	me.background_id = &"mecanico"
	var mend_alone: float = me.crafter.recipe_time(_recipe(&"raft_mend"))
	var hold_alone: float = generator.hold_time_for(me)
	assert_almost_eq(hold_alone, generator.data.fix_hold_s * 0.5, 0.001, "his trade alone")
	var papo := _stand_papo()
	assert_almost_eq(me.crafter.recipe_time(_recipe(&"raft_mend")), mend_alone * 0.5, 0.001)
	assert_almost_eq(generator.hold_time_for(me), hold_alone * 0.5, 0.001)
	papo.queue_free()


# Papo's body beside the player, as the companion skill reads him.
func _stand_papo() -> Node2D:
	var stood := FakePapo.new()
	stood.data = GameState.content.get_entry(&"npcs", &"papo") as NpcData
	session.add_child(stood)
	stood.global_position = me.global_position + Vector2(TILE, 0.0)
	stood.add_to_group(CompanionState.GROUP)
	return stood


class FakePapo:
	extends Node2D
	var data: NpcData = null
	var alive: bool = true


# --- the lighter -------------------------------------------------------------------------------

func test_solo_the_lighter_lights_even_behind_the_flint() -> void:
	_start()
	me.inventory.add(&"flint_steel", 1)
	me.inventory.add(&"lighter", 1)
	me.held_slot = -1
	assert_almost_eq(me.crafter.recipe_time(_recipe(&"fire")), 1.0, 0.001, "the fastest one carried")
	me.held_slot = _slot_of(me, &"lighter")
	assert_almost_eq(me.crafter.recipe_time(_recipe(&"fire")), 1.0, 0.001, "the one in hand")
	me.held_slot = _slot_of(me, &"flint_steel")
	assert_almost_eq(me.crafter.recipe_time(_recipe(&"fire")), 10.0, 0.001, "the flint in hand saves the lighter's flames")


func test_solo_the_tool_that_worked_spends_its_use() -> void:
	_start()
	me.inventory.add(&"flint_steel", 1)
	me.inventory.add(&"lighter", 1)
	me.held_slot = -1
	var full: int = _uses(me, &"lighter")
	for lit: int in 2:
		me.inventory.add(&"driftwood", 3)
		me.inventory.add(&"dry_grass", 1)
		var site := me.crafter.place_site(_recipe(&"fire"), me.position, me.get_parent())
		site.deposit(me)
		assert_true(me.crafter.start_work(site))
		for step: int in roundi(me.crafter.recipe_time(_recipe(&"fire")) / STEP_S) + 1:
			me.crafter.advance(STEP_S)
		assert_true(site.built, "it burns")
		assert_eq(_uses(me, &"lighter"), full - 1, "one flame, and none for the flint's fire")
		site.queue_free()
		me.held_slot = _slot_of(me, &"flint_steel")


# --- the family photo ----------------------------------------------------------------------------

# Ánimo the manía of `background` takes in 60 s on dry sand, far from the water.
func _mania_takes(background: StringName, photo: bool) -> float:
	var rig := CreatureRig.make(self)
	var body := rig.player(Vector2i(0, 10))
	var dry := GridTerrain.new()
	dry.default_terrain = DataEnums.Terrain.BEACH
	body.terrain = dry
	body.background_id = background
	if photo:
		body.inventory.add(&"foto_familia", 1)
	body.meters.morale_drain_factor = Equipo.factor(body, ModifierData.Stat.MORALE_DRAIN, ModifierData.Context.ON_LAND)
	body.meters.morale = 80.0
	for step: int in 600:
		Oficio.of(body).tick(STEP_S)
	return 80.0 - body.meters.morale


func test_solo_the_photo_slows_a_mania_too() -> void:
	for background: StringName in [&"pescador", &"el_recomendado"]:
		var bare: float = _mania_takes(background, false)
		assert_gt(bare, 0.0, "%s loses Ánimo" % background)
		assert_almost_eq(_mania_takes(background, true), bare * 0.7, 0.001, "%s: 30%% slower" % background)


# --- the Recuerdos page, the oficio window and the prize -------------------------------------------

# The prize of a first landing as a Pescador, dead or alive when the others landed.
func test_a_first_landing_says_whether_you_lived_to_see_it() -> void:
	var pescador := GameState.content.get_entry(&"backgrounds", &"pescador") as BackgroundData
	assert_eq(RunPrize.landed_as(pescador, 6).title(), "Primera llegada de Pescador.")
	assert_eq(RunPrize.landed_as(pescador, 6, true).title(), "Primer viaje de Pescador que llega.")


# A guest's level eases nothing on another's boat, and the page says so at every level, inside the view.
func test_the_recuerdos_page_says_whose_level_counts() -> void:
	var view := Rect2(0.0, 0.0, 640.0, 360.0)
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		for level: int in [0, 3, 8]:
			var perfil := Perfil.new()
			perfil.experiencia_level = level
			perfil.runs = 123
			perfil.landings = 45
			perfil.best_mile = 90
			for keepsake: KeepsakeData in Recuerdos.all():
				perfil.keepsakes.append(String(keepsake.id))
			for id: StringName in GameState.content.list_ids(&"recipes"):
				perfil.taught_recipes.append(String(id))
			var page := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
			add_child_autofree(page)
			page.show_profile(perfil)
			await wait_process_frames(2)
			assert_string_contains(page.level.text, "la ayuda de quien hospeda" if locale == "es" else "the host's help")
			assert_string_contains(page.record.text, "Llegaron: 45" if locale == "es" else "Landed: 45")
			var panel := page.get_node("Panel") as Control
			assert_true(view.encloses(panel.get_global_rect()), "%s, level %d: %s" % [locale, level, panel.get_global_rect()])
			assert_lte(panel.get_combined_minimum_size().y, panel.size.y, "%s, level %d: all of it shows" % [locale, level])
	Habla.set_locale("es")


# --- the feather ----------------------------------------------------------------------------------

func test_solo_the_feather_guards_what_you_carry_and_its_card_says_so() -> void:
	var rig := CreatureRig.make(self)
	var gull := rig.creature(&"seagull", Vector2i(2, 3))
	var holder := rig.player(Vector2i(5, 3))
	holder.inventory.add(&"pluma_galleguito", 1)
	holder.inventory.add(&"coco", 1)
	rig.run(6.0)
	assert_eq(holder.inventory.count_id(&"coco"), 1, "what they carry is safe")
	holder.inventory.remove_id(&"coco", 1)
	rig.pickup(&"coco", 1, Vector2i(5, 3))
	rig.run(6.0)
	assert_eq(gull.carried.get(&"coco", 0), 1, "what they put down is not")
	var feather := _item(&"pluma_galleguito") as KeepsakeData
	assert_string_contains(feather.effect_es, "lo que llevas")
	assert_string_contains(feather.effect_en, "what you carry")


# --- raw and roasted ------------------------------------------------------------------------------

# The two tips say roasted food keeps up to twice as long as raw: true of everything that roasts.
func test_what_is_roasted_keeps_up_to_twice_as_long_as_raw() -> void:
	var best: float = 0.0
	for id: StringName in GameState.content.list_ids(&"items"):
		var raw := _item(id)
		if not raw.tags.has(DataEnums.ItemTag.FOOD) or raw.cooks_into.is_empty():
			continue
		var roasted := _item(raw.cooks_into)
		assert_gt(raw.spoil_s, 0.0, "%s spoils raw" % id)
		assert_gte(roasted.spoil_s, raw.spoil_s, "%s keeps no less roasted" % id)
		assert_lte(roasted.spoil_s, raw.spoil_s * 2.0, "%s: twice at most" % id)
		best = maxf(best, roasted.spoil_s / raw.spoil_s)
	assert_almost_eq(best, 2.0, 0.001)
	for id: StringName in [&"hutia_raw", &"iguana_raw"]:
		assert_eq(_item(id).spoil_s, _item(&"fish_raw").spoil_s, "%s keeps as raw fish does" % id)
	var tips := GameState.content.get_entry(&"dialogue", &"death_tips") as DialogueData
	var said: int = 0
	for state: DialogueStateData in tips.states:
		for line: DialogueLineData in state.lines:
			if line.text_es.contains("asado dura"):
				said += 1
				assert_string_contains(line.text_es, "hasta el doble")
				assert_string_contains(line.text_en, "up to twice")
	assert_eq(said, 2)


# --- the libreta ----------------------------------------------------------------------------------

# A stop is reached by raft, boat, board, turtle or swimming, and the libreta does not ask which: only
# the lines of a worn raft, read with that raft on the beach, may name it.
func test_the_libreta_s_arrival_lines_are_true_however_you_came() -> void:
	var words := RegEx.create_from_string("(?i)\\b(balsa|remo|remos|remé|raft|oar|oars|row|rowed|rowing)\\b")
	var lines := DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	var pools: Array[StringName] = [Libreta.LANDING, Libreta.MOURNING, Libreta.NIGHT, DeathCause.OTHER]
	for index: int in range(Libreta.FIRST_STOP, Journey.island_count() + 1):
		pools.append(StringName(Libreta.STOP_STATE % index))
	for pool: StringName in pools:
		for n: int in lines.count(pool):
			var line := lines.line_for(pool, 0, n)
			assert_null(words.search(line.text_es), line.text_es)
			assert_null(words.search(line.text_en), line.text_en)


# --- the trades' recipes -------------------------------------------------------------------------

func test_solo_dew_water_is_made_at_any_hour_and_says_so() -> void:
	_start()
	me.background_id = &"maestro"
	var hours := RegEx.create_from_string("(?i)madrugada|salga el sol|small-hours|sunrise|dawn|amanecer")
	for hour_s: float in [100.0, DayClock.MIDDAY_START_S + 30.0, 520.0]:
		WeatherManager.sky.start_at(hour_s)
		PeopleRig.empty_hands(me)
		me.inventory.add(&"cloth", 1)
		me.inventory.add(&"dry_grass", 1)
		assert_true(me.crafter.can_craft(_recipe(&"agua_de_sereno")), "at %d s" % int(hour_s))
	var recipe := _recipe(&"agua_de_sereno")
	var page := _item(&"cuaderno_maestra")
	for text: String in [recipe.description_es, recipe.description_en, page.description_es, page.description_en]:
		assert_null(hours.search(text), text)
	for text: String in [recipe.description_es, page.description_es]:
		assert_string_contains(text, "a cualquier hora")
	for text: String in [recipe.description_en, page.description_en]:
		assert_string_contains(text, "at any hour")


func test_solo_the_salted_catch_says_what_it_takes() -> void:
	_start()
	me.background_id = &"pescador"
	WeatherManager.sky.start_at(520.0)
	var recipe := _recipe(&"pescado_salao")
	for id: StringName in [&"fish_raw", &"lobster", &"crab_raw", &"conch", &"oysters"]:
		PeopleRig.empty_hands(me)
		me.inventory.add(id, 1)
		assert_eq(me.crafter.can_craft(recipe), id not in [&"conch", &"oysters"], "%s at night, with no salt" % id)
	for text: String in [recipe.description_es, _teaches(&"ramon_la_nasa_done_teach").text_es, _teaches(&"ramon_watched_ramon_la_nasa_done_3").text_es]:
		assert_string_contains(text, "langosta o")
		assert_false(text.contains("lo que saques del mar") or text.contains("al sol") or text.contains("pa'l sol"), text)
	for text: String in [recipe.description_en, _teaches(&"ramon_la_nasa_done_teach").text_en, _teaches(&"ramon_watched_ramon_la_nasa_done_3").text_en]:
		assert_string_contains(text, "lobster or crab")
		assert_false(text.contains("whatever you take from the sea") or text.contains("in the sun"), text)
	var catch := GameState.content.get_entry(&"items", &"pescado_salao") as ItemData
	assert_false(catch.description_es.contains("al sol") or catch.description_en.contains("in the sun"), "no card says the sun dried it")


func _teaches(id: StringName) -> DialogueLineData:
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"ramon_talk") as DialogueData).states:
		for line: DialogueLineData in state.lines:
			if line.id == id:
				return line
	return null


# --- what a tool is for ---------------------------------------------------------------------------

func _phrase(capability: DataEnums.Capability, locale: String) -> String:
	return HudText.load_default().tool_phrase(capability, locale)


# The compass and the charts hold the course together, and each says it wants the other.
func test_solo_the_compass_and_the_charts_hold_the_course_together() -> void:
	var crossing := CrossingRig.make(self, &"tarp_sail", 1, 100.0, 60.0)
	var rider := crossing.body_of(1)
	rider.background_id = &"pescador"
	for bag: Array in [[&"compass"], [&"charts"], [&"compass", &"charts"], [&"compass", &"cartas_de_caridad"]]:
		PeopleRig.empty_hands(rider)
		for id: StringName in bag:
			rider.inventory.add(id, 1)
		assert_eq(crossing.drift.is_navigator(rider), bag.size() == 2, "%s" % [bag])
	assert_string_contains(_phrase(DataEnums.Capability.STEER, "es"), "con las cartas, aguantas el rumbo")
	assert_string_contains(_phrase(DataEnums.Capability.STEER, "en"), "with the charts, you hold the course")
	assert_string_contains(_phrase(DataEnums.Capability.NAVIGATE_STREAM, "es"), "con la brújula, aguantas el rumbo")
	assert_string_contains(_phrase(DataEnums.Capability.NAVIGATE_STREAM, "en"), "with the compass, you hold the course")


# What a recipe asks for with CRAFT_BLADE is a knife, by its name, wherever the phrase is read.
func test_a_recipe_that_wants_a_knife_says_a_knife() -> void:
	var words := HudText.load_default()
	for id: StringName in GameState.content.list_ids(&"items"):
		if _item(id).capabilities.has(DataEnums.Capability.CRAFT_BLADE):
			assert_true(id in [&"knife", &"cuchillo_abuelo"], "%s is no knife" % id)
	assert_string_contains(_phrase(DataEnums.Capability.CRAFT_BLADE, "es"), "cuchillo")
	assert_string_contains(_phrase(DataEnums.Capability.CRAFT_BLADE, "en"), "knife")
	assert_eq(words.refusal(&"condition", "es") % _phrase(DataEnums.Capability.CRAFT_BLADE, "es"), "Te falta con qué cortar a cuchillo.")
	assert_eq(words.refusal(&"condition", "en") % _phrase(DataEnums.Capability.CRAFT_BLADE, "en"), "You need something to do knife work.")


# The sunglasses do nothing for Calor: they are for the binoculars in the glare.
func test_the_sunglasses_promise_the_glare_and_no_shade() -> void:
	_start()
	me.inventory.add(&"sunglasses", 1)
	me.inventory.wear(_slot_of(me, &"sunglasses"))
	assert_gte(me.inventory.capability_slot(DataEnums.Capability.GLARE_PROTECTION), 0, "worn")
	assert_eq(Equipo.factor(me, ModifierData.Stat.HEAT_GAIN, ModifierData.Context.ON_LAND), 1.0)
	assert_eq(_phrase(DataEnums.Capability.GLARE_PROTECTION, "es"), "mirar con la resolana")
	assert_eq(_phrase(DataEnums.Capability.GLARE_PROTECTION, "en"), "see in the glare")


# Every sentence that names a tool shows whole: two rows of the notice, one of the strip's line.
func test_every_tool_sentence_fits_its_row() -> void:
	var words := HudText.load_default()
	for capability: DataEnums.Capability in words.tool_phrases:
		for locale: String in ["es", "en"]:
			var said: String = words.refusal(&"condition", locale) % words.tool_phrase(capability, locale)
			assert_lte(Letra.wrap(said, HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, said)
	for locale: String in ["es", "en"]:
		assert_lte(HudStyle.text_px(words.refusal(&"condition", locale) % _phrase(DataEnums.Capability.CRAFT_BLADE, locale)), InventoryStrip.LINE_WIDTH_PX)


# --- the notes ------------------------------------------------------------------------------------

func _note(id: StringName) -> Apunte:
	return ApuntesTable.standard().row_for(id)


# The guard's own walk: marked all the way to the point and while he searches it, never on his round.
func test_solo_the_guard_is_marked_while_he_heads_for_a_point() -> void:
	var rig := CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	var guard := rig.creature(&"shore_soldier", Vector2i(3, 4))
	(guard.brain as SearchCapture).patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	(guard.brain as SearchCapture).lost_at = Vector2i(3, 14)
	var walked: float = 0.0
	var marked: float = 0.0
	var searched: bool = false
	for step: int in 200:
		var from: Vector2 = guard.position
		rig.run(STEP_S)
		var state: StringName = ApuntesKeeper.state_of(guard)
		searched = searched or state == &"POINT_SEARCH"
		if state == &"POINT_SEARCH":
			assert_true(_note(&"shore_soldier").mark_states.has(state))
		if not searched:
			walked += from.distance_to(guard.position)
			marked += from.distance_to(guard.position) if _note(&"shore_soldier").mark_states.has(state) else 0.0
	assert_true(searched, "he got there")
	assert_gt(walked, 8.0 * TILE)
	assert_almost_eq(marked, walked, 0.01, "the whole walk")
	assert_false(_note(&"shore_soldier").mark_states.has(&"WALK"), "his round is not a point")


# The night crab's own evening: it goes for the food on the ground, not for the bag, and what is marked is
# the crab about to pinch and the crab that chases.
func test_solo_the_crab_s_note_tells_the_crab_there_is() -> void:
	var note := _note(&"land_crab")
	var rig := CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.NIGHT
	var crab := rig.creature(&"land_crab", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 16))
	body.inventory.add(&"fish_raw", 2)
	body.inventory.add(&"mango", 1)
	var seen: Dictionary[StringName, bool] = {}
	for step: int in 100:
		rig.run(STEP_S)
		if crab.position.distance_to(body.global_position) > 3.0 * TILE:
			seen[ApuntesKeeper.state_of(crab)] = true
	assert_eq(seen.keys(), [&"WANDER"], "a full bag does not call it")
	rig.pickup(&"fish_raw", 1, Vector2i(3, 4))
	crab.position = CreatureRig.center(Vector2i(3, 9))
	rig.run(STEP_S)
	assert_eq(ApuntesKeeper.state_of(crab), &"SEEK", "food on the ground does")
	assert_false(note.mark_states.has(&"SEEK"), "which is nobody's business yet")
	body.global_position = crab.position + Vector2(TILE, 0.0)
	rig.run(STEP_S)
	assert_eq(ApuntesKeeper.state_of(crab), &"PINCH")
	assert_true(note.mark_states.has(&"PINCH"), "about to pinch: marked before it lands")
	assert_true(note.mark_states.has(&"CHASE"))
	assert_string_contains(note.text_es, "comida")
	assert_false(note.text_es.contains("mira lo que tú cargas"))
	assert_false(note.text_en.contains("eyes what you carry"))


# The note is one of the page's rows, no longer than the longest there was.
func test_the_two_notes_are_no_longer_than_the_others() -> void:
	var longest: Dictionary[String, int] = {}
	for row: Apunte in ApuntesTable.standard().rows:
		if row.creature_id in [&"land_crab", &"shore_soldier"]:
			continue
		for field: String in ["text_es", "text_en", "perk_es", "perk_en"]:
			longest[field] = maxi(longest.get(field, 0), String(row.get(field)).length())
	for id: StringName in [&"land_crab", &"shore_soldier"]:
		for field: String in longest:
			assert_lte(String(_note(id).get(field)).length(), longest[field], "%s of %s" % [field, id])
