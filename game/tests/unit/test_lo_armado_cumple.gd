extends GutTest
## lo-armado-cumple: what the cards of lamps, traps, structures and gear promise, and the code keeps.
## Pure logic and scenes stepped by hand; nothing here needs a second player. The whole-run checks are
## in test_lo_armado_cumple_solo.gd and what a client sees in test_lo_armado_cumple_net.gd.

const NIGHT := DataEnums.DayPhase.NIGHT
const TILE: float = CreatureNav.TILE
const T := DataEnums.Terrain
const ST := DataEnums.Status
const FISH: StringName = &"fish_raw"
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const ITEM_SCENE: PackedScene = preload("res://scenes/items/world_item.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const CATCHER_SCENE: PackedScene = preload("res://scenes/structures/rain_catcher.tscn")
const PIT_SCENE: PackedScene = preload("res://scenes/structures/hueco.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")

var hud_text: HudText = load("res://resources/hud_text.tres") as HudText


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _rig() -> CreatureRig:
	var rig := CreatureRig.make(self)
	rig.world.phase = NIGHT
	return rig


func _light(rig: CreatureRig, id: StringName, cell: Vector2i) -> LightSpot:
	var spot := LightSpot.new()
	spot.use_kind(LightTuning.standard().kind_of(id))
	spot.position = CreatureRig.center(cell)
	rig.root.add_child(spot)
	return spot


# How near `creature` came to `at` in `seconds`, in tiles.
func _nearest(rig: CreatureRig, creature: Creature, at: Vector2, seconds: float) -> float:
	var nearest: float = INF
	for step: int in roundi(seconds / CreatureRig.STEP_S):
		rig.run(CreatureRig.STEP_S)
		nearest = minf(nearest, creature.position.distance_to(at) / TILE)
	return nearest


# --- lamps and the beach's crabs ---------------------------------------------------------------

func test_solo_the_beach_crab_keeps_out_of_lamp_light() -> void:
	for id: StringName in [&"chismosa", &"torch"]:
		var kind: LightKind = LightTuning.standard().kind_of(id)
		var rig := _rig()
		var body := rig.player(Vector2i(3, 16))
		var food := rig.pickup(&"coco", 3, Vector2i(2, 16))
		var lamp := _light(rig, id, Vector2i(3, 16))
		var crab := rig.creature(&"land_crab", Vector2i(3, 8))
		var nearest: float = _nearest(rig, crab, lamp.position, 90.0)
		assert_gte(nearest, kind.crab_radius_tiles - 0.001, "%s: no closer than its light" % id)
		assert_eq(food.count, 3, "%s: what lies in the light is left" % id)
		assert_eq(body.meters.health, 100.0, "%s: and whoever holds it is not pinched" % id)


func test_solo_the_beach_crab_still_steals_in_the_dark_and_beyond_the_lamp() -> void:
	var rig := _rig()
	var near := rig.pickup(&"coco", 3, Vector2i(3, 13))
	var far := rig.pickup(&"coco", 3, Vector2i(3, 3))
	_light(rig, &"chismosa", Vector2i(3, 15))
	rig.creature(&"land_crab", Vector2i(3, 9))
	rig.run(90.0)
	assert_eq(near.count, 3, "the nearer food is by the lamp")
	assert_lt(far.count, 3, "so it goes for what lies in the dark")


func test_solo_a_crab_caught_in_the_light_leaves_and_a_chase_ends_at_it() -> void:
	var rig := _rig()
	var body := rig.player(Vector2i(3, 16))
	var crab := rig.creature(&"land_crab", Vector2i(3, 15))
	rig.run(1.2)
	assert_lt(body.meters.health, 100.0, "in the dark it pinches")
	assert_eq((crab.brain as NightThief).chase_target, body)
	var left: float = body.meters.health
	var lamp := _light(rig, &"chismosa", Vector2i(3, 16))
	rig.run(0.1)
	assert_eq(crab.state_name(), &"LIGHT_FLEE", "the lamp lit beside it sends it off")
	rig.run(3.0)
	assert_gte(crab.position.distance_to(lamp.position) / TILE, 2.9, "out of the light")
	rig.run(30.0)
	assert_eq(body.meters.health, left, "and it does not come back for them")


func test_a_ship_rat_minds_only_a_fire() -> void:
	# los-ratones: the rats' rule and card name a fire's light, never a lamp's.
	var rig := _rig()
	var food := rig.pickup(&"coco", 3, Vector2i(3, 12))
	_light(rig, &"torch", Vector2i(3, 12))
	rig.creature(&"rata", Vector2i(3, 9))
	rig.run(35.0)
	assert_lt(food.count, 3, "it takes food by a lamp")
	var by_fire := _rig()
	var kept := by_fire.pickup(&"coco", 3, Vector2i(3, 12))
	by_fire.fire(Vector2i(3, 12))
	by_fire.creature(&"rata", Vector2i(3, 9))
	by_fire.run(35.0)
	assert_eq(kept.count, 3, "never by a fire")


# --- the sea takes what lies, not what floats ----------------------------------------------------

# An offline session with its lone player standing still, on `ground` when it is given.
func _session(ground: GridTerrain = null) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var me := session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	if ground != null:
		session.terrain = ground
		me.terrain = ground
	return session


func test_solo_the_king_tide_leaves_a_tied_bundle_and_a_closed_cooler() -> void:
	var built := IslandLayout.build(SANDBAR)
	var session := _session(built.terrain)
	session.run_record.set_flag(MareaViva.FLAG)
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, built, 7)
	session.climate.time_of_day_s = 200.0
	keeper.step()
	var afloat: Array[WorldItem] = []
	for id: StringName in [&"jaba_amarrada", &"nevera_cerrada", &"nevera"]:
		afloat.append(session.spawn_pickup(id, 1, IslandLayout.cell_center(keeper.flood[afloat.size()])))
	var lost := session.spawn_pickup(&"rope", 2, IslandLayout.cell_center(keeper.flood[3]))
	session.climate.time_of_day_s = 280.0
	keeper.step()
	assert_true(keeper.king, "the king tide is in")
	assert_true(lost.is_queued_for_deletion(), "what is loose goes")
	for item: WorldItem in afloat:
		assert_false(item.is_queued_for_deletion(), "%s floats where it was left" % item.item_id)
		var cell := Vector2i((item.position / TILE).floor())
		assert_eq(keeper.live.cells[cell], T.SHALLOWS, "in water a player wades to it")
	assert_eq(keeper.washed_count, 1)


