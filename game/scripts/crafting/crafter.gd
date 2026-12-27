class_name Crafter
extends Node
## Runs one RecipeData for its player (crafting-inventory "Recipes", "Workbench", "Shared builds"):
## a station craft takes the recipe's time at a workbench in reach (paying the recipe's work cost,
## if it has one, each second: rope-refining) and consumes inputs and tool wear only when it completes; a build-site recipe places a BuildSite the player then works.
## A ground recipe (crafting-inventory "Ground craft") needs no bench: the player's ground craft
## point, made here, is held where they stand and `make_on_ground` makes the structure.
## Host only: the host steps it from the player's physics frame. Clients never run it (they only
## read `ground_recipe` for the prompt).

signal crafted(recipe: RecipeData)

## cada-oficio-cumple: the raft's plain mend, whose pace every repair hold takes (`mend_factor`).
const MEND: StringName = &"raft_mend"

var body: PlayerBody

var _recipes: Dictionary[StringName, RecipeData] = {}
var _recipe: RecipeData = null
var _station: Node2D = null
var _site: BuildSite = null
var _elapsed_s: float = 0.0
# The known ground recipes, by id order; null until first asked, and after `register`.
var _ground: Variant = null

## The player's ground craft point.
var ground_point: GroundCraft = null
## enredado: what the net in the player's hand does where they stand.
var hand_work: HandWork = null
## The player's oficio (recetas-de-oficio): which recipes they know and their background's manía.
## Made in `_ready` on every peer.
var oficio: Oficio = null


func _ready() -> void:
	body = get_parent() as PlayerBody
	oficio = Oficio.new()
	oficio.name = Oficio.NODE_NAME
	oficio.body = body
	add_child(oficio)
	if body != null:
		ground_point = GroundCraft.new()
		ground_point.crafter = self
		ground_point.interacted.connect(_on_ground_held)
		add_child(ground_point)
		hand_work = HandWork.new()
		hand_work.crafter = self
		add_child(hand_work)
	# la-practica: finished work is practice (the host alone runs a Crafter's work).
	crafted.connect(_on_crafted)


## Makes `recipe` known without a file (tests).
func register(recipe: RecipeData) -> void:
	_recipes[recipe.id] = recipe
	_ground = null


## Every recipe this player can make (recetas-de-oficio): the content's recipe files and those
## registered here, one per id (a registered one in place of the file), without the recipes of
## other backgrounds the run has not taught them (`Oficio.knows`).
func known_recipes() -> Array[RecipeData]:
	var by_id: Dictionary[StringName, RecipeData] = {}
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		if recipe != null:
			by_id[id] = recipe
	by_id.merge(_recipes, true)
	var known: Array[RecipeData] = []
	for recipe: RecipeData in by_id.values():
		if knows(recipe):
			known.append(recipe)
	return known


## The recipe `id` if this player can make it, else null: the host's craft request reads it, so a
## recipe of another background is refused whatever a client asked. With `known_only` false, the
## recipe whoever knows it.
func recipe_for(id: StringName, known_only: bool = true) -> RecipeData:
	var recipe: RecipeData = _recipes.get(id)
	if recipe == null:
		recipe = GameState.content.get_entry(&"recipes", id) as RecipeData
	return recipe if not known_only or knows(recipe) else null


## Whether this player can make `recipe` (recetas-de-oficio): everyone's, their background's, or
## taught to them this run.
func knows(recipe: RecipeData) -> bool:
	if recipe == null:
		return false
	return oficio.knows(recipe) if oficio != null else recipe.open_to(&"")


## The known ground recipes are listed again on the next ask (what the player knows changed).
func forget_ground() -> void:
	_ground = null


func is_crafting() -> bool:
	return _recipe != null or (_site != null and not _waits_for_things())


