class_name TideKeeper
extends Node2D
## The island's tide on every peer (mareas; weather-daynight "Tides"). The island adds it to the
## session in `furnish`, so it goes with the island's other furniture when the party travels.
## - The state is `Tide.is_low` of the session's climate clock, which the host's sky writes and
##   every client's follows, so every peer turns the tide at the same time of day and nothing of
##   its own is sent for it.
## - The ground the players stand on is `live`, a copy of the island's terrain that the session,
##   the island and the bodies read from then on. The built layout's own terrain is never changed,
##   so everything that places things from it (caches, food, heavy finds, NPCs, creature spawns) is
##   the same on every peer whatever the tide. At low tide the band (TideBand.cells) reads as
##   beach; at high tide it is shallows again and a player standing there is simply wading.
## - An island with shade of its own over rock gets an inner chamber beside it (TideBand.chamber): dry rock at low tide, deep water at
##   high tide. Its cache (a CaveCache) can be searched only while it is dry; the host rolls what it
##   holds and tells the clients it is open (a joiner hears it once its island has loaded). A player
##   standing in the chamber when it floods is caught, on the host: they pay `caught_meters`, the
##   water may take what they have in hand (left floating there as a pick-up) and they swim out.
## - Host: the creatures' navigation grids follow every change (CreatureNav.set_tide_cell), and a
##   creature the turn left on a cell it cannot use is put on the nearest one it can.
## - Drawing (every peer, changes nothing): wet specks on the uncovered band (the band's ground is
##   the island's own terrain art, drawn again at each turn), the chamber's floor or water, and a
##   tide mark on the rocks beside the chamber.
## - la-marea-viva: on a king-tide run's island (the run flag MareaViva.FLAG, which the host sets
##   and every client holds) the flood comes in each day from MareaViva.from_s to until_s: the cells
##   of MareaViva.flood_cells read as shallows on every peer, and as it comes in the host washes away
##   what lies on them (pick-ups, a pit's stash), less what floats (ItemData.floats). Every peer reads the same flag and clock, so nothing
##   of its own is sent.
## - las-noventa-millas (weather-daynight "The last tide"): an island whose chain is submerged at
##   high tide (the final bar) floods instead: no band, no chamber, no cache. Each sand cell's ring
##   is its Chebyshev distance to the built terrain's water; at the times of `TideTuning.flood_at`
##   (fractions of the chain's time limit, on the host's physics clock from the island's furnishing,
##   so a paused tree holds it) the sea climbs the rings and the live ground turns to shallows. The
##   host sends each step to the clients (`receive_bar_step`) and to a joiner after its join state; a
##   lit fire on the flooded sand goes out; `bar_flooded` tells the island, which sends the raft off at
##   the last step.
## - el-ciclon (weather-daynight "Hurricane boss"): on the storm key the hurricane's surge rides on the
##   day tide (`set_surge`). Its level, 0 to the weather's `water_rise_tiles` rings, is a pure reading
##   of the storm's time on this peer's synced sky (HurricaneTuning.surge_level), so every peer and a
##   joiner put the same cells under water and nothing is sent. A land cell whose ring is at or under
##   the level reads as shallows and goes back to its built ground when the sea falls below it; while
##   the level is above 0 the band and the surged sand stay under water whatever the day's tide or the
##   king tide does (`is_surged`). On the host each rise puts out a fire, takes every pick-up lying
##   there that does not float (the spawner removes it on every client) and moves a creature off a cell it cannot use.
## - la-mar-llega-primero: what a rise takes (the surge, the king tide, the high tide in a pool) lay there as the
##   ground turned, and every peer knows it (`is_taking`), so each draws it going under as the edge of the sea gets
##   to it on that screen (TideTakes). The host takes it TAKES_AFTER_S after the turn, when no screen shows it any
##   more; until then whoever sees it can pick it up.
## The same with exactly one player offline: the peer is the host and nothing is sent.

## The tide turned on this peer (also the first reading after the island loads).
signal turned(low: bool)
## Host: the flood caught `player` in the chamber; `swept` is what the water took from their hand
## (empty for nothing).
signal caught(player: PlayerBody, swept: StringName)
## la-cueva-avisa: the flood caught this peer's own player; `swept` is what it took from their hand.
signal caught_me(swept: StringName)
## The chamber's cache was searched on this peer.
signal cache_opened
## la-marea-viva: the king tide came in (`on`) or went out on this peer.
signal flooded(on: bool)
## las-noventa-millas: the last tide took a step on this peer (1-based; `step == steps` is the last).
signal bar_flooded(step: int, steps: int)
## el-ciclon: the hurricane's surge stands at `level` rings on this peer now.
signal surged(level: int)

const NAME: StringName = &"Tide"
const CACHE_NAME: StringName = &"Cache"
## la-cueva-se-ve: GrowthView.LAID_GROUP, by its name alone: this script is read by the HUD, and that one is not.
const LAID_GROUP: StringName = &"laid_on_growth"
const HOST_ID: int = CoopSession.HOST_ID
const CREATURES_NAME: StringName = &"Creatures"
const TILE: float = float(IslandLayout.TILE)
## How far a stranded creature is moved at most, in tiles.
const UNSTICK_TILES: int = 8
const STEPS_8: Array[Vector2i] = [
	Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1),
	Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1),
]
## Where the cache's things land round it, in order.
const DROP_STEPS: Array[Vector2i] = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]
## Simple drawn shapes in the master palette for what has no art (the wet specks, the waterline).
const WET_SPECK: Color = Color("#8f563b")
const WATER: Color = Color("#5b6ee1")
const NOTCH: Color = Color("#ac3232")
## The tide mark's staff: its foot from its cell's middle, its painted face in the frame, and where its
## first warning tick goes.
const MARK_NAME: StringName = &"Mark"
const MARK_FOOT_PX: float = 8.0
const MARK_FACE: Rect2 = Rect2(6.0, 3.0, 6.0, 25.0)
const MARK_TICK: Vector2 = Vector2(17.0, 22.0)
## el-farallon: the chamber's neighbours by bit (north 1, east 2, south 4, west 8), and how much of the
## flood shows over the dry floor when the turn is due.
const CHAMBER_STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const COMING_WATER: float = 0.75
## la-mar-llega-primero: seconds after a turn that the host takes what the sea reached: by then the edge has run its
## way (TideCreep.LATE_S) and what lay there has gone under on every screen. And how much longer a client waits for
## the host's word, before it shows again what the host has not taken.
const TAKES_AFTER_S: float = TideCreep.LATE_S + 1.0
const WORD_S: float = 4.0

