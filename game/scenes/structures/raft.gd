class_name Raft
extends Node2D
## A built raft lying on the beach (escape-routes "Raft build site"; island-stop). Holding interact
## on it for 1 s launches the route named by its recipe id for whoever uses it: the host picks the
## riders. It stays until the route starts; the island then puts a fresh build site in its place.
##
## Its work point, on the land-side neighbour cell (island-stop "Raft jobs are shared"), opens the
## raft's list of mends and fittings on the local HUD; a chosen one becomes the raft's one job, a
## build site where the finished thing will be (`job_offset`) that anyone feeds and works. When it is done the host mends the
## raft or fits it; a launch ends it and gives the deposits back. The host decides the integrity,
## the maximum, the fittings and the job and sends them to every client, and a client asks for
## them as its raft appears (a joiner, or the raft a level site became), so every peer shows the
## same raft.
## el-cajon: a raft with the cajón fitting has a locker (`RaftLocker`, child `Cajon`) and one with the
## fogón fitting a tin stove (`RaftStove`, child `Fogon`), each on the land beside the work point,
## one on each side of it. They come and go with the fittings on every peer. A launch takes the
## locker's stacks off for the crossing (`unload_for_crossing`); a beached raft gets them back
## (`restock`). fogon-a-bordo: the stove and its pot cross too (`stove_to_sea`, read as the route
## starts; `restove` on the beached raft).

## pa-que-sirve: a mend, a fitting or the tie of this raft was just finished, on every peer: its recipe
## and the integrity it brought.
signal job_done(recipe: RecipeData, gained: float)

const NAMED_LABEL: String = "%s.named"
## a-la-primera: what a raft with nothing to mend has its work named by.
const WHOLE_WORK: StringName = &"raft_work.whole"
const LAUNCH_HOLD_S: float = 1.0
const WORK_POINT_NAME: StringName = &"WorkPoint"
const JOB_NAME: StringName = &"Job"
## Loaded when a job opens, not preloaded: the job's look reads the Raft class, so a preload here
## would load in a cycle.
const JOB_SCENE_PATH: String = "res://scenes/structures/raft_job.tscn"
const HOST_ID: int = 1
## lo-que-se-ve: the stretch of its own row, from its cell to its land side, that what rode with the raft is laid
## beside (HeavyLoads.cargo_cells). As drawn she is longer: `hull_distance`.
const FAR_END_PX: float = 48.0
## The work point's side is the first of these with the most land around it, the same on every peer.
const SIDES: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]
## cada-cosa-a-mano: what a palm on a side takes from its land: any side without one is better.
const PALM_LAND: int = -100
## quien-cae-suelta: from the flame of the lamp on a beached raft (LightKind.flame_at) down to the lamp's own foot.
const LAMP_FOOT: Vector2 = Vector2(0.0, 1.0)
## A raft takes at most this many fittings, whatever a forged message says.
## el-cajon: 10, was 8; the cajón and the fogón make nine fittings, and a raft may have them all.
const MAX_FITTINGS: int = 10

var climate: ClimateState = null
var recipe_id: StringName = &""
var integrity: float = 0.0
## The recipe's integrity plus the fittings' bonuses (island-stop "Raft maximum and fittings at sea").
var max_integrity: float = 0.0
## The recipe ids of the fittings on this raft, in the order they were done.
var fittings: Array[StringName] = []
## The mend or fitting being worked, or null.
var job: RaftJob = null
## el-ciclon: tied down against the storm key's hurricane (its tie job done); it stays tied until it
## sails. The host decides it and it travels in the raft's state.
var tied: bool = false
## el-cajon: the locker and the stove the fittings give, or null.
var locker: RaftLocker = null
# el-cajon: a locker's or stove's state that reached this client before its fitting did.
var _pending_locker: Array = []
var _pending_stove: Array = []
var stove: RaftStove = null
# el-cajon: the fittings the locker and the stove were last fitted for.
var _base_for: Array[StringName] = []
# Drawing only: the fittings on it, and de-la-mano-al-sitio, the dust of the job just done, which what it made lands in.
var _fittings_look: RaftFittingsLook = null
var _job_dust: BuildPuff = null

@onready var interactable: Interactable = $Interactable
@onready var work_point: Interactable = $WorkPoint