# ni-una-palabra-a-medias: whether the build they are at lacks something it is made of and cannot go on. Waiting for a
# stick is not working: it makes nobody hungrier and shows no hands at it. They are still the ones at it: with the last
# of it in, whoever puts it there, they go on by themselves. la-etapa-que-espera: a build with stages (the raft) too,
# whose key is still held as one stage ends and what the next is made of is not in.
func _waits_for_things() -> bool:
	return is_instance_valid(_site) and _site.recipe != null and not _site.built and _site.work_room() <= BuildSite.STAGE_EPSILON


## la-gente-se-mueve: where the bench or the site worked at stands, or `body`'s own place with neither.
func work_at() -> Vector2:
	var thing: Node2D = _site if _site != null else _station
	return thing.global_position if is_instance_valid(thing) else body.global_position


## Whether a build's site that still stands is being worked now.
func is_at_site() -> bool:
	return _site != null and is_instance_valid(_site)


## de-la-mano-al-sitio: whether that site's work goes on now: there is some to do with what is in it, and hands with the
## strength for it. A raft job goes on so after the button is up; one that waits for materials does not.
func works_site() -> bool:
	return is_at_site() and _site.work_room() > BuildSite.STAGE_EPSILON and (not _site.needs_strength(body) or _site.recipe.exhausted_work_factor > 0.0)


## quien-cae-suelta: whether that site is `site`.
func builds(site: BuildSite) -> bool:
	return works_site() and _site == site


## las-manos-en-la-obra: the recipe being made at a bench now (null: none, or a build's site), the seconds of
## it done and the seconds it takes, for the row every peer draws it from.
func recipe_at_bench() -> RecipeData:
	return _recipe if is_instance_valid(_station) else null


func bench_worked_s() -> float:
	return _elapsed_s


func bench_time_s() -> float:
	return recipe_time(_recipe) if _recipe != null else 0.0


## Whether the player carries every input and tool of `recipe`; podrido food is no input by tag (la-sal).
func can_craft(recipe: RecipeData) -> bool:
	var inventory := body.inventory
	for id: StringName in recipe.inputs:
		if inventory.count_id(id) < recipe.inputs[id]:
			return false
	for tag: DataEnums.ItemTag in recipe.input_tags:
		if inventory.count_tag(tag, true) < recipe.input_tags[tag]:
			return false
	for capability: DataEnums.Capability in recipe.tools:
		if inventory.capability_slot(capability) < 0:
			return false
	return true


## con-algo-en-la-mano (inventory-hud "Choosing a recipe"): whether this player carries anything `recipe` is made
## of, so there is something to begin it with. True for a recipe made of nothing.
func can_begin(recipe: RecipeData) -> bool:
	if recipe.inputs.is_empty() and recipe.input_tags.is_empty():
		return true
	for id: StringName in recipe.inputs:
		if body.inventory.count_id(id) > 0:
			return true
	for tag: DataEnums.ItemTag in recipe.input_tags:
		if body.inventory.count_tag(tag, true) > 0:
			return true
	return false


## Seconds the craft takes this player: a carried fast tool replaces the recipe's own time, and a
## player whose background has the recipe's skill works it `skill_speed_multiplier` times as fast
## (a Mecánico mends and builds the raft at 2×; escape-routes "Shared crafting", island-stop). A
## background's manía may slow it (recetas-de-oficio: `Oficio.work_factor`). cada-oficio-cumple: a mend
## takes the pliers' share too when they are in hand, as a well's does (ToolVerbs.repair_share).
func recipe_time(recipe: RecipeData) -> float:
	var fast := _fast_item(recipe)
	if fast != null and fast.tool_action_time_s >= 0.0:
		return _wet_hands(recipe, fast.tool_action_time_s)
	var seconds: float = recipe.time_s
	if recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR:
		seconds *= ToolVerbs.repair_share(body)
	# papo: a companion who builds and mends twice as fast works a raft beside the player.
	return _wet_hands(recipe, seconds / (own_factor(recipe) * CompanionSkill.work_factor_at(body, recipe)))


