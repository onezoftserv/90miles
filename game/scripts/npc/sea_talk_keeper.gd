class_name SeaTalkKeeper
extends NpcRole
## se-habla-a-bordo (npcs-dialogue "The companions talk at sea"): what the companions aboard a crossing say as
## it goes: setting off, in a calm stretch, once a shark went by, a rock or a swell hit or the squall blew,
## once the cutter went away or a castaway climbed on, with land ahead, with Florida ahead, to a rider who fell
## in, and in the water once the vessel broke. The words are data: the state `mar` of a companion's dialogue,
## whose lines each name their moment (`slot`).
## - Host: reads each crossing under way, and when nothing needs the riders' eyes it has one companion say
##   one line, each line once a run. What the crossing's HUD says on its row always goes first
##   (con-los-ojos-en-el-mar: how it opens and how a danger ended too, not only the danger).
## - Every peer: the riders of that crossing see it by the companion drawn aboard (CrossingCompanionsLook,
##   CallWindows), and their profile keeps it.
## Words only: nothing on the crossing changes. Works the same with exactly one player offline.

const NODE_NAME: StringName = &"CharlaDeMar"
## The dialogue state of the lines, and their moments.
const SEA: StringName = &"mar"
const OUT: StringName = &"salida"
const CALM: StringName = &"calma"
const SHARK: StringName = &"tiburon"
const HIT: StringName = &"golpe"
const SQUALL: StringName = &"turbonada"
const LAND: StringName = &"tierra"
const FLORIDA: StringName = &"yuma"
const OVERBOARD: StringName = &"borda"
const WATER: StringName = &"agua"
## con-los-ojos-en-el-mar: setting off on the last crossing, the cutter gone, and a castaway pulled aboard.
const LAST_OUT: StringName = &"estrecho"
const CUTTER: StringName = &"lancha"
const CASTAWAY: StringName = &"naufrago"
const MOMENTS: Array[StringName] = [OUT, CALM, SHARK, HIT, SQUALL, LAND, FLORIDA, OVERBOARD, WATER, LAST_OUT, CUTTER, CASTAWAY]
## con-los-ojos-en-el-mar: said however much was said before: nobody spends on small talk the word for the coast,
## for the cutter or for whoever climbs aboard.
const ALWAYS: Array[StringName] = [LAND, FLORIDA, OVERBOARD, WATER, CUTTER, CASTAWAY]
## These two are shouts at somebody in the water, and count for nothing.
const SHOUTS: Array[StringName] = [OVERBOARD, WATER]
## Seconds of crossing before the first word, between two, before small talk, and after the vessel breaks or
## a rider falls in.
const FIRST_S: float = 3.0
const GAP_S: float = 11.0
const CALM_GAP_S: float = 17.0
const WATER_S: float = 1.0
## Setting off is over after this long; what just happened is worth a word this long.
const OUT_UNTIL_S: float = 20.0
const FRESH_S: float = 12.0
## And no sooner than this after it.
const AFTER_S: float = 1.5
## The share of the crossing gone by when land shows.
const LAND_SHARE: float = 0.8
## con-los-ojos-en-el-mar: from here on the coast is told beside whatever the row says but a danger: there is
## no later.
const COAST_SHARE: float = 0.9
## Lines in one crossing, by one companion in it, and small talk in it: one, and with two aboard another past
## the middle.
const PER_CROSSING: int = 5
const PER_MATE: int = 3
const CALMS: int = 2
const SECOND_CALM_SHARE: float = 0.5
## con-los-ojos-en-el-mar: nobody calls the sea calm this soon after something went by, dodged or not.
const STIRRED_S: float = 8.0
## Seconds between two looks at the crossings under way.
const LOOK_S: float = 0.2
## What the vessel loses to a rock or debris, at least; a leak loses less between two looks.
const HIT_LOSS: float = 1.0