var tuning: TideTuning = null
## The ground the players read: the island's terrain with the tide on it.
var live: GridTerrain = null
var band: Array[Vector2i] = []
var chamber: Array[Vector2i] = []
var mark: Vector2i = TideBand.NO_CELL
## The staff drawn on `mark`, or null where there is none.
var mark_view: Node2D = null
var cache: CaveCache = null
## The tide on this peer.
var low: bool = false
## Host: the messages it sent (the solo test reads it).
var sent_count: int = 0
## Host: creatures the tide has moved off a cell they could not use.
var unstuck_count: int = 0
## Tests: a roll in [0, 1) in place of the keeper's own dice.
var roll: Callable = Callable()
## la-marea-viva: the king tide's numbers and the cells it covers on this island.
var viva: MareaViva = null
var flood: Array[Vector2i] = []
## la-marea-viva: whether the king tide is in on this peer.
var king: bool = false
## la-marea-baja: whether this island's layout is one the king tide covers (set by `furnish`; true
## for a keeper set up by hand, as the tests do).
var king_ground: bool = true
## la-proa-no-es-cueva: whether shade over rock opens a chamber here that the tide floods. Not on an
## island with a ship aground (set by `furnish`): what shades the rock there is her bow.
var caves: bool = true
## hueco-entre-piedras: whether the chamber lies beside a cave. Beside a roof (the guard post, a village's
## houses) it is a hollow in the rocks, and is called that (MareaWatch).
var in_cave: bool = true
## los-charcos: the tide pools of this island (the layout's own), and on the host how many catches
## the low tides have left in them and how many the high tides took back (tests read them).
var pools: Array[Vector2i] = []
## los-mangles: the mangrove cells the high tide floods on this island.
var rim: Array[Vector2i] = []
var pool_laid_count: int = 0
var pool_taken_back_count: int = 0
## Host: the pick-ups and pit stashes the king tide has washed away (tests read it).
var washed_count: int = 0
## las-noventa-millas: whether this island floods instead of turning the day's tide.
var bar_floods: bool = false
## Seconds from the island's furnishing to the flood's last step (the chain's time limit).
var bar_limit_s: float = 0.0
## la-boya: the chain variant this island drew (the buoy), whose own lines tell the flood's steps;
## null for a standard island.
var variant: ChainVariantData = null
## Each sand cell's ring: its Chebyshev distance to the built terrain's water, 1 at the edge.
var rings: Dictionary[Vector2i, int] = {}
var deepest_ring: int = 0
## The steps the flood has taken on this peer (0 before the first).
var bar_step: int = 0
## The flood's clock: the host's own; a client's copy is set again at each step (drawing only).
var bar_clock_s: float = 0.0
## The sand the flood has taken on this peer.
var bar_drowned: Dictionary[Vector2i, bool] = {}
## Host: the fires the flood put out.
var bar_doused_count: int = 0
## el-ciclon: the hurricane whose surge this island takes, or null; the rings of its land, how many of
## them the surge covers now on this peer, and (host) the pick-ups it took.
var surge: HurricaneKeeper = null
var surge_level: int = 0
var swept_count: int = 0

var _session: CoopSession = null
var _built: IslandLayout = null
var _seed: int = 0
var _read: bool = false
## la-tierra-viva: when the tide went out on this peer, and whether the band lies bare (drawing only).
var _low_at_s: float = 0.0
var _bare: bool = false
var _warn: int = 0
var _was_king: bool = false
var _nav: CreatureNav = null
var _flood_set: Dictionary[Vector2i, bool] = {}
var _rim_set: Dictionary[Vector2i, bool] = {}
var _pool_catch: Dictionary[Vector2i, Node] = {}
var _flood_marked: bool = false
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
## la-mar-llega-primero: what the sea is taking, by its instance id, with the count of the host's that it goes to; and
## the time of day at which the host takes it.
var _going: Dictionary[int, StringName] = {}
var _takes_at_s: float = 0.0
## los-charcos: the pools' own dice, so the cache's rolls stay as they were.
var _pool_dice: RandomNumberGenerator = RandomNumberGenerator.new()
## la-marca: the tide's own art (StructureArtData.tide_mark and tide_chamber), read on the first draw.
var _art: StructureArtData = null


## Every peer: the tide of the island `built` from `layout`, the journey's island number
## `journey_index`, in `session`. The caller hands `live` on as its own ground. (The island's scene
## is never named here: this script is read by the HUD, and the island preloads scenes that read
## the HUD.) An off-graph layout (the secret cay) has a band and, with no cave, no chamber.
## las-noventa-millas: a `chain` submerged at high tide with a time limit floods instead. la-boya: the
## keeper keeps the island's chain variant for its flood lines. la-proa-no-es-cueva: a `chain` with a ship
## has no cave, so no chamber opens in her camp or before her bow.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int, chain: ChainData = null) -> TideKeeper:
	var keeper := TideKeeper.new()
	keeper.name = NAME
	if chain != null and chain.submerged_at_high_tide and chain.time_limit_s > 0.0:
		keeper.bar_floods = true
		keeper.bar_limit_s = chain.time_limit_s
	# la-marea-baja: only an island the king tide covers has its ground (the run flag is the run's,
	# and the one the sandbar set stands until the host clears it later in the next island's set-up).
	var viva_numbers: MareaViva = MareaViva.standard()
	keeper.king_ground = layout != null and not layout.off_graph and viva_numbers.layout_ids.has(layout.id)
	keeper.variant = ChainVariants.variant_of(layout)
	# los-yates: her variant without the ship (the yacht graveyard) has its caves like any other key.
	keeper.caves = chain == null or chain.hull == null or (built != null and not built.poi_cells.has(chain.signature_poi_id))
	keeper.in_cave = ShelterArtData.standard().caves.get(IslandSource.source_id(layout), false)
	session.add_child(keeper)
	keeper.setup(session, built, TideBand.layout_seed(layout, journey_index))
	return keeper


## The tide of `session`'s island, or null.
static func of(session: CoopSession) -> TideKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as TideKeeper


## la-cueva-se-ve: the ground of the chamber and of the tide mark, in the world, for the plants to keep off
## (GrowthView, which finds this node by LAID_GROUP): a crown over the hollow hides the whole find.
func laid_on() -> Array[Rect2]:
	var grounds: Array[Rect2] = []
	var cells: Array[Vector2i] = chamber.duplicate()
	if mark != TideBand.NO_CELL:
		cells.append(mark)
	for cell: Vector2i in cells:
		grounds.append(Rect2(to_global(Vector2(cell) * TILE), Vector2.ONE * TILE))
	return grounds