## How many times as fast this player works `recipe` for who they are: the background's skill, its
## manía with what they carry and the song they hear, and (la-practica) each level of Construcción.
func own_factor(recipe: RecipeData) -> float:
	return _skill_factor(recipe) * (oficio.work_factor(recipe) if oficio != null else 1.0) * Practica.work_factor(body, recipe)


## cada-oficio-cumple: how many times as fast this player mends the raft for who they are, which is how
## fast they hold any other repair (RepairWork). 1 with no mend among the recipes.
func mend_factor() -> float:
	var mend := recipe_for(MEND, false)
	return own_factor(mend) if mend != null else 1.0


## la-primera-pagina: the seconds the craft takes this player as they are now: `recipe_time`, slower from where
## their energy runs out (lo-que-cuesta). What a list says before the work begins, and what the ring counts.
func seconds_now(recipe: RecipeData) -> float:
	var held: Vector2 = _held_seconds(recipe, recipe_time(recipe))
	return held.x + held.y


## lo-que-cuesta: what `share` of `recipe` takes from this body, on top of what the day itself takes: its energy
## in x and its thirst in y. Work is charged by the second at this player's own pace, and what is made on the
## ground in one go, unless a fast tool does it. Nobody pays energy they do not have: a body with less than the
## job asks pays what it has, and the slower work that is left takes only thirst.
func price_of(recipe: RecipeData, share: float = 1.0) -> Vector2:
	if recipe == null:
		return Vector2.ZERO
	if recipe.has_work_cost():
		var held: Vector2 = _held_seconds(recipe, recipe_time(recipe) * share)
		return Vector2(recipe.work_energy_per_s * held.x, recipe.work_thirst_per_s * (held.x + held.y))
	return Vector2(minf(recipe.ground_energy, body.meters.energy) if _fast_slot(recipe) < 0 else 0.0, 0.0)


# lo-que-cuesta: how long this body holds `work_s` seconds' worth of `recipe` with the energy it has: x with
# strength, y with none left, at the slow-work pace (`_pay_for_work`'s own rule).
func _held_seconds(recipe: RecipeData, work_s: float) -> Vector2:
	if recipe.work_energy_per_s <= 0.0 or recipe.exhausted_work_factor <= 0.0:
		return Vector2(work_s, 0.0)
	var strong_s: float = 0.0
	if body.meters.energy > SurvivalMeters.EMPTY_EPSILON:
		strong_s = minf(work_s, body.meters.energy / recipe.work_energy_per_s)
	return Vector2(strong_s, (work_s - strong_s) / recipe.exhausted_work_factor)


# empapao: wet hands light a fire slower (SoakTuning.wet_hands_factor, on the recipes it names).
# Every peer reads the synced status, so the HUD's ring and the host's hold agree.
func _wet_hands(recipe: RecipeData, seconds: float) -> float:
	if body == null or body.meters == null or body.meters.soak == null:
		return seconds
	return body.meters.soak.lighting_time(recipe.id, seconds, body.meters.has_status(DataEnums.Status.SOAKED))


## lo-que-cuesta: whether wet hands make `recipe` take longer now, so the time can say why.
func wet_hands(recipe: RecipeData) -> bool:
	return recipe != null and _wet_hands(recipe, 1.0) > 1.0


# The recipe's speed-up for this player's background skill, 1 without one.
func _skill_factor(recipe: RecipeData) -> float:
	if recipe.skill == DataEnums.Skill.NONE or recipe.skill_speed_multiplier <= 0.0 or body == null:
		return 1.0
	var background_id: StringName = body.background_id
	if background_id.is_empty():
		return 1.0
	var background := GameState.content.get_entry(&"backgrounds", background_id) as BackgroundData
	if background != null and background.skills.has(recipe.skill):
		return recipe.skill_speed_multiplier
	return 1.0