func test_solo_a_flooded_pit_keeps_the_tied_bundle_and_what_is_in_it() -> void:
	var pit := PIT_SCENE.instantiate() as Hueco
	add_child_autofree(pit)
	var cans := InventorySlot.new()
	cans.item_id = &"canned_food"
	cans.count = 2
	var tied: Array[InventorySlot] = [cans]
	assert_true(pit.contents.add_bundle(&"jaba_amarrada", tied))
	pit.contents.add(&"rope", 1)
	assert_eq(pit.wash_away(), 1, "the rope alone")
	assert_eq(pit.buried_ids(), [&"jaba_amarrada"] as Array[StringName])
	assert_eq(pit.contents.slots.filter(func(slot: InventorySlot) -> bool: return not slot.is_empty())[0].bundle[0].count, 2, "with its two cans")


# What floats stays, so the warning speaks of what lies loose.
func test_the_king_tides_warning_speaks_of_what_is_loose() -> void:
	assert_string_contains(hud_text.line(&"marea_viva_coming", "es"), "suelto")
	assert_string_contains(hud_text.line(&"marea_viva_coming", "en"), "loose")


# --- rain is rain ----------------------------------------------------------------------------------

func test_solo_the_hurricanes_rain_fills_the_catcher() -> void:
	for id: StringName in GameState.content.list_ids(&"weather"):
		var weather := GameState.content.get_entry(&"weather", id) as WeatherData
		var catcher := CATCHER_SCENE.instantiate() as RainCatcher
		catcher.climate = ClimateState.new()
		add_child_autofree(catcher)
		catcher.climate.weather_id = id
		catcher.climate.rain = weather.rain
		catcher.advance(catcher.tuning.rain_fill_s + 0.5)
		assert_eq(catcher.cups, 1 if weather.rain else 0, "%s: a cup when it rains and only then" % id)
		if not weather.rain:
			assert_eq(catcher.wait_key(null), &"wait_catcher_dry", String(id))
	var full := CATCHER_SCENE.instantiate() as RainCatcher
	full.climate = ClimateState.new()
	add_child_autofree(full)
	full.climate.weather_id = &"huracan"
	full.climate.rain = true
	assert_eq(full.wait_key(null), &"wait_catcher_rain", "and its line says it is filling")