## Every peer: reads `built` and takes over the ground of `session`. Call once, with this node in it.
func setup(session: CoopSession, built: IslandLayout, chamber_seed: int, with_tuning: TideTuning = null) -> void:
	tuning = with_tuning if with_tuning != null else TideTuning.standard()
	_session = session
	_built = built
	_seed = chamber_seed
	_dice.seed = chamber_seed
	_pool_dice.seed = chamber_seed + 1
	z_index = -1
	live = GridTerrain.new()
	live.cells = built.terrain.cells.duplicate()
	live.default_terrain = built.terrain.default_terrain
	live.current = built.terrain.current
	live.shaded = built.terrain.shaded
	live.indoors = built.terrain.indoors
	live.open_shade = built.terrain.open_shade
	live.structure_shade = built.terrain.structure_shade.duplicate()
	live.built = built.terrain
	if bar_floods:
		rings = rings_of(built)
		for cell: Vector2i in rings:
			deepest_ring = maxi(deepest_ring, rings[cell])
	else:
		band = TideBand.cells(built, tuning.band_tiles)
		if caves:
			chamber = TideBand.chamber(built, tuning, chamber_seed)
		mark = TideBand.mark_cell(built, chamber)
		if mark != TideBand.NO_CELL:
			_stand_mark()
		pools = built.tide_pools.duplicate()
		rim = TideBand.mangrove_rim(built, tuning.mangrove_flood_tiles)
		for cell: Vector2i in rim:
			_rim_set[cell] = true
			live.tidal[cell] = true
		# la-marea-baja: the band is the sea's at high tide, so nothing is built on it.
		for cell: Vector2i in band:
			live.tidal[cell] = true
	# la-marea-viva: the king tide never paints the final bar, which has its own last tide.
	viva = MareaViva.standard()
	if not bar_floods and king_ground:
		flood = viva.flood_cells(built)
		for cell: Vector2i in flood:
			_flood_set[cell] = true
	if not chamber.is_empty():
		cache = CaveCache.new()
		cache.name = CACHE_NAME
		cache.position = IslandLayout.cell_center(chamber[0])
		cache.hold_time_s = tuning.cache_hold_s
		cache.interacted.connect(_on_cache_searched)
		add_child(cache)
		add_to_group(LAID_GROUP)
	if session != null:
		var base: TerrainQuery = built.terrain
		if session.terrain == base or session.terrain == null:
			session.terrain = live
		for peer: int in session.peer_ids():
			var player := session.body(peer)
			if player != null and player.terrain == base:
				player.terrain = live
		session.join_state_sent.connect(_send_cache)
		if bar_floods:
			session.join_state_sent.connect(_send_bar)
	step()


func _process(_delta: float) -> void:
	step()


func _physics_process(delta: float) -> void:
	if not bar_floods:
		return
	if is_host():
		advance_bar(delta)
	elif bar_step < bar_steps():
		bar_clock_s += delta


## Reads the clock: turns the tide when its time has come and, on the host, keeps the creatures'
## grids with it. A flooding island has no day tide: its steps come from `advance_bar`.
func step() -> void:
	if tuning == null or live == null:
		return
	if bar_floods:
		if is_host():
			_bind_nav()
		return
	var now: float = time_s()
	var now_low: bool = Tide.is_low(tuning, now)
	var flagged: bool = king_flag()
	var now_king: bool = flagged and viva.is_in(now)
	# la-marea-baja: on a king-tide run its ground is the sea's for a while, so nothing is built on it.
	# The run flag is read here, and followed both ways: the host sets or clears it for each island
	# after its keeper is made, so a flag left from the sandbar can stand for a frame on the next.
	if flagged != _flood_marked:
		_flood_marked = flagged
		for cell: Vector2i in flood:
			if flagged:
				live.tidal[cell] = true
			else:
				live.tidal.erase(cell)
	if not _read or now_low != low or now_king != king:
		var first: bool = not _read
		var came_in: bool = now_king and not king
		var turned_now: bool = first or now_low != low
		_read = true
		if now_low and turned_now:
			_low_at_s = now - (TideCreep.TURN_S if first else 0.0)
		king = now_king
		_apply(now_low, first, turned_now)
		if came_in or (first and now_king):
			_wash(fposmod(now - viva.from_s, DayClock.DAY_S))
		if came_in or (not now_king and not first and _was_king):
			flooded.emit(now_king)
		_was_king = now_king
	# el-ciclon: the surge climbs and falls with the hurricane's time on this peer's sky.
	if surge != null:
		var level: int = surge_level_now()
		if level != surge_level:
			_surge_to(level)
	if not _going.is_empty() and fposmod(now - _takes_at_s - (0.0 if is_host() else WORD_S), DayClock.DAY_S) < DayClock.DAY_S / 2.0:
		_take()
	if is_host():
		_bind_nav()
	# la-tierra-viva: the wet specks show once the water's edge has run off the band (TideCreep), and as long
	# as no water stands on it or comes over it.
	var bare: bool = low and not king and surge_level <= 0 and next_turn_in_s() > TideCreep.TURN_S and fposmod(now - _low_at_s, DayClock.DAY_S) >= TideCreep.TURN_S
	if bare != _bare:
		_bare = bare
		queue_redraw()
	var warn: int = Tide.warn_step(tuning, now)
	if warn != _warn:
		_warn = warn
		queue_redraw()


## Seconds since dawn on this peer's copy of the host's clock.
func time_s() -> float:
	if _session != null and is_instance_valid(_session) and _session.climate != null:
		return _session.climate.time_of_day_s
	return WeatherManager.time_of_day_s()


## Seconds until the tide turns.
func next_turn_in_s() -> float:
	return Tide.next_turn_in_s(tuning, time_s())


## al-despertar: seconds until the day's tide, the king tide or a flood step puts the dry `cell` under water, on
## this peer's clock; INF for ground that none of them reaches. The hurricane's surge is not foreseen.
func dry_left_s(cell: Vector2i) -> float:
	if live == null or tuning == null:
		return INF
	if bar_floods:
		for step: int in range(bar_step + 1, bar_steps() + 1):
			if rings.has(cell) and rings[cell] <= ring_cut(step, bar_steps(), deepest_ring):
				return maxf(0.0, tuning.flood_at[step - 1] * bar_limit_s - bar_clock_s)
		return INF
	var left_s: float = next_turn_in_s() if low and (band.has(cell) or _rim_set.has(cell) or chamber.has(cell)) else INF
	if _flood_set.has(cell) and king_flag() and not king:
		left_s = minf(left_s, fposmod(viva.from_s - time_s(), DayClock.DAY_S))
	return left_s


