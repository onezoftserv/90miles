extends Node
## la-serie (build-verification "The card"): what this copy deals, one line a part, for tools/build/serie.py. It asks
## the game's own dice and never plays: no session, no network, no player. The source is asked with a two-line
## SceneTree that adds this node (serie.py), and an exported program as player.gd is, with an `override.cfg` that loads
## it as one more autoload; it prints the card and quits. On a phone, where an APK has no folder beside it, build.py
## makes it an autoload of the emulator's copy: it writes the card to the log on the first start, a slice a frame so
## the game goes on, and never quits.
##
## A card line is `<part> <how many run numbers> <hash>`: SHA-256, 16 digits, over every value the part read. A value
## never carries the run number itself, so two numbers that dealt the same would hash the same. The land and what
## lies on it read LAND_NUMBERS (generating an island takes a while); the rest read REST_NUMBERS.
## Not a test: none of the suite's holds (tests/hooks/pre_run.gd) are on.

const PREFIX: String = "SERIE-CARD "
const END: String = "end"
## A phone writes its card once: this file says it has.
const WRITTEN_PATH: String = "user://serie_card_written"
const HASH_DIGITS: int = 16
## How long it works before it lets a frame pass, where it must (a phone).
const SLICE_MS: int = 250
const DAYS: int = 4
const SQUALLS: int = 4
const LAUNCHES: int = 2
## The hours a fishing boat is asked in (IslandRoutes.ask_key), and the slots of the Aparecidos, that the card reads.
const ASK_KEYS: PackedInt32Array = [32, 60]
const PHANTOM_SLOTS: int = 8
## Who floats by a crossing is picked among the riders' peers.
const RIDERS: Array[int] = [1, 2, 3, 4]
const Sights: GDScript = preload("res://scenes/crossing/crossing_sights.gd")

var _tree: SceneTree = null
var _since_ms: int = 0
var _values: PackedStringArray = PackedStringArray()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var phone: bool = OS.has_feature("android")
	if phone and FileAccess.file_exists(WRITTEN_PATH):
		return
	await get_tree().process_frame
	var lines: PackedStringArray = await make(range(1, 4), range(1, 101), get_tree() if phone else null)
	for line: String in lines:
		print(PREFIX, line)
	print(PREFIX, END)
	if not phone:
		get_tree().quit(0 if lines.size() > 1 else 1)
		return
	FileAccess.open(WRITTEN_PATH, FileAccess.WRITE).store_string("written")


## The card over `land_numbers` (land and what lies on it) and `rest_numbers` (the rest): "serie <n>", then one line a
## part. With `tree` it lets a frame pass now and then. A part that read nothing is an error and the card is empty.
func make(land_numbers: Array, rest_numbers: Array, tree: SceneTree = null) -> PackedStringArray:
	_tree = tree
	_since_ms = Time.get_ticks_msec()
	var lines := PackedStringArray(["serie %d" % Serie.NUMBER])
	var land: PackedStringArray = PackedStringArray()
	var lies: PackedStringArray = PackedStringArray()
	await _islands(land_numbers, land, lies)
	_draws(rest_numbers, land, lies)
	var parts: Array = [["land", land_numbers.size(), land], ["lies", land_numbers.size(), lies]]
	for part: Array in [["pieces", _pieces], ["people", _people], ["weather", _weather], ["seas", _seas], ["loose", _loose]]:
		_values = PackedStringArray()
		for number: int in rest_numbers:
			(part[1] as Callable).call(number)
			await _breathe()
		parts.append([part[0], rest_numbers.size(), _values])
	for part: Array in parts:
		var values: PackedStringArray = part[2]
		if values.is_empty():
			push_error("serie: the part '%s' read nothing" % part[0])
			return PackedStringArray()
		lines.append("%s %d %s" % [part[0], part[1], "\n".join(values).sha256_text().substr(0, HASH_DIGITS)])
	# la-clave: the list every clave is said with. No number decides it; serie.py refuses a card in which it moved.
	var words: PackedStringArray = ClaveWords.standard().words
	lines.append("words %d %s" % [words.size(), " ".join(words).sha256_text().substr(0, HASH_DIGITS)])
	return lines


func _breathe() -> void:
	if _tree != null and Time.get_ticks_msec() - _since_ms >= SLICE_MS:
		await _tree.process_frame
		_since_ms = Time.get_ticks_msec()