## Starts a craft at `station` (a Workbench). False, changing nothing, when the recipe needs
## another station, the player is out of reach or lacks an input or tool.
func start(recipe: RecipeData, station: Node2D) -> bool:
	if recipe == null or recipe.build_site or recipe.output_kind != RecipeData.OutputKind.ITEM:
		return false
	if recipe.station != RecipeData.Station.WORKBENCH or not station is Workbench:
		return false
	if not knows(recipe) or not _in_reach(station) or not can_craft(recipe):
		return false
	# a-la-primera: chosen again while it is under way, it goes on where it was.
	if recipe == _recipe and station == _station:
		return true
	cancel()
	_recipe = recipe
	_station = station
	_elapsed_s = 0.0
	return true


## Places a build site for `recipe` at `at` under `parent` (the first player who starts it).
func place_site(recipe: RecipeData, at: Vector2, parent: Node) -> BuildSite:
	if recipe == null or not recipe.build_site:
		return null
	# Loaded here, not with the script: a site and an island name each other, and a scene preloaded in that ring
	# can come out empty.
	var site := (load("res://scenes/structures/build_site.tscn") as PackedScene).instantiate() as BuildSite
	site.recipe = recipe
	site.climate = body.climate
	site.position = at
	parent.add_child(site)
	return site


## The ground recipe this player can make now at `spot` (the body's parent's coordinates): the first
## by id of the known ground recipes whose inputs and tools they carry, when the cell under `spot` is
## ground it allows with nothing built or being built beside it. Null when there is none, and for a
## player who is down, captive, dead or gone from the island.
func ground_recipe(spot: Vector2) -> RecipeData:
	if body == null or body.downed or body.captive or body.left_island or body.meters.dead:
		return null
	var ground: Array[RecipeData] = _ground_recipes()
	var in_hand: ItemData = ToolVerbs.held_item(body)
	var taken: Array[Vector2] = []
	var counted: bool = false
	for recipe: RecipeData in ground:
		if not _ready_but_for_ground(recipe, in_hand):
			continue
		if not counted:
			taken = _taken_spots()
			counted = true
		if SitePlacer.ground_fits(SitePlacer.cell_at(spot), recipe, body.terrain, taken):
			return recipe
	return null


## aqui-no (crafting-inventory "The ground says why not"): the first ground recipe that this player has everything
## for, wherever they stand; null with none. The one a refusal names.
func ground_wish() -> RecipeData:
	var in_hand: ItemData = ToolVerbs.held_item(body)
	for recipe: RecipeData in _ground_recipes():
		if _ready_but_for_ground(recipe, in_hand):
			return recipe
	return null


## aqui-no: why `ground_wish` cannot go at `spot`, as a HudText refusal key; empty when it can, or with no wish.
func ground_refusal(spot: Vector2) -> StringName:
	if body == null or body.downed or body.captive or body.left_island or body.meters.dead or ground_recipe(spot) != null:
		return &""
	var recipe: RecipeData = ground_wish()
	return SitePlacer.ground_refusal(SitePlacer.cell_at(spot), recipe, body.terrain) if recipe != null else &""


# The ground recipes this player knows, the ones that ask for an item in hand first; listed once.
func _ground_recipes() -> Array[RecipeData]:
	if _ground == null:
		var found: Array[RecipeData] = []
		for recipe: RecipeData in known_recipes():
			if SitePlacer.grounds(recipe):
				found.append(recipe)
		# la-nasa, salpreso: the recipes that ask for an item in hand go first, then by id (el-ciclon:
		# with those, the ones that ask for nothing in hand).
		found.sort_custom(func(a: RecipeData, b: RecipeData) -> bool:
			if _asks_hand(a) != _asks_hand(b):
				return _asks_hand(a)
			return String(a.id) < String(b.id))
		_ground = found
	return _ground


# Whether this player could make `recipe` now if the ground took it: the hand, the weather and the bag are right.
func _ready_but_for_ground(recipe: RecipeData, in_hand: ItemData) -> bool:
	if not recipe.ground_in_hand_ids.is_empty() and (in_hand == null or not recipe.ground_in_hand_ids.has(in_hand.id)):
		return false
	if recipe.ground_bare_hands and in_hand != null:
		return false
	return recipe.offered_in(body.climate) and can_craft(recipe)