## What the flood takes from whoever it catches at `cell`, by meter: nothing outside the chamber.
func catch_takes(cell: Vector2i) -> Dictionary[DataEnums.Meter, float]:
	var takes: Dictionary[DataEnums.Meter, float] = {}
	if chamber.has(cell):
		takes.assign(tuning.caught_meters)
	return takes


## la-tierra-viva, for drawing only: the dry cells the next turn or flood step puts under water, when it
## comes within `within_s` seconds on this peer's clock: {cells, in_s, king}; empty otherwise. The king tide
## comes with the day's own turn, so its ground is told with it; the hurricane's surge is not foreseen.
## cuando-toca-el-agua: and for the ear, which has to know whether it is the king tide that comes (`king`).
func coming_flood(within_s: float) -> Dictionary:
	var found: Array[Vector2i] = []
	if live == null or tuning == null:
		return {}
	var king_s: float = fposmod(viva.from_s - time_s(), DayClock.DAY_S) if not king and king_flag() else INF
	var in_s: float = next_bar_step_in_s() if bar_floods else minf(next_turn_in_s() if low else INF, king_s)
	if in_s < 0.0 or in_s > within_s:
		return {}
	if bar_floods:
		var cut: int = ring_cut(bar_step + 1, bar_steps(), deepest_ring)
		for cell: Vector2i in rings:
			if rings[cell] <= cut and not bar_drowned.has(cell):
				found.append(cell)
	else:
		var told: Dictionary[Vector2i, bool] = {}
		var takes: Array[Array] = [band, rim]
		if king_s <= in_s:
			takes.append(flood)
		for cells: Array in takes:
			for cell: Vector2i in cells:
				if not told.has(cell) and not TerrainQuery.is_water(live.terrain_at(cell)):
					told[cell] = true
					found.append(cell)
	return {"cells": found, "in_s": in_s, "king": not bar_floods and king_s <= in_s} if not found.is_empty() else {}


## Whether `cell` is uncovered sand of the band now.
func is_exposed(cell: Vector2i) -> bool:
	return low and band.has(cell)


## la-marea-viva: whether this island is under the king tide on this run (the host's run flag).
func king_flag() -> bool:
	return viva != null and not flood.is_empty() and _session != null and is_instance_valid(_session) \
			and _session.run_record != null and _session.run_record.has_flag(MareaViva.FLAG)


## la-marea-viva: whether the king tide comes in within its warning on this peer.
func king_coming() -> bool:
	return king_flag() and viva.is_coming(time_s())


## la-marea-viva: whether `cell` is under the king tide now.
func is_flooded(cell: Vector2i) -> bool:
	return king and flood.has(cell)


# Every peer: the king tide came in `since_s` ago and takes what lies on the flooded ground: the pick-ups go out
# with the water (la-mar-llega-primero: `_sea_takes`) and, on the host, a pit's stash is lost. (Pits are asked by
# method: naming their class here would load the crafting scenes with the HUD.)
func _wash(since_s: float) -> void:
	_sea_takes(_loose_on(flood), &"washed_count", since_s)
	if not is_host() or _session == null or not is_instance_valid(_session):
		return
	for node: Node in _session.entities.get_children():
		var pit := node as Node2D
		if pit == null or not pit.has_method("wash_away"):
			continue
		if _flood_set.has(SitePlacer.cell_at(_session.to_local(pit.global_position))):
			washed_count += int(pit.call("wash_away"))


## la-mar-llega-primero: whether the sea that comes in takes the pick-up `item`: it lay on what the last rise covered,
## or lies on what the king tide, whose edge is on its way over the sand, is about to cover.
func is_taking(item: Node2D) -> bool:
	return _going.has(item.get_instance_id()) or (_king_near() and _flood_set.has(SitePlacer.cell_at(item.position)) and not _floats(item))


## la-mar-llega-primero: whether there may be anything that `is_taking` says yes to.
func is_taking_any() -> bool:
	return not _going.is_empty() or _king_near()


func _king_near() -> bool:
	return king_flag() and not king and fposmod(viva.from_s - time_s(), DayClock.DAY_S) <= TideCreep.TURN_S


# la-mar-llega-primero, every peer: the pick-ups lying on `cells` that do not float.
func _loose_on(cells: Array[Vector2i]) -> Array[Node]:
	var lying: Array[Node] = []
	if cells.is_empty() or _session == null or not is_instance_valid(_session) or _session.pickups == null:
		return lying
	var reached: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		reached[cell] = true
	for node: Node in _session.pickups.get_children():
		var item := node as Node2D
		if item == null or item.is_queued_for_deletion() or not ("item_id" in item):
			continue
		if reached.has(CreatureNav.cell_of(_session.to_local(item.global_position))) and not _floats(item):
			lying.append(item)
	return lying


# la-mar-llega-primero, every peer: the sea rose over `lying` `since_s` ago. The host counts what it takes in
# `counted`. A client that hears of the rise late has nothing to wait for: the host has taken it by then.
func _sea_takes(lying: Array[Node], counted: StringName, since_s: float) -> void:
	if lying.is_empty() or (since_s >= TAKES_AFTER_S and not is_host()):
		return
	for item: Node in lying:
		_going[item.get_instance_id()] = counted
	_takes_at_s = time_s() + TAKES_AFTER_S - since_s


# la-mar-llega-primero: its time is up. The spawner removes on every client what the host takes here.
func _take() -> void:
	for id: int in _going:
		var item := instance_from_id(id) as Node
		if is_host() and item != null and not item.is_queued_for_deletion():
			item.queue_free()
			set(_going[id], int(get(_going[id])) + 1)
	_going.clear()


# lo-armado-cumple: whether the pick-up `item` floats (a tied bundle, a cooler): the water that takes the
# rest leaves it, in shallows anyone wades to and on the sand again once the sea goes down.
static func _floats(item: Node) -> bool:
	if not ("item_id" in item):
		return false
	var data := GameState.content.get_entry(&"items", item.get(&"item_id")) as ItemData
	return data != null and data.floats


func is_host() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()


## Whether the chamber's cache has been searched, on this peer.
func cache_is_open() -> bool:
	return cache != null and cache.opened


## What the chamber's cache holds: the tuning's roll for this island, the same whoever searches it.
func cache_contents() -> Array[TideLoot]:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed ^ 0x5eaca5e
	return tuning.roll_cache(rng)


@rpc("authority", "call_remote", "reliable")
func receive_cache_open() -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		_open_cache()


