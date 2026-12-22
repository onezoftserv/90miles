class_name PeleaTuning
extends Resource
## la-pelea: every number of a player's melee hit, in game/resources/pelea_tuning.tres.

const PATH: String = "res://resources/pelea_tuning.tres"

@export_group("Bare hands")
## Damage of a hit with nothing (or no weapon) in hand.
@export var fist_damage: float = 3.0
## Reach of a bare hand, in tiles from the player's centre to the creature's.
@export var fist_reach_tiles: float = 1.0

@export_group("Timing")
## Seconds between two swings, by ItemData.WeaponClass (NONE is a bare hand). A class missing here
## swings at `default_period_s`.
@export var period_s: Dictionary[ItemData.WeaponClass, float] = {}
@export var default_period_s: float = 0.8
## Reach slack added to every weapon's reach, in tiles: a creature's body is not a point.
@export var reach_slack_tiles: float = 0.6

@export_group("Cost and noise")
## Energy one swing costs, hit or miss.
@export var energy_per_swing: float = 1.0
## Noise radius, in tiles, of a swing that hits nothing, and of one that lands.
@export var swing_noise_tiles: float = 2.0
## A hit that lands is loud: nests, dogs and the guard hear it.
@export var hit_noise_tiles: float = 5.0
## Uses of the weapon one landed hit spends (a miss spends none).
@export var wear_per_hit: int = 1

@export_group("Sneak hit")
## A hit on a creature that sleeps, is tangled or is not after anyone does this times the damage.
@export var sneak_mult: float = 3.0
## Items whose sneak hit does `quick_blade_sneak_mult` instead (a short blade finds the gap).
@export var quick_blade_ids: Array[StringName] = []
@export var quick_blade_sneak_mult: float = 5.0

@export_group("Wounds")
## la-herida: health a second a creature loses from each status a weapon's hit effects can give it
## (DataEnums.Status -> health a second). A hit effect whose status is missing here does nothing to a
## creature (it is a player's).
@export var creature_drain_per_s: Dictionary[DataEnums.Status, float] = {}

@export_group("Feedback")
## Seconds the struck creature is drawn white, and the swing arc is drawn.
@export var flash_s: float = 0.12
@export var swing_s: float = 0.25

static var _standard: PeleaTuning = null


## The shipped numbers.
static func standard() -> PeleaTuning:
	if _standard == null:
		_standard = load(PATH) as PeleaTuning
	return _standard


## Seconds between two swings with an item of `weapon_class`.
func period_for(weapon_class: ItemData.WeaponClass) -> float:
	return float(period_s.get(weapon_class, default_period_s))