# The land of every island on offer at each fork, and what lies on each: Journey.offers, IslandSource, and the static
# functions the island is furnished with.
func _islands(numbers: Array, land: PackedStringArray, lies: PackedStringArray) -> void:
	IslandSource.clear_cache()
	for number: int in numbers:
		for index: int in range(1, Journey.island_count() + 1):
			for id: StringName in Journey.offers(index, number):
				var resolved: Dictionary = IslandSource.resolve(id, index, number)
				var layout := resolved.get("layout") as IslandLayoutData
				if layout == null:
					push_error("serie: no island '%s'" % id)
					continue
				var text: String = IslandSource.text_of(resolved)
				if text.is_empty():
					# A drawn island as drawn: what it is made of.
					text = "drawn %s\n%s\n%s" % [layout.id, "\n".join(layout.rows), var_to_str(layout.set_piece_cells)]
				land.append("%d %s %s" % [index, id, text.sha256_text()])
				var built: IslandLayout = IslandLayout.build(layout)
				lies.append("%d %s" % [index, id])
				lies.append(var_to_str(BuriedCaches.pick_cells(built, BuriedCacheTable.standard(), BuriedCaches.layout_seed(layout, index))))
				lies.append(var_to_str(HeavyLoads.laid_cells(built, layout, index)))
				lies.append(var_to_str(Matas.plan_for(built, layout, index, IdentifyTuning.standard())))
				lies.append(var_to_str(NailonFinds.cells(built, layout, index, 4, NailonFinds.TUNING)))
				lies.append(var_to_str(InlandPieces.standing(built, number, index)))
				lies.append(var_to_str(SetPieceSites.standing(layout, number, index)))
				lies.append(var_to_str(SetPieceSites.ashore(built, number, index)))
				_more_lies(built, layout, number, index, lies)
				await _breathe()
		lies.append(var_to_str(PlantLooks.draw(number)))
# The rest of what is put on a generated island. Where the game makes a seed inside a keeper, which wants a session,
# the same seed is made here: the dice are the game's, but a change of the keeper's own line is not seen.
func _more_lies(built: IslandLayout, layout: IslandLayoutData, number: int, index: int, lies: PackedStringArray) -> void:
	var buried: Array[Vector2i] = BuriedCaches.pick_cells(built, BuriedCacheTable.standard(), BuriedCaches.layout_seed(layout, index))
	lies.append(var_to_str(HeavyLoads.pick(built, HeavyTable.standard(), HeavyLoads.layout_seed(layout, index), buried)))
	var salt := RandomNumberGenerator.new()
	salt.seed = BuriedCaches.layout_seed(layout, index) ^ FoodSpots.SEED_SALT
	lies.append(var_to_str(FoodSpots.salt_cells(built, FoodTuning.standard(), salt)))
	lies.append(var_to_str(Entierro.shore_cell(built, number, index, &"x")))
	lies.append(var_to_str(BotellaKeeper.pick_cell(built, number ^ (index * 7919) ^ BotellaKeeper.SEED_SALT, buried)))
	var kept: int = hash(Vector2i(number, index))
	lies.append(var_to_str(DominoKeeper.spots(built, DominoBoxTable.standard(), kept)))
	lies.append(var_to_str(ConsignaKeeper.spots(built, ConsignaTable.standard(), kept)))
	for id: StringName in _ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		lies.append("%s %s" % [id, IslandRoutes.nest_rolls(route, IslandRoutes.nest_seed(layout, index))])


# Which drawing of each island on offer comes up, and where the secret lies: cheap to ask, so of every number of the
# rest, not only of those whose land is generated.
func _draws(numbers: Array, land: PackedStringArray, lies: PackedStringArray) -> void:
	var content: ContentCatalog = GameState.content
	var boxes: DominoBoxTable = DominoBoxTable.standard()
	for number: int in numbers:
		lies.append(str(ManualPuzzle.island_for(ManualTuning.standard(), number)))
		for index: int in range(1, Journey.island_count() + 1):
			for id: StringName in Journey.offers(index, number):
				var drawn: ChainVariantData = null
				if content.has_entry(&"chains", id):
					drawn = ChainVariants.pick(content.get_entry(&"chains", id) as ChainData, index, number)
					var shape: IslandShapeRow = IslandShapes.row(id, number, index)
					land.append("%s %d %s" % [shape.id if shape != null else &"", IslandShapes.facing(id, number, index),
							",".join(ParajeDeck.dealt(id, number, index, content))])
				else:
					drawn = ChainVariants.pick_layout(content.get_entry(&"islands", id) as IslandLayoutData, index, number)
				land.append("%d %s %s" % [index, id, drawn.id if drawn != null else &""])
			land.append(var_to_str(SecretRun.piece_at(number, index, SecretTuning.standard())))
			for page: FoundPage in FoundPageTable.standard().pages:
				lies.append("%s %s" % [page.item_id, FoundPages.comes_up(page, number, index)])
			var box: int = hash(Vector2i(number, index))
			lies.append(var_to_str(DominoCode.roll(box, boxes.dials)))
			lies.append(var_to_str(boxes.contents(box, content)))
			lies.append(str(FavourLays.lay_seed(number, index, &"x", &"x")))