## la-cueva-avisa: the host tells this peer that the flood caught its player, and what it took.
@rpc("authority", "call_remote", "reliable")
func receive_caught(swept: String) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		caught_me.emit(StringName(swept))


## las-noventa-millas: how many flood steps there are (0 on an island that does not flood).
func bar_steps() -> int:
	return tuning.flood_at.size() if bar_floods and tuning != null else 0


## Seconds until the next flood step on this peer's clock, or -1 when no step is left.
func next_bar_step_in_s() -> float:
	var steps: int = bar_steps()
	if bar_step >= steps:
		return -1.0
	return maxf(0.0, tuning.flood_at[bar_step] * bar_limit_s - bar_clock_s)


## la-marea-avisada: seconds until the flood's last step, when the raft leaves, on this peer's clock; -1
## once it has come.
func bar_left_s() -> float:
	return -1.0 if bar_step >= bar_steps() else maxf(0.0, bar_limit_s - bar_clock_s)


## Whether the next flood step is near (inside the tuning's warning seconds).
func bar_warning() -> bool:
	var left: float = next_bar_step_in_s()
	return left >= 0.0 and left <= tuning.warn_s


## Host: runs the flood's clock `delta` seconds; a step whose time has come floods here and is sent
## to every client whose island is loaded.
func advance_bar(delta: float) -> void:
	if not bar_floods or bar_step >= bar_steps():
		return
	bar_clock_s += delta
	var due: int = step_at(tuning.flood_at, bar_limit_s, bar_clock_s)
	if due <= bar_step:
		return
	_bar_to(due)
	if _session == null or not is_instance_valid(_session):
		return
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			receive_bar_step.rpc_id(peer, bar_step, bar_clock_s)
			sent_count += 1


