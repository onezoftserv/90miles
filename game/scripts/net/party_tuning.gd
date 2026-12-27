class_name PartyTuning
extends Resource
## la-travesia "Per head" and "The ramp" on islands: every number of the per-player and per-stage
## rules for what an island holds and what the raft asks, only in res://resources/party_tuning.tres
## (the script has no defaults, like CrossingTuning). DifficultyScaling reads those; the "Hands" group (coop-hands) holds the co-op numbers of the hand-over, the revive's morale, the downed drain and the nudge.

const STANDARD_PATH: String = "res://resources/party_tuning.tres"

@export_group("Per head")
## Island consumables (coconuts on palms and food pick-ups) are multiplied by 1 + this for each
## living, connected player past the first.
@export var consumable_per_extra_player: float
## A water pick-up's item (the reef's seep) gives this many more cups per such player.
@export var water_cups_per_extra_player: int
## What the raft's build asks more of per such player, by item id; an island with a raft site holds
## that many more of each.
@export var raft_extra_inputs: Dictionary[StringName, int]

@export_group("Ramp")
## Consumables and water lose this share for every Journey.stage past `thin_after_stage`.
@export var thin_per_stage: float
@export var thin_after_stage: int
## A thinned kind never drops below this many units while the island held any.
@export var thin_floor_units: int
## la-sequia: the thinning stops at this share of what the island holds for the party, so the last
## reefs keep the same share for every party size however steep the ramp (the unit floor alone would
## leave four players the one coconut it leaves a lone player).
@export var thin_floor_share: float

@export_group("Hands")
## coop-hands "Hand-over": seconds the give button is held before the request goes to the host.
@export var handover_hold_s: float
## hasta-aqui: seconds a player on the ground whom nobody can help holds interact to end their wait.
@export var let_go_hold_s: float
## coop-hands "Revive pays": morale the reviver gains when their use stands a downed teammate up.
@export var revive_morale: float
## coop-hands "The downed cost": morale each standing player loses per second for each teammate
## who is downed (not dead, not out of play).
@export var downed_teammate_morale_per_s: float
## coop-hands "Who needs it more": the nudge shows when a teammate within `nudge_radius_tiles` has
## the meter under `nudge_teammate_below` and the player's own is over `nudge_own_above`.
@export var nudge_teammate_below: float
@export var nudge_own_above: float
@export var nudge_radius_tiles: float

@export_group("Back once")
## el-que-vuelve: the health a dead player lands with when they come back, and what their thirst,
## hunger, energy and morale are at.
@export var return_health: float
@export var return_meters: float

static var _standard: PartyTuning = null


static func standard() -> PartyTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as PartyTuning
	return _standard