# --- the rack and what is rotten --------------------------------------------------------------------

func _rack() -> Tendedero:
	var rack := Tendedero.new()
	add_child_autofree(rack)
	rack.set_physics_process(false)
	rack.climate = ClimateState.new()
	rack.climate.phase = DataEnums.DayPhase.DAY
	return rack


# A body with one `id` in hand with `left_s` of freshness.
func _holder(id: StringName, left_s: float) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	body.auto_advance = false
	add_child_autofree(body)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(id, 1, -1, left_s)
	body.held_slot = 0
	return body


func test_solo_what_is_rotten_is_not_hung() -> void:
	var rack := _rack()
	var body := _holder(FISH, 0.0)
	assert_eq(Spoilage.state_at(body, 0), Spoilage.State.PODRIDO)
	assert_eq(rack.point_prompt(body), &"", "nothing is offered")
	assert_eq(rack.wait_key(body), &"wait_rack_refused", "and the rack says why")
	rack.interactable.interacted.emit(body)
	assert_eq(rack.count, 0)
	assert_eq(body.inventory.count_id(FISH), 1, "it stays in the hand")
	var late := _holder(FISH, 1.0)
	assert_eq(rack.point_prompt(late), Tendedero.PROMPT_HANG, "one second fresh still hangs")
	for key: StringName in [&"wait_rack_refused", &"wait_rack_rotten"]:
		assert_ne(hud_text.line(key, "es"), hud_text.line(key, "en"), "%s in both languages" % key)


func test_solo_what_rots_on_the_line_says_so_and_comes_down() -> void:
	var rack := _rack()
	var body := _holder(FISH, 30.0)
	rack.interactable.interacted.emit(body)
	assert_eq(rack.count, 1)
	assert_eq(rack.wait_key(body), &"wait_rack_sun")
	rack.climate.phase = NIGHT
	rack.advance(29.0)
	assert_eq(rack.wait_key(body), &"wait_rack_dark")
	rack.advance(2.0)
	assert_true(rack.rotten)
	rack.climate.phase = DataEnums.DayPhase.DAY
	rack.advance(500.0)
	assert_false(rack.dried, "the sun is no use to it now")
	assert_eq(rack.wait_key(body), &"wait_rack_rotten", "it no longer promises the sun")
	assert_eq(rack.point_prompt(body), Tendedero.PROMPT_TAKE)
	rack.interactable.interacted.emit(body)
	assert_eq(rack.count, 0)
	assert_eq(Spoilage.state_at(body, 0), Spoilage.State.PODRIDO, "taken down as it is")
	assert_false(rack.rotten, "the line is free")
	var fresh := _holder(FISH, -1.0)
	assert_eq(rack.point_prompt(fresh), Tendedero.PROMPT_HANG, "for a sound one")


func test_solo_no_rain_dries_the_catch() -> void:
	for id: StringName in GameState.content.list_ids(&"weather"):
		var weather := GameState.content.get_entry(&"weather", id) as WeatherData
		if not weather.rain:
			continue
		var rack := _rack()
		rack.interactable.interacted.emit(_holder(FISH, -1.0))
		rack.climate.weather_id = id
		rack.climate.rain = true
		var before: float = rack.dry_left_s
		rack.advance(20.0)
		assert_eq(rack.dry_left_s, before, "%s: nothing dries in its rain" % id)
		assert_eq(rack.wait_key(null), &"wait_rack_dark", String(id))


# --- hands, bare and gloved ---------------------------------------------------------------------------

func _pick(body: PlayerBody, id: StringName) -> void:
	var item := ITEM_SCENE.instantiate() as WorldItem
	item.item_id = id
	item.position = body.global_position
	body.get_parent().add_child(item)
	item._on_interacted(body)


