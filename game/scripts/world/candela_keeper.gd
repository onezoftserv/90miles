class_name CandelaKeeper
extends Node
## la-candela-del-farallon (escape-routes "The cliff fire calls the fishing boat"; guardacostas-stealth
## "The guard sees the cliff fire"): the cliff fire's watch on the island the party stands on. The
## island furnishes it where its ground holds a beacon ground (CandelaTuning.beacon_terrains: the rocky
## key's cliff tops, in both its looks): a session child at the same path on every peer, gone with the
## island's other furniture, so its count is one stay's.
## - Every peer: `beacon_lit()` says whether one of this session's lit fires stands on a beacon ground.
##   The fishing boat's rules read it on the host (ConditionData.Kind.BEACON_LIT, through `lit_on`).
## - Host: while the clock's phase counts (`seen_phases`: the night) and a beacon burns, it adds the
##   seconds; at `seen_after_s` in all the guard has seen the fire: the run flag `seen_flag` (one of the
##   cutter's radio flags, so the party's next launch meets the cutter), once a stay, and `seen`. Two
##   beacons at once count once; a beacon put out keeps the seconds it burned.
## It lights, moves and calls nothing. Solo: the peer is the host and nothing is sent.

## Host: the guard has seen the cliff fire this stay.
signal seen()

const NAME: StringName = &"Candela"
const EPSILON: float = 0.0001

var tuning: CandelaTuning = null
## The island's ground (the tide's live ground, where a fire's cell is read).
var ground: GridTerrain = null
## Host: seconds of counting phases a beacon burned this stay.
var counted_s: float = 0.0
## Host: the guard has seen the fire this stay.
var seen_this_stay: bool = false

var _session: CoopSession = null


## Every peer: the cliff fire's keeper of `session`'s island whose ground is `of_ground`, or null when no
## cell of that ground is one of the tuning's beacon grounds.
static func furnish(session: CoopSession, of_ground: GridTerrain, of_tuning: CandelaTuning = null) -> CandelaKeeper:
	if session == null:
		return null
	var use: CandelaTuning = of_tuning if of_tuning != null else CandelaTuning.standard()
	if not has_beacon_ground(of_ground, use):
		return null
	var keeper := CandelaKeeper.new()
	keeper.name = NAME
	keeper.tuning = use
	session.add_child(keeper)
	keeper.setup(session, of_ground)
	return keeper


## Whether any cell of `of_ground` is one of `of_tuning`'s beacon grounds.
static func has_beacon_ground(of_ground: GridTerrain, of_tuning: CandelaTuning) -> bool:
	if of_ground == null or of_tuning == null:
		return false
	for cell: Vector2i in of_ground.cells:
		if of_tuning.is_beacon_ground(of_ground.cells[cell]):
			return true
	return false


## The cliff fire's keeper of `session`'s island, or null.
static func of(session: CoopSession) -> CandelaKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as CandelaKeeper


## Whether a beacon burns on `session`'s island: false with no session or no keeper (an island without
## cliffs). ConditionData.Kind.BEACON_LIT.
static func lit_on(session: CoopSession) -> bool:
	var keeper := of(session)
	return keeper != null and keeper.beacon_lit()


func setup(session: CoopSession, of_ground: GridTerrain) -> void:
	_session = session
	ground = of_ground
	if tuning == null:
		tuning = CandelaTuning.standard()


## This session's lit fires that stand on a beacon ground (none of an island being left).
func beacons() -> Array[Node2D]:
	var found: Array[Node2D] = []
	if ground == null or tuning == null or _session == null or not is_inside_tree():
		return found
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire == null or WorldEvents.is_leaving(fire) or CoopSession.of(fire) != _session:
			continue
		if tuning.is_beacon_ground(ground.terrain_at(CreatureNav.cell_of(fire.global_position))):
			found.append(fire)
	return found


func beacon_lit() -> bool:
	return not beacons().is_empty()


func _physics_process(delta: float) -> void:
	advance(delta)


func is_host() -> bool:
	return _session == null or not is_inside_tree() or not _session.is_inside_tree() or _session.multiplayer.is_server()


## Host: `delta` seconds of the clock. While its phase counts and a beacon burns, they count toward the
## guard's notice; at `seen_after_s` in all, the run flag, once a stay.
func advance(delta: float) -> void:
	if seen_this_stay or delta <= 0.0 or _session == null or tuning == null or not is_host():
		return
	if not tuning.counts_in(_session.climate.phase) or not beacon_lit():
		return
	counted_s += delta
	if counted_s >= tuning.seen_after_s - EPSILON:
		_see()


func _see() -> void:
	seen_this_stay = true
	if not tuning.seen_flag.is_empty():
		_session.run_record.set_flag(tuning.seen_flag)
	seen.emit()