# Whether a ground recipe asks something of the player's hand: an item in it, or nothing at all.
static func _asks_hand(recipe: RecipeData) -> bool:
	return not recipe.ground_in_hand_ids.is_empty() or recipe.ground_bare_hands


## Host: makes the ground recipe for `spot` there, on its cell's centre: the inputs go, the fast tool
## spends a use or, without one, the player pays the recipe's energy, and the session spawns the
## structure on every peer (outside a session it joins the body's parent). Null, changing nothing,
## when no ground recipe can be made there now.
func make_on_ground(spot: Vector2) -> Node2D:
	if not is_inside_tree() or not multiplayer.is_server():
		return null
	var recipe := ground_recipe(spot)
	if recipe == null:
		return null
	var inventory := body.inventory
	var fast: int = _fast_slot(recipe)
	for id: StringName in recipe.inputs:
		inventory.remove_id(id, recipe.inputs[id])
	for tag: DataEnums.ItemTag in recipe.input_tags:
		inventory.take_tag(tag, recipe.input_tags[tag], true)
	for capability: DataEnums.Capability in recipe.tools:
		for i: int in recipe.tool_wear:
			inventory.spend_use(inventory.capability_slot(capability))
	if fast >= 0:
		inventory.spend_use(fast)
	else:
		body.meters.spend_energy(recipe.ground_energy)
	var at: Vector2 = IslandLayout.cell_center(SitePlacer.cell_at(spot))
	var session := CoopSession.of(body)
	var made: Node2D = null
	var frame := body.get_parent() as Node2D
	if session != null:
		made = session.spawn_structure(recipe, session.to_local(frame.to_global(at)) if frame != null else at)
	else:
		made = SitePlacer.make_structure(recipe, String(recipe.id), at, body.climate, false)
		if made != null:
			body.get_parent().add_child(made, true)
			if made.has_method(&"on_built"):
				made.call(&"on_built", recipe)
	crafted.emit(recipe)
	return made


# la-practica: what this player finished is Construcción practice: a vessel built, a mend or a
# fitting done, or any other bench, site or ground craft.
func _on_crafted(recipe: RecipeData) -> void:
	if recipe == null:
		return
	var event: StringName = PracticaTuning.CRAFT
	if recipe.output_kind == RecipeData.OutputKind.VESSEL:
		event = PracticaTuning.VESSEL_BUILT
	elif recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR or recipe.output_kind == RecipeData.OutputKind.VESSEL_UPGRADE or recipe.output_kind == RecipeData.OutputKind.VESSEL_TIE:
		event = PracticaTuning.MEND
	Practica.award(body, DataEnums.Skill.BUILDING, event)


func _on_ground_held(by: Node) -> void:
	if by == body:
		make_on_ground(ground_point.spot)


# Where the sites and finished structures of this body's world stand, in its parent's coordinates
# (tests run a host and clients in one tree: only this peer's own count).
func _taken_spots() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	var frame := body.get_parent() as Node2D
	for group: StringName in [BuildSite.GROUP, PlayerBody.STRUCTURE_GROUP]:
		for node: Node in get_tree().get_nodes_in_group(group):
			var thing := node as Node2D
			if thing == null or thing.is_queued_for_deletion() or thing.multiplayer != body.multiplayer:
				continue
			spots.append(frame.to_local(thing.global_position) if frame != null else thing.global_position)
	return spots


## Starts working `site`; the work advances while this player stays in reach (and, on a staged site,
## holds interact).
func start_work(site: BuildSite) -> bool:
	if site == null or not is_instance_valid(site) or site.built or not _in_reach(site):
		return false
	cancel()
	_site = site
	return true


func cancel() -> void:
	_recipe = null
	_station = null
	_site = null
	_elapsed_s = 0.0