## Whether `recipe` is worked on a raft: a mend, a fitting or (el-ciclon) the tie.
static func is_job_recipe(recipe: RecipeData) -> bool:
	return recipe != null and (recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR or recipe.output_kind == RecipeData.OutputKind.VESSEL_UPGRADE or recipe.output_kind == RecipeData.OutputKind.VESSEL_TIE)


## Whether the raft's list offers `recipe` now: every mend and fitting; el-ciclon: the tie only while
## the island's hurricane is warned and has not come in, and only to a raft not tied yet.
func offers(recipe: RecipeData) -> bool:
	if recipe == null:
		return false
	if recipe.output_kind == RecipeData.OutputKind.VESSEL_TIE:
		return not tied and _ties_open()
	return true


# el-ciclon: whether the island's hurricane still lets the raft be tied (warned, not come in yet).
func _ties_open() -> bool:
	var keeper := HurricaneKeeper.of(CoopSession.of(self))
	return keeper != null and keeper.ties_open()


## lo-que-se-ve: from the raft's cell to the far end of its hull along that row, toward the land beside `cell`;
## zero between two waters. It is a line through the raft and not the raft: the picture is six tiles long and
## three deep (RaftBed), and what answers a hand is measured from all of it (`hull_distance`).
static func length_from(terrain: TerrainQuery, cell: Vector2i) -> Vector2:
	return Vector2(StructureArt.land_side(terrain, cell) * FAR_END_PX, 0.0)


## lo-que-se-ve, primero-el-remiendo: how far `from` (global) is from `lying`, a raft or the site of one, as it
## lies drawn (RaftBed): 0 anywhere on the picture, which leans to one side of its cell and up the beach. The
## site answers by it, and a raft's work point and its job (RaftPoint); its launch at its cell alone.
static func hull_distance(lying: Node2D, from: Vector2) -> float:
	var session := CoopSession.of(lying)
	var cell := Vector2i((lying.position / float(IslandLayout.TILE)).floor())
	return RaftBed.distance_to(session.terrain if session != null else TerrainQuery.new(), cell, from - lying.global_position + lying.position)


## de-la-mano-al-sitio: what a player at `from` (global) who works on `lying`, a raft or the site of one, is turned to:
## the nearest point of its picture's middle row, for its cell is only the corner it lies from.
static func aim_at(lying: Node2D, from: Vector2) -> Vector2:
	var session := CoopSession.of(lying)
	var cell := Vector2i((lying.position / float(IslandLayout.TILE)).floor())
	var off: Vector2 = lying.global_position - lying.position
	return RaftBed.nearest_to(session.terrain if session != null else TerrainQuery.new(), cell, from - off) + off


func aim_from(from: Vector2) -> Vector2:
	return aim_at(self, from)


## primero-el-remiendo: whether this raft is too loose for another trip, so its launch is refused
## (IslandRoutes.too_loose). Never a raft nobody built.
func wont_sail() -> bool:
	return max_integrity > 0.0 and IslandRoutes.too_loose(integrity)


## primero-el-remiendo: whether the launch gives the button to the raft's work for `by`: the raft will not take
## another trip, or its job is one `by` can take further now. Every peer reads it alike, from the raft's
## state, the job's and that player's bag.
func launch_waits(by: Node) -> bool:
	return wont_sail() or (job != null and job.takes_from(by))


## primero-el-remiendo: how many of item `id` `by` has for this raft's work: those in their bag and, for a
## heavy find, those lying by the raft that a press would put in.
func at_hand(by: PlayerBody, id: StringName) -> int:
	var heavy := HeavyLoads.of(CoopSession.of(self))
	return by.inventory.count_id(id) + (heavy.handy(work_point, id, by).size() if heavy != null else 0)


## primero-el-remiendo: whether `by` has all that `recipe` asks for, counting the heavy finds by the raft.
func has_all(by: PlayerBody, recipe: RecipeData) -> bool:
	if by.crafter.can_craft(recipe):
		return true
	for id: StringName in recipe.inputs:
		if at_hand(by, id) < recipe.inputs[id]:
			return false
	for tag: DataEnums.ItemTag in recipe.input_tags:
		if by.inventory.count_tag(tag, true) < recipe.input_tags[tag]:
			return false
	for capability: DataEnums.Capability in recipe.tools:
		if by.inventory.capability_slot(capability) < 0:
			return false
	return true