@rpc("authority", "call_remote", "reliable")
func receive_bar_step(step: int, at_s: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	bar_clock_s = at_s
	_bar_to(step)


## How many of `flood_at`'s steps have come `elapsed_s` into a flood whose last step is at
## `limit_s` (0 before the first).
static func step_at(flood_at: Array[float], limit_s: float, elapsed_s: float) -> int:
	var count: int = 0
	for fraction: float in flood_at:
		if elapsed_s >= fraction * limit_s:
			count += 1
	return count


## The deepest ring under water after step `step` of `steps` on a bar whose deepest ring is
## `deepest`: the edge goes at the first step, the rings between climb evenly, and the middle goes
## only at the last, so the bar is never gone before its time.
static func ring_cut(step: int, steps: int, deepest: int) -> int:
	if step <= 0 or steps <= 0:
		return 0
	if step >= steps:
		return deepest
	return mini(deepest - 1, maxi(1, step * deepest / steps))


## la-boya (weather-daynight "The last tide on a variant"): what this peer's player says as flood step
## `step` comes, in `locale`: the island's variant's own line when it carries one, else the tuning's.
func flood_line(step: int, locale: String = Habla.locale) -> String:
	var own: String = variant.flood_text(step, locale) if variant != null else ""
	if not own.is_empty() or tuning == null:
		return own
	return tuning.flood_line(step, locale)


## con-otros-ojos: the name the line of flood step `step` goes by where its other ways are written
## (OtrosOjos): the variant's own when the line is.
func flood_key(step: int) -> StringName:
	if variant != null and not variant.flood_text(step, "es").is_empty():
		return StringName("marea_%s_%d" % [variant.id, step])
	return StringName("marea_%d" % step)


## un-texto-a-la-vez: what whoever the raft floats off with says of the last step, in `locale`: the variant's own
## line first, as `flood_line`; and the name it goes by.
func off_line(locale: String = Habla.locale) -> String:
	if variant != null and not variant.flood_off_es.is_empty():
		return Habla.both(variant.flood_off_es, variant.flood_off_en, locale)
	return Habla.both(tuning.flood_off_es, tuning.flood_off_en, locale) if tuning != null else ""


func off_key() -> StringName:
	if variant != null and not variant.flood_off_es.is_empty():
		return StringName("marea_%s_a_bordo" % variant.id)
	return &"marea_a_bordo"


## la-boya: the weather window's text once flood step `step` has come, the variant's first.
func flood_hint(step: int, locale: String = Habla.locale) -> String:
	var own: String = variant.flood_text(step, locale, true) if variant != null else ""
	if not own.is_empty() or tuning == null:
		return own
	return tuning.flood_hint(step, locale)


## Each land cell of `built` and its ring: its Chebyshev distance to the nearest water (1 beside it).
static func rings_of(built: IslandLayout) -> Dictionary[Vector2i, int]:
	var terrain: GridTerrain = built.terrain
	var found: Dictionary[Vector2i, int] = {}
	var queue: Array[Vector2i] = []
	for cell: Vector2i in terrain.cells:
		if TerrainQuery.is_water(terrain.cells[cell]):
			continue
		for offset: Vector2i in STEPS_8:
			if TerrainQuery.is_water(terrain.terrain_at(cell + offset)):
				found[cell] = 1
				queue.append(cell)
				break
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for offset: Vector2i in STEPS_8:
			var next: Vector2i = cell + offset
			if found.has(next) or not terrain.cells.has(next) or TerrainQuery.is_water(terrain.cells[next]):
				continue
			found[next] = found[cell] + 1
			queue.append(next)
	return found


## el-ciclon: this island takes `keeper`'s surge from now on (the island calls it once the hurricane's
## keeper is furnished). The rings are read once from the built terrain.
func set_surge(keeper: HurricaneKeeper) -> void:
	surge = keeper
	if rings.is_empty() and _built != null:
		rings = rings_of(_built)
		for cell: Vector2i in rings:
			deepest_ring = maxi(deepest_ring, rings[cell])
	step()


## el-ciclon: whether the hurricane's surge covers `cell` now on this peer.
func is_surged(cell: Vector2i) -> bool:
	return surge_level > 0 and rings.has(cell) and rings[cell] <= surge_level


## techo-que-tape: whether the hurricane's surge covers `cell` now or will before it goes down: the rings it climbs, and
## the sand that only the low tide lends.
func surge_takes(cell: Vector2i) -> bool:
	if surge == null or not is_instance_valid(surge) or surge.tuning == null or surge.weather == null:
		return false
	if not rings.has(cell):
		return _built != null and TerrainQuery.is_water(_built.terrain.terrain_at(cell))
	return is_surged(cell) or (rings[cell] <= surge.weather.water_rise_tiles and surge.tuning.sea_rising(surge.weather, surge.elapsed_s()))


## el-ciclon: the rings the surge covers now on this peer's sky (0 with no surge or no storm blowing).
func surge_level_now() -> int:
	if surge == null or not is_instance_valid(surge) or surge.tuning == null:
		return 0
	return surge.tuning.surge_level(surge.weather, surge.elapsed_s())


# Every peer: the surge stands at `level` rings from now on. Land at or under it reads as shallows,
# land above it its built ground; the band is under water while it stands. On the host a rise puts
# out the fires, takes the pick-ups (la-mar-llega-primero: once the edge has got to them) and moves the creatures
# on the cells it reached.
func _surge_to(level: int) -> void:
	var rose: bool = level > surge_level
	if not rose:
		_take()
	surge_level = level
	if level <= 0 and low:
		# The band comes out now, whenever the tide went out.
		_low_at_s = time_s()
	var reached: Array[Vector2i] = []
	var changed: Array[Vector2i] = []
	for cell: Vector2i in rings:
		var under: bool = rings[cell] <= level
		var kind: DataEnums.Terrain = DataEnums.Terrain.SHALLOWS if under or is_flooded(cell) else _built.terrain.terrain_at(cell)
		if live.terrain_at(cell) != kind:
			live.cells[cell] = kind
			changed.append(cell)
			if under:
				reached.append(cell)
	var band_kind: DataEnums.Terrain = DataEnums.Terrain.BEACH if low and not king and level <= 0 else DataEnums.Terrain.SHALLOWS
	for cell: Vector2i in band:
		if live.terrain_at(cell) != band_kind:
			live.cells[cell] = band_kind
			changed.append(cell)
			if band_kind == DataEnums.Terrain.SHALLOWS:
				reached.append(cell)
	live.revision += 1
	if is_host():
		if _nav != null:
			for cell: Vector2i in changed:
				_nav.set_tide_cell(cell, live.cells[cell])
			_unstick()
		if rose:
			_douse(reached)
	if rose:
		# hasta-el-borde: whoever comes in as the last ring rises finds them all risen at once, and the sea takes only from
		# that one: what lies in the shallows of an earlier ring was set down there (the band went under with the first).
		var risen: Array[Vector2i] = reached if is_host() else reached.filter(func(cell: Vector2i) -> bool: return rings.get(cell, 1) == level)
		_sea_takes(_loose_on(risen), &"swept_count", surge.elapsed_s() - surge.tuning.rises_at_s(surge.weather, level))
	queue_redraw()
	surged.emit(level)


# Every peer: the flood stands at `step` from now on. The rings it reaches turn to shallows on the
# live ground (the art, the bodies and, on the host, the creatures' grids follow); on the host a fire
# on them goes out.
func _bar_to(step: int) -> void:
	var steps: int = bar_steps()
	var to: int = clampi(step, 0, steps)
	if to <= bar_step:
		return
	bar_step = to
	var cut: int = ring_cut(to, steps, deepest_ring)
	var taken: Array[Vector2i] = []
	for cell: Vector2i in rings:
		if rings[cell] <= cut and not bar_drowned.has(cell):
			bar_drowned[cell] = true
			live.cells[cell] = DataEnums.Terrain.SHALLOWS
			taken.append(cell)
	live.revision += 1
	if is_host():
		if _nav != null:
			for cell: Vector2i in taken:
				_nav.set_tide_cell(cell, DataEnums.Terrain.SHALLOWS)
			_unstick()
		_douse(taken)
	queue_redraw()
	bar_flooded.emit(to, steps)


# Host: a lit fire on sand the flood took goes out (Brogue's flood water puts fires out). Fires are
# asked by group and by method: this script is read by the HUD.
func _douse(cells: Array[Vector2i]) -> void:
	if cells.is_empty() or not is_inside_tree():
		return
	var taken: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		taken[cell] = true
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		if not (node is Node2D) or not node.has_method(&"put_out") or CoopSession.of(node) != _session:
			continue
		if taken.has(CreatureNav.cell_of((node as Node2D).global_position)):
			node.call(&"put_out")
			bar_doused_count += 1


# Host: a joiner or a rejoined player hears how far the flood has come and the clock, after the
# world state that loads its island.
func _send_bar(peer: int) -> void:
	if bar_floods and is_host() and multiplayer.get_peers().has(peer):
		receive_bar_step.rpc_id(peer, bar_step, bar_clock_s)
		sent_count += 1


func _apply(now_low: bool, first: bool, turned_now: bool = true) -> void:
	low = now_low
	# la-marea-viva: while the king tide is in, the low tide never uncovers the band; el-ciclon: nor
	# while the hurricane's surge stands.
	var band_kind: DataEnums.Terrain = DataEnums.Terrain.BEACH if low and not king and surge_level <= 0 else DataEnums.Terrain.SHALLOWS
	var chamber_kind: DataEnums.Terrain = DataEnums.Terrain.ROCK if low else DataEnums.Terrain.DEEP
	for cell: Vector2i in band:
		live.cells[cell] = band_kind
	# el-ciclon: sand under the hurricane's surge stays under it when the day's tide turns.
	for cell: Vector2i in flood:
		live.cells[cell] = DataEnums.Terrain.SHALLOWS if king or is_surged(cell) else _built.terrain.cells[cell]
	for cell: Vector2i in chamber:
		live.cells[cell] = chamber_kind
	# los-mangles: the high tide (and the king tide) floods the mangrove's rim; the low tide gives the
	# roots back.
	var rim_kind_wet: bool = not low or king
	for cell: Vector2i in rim:
		live.cells[cell] = DataEnums.Terrain.SHALLOWS if rim_kind_wet else DataEnums.Terrain.MANGROVE
	# The ground's art follows the tide: the island's TerrainView draws this grid again, so the
	# uncovered band is real beach with its shore foam, not squares laid over the water.
	live.revision += 1
	if cache != null:
		cache.dry = low
	if turned_now and not first and not low:
		_sea_takes(_catch_left(), &"pool_taken_back_count", Tide.since_turn_s(tuning, time_s()))
	if is_host():
		if _nav != null:
			_push_nav()
			_unstick()
		if turned_now and not first and not low:
			_catch_players()
		if turned_now and not first:
			_turn_pools()
	queue_redraw()
	if turned_now:
		turned.emit(low)


# los-charcos, every peer: the catches in the pools that nobody has picked up, which the high tide takes back. The
# host knows its own; a client tells them by what lies in the middle of a pool and was not set down there.
func _catch_left() -> Array[Node]:
	return _loose_on(pools).filter(func(item: Node2D) -> bool:
		if is_host():
			return _pool_catch.values().has(item)
		return item.get(&"item_id") == tuning.pool_catch_id and not item.get(&"set_down") and item.position == IslandLayout.cell_center(SitePlacer.cell_at(item.position)))


# los-charcos, host: a low tide (that the king tide does not hold back) may leave a catch in each
# empty tide pool; what the high tide takes back (`_catch_left`) is no longer its own.
func _turn_pools() -> void:
	if pools.is_empty() or _session == null or not is_instance_valid(_session) or not _session.has_method(&"spawn_pickup"):
		return
	if not low:
		_pool_catch.clear()
		return
	if king or tuning.pool_catch_chance <= 0.0 or tuning.pool_catch_id.is_empty():
		return
	for cell: Vector2i in pools:
		var held: Node = _pool_catch.get(cell, null)
		if held != null and is_instance_valid(held) and not held.is_queued_for_deletion():
			continue
		var chance: float = float(roll.call()) if roll.is_valid() else _pool_dice.randf()
		if chance >= tuning.pool_catch_chance:
			continue
		var item: Node = _session.call(&"spawn_pickup", tuning.pool_catch_id, maxi(tuning.pool_catch_count, 1), IslandLayout.cell_center(cell))
		if item != null:
			_pool_catch[cell] = item
			pool_laid_count += 1


# Host: the island's creature spawner is made after this keeper; once it is there its grids take
# the tide as it stands and its world reads the live ground. (Asked by name and by property: naming
# the spawner's class here would load every creature scene with the HUD.)
func _bind_nav() -> void:
	if _nav != null:
		return
	var spawner: Node = _spawner()
	var nav := spawner.get(&"nav") as CreatureNav if spawner != null else null
	if nav == null:
		return
	bind(nav)
	var world: Object = spawner.get(&"world")
	if world != null:
		world.set(&"terrain", live)
	_unstick()


func _spawner() -> Node:
	if _session == null or not is_instance_valid(_session):
		return null
	return _session.get_node_or_null(NodePath(CREATURES_NAME))


## Host: `nav` follows the tide from now on (the island's creature grids).
func bind(nav: CreatureNav) -> void:
	_nav = nav
	_push_nav()


## Host (el-casco-por-dentro): something other than the tide changed the live ground at `cell` (a deck
## plate that gave): the creatures' grids follow it.
func ground_changed(cell: Vector2i) -> void:
	if _nav != null:
		_nav.set_tide_cell(cell, live.terrain_at(cell))


func _push_nav() -> void:
	for cell: Vector2i in band:
		_nav.set_tide_cell(cell, live.cells[cell])
	for cell: Vector2i in chamber:
		_nav.set_tide_cell(cell, live.cells[cell])
	for cell: Vector2i in bar_drowned:
		_nav.set_tide_cell(cell, live.cells[cell])
	for cell: Vector2i in rim:
		_nav.set_tide_cell(cell, live.cells[cell])
	# la-marea-baja: the king tide's ground too, in and out (it was left to the drawn grid).
	for cell: Vector2i in flood:
		_nav.set_tide_cell(cell, live.cells[cell])
	if surge != null and surge_level > 0:
		for cell: Vector2i in rings:
			if rings[cell] <= surge_level:
				_nav.set_tide_cell(cell, live.cells[cell])


# Host: a creature standing on a cell the tide changed into one it cannot use (a crab in the
# flooded chamber, a fish on the uncovered sand) is put on the nearest cell it can use, and plans
# its way again.
func _unstick() -> void:
	var spawner: Node = _spawner()
	if spawner == null or not spawner.has_method(&"creatures"):
		return
	var all: Array = spawner.call(&"creatures")
	for entry: Variant in all:
		if not is_instance_valid(entry) or not (entry is Node2D):
			continue
		var creature: Node2D = entry
		var data := creature.get(&"data") as CreatureData
		if data == null:
			continue
		var cell: Vector2i = CreatureNav.cell_of(creature.position)
		if not band.has(cell) and not chamber.has(cell) and not bar_drowned.has(cell) and not _flood_set.has(cell) and not _rim_set.has(cell) and not (surge != null and rings.has(cell)):
			continue
		if suits(data.domains, live.terrain_at(cell)):
			continue
		# el-agua-mala-en-la-orilla: a drifting thing is left where the sea leaves it.
		if data.behavior == CreatureData.Behavior.DRIFT_TRAP and not TerrainQuery.blocks(live.terrain_at(cell)) and not TerrainQuery.is_water(live.terrain_at(cell)):
			continue
		var to: Vector2i = nearest_suited(cell, data.domains)
		if to == TideBand.NO_CELL:
			continue
		creature.position = CreatureNav.center_of(to)
		var brain: Variant = creature.get(&"brain")
		if brain is Object and (brain as Object).has_method(&"forget_path"):
			(brain as Object).call(&"forget_path")
		unstuck_count += 1


## Whether a creature of `domains` can stand on ground of `kind`: anything in the air; a land
## creature on dry ground, and in the shallows only if it also wades; a water creature in the water
## of its depth; nothing in a bulkhead.
static func suits(domains: Array, kind: DataEnums.Terrain) -> bool:
	if TerrainQuery.blocks(kind):
		return false
	if domains.has(CreatureData.Domain.AIR) or domains.is_empty():
		return true
	if kind == DataEnums.Terrain.DEEP:
		return domains.has(CreatureData.Domain.DEEP)
	if kind == DataEnums.Terrain.SHALLOWS:
		return domains.has(CreatureData.Domain.SHALLOW)
	return domains.has(CreatureData.Domain.LAND)


## The nearest cell to `from` a creature of `domains` can stand on, within UNSTICK_TILES; NO_CELL
## when there is none.
func nearest_suited(from: Vector2i, domains: Array) -> Vector2i:
	var seen: Dictionary[Vector2i, bool] = {from: true}
	var queue: Array[Vector2i] = [from]
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		if cell != from and live.cells.has(cell) and suits(domains, live.cells[cell]):
			return cell
		for step: Vector2i in STEPS_8:
			var next: Vector2i = cell + step
			if seen.has(next) or maxi(absi(next.x - from.x), absi(next.y - from.y)) > UNSTICK_TILES:
				continue
			seen[next] = true
			queue.append(next)
	return TideBand.NO_CELL


# Host: the chamber flooded. Whoever stands in it pays for staying past the turn.
func _catch_players() -> void:
	if chamber.is_empty() or _session == null or not is_instance_valid(_session):
		return
	for peer: int in _session.peer_ids():
		var player := _session.body(peer)
		if player == null or not is_instance_valid(player) or player.terrain != live:
			continue
		if player.meters.dead or player.taken or not chamber.has(player.cell()):
			continue
		for meter: DataEnums.Meter in tuning.caught_meters:
			player.meters.add(meter, tuning.caught_meters[meter])
		var swept: StringName = _sweep(player)
		caught.emit(player, swept)
		if peer == multiplayer.get_unique_id():
			caught_me.emit(swept)
		elif multiplayer.get_peers().has(peer):
			receive_caught.rpc_id(peer, String(swept))
			sent_count += 1


# Host: the water may take what `player` has in hand; it is left floating in the chamber as it was
# (uses, freshness). Worn gear is on the body, and a sealed bundle stays held: no pick-up carries one.
func _sweep(player: PlayerBody) -> StringName:
	var chance: float = float(roll.call()) if roll.is_valid() else _dice.randf()
	var slot: int = player.held_slot
	if chance >= tuning.sweep_chance or tuning.sweep_units <= 0 or slot < 0 or slot >= player.inventory.slots.size():
		return &""
	var held: InventorySlot = player.inventory.slots[slot]
	var id: StringName = held.item_id
	if id.is_empty() or held.worn or not held.bundle.is_empty():
		return &""
	var uses: int = held.uses_left
	var spoil_left_s: float = held.spoil_left_s if player.inventory.spoils(id) else -1.0
	var taken: int = player.inventory.take_from_slot(slot, tuning.sweep_units)
	if taken <= 0:
		return &""
	var lying: WorldItem = _session.spawn_pickup(id, taken, IslandLayout.cell_center(chamber[chamber.size() - 1]))
	if lying != null:
		lying.uses_left = uses
		lying.spoil_left_s = spoil_left_s
	return id


# Host: the first completed search on the dry floor lays what the cache holds beside it.
func _on_cache_searched(by: Node) -> void:
	if cache == null or cache.opened or not low or not is_host() or not (by is PlayerBody):
		return
	var rolled: Array[TideLoot] = cache_contents()
	var at: int = 0
	for row: TideLoot in rolled:
		if not GameState.content.has_entry(&"items", row.item_id):
			continue
		_session.spawn_pickup(row.item_id, row.count, cache.position + Vector2(DROP_STEPS[at % DROP_STEPS.size()]) * (TILE * 0.5), 0.0, cache.position)
		at += 1
	_open_cache()
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			receive_cache_open.rpc_id(peer)
			sent_count += 1


func _open_cache() -> void:
	if cache == null or cache.opened:
		return
	cache.opened = true
	PropPop.open(cache)
	cache_opened.emit()


# Host: a joiner or a rejoined player hears that the cache is open, after the world state that loads
# its island.
func _send_cache(peer: int) -> void:
	if cache_is_open() and is_host() and multiplayer.get_peers().has(peer):
		receive_cache_open.rpc_id(peer)
		sent_count += 1


## How far the coming turn shows, 0 to 1 (the water creeping back over the band, or off it).
func warn_fraction() -> float:
	return float(_warn) / float(tuning.warn_steps) if tuning != null and tuning.warn_steps > 0 else 0.0


func _draw() -> void:
	if live == null:
		return
	var coming: float = warn_fraction()
	# The band itself is drawn by the island's TerrainView (beach at low tide, shallows at high);
	# here only the wet specks that tell uncovered sand from the dry beach.
	if low:
		for cell: Vector2i in band if _bare else ([] as Array[Vector2i]):
			var origin: Vector2 = Vector2(cell) * TILE
			draw_rect(Rect2(origin + Vector2(float(posmod(cell.x * 7 + cell.y * 3, 11)) + 2.0, float(posmod(cell.x * 5 + cell.y * 11, 9)) + 3.0), Vector2(2.0, 1.0)), WET_SPECK)
		# At high tide the TerrainView draws the chamber as the sea it is.
		for cell: Vector2i in chamber:
			var at := Rect2(Vector2(cell) * TILE, Vector2(TILE, TILE))
			var dry := Rect2(Vector2(chamber_sides(cell, chamber) * TILE, 0.0), Vector2(TILE, TILE))
			draw_texture_rect_region(_tide_art().tide_chamber, at, dry)
			if coming > 0.0:
				draw_texture_rect_region(_tide_art().tide_chamber, at, Rect2(dry.position + Vector2(0.0, TILE), dry.size), Color(1.0, 1.0, 1.0, coming * COMING_WATER))
	if mark_view != null:
		mark_view.queue_redraw()


## el-farallon: the sides on which `cell`'s chamber goes on (north 1, east 2, south 4, west 8), the column
## of its tile in StructureArtData.tide_chamber: a hollow of several cells has one rim round it all.
static func chamber_sides(cell: Vector2i, cells: Array[Vector2i]) -> int:
	var sides: int = 0
	for index: int in CHAMBER_STEPS.size():
		if cells.has(cell + CHAMBER_STEPS[index]):
			sides |= 1 << index
	return sides


# The tide mark on the rocks: a staff as tall as a person with its painted face, a notch across its middle
# and the water on it. Wet up to the line; one red tick beside it per warning step as the turn comes.
func _draw_mark() -> void:
	var texture: Texture2D = _tide_art().tide_mark
	var corner: Vector2 = Vector2(-texture.get_size().x / 2.0, MARK_FOOT_PX - texture.get_size().y)
	mark_view.draw_texture(texture, corner)
	var wet: float = floorf(mark_level() * MARK_FACE.size.y)
	mark_view.draw_rect(Rect2(corner + MARK_FACE.position + Vector2(0.0, MARK_FACE.size.y - wet), Vector2(MARK_FACE.size.x, wet)), Color(WATER, 0.8))
	for i: int in _warn:
		mark_view.draw_rect(Rect2(corner + MARK_TICK + Vector2(0.0, -float(i) * 4.0), Vector2(2.0, 2.0)), NOTCH)


func _tide_art() -> StructureArtData:
	if _art == null:
		_art = StructureArtData.standard()
	return _art


# los-trastos-de-la-playa: the staff stands, so it is sorted among the people round it and not under them.
func _stand_mark() -> void:
	y_sort_enabled = true
	mark_view = Node2D.new()
	mark_view.name = MARK_NAME
	mark_view.z_index = -z_index
	mark_view.position = IslandLayout.cell_center(mark)
	mark_view.draw.connect(_draw_mark)
	add_child(mark_view)


## The waterline on the mark, 0 (lowest) to 1 (highest): under the notch at low tide, over it at
## high tide, and at the notch as the tide turns.
func mark_level() -> float:
	var swing: float = 0.5 * sin(PI * Tide.stretch_fraction(tuning, time_s()))
	return 0.5 - swing if low else 0.5 + swing
