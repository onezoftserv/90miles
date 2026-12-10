class_name Aparecidos
extends RefCounted
## animo-tiers, ui-shell "Los aparecidos": the schedule of what a player who is seeing things sees.
## Pure and deterministic: the run seed, the player's key (their peer id) and the time name the
## phantom, so a test pins it and nothing is ever sent. It is drawing only: nothing here is read by
## the simulation.

enum Kind {
	## A figure standing at the edge of the view, or a shape in the water if that spot is water.
	WORLD,
	## The raft-site arrow, flickering toward nowhere.
	FALSE_ARROW,
	## A patrol chip's outline on the horizon band.
	FALSE_PATROL,
}


class Phantom:
	extends RefCounted

	var kind: Kind = Kind.WORLD
	var slot: int = 0
	var start_s: float = 0.0
	var end_s: float = 0.0
	## WORLD: where it stands from the player when it appears, in pixels.
	var offset: Vector2 = Vector2.ZERO
	## FALSE_ARROW: which of SiteArrow's eight directions it points.
	var octant: int = 0
	## FALSE_PATROL: where along the horizon band, 0 (west edge) to 1 (east edge).
	var band: float = 0.5


## The seed of `slot`'s dice for this run and player.
static func slot_seed(run_seed: int, player_key: int, slot: int) -> int:
	return ("%d|%d|%d|aparecidos" % [run_seed, player_key, slot]).sha256_text().substr(0, 15).hex_to_int()


## The phantom slot `slot` holds for this run and player, or null for an empty slot.
static func in_slot(run_seed: int, player_key: int, slot: int, tuning: AnimoTuning) -> Phantom:
	if tuning == null or tuning.slot_s <= 0.0:
		return null
	var dice := RandomNumberGenerator.new()
	dice.seed = slot_seed(run_seed, player_key, slot)
	if dice.randf() >= tuning.appear_chance:
		return null
	var phantom := Phantom.new()
	phantom.slot = slot
	var total: float = tuning.world_weight + tuning.arrow_weight + tuning.patrol_weight
	var pick: float = dice.randf() * total
	var span: Vector2 = tuning.world_s
	if pick < tuning.world_weight:
		phantom.kind = Kind.WORLD
	elif pick < tuning.world_weight + tuning.arrow_weight:
		phantom.kind = Kind.FALSE_ARROW
		span = tuning.flicker_s
	else:
		phantom.kind = Kind.FALSE_PATROL
		span = tuning.flicker_s
	var angle: float = dice.randf() * TAU
	phantom.offset = Vector2(cos(angle) * tuning.edge_half_px.x, sin(angle) * tuning.edge_half_px.y).round()
	phantom.octant = dice.randi_range(0, 7)
	phantom.band = dice.randf()
	var lasts: float = minf(dice.randf_range(span.x, span.y), tuning.slot_s)
	phantom.start_s = float(slot) * tuning.slot_s + dice.randf() * (tuning.slot_s - lasts)
	phantom.end_s = phantom.start_s + lasts
	return phantom


## The phantom on show at `time_s`, or null.
static func at(run_seed: int, player_key: int, time_s: float, tuning: AnimoTuning) -> Phantom:
	if tuning == null or tuning.slot_s <= 0.0 or time_s < 0.0:
		return null
	var phantom := in_slot(run_seed, player_key, floori(time_s / tuning.slot_s), tuning)
	if phantom == null or time_s < phantom.start_s or time_s >= phantom.end_s:
		return null
	return phantom


## Whether a blinking mark that started at `start_s` shows at `time_s`.
static func blink_on(time_s: float, start_s: float, tuning: AnimoTuning) -> bool:
	var beat: float = tuning.blink_on_s + tuning.blink_off_s
	if beat <= 0.0:
		return true
	return fposmod(time_s - start_s, beat) < tuning.blink_on_s
