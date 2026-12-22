class_name SeaLightning
extends LightningKeeper
## el-rayo-en-el-palo (crossing "Lightning at sea"): the lightning of a crossing's squall. The same
## strikes, drawing, thunder and messages as the storm key's (LightningKeeper), as a child of the
## crossing on every peer, with three things of its own:
## - When: from the tell before the squall's blow lands, so the first bolt falls with it, to the end of
##   the blow, a strike every `LightningTuning.sea_interval_s` (times 1 ± the spread).
## - Where: the mast while the sail is set, for it is the tallest thing for miles; else the open water
##   round the vessel, where it is only a sight. Lowering the sail is the counter.
## - What: a bolt on a sail still set burns it, exactly as the blow rips it, and strikes every rider
##   aboard within the splash of the mast who is not low: crouched, or tied down flat.
## The crossing steps it (Crossing.advance), on its own clock. Exactly one player offline: the same,
## with nothing sent; a lone rider lowers the sail from where they sit.

## Keeps a crossing's bolts drawn unlike any island's.
const INDEX_BASE: int = 1000

var crossing: Crossing = null


## Every peer: the lightning of `on`, as its child at the same path everywhere, or null when the game
## has no lightning weather.
static func furnish_sea(on: Crossing) -> SeaLightning:
	var data := GameState.content.get_entry(&"weather", &"rayos") as WeatherData
	if not is_lightning(data):
		return null
	var keeper := SeaLightning.new()
	keeper.name = NAME
	keeper.crossing = on
	on.add_child(keeper)
	keeper.set_process(false)
	keeper.setup(on.session(), data, [], Vector2i.ZERO, INDEX_BASE + on.serial)
	return keeper


## The lightning of the crossing `peer` rides in `session`, or null.
static func ridden(session: CoopSession, peer: int) -> SeaLightning:
	var riding: Crossing = Crossing.ridden_by(session, peer)
	return riding.lightning if riding != null else null


## Whether the strikes come now: the squall's blow, begun a tell early so the first bolt falls as it
## lands, and ended a tell early so the last falls before it is over.
func is_active() -> bool:
	if not is_instance_valid(crossing) or crossing.finished or crossing.plan == null or weather == null:
		return false
	var hit: float = crossing.plan.squall_hit_s()
	if hit < 0.0:
		return false
	var at: float = crossing.elapsed_s + weather.warning_lead_s
	return at >= hit - Crossing.EPSILON_S and at < hit + crossing.tuning.squall_blow_s


## Host: the first strike comes at once (it falls with the blow), the others a gap apart.
func next_gap() -> float:
	_seed_dice()
	if strikes == 0 and falling.is_empty():
		return 0.0
	var spread: float = tuning.sea_interval_s * tuning.interval_spread
	return snappedf(gap_dice.randf_range(tuning.sea_interval_s - spread, tuning.sea_interval_s + spread), 0.001)


## Host: the mast while the sail is set, else open water beside the vessel.
func aim() -> Vector2:
	_seed_dice()
	if sail_is_up():
		return _mast_point()
	var angle: float = pick_dice.randf_range(0.0, TAU)
	var away: float = pick_dice.randf_range(tuning.sea_reach_tiles.x, tuning.sea_reach_tiles.y) * TILE
	return _session.to_local(crossing.deck_center() + Vector2.from_angle(angle) * away).round()


## Whether the sail stands on the mast now.
func sail_is_up() -> bool:
	return crossing.sail.state == CrossingSail.State.SET and crossing.sail.workable(crossing)


## Whether `peer` is on the vessel, where getting down means something.
func is_aboard(peer: int) -> bool:
	return [Crossing.Rider.ABOARD, Crossing.Rider.TIED].has(crossing.rider_state(peer))


# The mast's foot, in session space.
func _mast_point() -> Vector2:
	return _session.to_local(crossing.sail.mast.global_position)


# Host: a bolt on the mast strikes whoever stands by it and burns a sail still set; one in the water
# strikes nobody.
func _fall(point: Vector2, strike: int) -> void:
	if crossing.sail.mast != null and point.is_equal_approx(_mast_point()):
		for peer: int in crossing.peers():
			var body: PlayerBody = crossing.body_of(peer)
			if body == null or crossing.rider_state(peer) != Crossing.Rider.ABOARD or is_low(body):
				continue
			if body.global_position.distance_to(crossing.sail.mast.global_position) <= tuning.splash_tiles * TILE:
				body.meters.harm(float(weather.hazard_damage), DeathCause.LIGHTNING)
				hits += 1
		if sail_is_up():
			crossing.sail.on_squall(crossing)
	for peer: int in _peers_in_run():
		receive_fall.rpc_id(peer, point, strike)
	fell.emit(point, strike)


# Host: the clients that have this crossing.
func _peers_in_run() -> Array[int]:
	return crossing._connected_recipients()
