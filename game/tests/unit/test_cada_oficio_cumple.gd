extends GutTest
## cada-oficio-cumple: what the oficios, the tools, the keepsakes and the notes promise is what the
## run does. Rules on a bare session or on a CreatureRig, with exactly 1 player, offline, unless the
## promise is about a teammate (then a second body stands in the same session). What needs a whole run
## is in test_cada_oficio_cumple_solo.gd, what needs a second peer in test_cada_oficio_cumple_net.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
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
	for text: String in [item.description_es, item.description_en]:
		assert_true(text.to_lower().contains("sabor"), text)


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