func advance(delta: float) -> void:
	if oficio != null:
		oficio.tick(delta)
	if _site != null:
		_advance_site(delta)
	elif _recipe != null:
		_advance_station(delta)


func _advance_station(delta: float) -> void:
	# A body that is down (a solo last stand too), captive or dead finishes nothing.
	if _hands_taken() or not is_instance_valid(_station) or not _in_reach(_station):
		cancel()
		return
	# rope-refining (crafting-inventory "Refining costs energy"): a bench recipe with a work cost
	# charges each second worked as a build site does; with no energy it goes at the recipe's
	# slow-work factor, or stops when that is 0. A recipe with no cost counts the seconds as before.
	var work_s: float = delta
	if _recipe.has_work_cost():
		work_s = _pay_for_work(_recipe, delta * _speed(_recipe))
	_elapsed_s += work_s
	if _elapsed_s < recipe_time(_recipe):
		return
	var recipe := _recipe
	var bench_at: Vector2 = _station.global_position
	cancel()
	var had: int = body.inventory.count_id(recipe.output_item_id) if not recipe.output_item_id.is_empty() else 0
	if _finish(recipe):
		# las-manos-en-la-obra: the thing made goes from over the bench to the hands, on every peer; not when there
		# was no room for it and it lies at their feet.
		var session := CoopSession.of(body)
		if session != null and not recipe.output_item_id.is_empty() and body.inventory.count_id(recipe.output_item_id) > had:
			session.show_take(recipe.output_item_id, bench_at + MakingLook.OVER_PX, body)
		crafted.emit(recipe)


# A staged site is worked only while the body holds interact and can act (island-pressure D2); letting
# go ends the work and keeps the progress. Work never runs past the site's limit, and a recipe with a
# work cost charges each second actually worked (D3): no energy, no work.
func _advance_site(delta: float) -> void:
	# quien-cae-suelta: as at the bench, a body that is down, captive or dead works at nothing: a mend, an awning or
	# a fire on the ground went on by itself under whoever fell beside it. What was done stays done.
	if _hands_taken() or not is_instance_valid(_site) or _site.built or not _in_reach(_site):
		_end_site_work()
		return
	var recipe := _site.recipe
	if recipe.is_staged() and not _holding():
		_end_site_work()
		return
	var seconds := recipe_time(recipe)
	var fast: int = _fast_slot(recipe)
	var work_s: float = delta * _speed(recipe)
	if seconds > 0.0:
		work_s = minf(work_s, _site.work_room() * seconds)
		if work_s <= 0.0:
			return
		work_s = _pay_for_work(recipe, work_s)
		if work_s <= 0.0:
			return
	_site.work(1.0 if seconds <= 0.0 else work_s / seconds)
	if _site.built:
		if fast >= 0:
			body.inventory.spend_use(fast)
		cancel()
		crafted.emit(recipe)


# Charges `work_s` seconds of `recipe`'s work cost and returns the seconds of work done. With energy,
# each second worked costs the energy and the thirst (fewer seconds when the energy runs out). With
# none, the hold works at the recipe's slow-work factor and costs the thirst alone (owner Q4 (a)).
func _pay_for_work(recipe: RecipeData, work_s: float) -> float:
	var meters := body.meters
	if recipe.work_energy_per_s > 0.0 and meters.energy <= SurvivalMeters.EMPTY_EPSILON:
		if recipe.exhausted_work_factor <= 0.0:
			return 0.0
		var held_s: float = work_s / recipe.exhausted_work_factor
		if recipe.work_thirst_per_s > 0.0:
			meters.add(DataEnums.Meter.THIRST, -recipe.work_thirst_per_s * held_s)
		return work_s
	if recipe.work_energy_per_s > 0.0:
		work_s = meters.spend_energy(recipe.work_energy_per_s * work_s) / recipe.work_energy_per_s
	if recipe.work_thirst_per_s > 0.0 and work_s > 0.0:
		meters.add(DataEnums.Meter.THIRST, -recipe.work_thirst_per_s * work_s)
	return work_s


