class_name IslandSoundTuning
extends Resource
## la-candela-y-el-ciclon: the ids and numbers of what is heard on an island (IslandSounds): fires, a storm, the
## lightning's mark, the palms, the wells and nightfall. Saved as res://resources/island_sounds.tres. Sound only:
## the simulation never reads it.

const STANDARD_PATH: String = "res://resources/island_sounds.tres"

@export_group("Fires")
## A lit fire near: a loop, full up to `fire_near_tiles` and gone at `fire_hear_tiles`.
@export var fire_id: StringName = &"fire_crackle"
@export var fire_near_tiles: float = 2.0
@export var fire_hear_tiles: float = 9.0
## A fire catches, takes wood, burns low, is put out by hand, and is drowned or burns out.
@export var fire_catch_id: StringName = &"fire_catch"
@export var fire_feed_id: StringName = &"fire_feed"
@export var fire_low_id: StringName = &"fire_low"
@export var fire_out_id: StringName = &"fire_stamp"
@export var fire_drown_id: StringName = &"stove_hiss"
## Something goes on the sticks, and is done; something goes in the pot.
@export var roast_on_id: StringName = &"sizzle_on"
@export var roast_done_id: StringName = &"roast_ready"
@export var pot_add_id: StringName = &"drop_plop"

@export_group("The storm")
## The weathers that come as a hurricane: warned, howling (a loop) and gone.
@export var storm_ids: Array[StringName] = [&"huracan"]
@export var storm_warn_id: StringName = &"cyclone_warn"
@export var storm_howl_id: StringName = &"cyclone_howl"
@export var storm_gone_id: StringName = &"cyclone_gone"
## The howl rises over the last seconds of the warning, up to this level when it comes in.
@export var storm_near_s: float = 45.0
@export_range(0.0, 1.0, 0.01) var storm_near_level: float = 0.35
## Gusts while one of these blows: the gap between two, in seconds, and how loud each is, in dB. Audio's own dice.
@export var gust_weathers: Array[StringName] = [&"squall", &"huracan"]
@export var gust_id: StringName = &"gust"
@export var gust_gap_s: Vector2 = Vector2(5.0, 12.0)
@export var gust_db: Vector2 = Vector2(-9.0, 0.0)
## a-su-tiempo: the gusts that are drawn: no two heard nearer than the first, and the dice wait the second after one,
## longer than the next one drawn takes to come.
@export var gust_drawn_s: Vector2 = Vector2(3.0, 15.0)

@export_group("Lightning")
## The ground crackles where the bolt will fall; the grass there burns a moment after it has.
@export var mark_id: StringName = &"ground_crackle"
@export var scorch_id: StringName = &"scorch"
@export var scorch_after_s: float = 0.7

@export_group("Around the island")
## A palm shakes before it drops a coconut (the landing is CocoDropTuning's own).
@export var palm_shake_id: StringName = &"palm_shake"
## A well's bucket goes down and comes up; its rope is mended.
@export var bucket_down_id: StringName = &"well_down"
@export var bucket_up_id: StringName = &"well_up"
@export var well_fixed_id: StringName = &"rope_tie"
## The day ends.
@export var night_id: StringName = &"night_falls"

@export_group("Arriving")
## What an island already holds is not news for this long after this peer's player stands on it.
@export var settle_s: float = 2.0

static var _standard: IslandSoundTuning = null


static func standard() -> IslandSoundTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as IslandSoundTuning
	return _standard


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if fire_near_tiles < 0.0 or fire_hear_tiles <= fire_near_tiles:
		found.append("its fires must be heard farther than they are full")
	if gust_gap_s.x <= 0.0 or gust_gap_s.y < gust_gap_s.x or gust_db.y < gust_db.x:
		found.append("its gusts' gaps must be above 0 and rise, and so must how loud they are")
	if storm_near_s <= 0.0 or scorch_after_s < 0.0 or settle_s < 0.0:
		found.append("its times must run forward")
	return found


## How loud a fire `tiles` away is, 0 to 1.
func fire_level(tiles: float) -> float:
	if tiles >= fire_hear_tiles:
		return 0.0
	var gone: float = clampf(inverse_lerp(fire_near_tiles, fire_hear_tiles, tiles), 0.0, 1.0)
	return (1.0 - gone) * (1.0 - gone)