func test_solo_worn_gloves_keep_the_guao_off() -> void:
	var bare := _session().body(CoopSession.HOST_ID)
	bare.inventory.add(&"gloves", 1)
	_pick(bare, &"guao")
	assert_true(bare.meters.has_status(ST.SUNBURN), "gloves in the bag: it burns")
	var gloved := _session().body(CoopSession.HOST_ID)
	gloved.inventory.add(&"gloves", 1)
	assert_true(Equipo.toggle(gloved.inventory, 0), "the gloves go on")
	_pick(gloved, &"guao")
	assert_eq(gloved.inventory.count_id(&"guao"), 1, "it is picked")
	assert_false(gloved.meters.has_status(ST.SUNBURN), "and the hand is whole")


# The oysters' card and the place they grow in teach the same thing: gloves, for a knife saves nobody.
func test_solo_the_oyster_roots_ask_for_gloves_and_not_for_a_knife() -> void:
	var me := _session().body(CoopSession.HOST_ID)
	me.inventory.add(&"knife", 1)
	me.held_slot = 0
	_pick(me, &"oysters")
	assert_eq(me.inventory.count_id(&"oysters"), 1, "a knife is not asked for")
	assert_true(me.meters.has_status(ST.BLEEDING), "and it does not keep the hand from the cut")
	var place := GameState.content.get_entry(&"pois", &"ostionera") as PoiData
	assert_string_contains(place.description_es, "guantes")
	assert_string_contains(place.description_en, "gloves")
	assert_false(place.description_es.contains("cuchillo") or place.description_en.contains("knife"), "so the place promises no knife")


# --- the man o' war ---------------------------------------------------------------------------------------

func test_solo_a_bare_hand_that_kills_a_man_o_war_is_stung() -> void:
	for tool: StringName in [&"", &"driftwood", &"knife", &"spear"]:
		var rig := _rig()
		var jelly := rig.creature(&"aguaviva", Vector2i(7, 10))
		var body := rig.player(Vector2i(6, 10))
		if tool != &"":
			body.inventory.add(tool, 1)
			body.held_slot = 0
		var pelea := Pelea.new()
		var struck: Array[Node] = [jelly]
		assert_eq(pelea.swing(body, struck, 0.0), Pelea.Outcome.KILLED, "'%s': one blow does it" % tool)
		var bare: bool = Pelea.weapon_of(body) == null
		assert_eq(body.meters.has_status(ST.STUNG), bare, "'%s': only a bare hand is stung" % tool)
		assert_eq(body.meters.health < 100.0, bare, "'%s': and hurt" % tool)


func test_solo_a_blade_that_breaks_in_the_blow_is_no_bare_hand() -> void:
	for tool: StringName in [&"knife", &"spear", &"broken_bottle"]:
		var rig := _rig()
		var jelly := rig.creature(&"aguaviva", Vector2i(7, 10))
		var body := rig.player(Vector2i(6, 10))
		body.inventory.add(tool, 1, 1)
		body.held_slot = 0
		var struck: Array[Node] = [jelly]
		assert_eq(Pelea.new().swing(body, struck, 0.0), Pelea.Outcome.KILLED, String(tool))
		assert_eq(body.inventory.count_id(tool), 0, "%s: that was its last use" % tool)
		assert_false(body.meters.has_status(ST.STUNG), "%s: and it was the blade that struck" % tool)


# --- a light that would go nowhere stays in the hand --------------------------------------------------------

func _by_the_sea() -> CoopSession:
	var grid := GridTerrain.new()
	grid.default_terrain = T.DEEP
	grid.fill_rect(Rect2i(0, 0, 20, 10), T.BEACH)
	return _session(grid)


func test_solo_a_flare_is_not_wasted_on_the_water() -> void:
	var session := _by_the_sea()
	var me := session.body(CoopSession.HOST_ID)
	var keeper := LightKeeper.of(session)
	keeper.set_physics_process(false)
	me.inventory.add(&"flare", 1)
	me.position = Vector2(25.5, 5.5) * TILE
	keeper.set_facing(me, Vector2.RIGHT)
	assert_eq(ItemUser.check(me, 0, 0, me), ItemUser.Reason.FLARE_LOST)
	assert_false(session.use_for(CoopSession.HOST_ID, 0, 0, 0), "not thrown")
	assert_eq(me.inventory.count_id(&"flare"), 1, "and not spent")
	assert_eq(keeper.flares_left_s().size(), 0)
	keeper.set_facing(me, Vector2.LEFT)
	assert_eq(ItemUser.check(me, 0, 0, me), ItemUser.Reason.OK, "facing the land it flies")
	assert_true(session.use_for(CoopSession.HOST_ID, 0, 0, 0))
	assert_eq(me.inventory.count_id(&"flare"), 0)
	assert_eq(keeper.flares_left_s().size(), 1)