## la-balsa-con-nombre: a raft with a name is named by its prompts ("Zarpar en La Ya Casi"); "" keeps the plain
## words.
func prompt_target_at(point: Interactable, locale: String) -> String:
	var session := CoopSession.of(self)
	var called: String = LaBalsa.name_in(session.run_record) if session != null else ""
	var words := HudText.load_default()
	if called.is_empty() or words == null:
		return ""
	# lo-dicho-dicho: a whole raft's work is putting something ON it (InteractPrompt.head_parts), so its name takes an "a".
	var id: StringName = WHOLE_WORK if point == work_point and integrity >= max_integrity else point.prompt_id
	return words.prompt_label(StringName(NAMED_LABEL % id), locale) % called


func _ready() -> void:
	interactable.hold_time_s = LAUNCH_HOLD_S
	interactable.interacted.connect(_on_interacted)
	add_to_group(BodyTask.LIES_LONG)
	work_point.hold_time_s = 0.0
	work_point.position = work_offset()
	# que-se-vea-el-pescao: the locker, the stove and a job stand beside the raft, each on its own row among people, not
	# on the raft's: whoever stood below the box was drawn behind it. The raft itself lies under them all.
	y_sort_enabled = true
	# Drawing only: the fittings on the raft (island-stop).
	_fittings_look = RaftFittingsLook.create()
	add_child(_fittings_look)
	_fit_base()
	ask_for_state()


func _process(_delta: float) -> void:
	# el-cajon: fittings set by a test or a crossing's refit change the locker and stove too.
	if fittings != _base_for:
		_fit_base()


## Called by a BuildSite when the build completes, and by an island that beaches a raft.
func on_built(recipe: RecipeData) -> void:
	recipe_id = recipe.id
	integrity = recipe.vessel_integrity
	max_integrity = recipe.vessel_integrity
	set_meta(&"recipe_id", recipe_id)
	add_to_group(PlayerBody.STRUCTURE_GROUP)


## Where the work point stands from the raft's origin: one tile toward the neighbour cell that is
## land and has the most land round it (south, east, west, north on a tie), so it is on the raft's
## land side. It reads the session's terrain, the same on every peer. cada-cosa-a-mano: not on a palm's
## cell, where nobody could climb it again, unless every side has one.
func work_offset() -> Vector2:
	var session := CoopSession.of(self)
	var terrain: TerrainQuery = session.terrain if session != null else TerrainQuery.new()
	var cell := Vector2i((position / float(IslandLayout.TILE)).floor())
	return Vector2(work_side(terrain, cell, _palms_by(cell)) * IslandLayout.TILE)


## The neighbour of `cell` a raft on it is worked from (see `work_offset`), as a step, with `palms` standing.
static func work_side(terrain: TerrainQuery, cell: Vector2i, palms: Array[Vector2i]) -> Vector2i:
	var best: Vector2i = SIDES[0]
	var best_land: int = -1
	for side: Vector2i in SIDES:
		var next: Vector2i = cell + side
		if TerrainQuery.is_water(terrain.terrain_at(next)):
			continue
		var land: int = 0 if not palms.has(next) else PALM_LAND
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				if not TerrainQuery.is_water(terrain.terrain_at(next + Vector2i(dx, dy))):
					land += 1
		if best_land == -1 or land > best_land:
			best = side
			best_land = land
	return best