## What the host keeps of one crossing under way.
class Trip extends RefCounted:
	## Its beats were read up to here, with this left of its vessel.
	var read_s: float = 0.0
	var value: float = 0.0
	## What just happened, and when.
	var fresh: StringName = &""
	var fresh_s: float = 0.0
	## When anything last went by, whether it touched the vessel or not.
	var stirred_s: float = -INF
	## Whether the cutter had gone already, and how many encounters were settled.
	var cutter_gone: bool = false
	var settled: int = 0
	## When the last line was said and the next one may be, and when the vessel broke.
	var said_s: float = 0.0
	var next_s: float = FIRST_S
	var broke_s: float = -1.0
	## Since when somebody is in the water beside the vessel, or -1.
	var fell_s: float = -1.0
	## Riders already dead when it set off: somebody else dying on it keeps everybody quiet.
	var dead: int = 0
	var lines: int = 0
	## Companion id -> lines, and moment -> lines.
	var by_mate: Dictionary[StringName, int] = {}
	var by_moment: Dictionary[StringName, int] = {}


## Host: the ids of the lines said at sea this run.
var said: Array[StringName] = []
# Host: crossing number -> its Trip; and seconds to the next look.
var _trips: Dictionary[int, Trip] = {}
var _wait_s: float = 0.0


func node_name() -> StringName:
	return NODE_NAME


## The party is ashore: what was kept of its crossings goes.
func island_ready() -> void:
	_trips.clear()


func _physics_process(delta: float) -> void:
	_wait_s -= delta
	if _wait_s > 0.0 or not is_host():
		return
	_wait_s = LOOK_S
	for crossing: Crossing in Crossing.under_way(session()):
		look(crossing)


## Host: reads what happened on `crossing` since the last look and, if it is time, has somebody speak.
## Returns the id of the line said, or "".
func look(crossing: Crossing) -> StringName:
	if not _trips.has(crossing.serial):
		_trips[crossing.serial] = Trip.new()
		_trips[crossing.serial].value = crossing.integrity.value
		_trips[crossing.serial].dead = _dead_on(crossing)
		_trips[crossing.serial].cutter_gone = _cutter_gone(crossing)
		_trips[crossing.serial].settled = _settled_encounters(crossing)
	var trip: Trip = _trips[crossing.serial]
	_read(crossing, trip)
	if keeper.news.mourning or _dead_on(crossing) > trip.dead:
		return &""
	var moment: StringName = _call_out(crossing, trip)
	if moment.is_empty() and crossing.elapsed_s >= trip.next_s:
		moment = _moment(crossing, trip)
		if trip.lines >= PER_CROSSING and not ALWAYS.has(moment):
			# Not kept either: it would stand before the coast, which is told however much was said.
			trip.fresh = &""
			return &""
	return &"" if moment.is_empty() else _speak(crossing, trip, moment)


# What the crossing's beats did to the vessel since the last look.
func _read(crossing: Crossing, trip: Trip) -> void:
	var now: float = crossing.elapsed_s
	var lost: float = trip.value - crossing.integrity.value
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if beat.time_s <= trip.read_s or beat.time_s > now:
			continue
		if beat.kind != CrossingBeat.Kind.FLOTSAM:
			trip.stirred_s = now
		match beat.kind:
			CrossingBeat.Kind.SHARK_PASS:
				_happened(trip, SHARK, now)
			CrossingBeat.Kind.SQUALL:
				_happened(trip, SQUALL, now)
			CrossingBeat.Kind.SWELL:
				_happened(trip, HIT, now)
			CrossingBeat.Kind.ROCK, CrossingBeat.Kind.DEBRIS:
				if lost >= HIT_LOSS:
					_happened(trip, HIT, now)
	_read_company(crossing, trip)
	trip.read_s = maxf(trip.read_s, now)
	trip.value = crossing.integrity.value
	if crossing.integrity.broken and trip.broke_s < 0.0:
		trip.broke_s = now
	elif not crossing.integrity.broken:
		trip.broke_s = -1.0
	if not crossing.integrity.intact() or not _somebody_in_water(crossing):
		trip.fell_s = -1.0
	elif trip.fell_s < 0.0:
		trip.fell_s = now


# con-los-ojos-en-el-mar: who came by since the last look: the cutter, gone without them, and whoever the sea
# brought (a castaway, a turtle, another raft), taken in or left behind; and a bottle fished out.
func _read_company(crossing: Crossing, trip: Trip) -> void:
	var now: float = crossing.elapsed_s
	if not trip.cutter_gone and _cutter_gone(crossing):
		trip.cutter_gone = true
		trip.stirred_s = now
		_happened(trip, CUTTER, now)
	var settled: int = _settled_encounters(crossing)
	if settled > trip.settled:
		trip.stirred_s = now
		for encounter: CrossingEncounter in crossing.encounters:
			if encounter.tuning.piece_id == CASTAWAY and encounter.state > 0 and encounter.since_s > trip.read_s - LOOK_S:
				_happened(trip, CASTAWAY, now)
	trip.settled = settled
	if crossing.bottle.taker != 0:
		trip.stirred_s = maxf(trip.stirred_s, crossing.bottle.taken_at_s)


