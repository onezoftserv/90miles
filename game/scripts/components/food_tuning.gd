class_name FoodTuning
extends Resource
## Every number of the food changes (salpreso, la-nasa, enredado), in game/resources/food_tuning.tres:
## how food turns, what the net does in the water and over a pack of crabs, what the islands lay
## (salt in the rock pools, an old net on the tide line) and what each bait brings in the trap.

const PATH: String = "res://resources/food_tuning.tres"

@export_group("Spoilage")
## A stack with less than this share of its freshness left is pasado.
@export var pasado_below: float = 0.4
## What a meter gain at once is multiplied by when the food is pasado.
@export var pasado_gain_factor: float = 0.5
## The same for podrido food.
@export var podrido_gain_factor: float = 0.25
## Applied after the food's own effects when it is eaten podrido.
@export var podrido_effects: Array[EffectData] = []

@export_group("Drying rack")
## Units one rack holds.
@export var rack_slots: int = 4
## WeatherData ids that stop the drying (rain).
@export var rack_wet_weather_ids: Array[StringName] = []

@export_group("Net in the water")
## Terrains a cast is made from.
@export var cast_terrain: Array[DataEnums.Terrain] = []
## Seconds interact is held for one cast.
@export var cast_hold_s: float = 5.0
## Energy a cast costs.
@export var cast_energy: float = 4.0
## The item a cast brings up.
@export var cast_item_id: StringName = &"fish_raw"
## Weights of bringing up 0, 1, 2... units; never more than the net's catch_per_use.
@export var cast_weights: PackedInt32Array = PackedInt32Array()

@export_group("Spear and line")
## la-pesquera: terrains a spear strikes fish from (the wading water).
@export var spear_terrain: Array[DataEnums.Terrain] = []
## Seconds interact is held for one strike of the spear.
@export var spear_hold_s: float = 3.0
## Energy a strike costs.
@export var spear_energy: float = 2.0
## Share of strikes that bring up one fish (the item is `cast_item_id`).
@export_range(0.0, 1.0) var spear_chance: float = 0.35
## The line is cast from any cell with deep water this near (tiles, either axis).
@export var line_reach_tiles: int = 2
## Seconds interact is held for one cast of the line from the shore (divided by the carried line-fishing rate).
@export var line_hold_s: float = 8.0
## Share of the line's holds a fish bites on (one fish, one use of the line).
@export_range(0.0, 1.0) var line_chance: float = 0.5

@export_group("Seawater")
## agua-de-mar: terrains a container in hand is filled with seawater from (the wading water).
@export var scoop_terrain: Array[DataEnums.Terrain] = []
## Items that hold seawater when they are in hand there (the plastic jug); never spent.
@export var scoop_container_ids: Array[StringName] = []
## Seconds interact is held for one cup.
@export var scoop_hold_s: float = 2.0
## The item one hold brings up (the seawater cup).
@export var scoop_item_id: StringName = &"seawater_cup"

@export_group("Traps overnight")
## el-lazo: terrains a trap is set on (where a stake goes in).
@export var trap_terrain: Array[DataEnums.Terrain] = []
## Seconds interact is held to set the trap in hand.
@export var trap_set_hold_s: float = 1.5
## Seconds of night a set trap must lie through for the dawn to bring a catch.
@export var trap_min_night_s: float = 60.0
## Seconds between the keeper's looks for the creatures that come near a trap at night.
@export var trap_scan_s: float = 1.0
## A creature of a trap's list this near (tiles) during its night may be caught at dawn.
@export var trap_reach_tiles: float = 8.0
## Share of visited dawns a trap catches on (times its setter's Pesca luck).
@export_range(0.0, 1.0) var trap_chance: float = 0.5
## Seconds interact is held to take a catch out of a trap.
@export var trap_take_hold_s: float = 1.0
## Uses a catch takes off the trap.
@export var trap_wear: int = 1

@export_group("Net over a pack")
## A thieving creature this near (tiles) can have the net thrown over it.
@export var throw_range_tiles: float = 4.0
## Every thieving creature within this many tiles of the one it lands on is tangled too.
@export var tangle_radius_tiles: float = 2.5
## Seconds the tangled creatures cannot move, bite or steal.
@export var tangle_s: float = 8.0
## Seconds interact is held to throw.
@export var throw_hold_s: float = 0.4
## Uses of the net a throw tears off.
@export var throw_wear: int = 3
## The item the net becomes once thrown, and what it is again after untangling.
@export var tangled_id: StringName = &"net_tangled"
@export var untangled_id: StringName = &"net"
## Seconds interact is held to untangle it.
@export var untangle_hold_s: float = 8.0

@export_group("What the islands lay")
## Salt crusts per island, units in each and the hold to scrape one.
@export var salt_spots: int = 2
@export var salt_units: int = 2
@export var salt_hold_s: float = 3.0
## The first island of the journey (1 is the sandbar) whose crusts take the hold: before it a crust
## is a plain press (tuning-pass-1: nothing on the first two islands takes a hold).
@export var salt_hold_from_island: int = 3
@export var salt_item_id: StringName = &"salt"
## Where a crust forms, and where it forms on an island with none of those (the tide line).
@export var salt_terrain: Array[DataEnums.Terrain] = []
@export var salt_fallback_terrain: Array[DataEnums.Terrain] = []
## Crusts keep this many tiles apart, and this many steps of walking from the landing.
@export var salt_apart_tiles: int = 4
@export var salt_min_walk_tiles: int = 4
## Share of islands with an old net washed up, and the item it is.
@export var net_chance: float = 0.35
@export var net_item_id: StringName = &"net"

@export_group("Trap")
## Bait rows, first match wins; a row with no bait id is the answer for any other food.
@export var nasa_rows: Array[NasaRow] = []
## Seconds of night the bait must have lain in the trap for dawn to bring a catch.
@export var nasa_min_night_s: float = 60.0
## Units added to the catch when the bait was podrido.
@export var nasa_spoiled_bait_extra: int = 1
## Seconds interact is held to bait it and to take the catch out.
@export var nasa_bait_hold_s: float = 1.0
@export var nasa_take_hold_s: float = 2.0

static var _standard: FoodTuning = null


## The shipped numbers.
static func standard() -> FoodTuning:
	if _standard == null:
		_standard = load(PATH) as FoodTuning
	return _standard


## The row for `bait_id`: its own, else the row with no bait id, else null.
func nasa_row(bait_id: StringName) -> NasaRow:
	var any: NasaRow = null
	for row: NasaRow in nasa_rows:
		if row == null:
			continue
		if row.bait_id == bait_id:
			return row
		if row.bait_id.is_empty() and any == null:
			any = row
	return any


## Seconds a salt crust takes to scrape on island `journey_index` of the journey (1 is the sandbar):
## none before `salt_hold_from_island`.
func salt_hold(journey_index: int) -> float:
	return maxf(salt_hold_s, 0.0) if journey_index >= salt_hold_from_island else 0.0