# The share of a second's work a second held does: 1, or the slow-work factor with no energy.
func _speed(recipe: RecipeData) -> float:
	if recipe.work_energy_per_s > 0.0 and body.meters.energy <= SurvivalMeters.EMPTY_EPSILON:
		return recipe.exhausted_work_factor
	return 1.0


# The body holds interact and can act: not downed (a solo last stand lies down too), not captive.
func _holding() -> bool:
	return body.intent.interact_held and not _hands_taken()


func _hands_taken() -> bool:
	return body.downed or body.captive or body.meters.dead


# The work on a site stops: the site tells every peer where it stopped.
func _end_site_work() -> void:
	if is_instance_valid(_site):
		_site.sync_now()
	cancel()


# Consumes the inputs, spends tool wear and adds the output. What does not fit is laid at the
# player's feet (lo-de-la-mano); off the island, where nothing can lie, nothing is crafted.
func _finish(recipe: RecipeData) -> bool:
	var inventory := body.inventory
	if not can_craft(recipe):
		return false
	var before: Array = inventory.to_net()
	var fast: int = _fast_slot(recipe)
	for id: StringName in recipe.inputs:
		inventory.remove_id(id, recipe.inputs[id])
	for tag: DataEnums.ItemTag in recipe.input_tags:
		inventory.take_tag(tag, recipe.input_tags[tag], true)
	for capability: DataEnums.Capability in recipe.tools:
		for i: int in recipe.tool_wear:
			inventory.spend_use(inventory.capability_slot(capability))
	if fast >= 0:
		inventory.spend_use(fast)
	if not recipe.output_item_id.is_empty():
		var short: int = recipe.output_count - inventory.add(recipe.output_item_id, recipe.output_count)
		if short > 0 and body.left_island:
			inventory.from_net(before)
			return false
		if short > 0:
			inventory.overflowed.emit(recipe.output_item_id, short, -1, -1.0)
	# el-manual "Te tiro un cabo": a lent recipe has one make fewer (a raft job spends it when it opens).
	if oficio != null:
		oficio.spend(recipe.id)
	return true


func _fast_item(recipe: RecipeData) -> ItemData:
	var slot: int = _fast_slot(recipe)
	return body.inventory.item_for(body.inventory.slots[slot].item_id) if slot >= 0 else null


# cada-oficio-cumple: the slot of the fast tool that works `recipe` and spends the use: the one in hand
# when it can do it (the player chose it), else the quickest carried, the first on a tie. -1 with none.
func _fast_slot(recipe: RecipeData) -> int:
	if recipe.fast_tool == DataEnums.Capability.NONE:
		return -1
	var held: int = ToolVerbs.held_slot(body)
	if held != ToolVerbs.NO_SLOT and _is_fast(held, recipe):
		return held
	var best: int = -1
	var best_s: float = INF
	for index: int in body.inventory.slots.size():
		if not _is_fast(index, recipe):
			continue
		var takes: float = body.inventory.item_for(body.inventory.slots[index].item_id).tool_action_time_s
		if takes < 0.0:
			takes = recipe.time_s
		if best < 0 or takes < best_s:
			best = index
			best_s = takes
	return best


# Whether the item in slot `index` works now and has `recipe`'s fast tool's capability.
func _is_fast(index: int, recipe: RecipeData) -> bool:
	if not body.inventory.in_effect(index):
		return false
	return body.inventory.item_for(body.inventory.slots[index].item_id).capabilities.has(recipe.fast_tool)


func _in_reach(node: Node2D) -> bool:
	var site := node as BuildSite
	if site != null:
		return site.interactable.distance_from(body.global_position) <= PlayerBody.HOLD_REACH_PX
	if node is Workbench:
		return (node as Workbench).in_reach(body.global_position)
	return body.global_position.distance_to(node.global_position) <= PlayerBody.HOLD_REACH_PX