static func _cutter_gone(crossing: Crossing) -> bool:
	return crossing.cutter.phase(crossing) in [CrossingCutter.Phase.PASSED, CrossingCutter.Phase.LOST]


static func _settled_encounters(crossing: Crossing) -> int:
	return crossing.encounters.filter(func(encounter: CrossingEncounter) -> bool: return encounter.state != 0).size()


func _happened(trip: Trip, moment: StringName, now: float) -> void:
	trip.fresh = moment
	trip.fresh_s = now


# What waits for no quiet moment, each once a crossing: the vessel broke, or a rider just fell in.
static func _call_out(crossing: Crossing, trip: Trip) -> StringName:
	if trip.broke_s >= 0.0:
		return WATER if crossing.elapsed_s >= trip.broke_s + WATER_S and trip.by_moment.get(WATER, 0) == 0 else &""
	if trip.fell_s < 0.0 or trip.by_moment.get(OVERBOARD, 0) > 0:
		return &""
	var since: float = crossing.elapsed_s - trip.fell_s
	return OVERBOARD if since >= WATER_S and since <= FRESH_S else &""


# What there is to speak about on `crossing` now, or "" while nobody should.
func _moment(crossing: Crossing, trip: Trip) -> StringName:
	if not crossing.integrity.intact() or not _settled(crossing):
		return &""
	var now: float = crossing.elapsed_s
	if not trip.fresh.is_empty() and now - trip.fresh_s <= FRESH_S:
		return trip.fresh if now - trip.fresh_s >= AFTER_S else &""
	if crossing.progress() >= LAND_SHARE:
		var ahead: StringName = FLORIDA if crossing.in_strait else LAND
		return ahead if trip.by_moment.get(ahead, 0) == 0 else &""
	if now <= OUT_UNTIL_S and trip.lines == 0:
		return LAST_OUT if crossing.in_strait and _has_words(crossing, LAST_OUT) else OUT
	if now - trip.said_s >= CALM_GAP_S and _is_calm(crossing, trip):
		return CALM
	return &""


# con-los-ojos-en-el-mar: whether somebody may call the sea calm: no leak open, nothing just gone by, no squall
# on them or in sight, and small talk left. la-ultima-lectura: nor with rain coming down on them, storm or not.
func _is_calm(crossing: Crossing, trip: Trip) -> bool:
	var now: float = crossing.elapsed_s
	if keeper.session.climate.rain or not crossing.leaks.list.is_empty() or now - trip.stirred_s < STIRRED_S:
		return false
	var told: int = trip.by_moment.get(CALM, 0)
	if told >= mini(CALMS, keeper.companions.aboard_with(crossing.peers()).size()) or (told > 0 and crossing.progress() < SECOND_CALM_SHARE):
		return false
	var hud := crossing.get_node_or_null(^"Hud") as CrossingHud
	var far_s: float = hud.text.squall_far_s if hud != null else 0.0
	return not crossing.plan.events.any(func(item: RefCounted) -> bool:
		var beat := item as CrossingBeat
		return beat.kind == CrossingBeat.Kind.SQUALL and beat.time_s > now and beat.time_s <= now + far_s)


# Whether somebody aboard has a line for `moment` nobody said this run.
func _has_words(crossing: Crossing, moment: StringName) -> bool:
	return keeper.companions.aboard_with(crossing.peers()).any(func(id: StringName) -> bool: return not _left(id, moment).is_empty())


func _left(id: StringName, moment: StringName) -> Array[DialogueLineData]:
	return lines_of(id, moment).filter(func(line: DialogueLineData) -> bool: return not said.has(line.id))


static func _dead_on(crossing: Crossing) -> int:
	return crossing.peers().filter(func(peer: int) -> bool: return crossing.rider_state(peer) == Crossing.Rider.DEAD).size()


static func _somebody_in_water(crossing: Crossing) -> bool:
	return crossing.peers().any(func(peer: int) -> bool: return crossing.rider_state(peer) == Crossing.Rider.IN_WATER)