func _pieces(number: int) -> void:
	var content: ContentCatalog = GameState.content
	for index: int in range(1, Journey.island_count() + 1):
		var standing := PackedStringArray()
		for id: StringName in _ids(&"set_pieces"):
			if SetPieceSites.rolled(content.get_entry(SetPieceSites.SET_PIECES, id) as SetPieceData, number, index):
				standing.append(id)
		_values.append("%d %s %s %s" % [index, ",".join(standing), InlandPieces.piece_id(number, index, true), InlandPieces.piece_id(number, index, false)])
		var chain := _chain_of(index)
		if chain != null:
			_values.append("%s %s %s %s %s" % [
					Chalupa.stands(Chalupa.piece_of(ChalupaTuning.standard()), chain.family, number, index),
					Chapuzon.stands(Chapuzon.piece_of(ChapuzonTuning.standard()), chain.family, number, index),
					Humareda.stands(Humareda.piece_of(HumaredaTuning.standard()), chain.family, number, index),
					ConcursoKeeper.stands(ConcursoKeeper.piece_of(ConcursoTuning.standard()), chain, number, index),
					DroneKeeper.stands(DroneKeeper.piece_of(DroneTuning.standard()), chain, number, index)])
		_values.append("%s %s %s" % [DominoNight.stands(DominoNight.piece(), number, index, index == Journey.island_count()),
				var_to_str(DroneKeeper.come_after_s(DroneTuning.standard(), number, index)),
				var_to_str(Humareda.light_after(HumaredaTuning.standard(), number, index))])
	_values.append(var_to_str(SecretPlan.roll(number, SecretTuning.standard())))


func _people(number: int) -> void:
	var content: ContentCatalog = GameState.content
	var plan: Dictionary[StringName, int] = CompanionLot.plan_for(number, content)
	for id: StringName in _ids(&"npcs"):
		var npc := content.get_entry(&"npcs", id) as NpcData
		var stands := PackedStringArray()
		for rule: NpcSpawnRuleData in npc.spawn_rules:
			if rule != null and rule.rolled:
				for index: int in range(1, Journey.island_count() + 1):
					stands.append("1" if NpcPlacement.rolls_in(id, rule, number, index) else "0")
		_values.append("%s %d %d %s" % [id, plan.get(id, -1), CompanionLot.own_island(number, npc), "".join(stands)])
		var boats: SmugglersData = SmugglersData.of(id)
		if boats != null:
			var deals := PackedStringArray()
			for index: int in range(1, Journey.island_count() + 1):
				deals.append(str(boats.rolls_deal(number, id, index)))
			_values.append("%s %s %s" % [id, boats.turns_up(number, id), ",".join(deals)])
		var inspector: InspectorData = InspectorData.of(id)
		if inspector != null:
			_values.append("%s %s" % [id, inspector.turns_up(number, id)])
		var crew: BalserosData = BalserosData.of(id)
		if crew != null:
			var camps := PackedStringArray()
			for index: int in range(1, Journey.island_count() + 1):
				camps.append(str(BalserosKeeper.camps(crew, number, index, &"")))
			_values.append("%s %s %s" % [id, ",".join(crew.mates(number, id)), ",".join(camps)])


func _weather(number: int) -> void:
	var content: ContentCatalog = GameState.content
	var sky: WorldSky = WorldSky.from_catalog(content)
	sky.weather.seed_rolls(number)
	for index: int in range(1, Journey.island_count() + 1):
		var chain := _chain_of(index)
		var family: int = chain.family if chain != null else WeatherCycle.NO_FAMILY
		sky.weather.family_source = func() -> int: return family
		# As the game does (GameShell, travel.islands_reached): the dice of a phase are each island's own.
		sky.weather.islands_source = func() -> int: return index
		for day: int in range(1, DAYS + 1):
			for phase: int in DataEnums.DayPhase.values():
				sky.weather.apply(WeatherCycle.DEFAULT_ID, 0.0, &"", -1.0)
				sky.weather.on_phase_started(phase as DataEnums.DayPhase, day)
				var fell: WeatherData = sky.weather.pending if sky.weather.pending != null else sky.weather.current
				_values.append("%d %s" % [WeatherCycle.roll_seed(number, day, phase as DataEnums.DayPhase, sky.weather.islands_reached()), fell.id])
	for nth: int in SQUALLS:
		_values.append(var_to_str(SquallPressure.goal_for(sky.weather.pressure.tuning, number, nth)))
	var red: MareaRoja = MareaRoja.standard()
	var spring: MareaViva = MareaViva.standard()
	_values.append("%s %s %s %s" % [red.strikes(number), var_to_str(red.families), spring.strikes(number), var_to_str(spring.layout_ids)])
	# The sky of the night lesson.
	for day: int in range(1, DAYS + 1):
		_values.append(var_to_str(PolarisSky.turn_at(LeccionTuning.standard(), number, day, DayClock.HOUR_S)))