# A swimmer far out who faces the beach is refused too, so the line may not send them to face it: what
# mends it, near or far, is to come closer, for whoever swims to the beach faces it.
func test_solo_the_line_of_a_flare_that_would_be_lost_is_true_far_from_the_beach() -> void:
	var session := _by_the_sea()
	var me := session.body(CoopSession.HOST_ID)
	var keeper := LightKeeper.of(session)
	keeper.set_physics_process(false)
	me.inventory.add(&"flare", 1)
	me.position = Vector2(35.5, 5.5) * TILE
	keeper.set_facing(me, Vector2.LEFT)
	assert_eq(ItemUser.check(me, 0, 0, me), ItemUser.Reason.FLARE_LOST, "facing the beach from 15 tiles out")
	assert_string_contains(hud_text.refusal(&"flare_lost", "es"), "Acércate a tierra")
	assert_string_contains(hud_text.refusal(&"flare_lost", "en"), "closer to land")
	me.position = Vector2(26.5, 5.5) * TILE
	assert_eq(ItemUser.check(me, 0, 0, me), ItemUser.Reason.OK, "closer in, as the line says, it flies")


func test_solo_one_flare_too_many_stays_in_the_hand() -> void:
	var session := _by_the_sea()
	var me := session.body(CoopSession.HOST_ID)
	var keeper := LightKeeper.of(session)
	keeper.set_physics_process(false)
	me.position = Vector2(5.5, 5.5) * TILE
	for i: int in FlareTuning.standard().max_burning:
		keeper.throw_flare(me, 2.0, 30.0)
	me.inventory.add(&"flare", 1)
	assert_eq(ItemUser.check(me, 0, 0, me), ItemUser.Reason.FLARES_ENOUGH)
	assert_false(session.use_for(CoopSession.HOST_ID, 0, 0, 0))
	assert_eq(me.inventory.count_id(&"flare"), 1)


func test_solo_a_lamp_is_not_set_down_in_the_water_and_says_so() -> void:
	var session := _by_the_sea()
	var me := session.body(CoopSession.HOST_ID)
	LightKeeper.of(session).set_physics_process(false)
	for id: StringName in [&"chismosa", &"torch"]:
		me.inventory.slots[0].clear()
		me.inventory.add(id, 1)
		var item := GameState.content.get_entry(&"items", id) as ItemData
		var set_down: int = -1
		for i: int in item.uses.size():
			for effect: EffectData in item.uses[i].effects:
				if effect.kind == EffectData.Kind.DECOY and effect.param == LightKeeper.SET_PARAM:
					set_down = i
		assert_gte(set_down, 0, "%s is set down" % id)
		me.position = Vector2(25.5, 5.5) * TILE
		assert_eq(ItemUser.check(me, 0, set_down, me), ItemUser.Reason.LIGHT_WATER, String(id))
		me.position = Vector2(5.5, 5.5) * TILE
		assert_eq(ItemUser.check(me, 0, set_down, me), ItemUser.Reason.OK, String(id))