# Whether the riders have a moment to read: everybody on the vessel, no danger called on the crossing's HUD nor
# a cutter bearing down (the libreta's pages wait for the same), and the row done with whatever it is telling.
static func _settled(crossing: Crossing) -> bool:
	if _somebody_in_water(crossing):
		return false
	var hud := crossing.get_node_or_null(^"Hud") as CrossingHud
	if hud == null:
		return true
	return not hud.danger_called() and (crossing.progress() >= COAST_SHARE or not hud.telling())


# Host: the companion aboard who spoke least and has a line for `moment` nobody said this run says it: of
# their lines, the one its first rider has not heard, or heard longest ago.
func _speak(crossing: Crossing, trip: Trip, moment: StringName) -> StringName:
	var riders: Array[int] = crossing.peers()
	var first := crossing.body_of(riders[0]) if not riders.is_empty() else null
	var speaker: StringName = &""
	var words: DialogueLineData = null
	for id: StringName in keeper.companions.aboard_with(riders):
		if (trip.by_mate.get(id, 0) >= PER_MATE and not ALWAYS.has(moment)) or (not speaker.is_empty() and _spoke(trip, id) >= _spoke(trip, speaker)):
			continue
		var left: Array[DialogueLineData] = _left(id, moment)
		if not left.is_empty():
			speaker = id
			words = YaDicho.in_order(left, first.get_instance_id() if first != null else 0)[0]
	if words == null:
		if trip.fresh == moment:
			trip.fresh = &""
		return &""
	if moment != OVERBOARD:
		trip.fresh = &""
	trip.said_s = crossing.elapsed_s
	trip.next_s = crossing.elapsed_s + GAP_S
	if not SHOUTS.has(moment):
		trip.lines += 1
		trip.by_mate[speaker] = trip.by_mate.get(speaker, 0) + 1
	trip.by_moment[moment] = trip.by_moment.get(moment, 0) + 1
	said.append(words.id)
	call_at_sea.rpc(crossing.serial, String(speaker), String(words.id))
	return words.id


# How much `id` has said, on this crossing first and then ashore this run.
func _spoke(trip: Trip, id: StringName) -> int:
	return trip.by_mate.get(id, 0) * 1000 + keeper.news.spoken.get(id, 0)


## What companion `id` can say at sea about `moment`.
func lines_of(id: StringName, moment: StringName) -> Array[DialogueLineData]:
	var found: Array[DialogueLineData] = []
	var talk := keeper.talk_of(id)
	if talk == null or talk.dialogue == null:
		return found
	for state: DialogueStateData in talk.dialogue.states:
		if state != null and state.state == SEA:
			for line: DialogueLineData in state.lines:
				if line.slot == moment:
					found.append(line)
	return found


## Every peer, from the host: companion `npc_id`, aboard crossing number `serial`, says its line `line_id`.
## Its riders see it and keep it; anybody else does not.
@rpc("authority", "call_local", "reliable")
func call_at_sea(serial: int, npc_id: String, line_id: String) -> void:
	if not _is_from_host():
		return
	var crossing := session().get_node_or_null(NodePath(Crossing.node_name_for(serial))) as Crossing
	var talk := keeper.talk_of(StringName(npc_id))
	var words := talk.line(StringName(line_id)) if talk != null else null
	if crossing == null or crossing.finished or words == null or not crossing.peers().has(multiplayer.get_unique_id()):
		return
	keeper.companions.last_call = words.id
	var recuerdos := RecuerdosKeeper.of(session())
	if recuerdos != null:
		recuerdos.note_said([words.id])
	var look := crossing.get_node_or_null(^"Companions") as CrossingCompanionsLook
	var sprite: Sprite2D = look.sprites.get(StringName(npc_id)) if look != null else null
	if sprite == null or not sprite.visible:
		return
	# mijo-y-mija: a shout to the one who fell in is in their form on every deck; a swimmer reads it as their own.
	var her: bool = Habla.woman
	if words.slot == OVERBOARD and crossing.rider_state(multiplayer.get_unique_id()) != Crossing.Rider.IN_WATER:
		for peer: int in crossing.peers():
			if crossing.rider_state(peer) == Crossing.Rider.IN_WATER:
				her = session().is_woman(peer)
				break
	session().call_shown.emit(sprite, DeathLines.text(words, CoopSession.locale_of(session()), false, her))