# cada-cosa-a-mano: the cells beside `cell` a palm stands on.
func _palms_by(cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not is_inside_tree():
		return cells
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var palm := node.get_parent() as Palm
		if palm != null:
			var at: Vector2i = CreatureNav.cell_of(palm.position)
			if (at - cell).length_squared() <= 2:
				cells.append(at)
	return cells


## Why the raft cannot take `recipe` now, or empty when it can: a job already open ("in_progress"),
## a mend at its maximum ("raft_whole"), a fitting it has ("raft_has_it"), anything else ("not_now").
func refusal(recipe: RecipeData) -> StringName:
	if not is_job_recipe(recipe):
		return &"not_now"
	if job != null:
		return &"in_progress"
	if recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR and integrity >= max_integrity:
		return &"raft_whole"
	if recipe.output_kind == RecipeData.OutputKind.VESSEL_UPGRADE and fittings.has(recipe.id):
		return &"raft_has_it"
	if recipe.output_kind == RecipeData.OutputKind.VESSEL_TIE:
		if tied:
			return &"raft_tied"
		if not _ties_open():
			return &"not_now"
	return &""


## primero-el-remiendo: `refusal`, and what a choice of `by`'s adds to it: a raft that will not take another trip
## takes only its plain mend from somebody without all the materials ("missing_materials", as at the bench).
## No launch takes any other job off it there, so one laid for nothing would keep the mend out for good.
func refusal_for(by: PlayerBody, recipe: RecipeData) -> StringName:
	var refused: StringName = refusal(recipe)
	if refused.is_empty() and wont_sail() and not _is_plain_mend(recipe) and not has_all(by, recipe):
		return &"missing_materials"
	return refused


# The mend everybody knows: every island has its wood and its rope.
static func _is_plain_mend(recipe: RecipeData) -> bool:
	return recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR and recipe.open_to(&"")


## Host: `player` opens a job of `recipe` at the work point, which they must be in reach of. False,
## changing nothing, when the raft cannot take it (`refusal_for`) or the recipe is not one every player
## knows (an NPC teaches it), as the site placer refuses one. primero-el-remiendo: what the player who chose
## it has for it goes in at once, as with a press on it, so their next hold already works.
func open_job_for(player: PlayerBody, recipe: RecipeData) -> bool:
	if not multiplayer.is_server() or player == null or not refusal_for(player, recipe).is_empty():
		return false
	if recipe.availability != RecipeData.Availability.KNOWN:
		return false
	if work_point.distance_from(player.global_position) > PlayerBody.HOLD_REACH_PX:
		return false
	_open_job(recipe.id)
	# The clients hear of the job before they hear what is in it.
	_push_state()
	if job != null and job.deposit(player) > 0:
		job.tell_put_in(player)
	# el-manual "Te tiro un cabo": opening the job is one make of a recipe somebody lent the player.
	var oficio := Oficio.of(player)
	if job != null and oficio != null:
		oficio.spend(recipe.id)
	return job != null


## Host: the job of `recipe` is done: a mend adds its integrity, a fitting raises the maximum and
## the integrity by its bonus and stays on the raft; the job goes and every client hears it.
func finish_job(recipe: RecipeData) -> void:
	if not multiplayer.is_server() or recipe == null:
		return
	if recipe.output_kind == RecipeData.OutputKind.VESSEL_UPGRADE and not fittings.has(recipe.id):
		fittings.append(recipe.id)
		max_integrity += recipe.integrity_delta
		integrity = minf(integrity + recipe.integrity_delta, max_integrity)
	elif recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR:
		integrity = minf(integrity + recipe.integrity_delta, max_integrity)
	elif recipe.output_kind == RecipeData.OutputKind.VESSEL_TIE:
		# A tie finished after the ties closed (the storm all but in) holds nothing.
		tied = tied or _ties_open()
	_close_job()
	_fit_base()
	_push_state()
	# lo-que-dice-la-mar: the pot the fogón is made with stands on it, to cook in at once.
	if stove != null and recipe.inputs.has(stove.pot.table.pot_item_id) and VesselFittings.has_flag([recipe.id] as Array[StringName], ModifierData.Stat.VESSEL_STOVE):
		stove.pot.mounted = true
		stove.push_now()


## pa-que-sirve: a job's work is done, on every peer (its copy of the job calls it, before the raft's
## state changes): the puff of a finished build, and `job_done` for the HUD. A tie finished too late
## holds nothing and says nothing.
func job_worked(recipe: RecipeData) -> void:
	if recipe.output_kind == RecipeData.OutputKind.VESSEL_TIE and not _ties_open():
		return
	job_done.emit(recipe, RaftWork.gain(recipe, self))
	if get_parent() == null:
		return
	# de-la-mano-al-sitio: where its frame stands, and at each other place where it shows.
	var spots: Array[Vector2] = _fittings_look.feet_of(recipe.id)
	if spots.is_empty():
		spots.append(job_offset(recipe))
	for spot: Vector2 in spots:
		_job_dust = BuildPuff.new()
		_job_dust.position = position + spot
		get_parent().add_child(_job_dust)


## Host: this beached raft is the one a crossing left with `left_fittings` on it (crossing "Fittings
## ride with the raft"): it keeps them, its maximum is the recipe's plus their bonuses, and every
## client hears it.
func refit(left_fittings: Array[StringName]) -> void:
	if not multiplayer.is_server():
		return
	fittings = VesselFittings.checked(left_fittings, MAX_FITTINGS)
	var recipe := GameState.content.get_entry(&"recipes", recipe_id) as RecipeData
	var base: float = recipe.vessel_integrity if recipe != null else max_integrity
	max_integrity = base + VesselFittings.bonus(fittings)
	integrity = minf(integrity, max_integrity)
	_fit_base()
	_push_state()


## la-balsa-en-la-sala (escape-routes "A vessel laid whole by a set piece"), host: a raft a set piece
## laid whole comes with `fitted` and its integrity at the maximum they give it; every client hears it.
func fit_whole(fitted: Array[StringName]) -> void:
	if not multiplayer.is_server():
		return
	fittings = VesselFittings.checked(fitted, MAX_FITTINGS)
	var recipe := GameState.content.get_entry(&"recipes", recipe_id) as RecipeData
	var base: float = recipe.vessel_integrity if recipe != null else max_integrity
	max_integrity = base + VesselFittings.bonus(fittings)
	integrity = max_integrity
	_fit_base()
	_push_state()


## el-ciclon, host: the storm key's hurricane came in on this tied raft: it loses `damage`, never below
## `floor_integrity` (nor below what it had), and every client hears it. primero-el-remiendo: one it leaves too
## loose to sail loses any job on it but the plain mend, its materials given back (`refusal_for` says why).
func storm_damage(damage: float, floor_integrity: float) -> void:
	if not multiplayer.is_server():
		return
	integrity = maxf(integrity - damage, minf(integrity, floor_integrity))
	if job != null and wont_sail() and not _is_plain_mend(job.recipe):
		end_job()
	_push_state()


## Host (seguir-sin-perder): the raft a kept run goes on with had been tied down, so it is still, with
## the ties open or closed; every client hears it.
func tie_again() -> void:
	if not multiplayer.is_server():
		return
	tied = true
	_push_state()


## Host: the raft is launching, so an unfinished job ends: each deposit goes back to the player who
## made it, or lies on the raft's cell when they cannot carry it all (island-stop "A launch ends an
## unfinished job"). The work done is lost.
func end_job() -> void:
	if job == null:
		return
	if multiplayer.is_server():
		var session := CoopSession.of(self)
		for given: Dictionary in job.given():
			var player: Variant = given["body"]
			var id: StringName = given["id"]
			var count: int = given["count"]
			# lo-pesao: a heavy find never goes in an inventory; it lies by the raft again.
			var heavy := HeavyLoads.of(session)
			if heavy != null and HeavyLoads.is_heavy(id):
				for i: int in count:
					heavy.lay(id, heavy.to_local(work_point.global_position))
				continue
			if is_instance_valid(player) and player is PlayerBody:
				count -= (player as PlayerBody).inventory.add(id, count)
			if count > 0 and session != null:
				session.spawn_pickup(id, count, position)
	_close_job()


## Host (fogon-a-bordo): the stove and its pot as they go to sea (RaftStove.to_sea), or empty with
## no stove. IslandRoutes reads it as the route starts, as it reads the fittings.
func stove_to_sea() -> Dictionary:
	return stove.to_sea() if stove != null and multiplayer.is_server() else {}


## Host (fogon-a-bordo): the stove of this beached raft takes back what crossed on it.
func restove(state: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	_fit_base()
	if stove != null:
		stove.from_sea(state)


## Host (el-cajon): the raft is launching: the locker's stacks come off it for the crossing. Returns
## the stacks (none without a locker). fogon-a-bordo: the pot stays on its stove and crosses with it.
func unload_for_crossing() -> Array[InventorySlot]:
	if locker == null or not multiplayer.is_server():
		return [] as Array[InventorySlot]
	return locker.unload()


## Host (el-cajon): `stacks` that crossed with this raft go back in its locker; with no locker, or
## past its slots, they are lost. Returns how many stacks went in.
func restock(stacks: Array[InventorySlot]) -> int:
	if not multiplayer.is_server():
		return 0
	_fit_base()
	return locker.load_stacks(stacks) if locker != null else 0


## Where the locker (side 1) or the stove (side -1) stands from the raft's origin: one tile to the
## side of the work point, across the work point's line from the raft.
func base_offset(side: int) -> Vector2:
	var work: Vector2 = work_offset()
	var across := Vector2(-work.y, work.x).normalized() * float(IslandLayout.TILE)
	return work + across * float(signi(side))


## de-la-mano-al-sitio: where the frame of `recipe`'s job stands from the raft's origin: where the thing will stand when it
## is done. A fitting drawn at two places has it at the one nearer the work point; what is not seen on the beach (a
## mend, the sail, the outboard) at the work point itself.
func job_offset(recipe: RecipeData) -> Vector2:
	var made: Array[StringName] = [recipe.id]
	if VesselFittings.set_value(made, ModifierData.Stat.VESSEL_LOCKER_SLOTS) > 0.0:
		return base_offset(1)
	if VesselFittings.has_flag(made, ModifierData.Stat.VESSEL_STOVE):
		return base_offset(-1)
	# quien-cae-suelta: the lamp is drawn by its light (LaidLight), and its frame stands where that does.
	var lamp: LightTuning = LightTuning.standard()
	if recipe.id == lamp.raft_fitting_id and lamp.raft_kind != null:
		var session := CoopSession.of(self)
		var cell := Vector2i((position / float(IslandLayout.TILE)).floor())
		return LaidLight.on_raft(session.terrain if session != null else TerrainQuery.new(), cell) + lamp.raft_kind.flame_at + LAMP_FOOT
	var work: Vector2 = work_offset()
	var nearest: Vector2 = Vector2.INF
	for foot: Vector2 in _fittings_look.feet_of(recipe.id):
		if not nearest.is_finite() or foot.distance_to(work) < nearest.distance_to(work):
			nearest = foot
	return nearest if nearest.is_finite() else work


## Clients: the host's integrity, maximum, fittings and open job. Anything not from the host, or
## not shaped like a raft's state, is dropped.
@rpc("authority", "call_remote", "reliable")
func receive_state(new_integrity: float, new_max: float, new_fittings: Array, job_id: StringName, new_tied: bool = false) -> void:
	if not _from_host() or not is_finite(new_integrity) or not is_finite(new_max) or new_max <= 0.0:
		return
	max_integrity = new_max
	tied = new_tied
	integrity = clampf(new_integrity, 0.0, new_max)
	fittings = VesselFittings.checked(new_fittings, MAX_FITTINGS)
	_fit_base()
	if job != null and (job_id.is_empty() or job.recipe.id != job_id):
		_close_job()
	if job == null and not job_id.is_empty():
		_open_job(job_id)


## Whether the message being handled came from the host. coop-party-run: a launched raft leaves the
## tree at once and is freed at the frame's end, and a message the host sent before it heard of
## the launch (the locker unloading) can still reach it there, with no multiplayer: it is dropped.
func _from_host() -> bool:
	return is_inside_tree() and multiplayer.get_remote_sender_id() == HOST_ID


## Clients (el-cajon): the locker's stacks, relayed through the raft every peer has. One that
## lands before the fittings made the locker waits for it (`_fit_base`).
@rpc("authority", "call_remote", "reliable")
func receive_locker(count: int, state: Array) -> void:
	if not _from_host():
		return
	if locker != null:
		locker.receive_contents(count, state)
	else:
		_pending_locker = [count, state]


## Clients (el-cajon): the stove's state, relayed like the locker's; agua-dulce adds the pot's `hot`.
@rpc("authority", "call_remote", "reliable")
func receive_stove(is_lit: bool, mounted: bool, stew: String, spoiled: bool, is_hot: bool = false) -> void:
	if not _from_host():
		return
	if stove != null:
		stove.receive_state(is_lit, mounted, stew, spoiled, is_hot)
	else:
		_pending_stove = [is_lit, mounted, stew, spoiled, is_hot]


## Host: sends this raft's state to `peer` alone (the session checked the ask).
func send_state_to(peer: int) -> void:
	if multiplayer.is_server():
		receive_state.rpc_id(peer, integrity, max_integrity, fittings, _job_id(), tied)
		# el-cajon: after the fittings, so the client's locker and stove exist when these land.
		if locker != null:
			locker.send_to(peer)
		if stove != null:
			stove.send_to(peer)


## Client: asks the host for this raft's live state once connected.
func ask_for_state() -> void:
	if is_inside_tree() and not multiplayer.is_server() and _connected():
		_send_state_request.call_deferred()


func _send_state_request() -> void:
	var session := CoopSession.of(self)
	if session != null and is_inside_tree() and not multiplayer.is_server() and _connected():
		session.ask_site_state(self)


func _connected() -> bool:
	var peer := multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED


# Host: the current state to every client.
func _push_state() -> void:
	if is_inside_tree() and multiplayer.is_server():
		for peer: int in run_peers():
			receive_state.rpc_id(peer, integrity, max_integrity, fittings, _job_id(), tied)


## Host (coop-party-run): the clients this raft's messages go to (CoopSession.run_peers): one
## still joining has no raft yet and asks for its state once it has (`ask_for_state`).
func run_peers() -> Array[int]:
	return CoopSession.run_peers(self)


func _job_id() -> StringName:
	return job.recipe.id if job != null and job.recipe != null else &""


# The job node, named the same on every peer, where the finished thing will be; the work point waits meanwhile.
func _open_job(id: StringName) -> void:
	var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
	if job != null or not is_job_recipe(recipe):
		return
	var made := (load(JOB_SCENE_PATH) as PackedScene).instantiate() as RaftJob
	made.name = JOB_NAME
	made.recipe = recipe
	made.climate = climate
	made.synced = true
	made.raft = self
	made.position = job_offset(recipe)
	add_child(made)
	job = made
	work_point.enabled = false


# el-cajon: the locker and the stove follow the fittings: one comes when its fitting is on, sized
# by it, and goes with it (on every peer, under the same names).
func _fit_base() -> void:
	_base_for = fittings.duplicate()
	if not is_node_ready():
		return
	var slots: int = int(VesselFittings.set_value(fittings, ModifierData.Stat.VESSEL_LOCKER_SLOTS))
	if slots > 0 and locker == null:
		locker = RaftLocker.new()
		locker.position = base_offset(1)
		add_child(locker)
		_land(locker)
	elif slots <= 0 and locker != null:
		_drop(locker)
		locker = null
	if locker != null and locker.slot_count() != slots:
		locker.set_slots(slots)
	if locker != null and not _pending_locker.is_empty():
		locker.receive_contents(int(_pending_locker[0]), _pending_locker[1] as Array)
		_pending_locker = []
	var has_stove: bool = VesselFittings.has_flag(fittings, ModifierData.Stat.VESSEL_STOVE)
	if has_stove and stove == null:
		stove = RaftStove.new()
		stove.position = base_offset(-1)
		add_child(stove)
		_land(stove)
	elif not has_stove and stove != null:
		_drop(stove)
		stove = null
	if stove != null and not _pending_stove.is_empty():
		stove.receive_state(bool(_pending_stove[0]), bool(_pending_stove[1]), str(_pending_stove[2]), bool(_pending_stove[3]), _pending_stove.size() > 4 and bool(_pending_stove[4]))
		_pending_stove = []


# de-la-mano-al-sitio: `made` lands in the dust of the job that has just made it; one that came with the raft is there.
func _land(made: Node2D) -> void:
	var look := made.get_node_or_null(^"Look") as Node2D
	if look != null and is_instance_valid(_job_dust) and _job_dust.position.is_equal_approx(position + made.position):
		_job_dust.land(look)


func _drop(node: Node) -> void:
	remove_child(node)
	node.queue_free()


# Out of the tree at once, so the next job can take its name.
func _close_job() -> void:
	if job == null:
		return
	var old := job
	job = null
	remove_child(old)
	old.queue_free()
	work_point.enabled = true


func _on_interacted(by: Node) -> void:
	var routes := get_tree().get_first_node_in_group(IslandRoutes.GROUP) as IslandRoutes
	if routes != null and by is PlayerBody and multiplayer.is_server():
		routes.start_for(routes.peer_of(by as PlayerBody), recipe_id)