# The slot is dimmed while the button would refuse, and only then: what the check reads is where the
# player stands and faces, and nothing in the bag or the meters changes with that.
func test_solo_the_slot_of_a_flare_or_a_lamp_brightens_on_reaching_the_land() -> void:
	var session := _by_the_sea()
	var me := session.body(CoopSession.HOST_ID)
	var keeper := LightKeeper.of(session)
	keeper.set_physics_process(false)
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	me.position = Vector2(30.5, 5.5) * TILE
	keeper.set_facing(me, Vector2.RIGHT)
	me.inventory.add(&"flare", 1)
	me.inventory.add(&"chismosa", 1)
	hud.strip._process(0.0)
	for slot: int in 2:
		assert_true(hud.strip.slot_view(slot).dimmed, "%s: dimmed out at sea" % me.inventory.slots[slot].item_id)
	me.position = Vector2(5.5, 5.5) * TILE
	hud.strip._process(0.0)
	for slot: int in 2:
		assert_false(hud.strip.slot_view(slot).dimmed, "%s: bright ashore" % me.inventory.slots[slot].item_id)
	me.position = Vector2(20.5, 5.5) * TILE
	hud.strip._process(0.0)
	assert_true(hud.strip.slot_view(0).dimmed, "one step into the water, facing out: dimmed again")
	keeper.set_facing(me, Vector2.LEFT)
	hud.strip._process(0.0)
	assert_false(hud.strip.slot_view(0).dimmed, "turned to the beach the flare may fly")
	var passes: int = hud.strip.dimming_passes
	hud.strip._process(0.0)
	assert_eq(hud.strip.dimming_passes, passes, "and nothing is worked out again while nothing changed")


# A lamp in the hand of a wader is lit, and so is one dropped in the shallows: the line may not say that
# it gives no light in the water.
func test_solo_the_line_of_a_lamp_not_set_down_is_true_of_a_lamp() -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = T.SHALLOWS
	var session := _session(grid)
	var me := session.body(CoopSession.HOST_ID)
	var keeper := LightKeeper.of(session)
	keeper.set_physics_process(false)
	keeper.phase_override = NIGHT
	me.position = Vector2(5.5, 5.5) * TILE
	me.inventory.add(&"chismosa", 1)
	me.held_slot = 0
	keeper.step(0.1)
	assert_true(LightSpot.carried_by(me), "it is lit in the hand of whoever wades")
	assert_eq(ItemUser.check(me, 0, 0, me), ItemUser.Reason.LIGHT_WATER)
	assert_false(hud_text.refusal(&"light_water", "es").contains("alumbra"))
	assert_false(hud_text.refusal(&"light_water", "en").contains("light"))


func test_every_new_refusal_has_its_line_and_it_fits() -> void:
	for reason: ItemUser.Reason in [ItemUser.Reason.FLARE_LOST, ItemUser.Reason.FLARES_ENOUGH, ItemUser.Reason.LIGHT_WATER]:
		var key: StringName = InventoryStrip.REFUSAL_KEYS.get(reason, &"")
		assert_ne(key, &"", ItemUser.Reason.keys()[reason])
		for locale: String in ["es", "en"]:
			assert_ne(hud_text.refusal(key, locale), "", "%s in %s" % [key, locale])
			assert_lte(HudStyle.text_px(hud_text.refusal(key, locale)), HudNotice.TEXT_PX, "%s in %s: one row" % [key, locale])
	for key: StringName in [&"wait_nasa_robbed", &"wait_rack_rotten", &"wait_rack_refused"]:
		for locale: String in ["es", "en"]:
			assert_lte(Letra.balance(hud_text.line(key, locale), InteractPrompt.TEXT_PX).size(), 2, "%s in %s: two rows at most" % [key, locale])


# --- what the ground's recipes are for --------------------------------------------------------------------

func test_every_recipe_no_bench_lists_is_told_in_the_libreta() -> void:
	var session := _session()
	var me := session.body(CoopSession.HOST_ID)
	for locale: String in ["es", "en"]:
		var rows: PackedStringArray = Recetario.lines(me, false, hud_text, locale)
		var notes: PackedStringArray = Recetario.about(me, false, locale)
		assert_eq(notes.size(), rows.size(), "a note a row, in %s" % locale)
	var unread: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		if CraftList.offers(recipe) or CraftList.offers_on_raft(recipe) or not SitePlacer.grounds(recipe):
			continue
		var asks: Array[StringName] = recipe.ground_in_hand_ids.duplicate()
		asks.append_array(recipe.inputs.keys())
		for slot: InventorySlot in me.inventory.slots:
			slot.clear()
		for item_id: StringName in asks:
			me.inventory.add(item_id, 1)
		me.climate.weather_id = recipe.only_in_weather[0] if not recipe.only_in_weather.is_empty() else &"calm"
		if not Recetario.about(me, false, "es").has(recipe.get_description("es")):
			unread.append(id)
	assert_eq(unread, [] as Array[StringName], "each one's description is somewhere to be read")