func _seas(number: int) -> void:
	var content: ContentCatalog = GameState.content
	var sky: WorldSky = WorldSky.from_catalog(content)
	var tuning: CrossingTuning = CrossingTuning.standard()
	var record := RunRecord.new()
	var last: int = Journey.island_count()
	var routes: Array[StringName] = _ids(&"routes")
	for left: int in range(1, last + 1):
		var chain := _chain_of(left)
		var band: DataEnums.DistanceBand = chain.distance_band if chain != null else DataEnums.DistanceBand.COAST
		# One route a crossing by turns, so every route is dealt and the card stays quick.
		var id: StringName = routes[(number + left) % routes.size()]
		var route := content.get_entry(&"routes", id) as RouteData
		var dice: RandomNumberGenerator = SeaDice.for_launch(record, number, left, id)
		var plan: CrossingPlan = CrossingPlan.roll(route, band, sky, dice, tuning, 1, Journey.stage(left), left == last, left)
		_values.append(var_to_str(plan.to_array()))
		for sight: Dictionary in Sights.roll(plan, number, left, RIDERS, SeaSightTable.standard()):
			_values.append("%s %s %s %d" % [(sight["sight"] as SeaSightData).id, var_to_str(sight["time_s"]), var_to_str(sight["lane"]), sight["peer"]])
		for route_id: StringName in routes:
			for key: int in ASK_KEYS:
				_values.append(str(IslandRoutes.carrier_stops(content.get_entry(&"routes", route_id) as RouteData, number, key)))
		for before: int in LAUNCHES:
			for route_id: StringName in routes:
				_values.append(str(SeaDice.seed_for(number, left, route_id, before)))


## Every act of RunDice the card reads, an act that names a thing with "x" for the thing. test_la_serie_solo.gd reads
## the code for the acts it passes and fails on one that is missing here.
func acts() -> Array[String]:
	return [String(CatchThief.THEFT_ACT), String(HiddenAmbush.GRAB_ACT), String(HandWork.CAST_ACT),
		String(HandWork.SPEAR_ACT), String(HandWork.LINE_ACT), EffectApplier.EFFECT_ACT % "x", EffectApplier.GROUP_ACT % "x",
		Lectura.PAGE_ACT % "x", String(TrapKeeper.TRAP_ACT), String(Suertes.HAND_ACT), String(LeccionRole.LESSON_ACT),
		String(Chest.CHEST_ACT), String(Nasa.NASA_ACT)]


func _loose(number: int) -> void:
	var content: ContentCatalog = GameState.content
	var every: Array[String] = acts()
	var animo: AnimoTuning = AnimoTuning.load_default()
	for slot: int in PHANTOM_SLOTS:
		var seen: Aparecidos.Phantom = Aparecidos.in_slot(number, 1, slot, animo)
		_values.append("-" if seen == null else "%d %s %d %s %s" % [seen.kind, var_to_str(seen.offset), seen.octant, var_to_str(seen.band), var_to_str(seen.start_s)])
	for index: int in range(1, Journey.island_count() + 1):
		for act: String in every:
			_values.append(str(RunDice.seed_for(number, index, "0", act, 1)))
	var layout_id: StringName = Journey.island_id(1)
	_values.append("%d %d %d" % [CreatureSpawner.patrol_stream(number, layout_id).randi(), RaidDirector.raid_stream(number, layout_id).randi(), CreaturePosts.stream(number, layout_id).randi()])
	_values.append(str(CreatureSpawner.own_patrol_stream(number, layout_id, &"x").randi()))
	for id: StringName in _ids(&"creatures"):
		var creature := content.get_entry(&"creatures", id) as CreatureData
		_values.append("%s %d" % [id, CreatureSpawner.own_stream(number, layout_id, id).randi()])
		for rule: int in creature.spawn_rules.size():
			for phase: DataEnums.DayPhase in creature.spawn_rules[rule].phases:
				_values.append(str(CreatureSpawner.hour_stream(number, layout_id, id, rule, 1, phase).randi()))


# The chain of the journey's main line at island `index`, or null where it is a drawn island.
func _chain_of(index: int) -> ChainData:
	var id: StringName = Journey.island_id(index)
	return GameState.content.get_entry(&"chains", id) as ChainData if GameState.content.has_entry(&"chains", id) else null


# The ids of `type` in the order of their text: the same on every machine.
func _ids(type: StringName) -> Array[StringName]:
	var ids: Array[StringName] = []
	ids.assign(GameState.content.list_ids(type))
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return ids
