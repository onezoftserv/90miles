class_name WildlifeKind
extends Resource
## creature-tells "La desbandada": one kind of ambient wildlife (a gull on the sand, a small crab),
## listed in res://resources/wildlife_tuning.tres. Drawing only: these animals are not creatures,
## are on no peer's simulation and are placed by each peer for itself. A new kind is a new entry in
## that file, with frames the game already has.

## How it gets away from a threat.
enum Escape {
	## It lifts and flies off, out of the picture.
	FLY,
	## It runs a few steps and digs itself into the ground (its frames' `burrow`).
	BURROW,
}

@export var id: StringName = &""
## The frames it is drawn with (a creature's own, or its own small ones).
@export var frames: SpriteFrames = null
## The state names CreatureAnim picks its animations by: standing (its first frame, held), walking a few
## steps, and getting away. A BURROW kind's frames have a `burrow` too: going into the ground, whole to gone.
@export var idle_state: StringName = &"idle"
@export var walk_state: StringName = &"idle"
@export var flee_state: StringName = &"move"
@export var escape: Escape = Escape.FLY
## la-tierra-viva: the one other thing it does while it stands (a peck, claws up): its frames and state.
@export var beat_frames: SpriteFrames = null
@export var beat_state: StringName = &""
## Drawn size (1 is the frames' own) and colour, so it is not taken for the creature whose frames it borrows.
@export var draw_scale: float = 1.0
@export var tint: Color = Color.WHITE
## The feet's row under the frame's middle, as in CreatureArtEntry.foot_px.
@export var foot_px: float = 5.0

## los-bichos-vivos: ground covered by each picture of its walk (0: by the clock).
@export var stride_px: float = 0.0

@export_group("Where")
## Terrains it stands on.
@export var terrains: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH]
## How many an island has (fewer when it has no room).
@export var per_island: int = 0
## How many fly along with a crossing's vessel (FLY kinds only).
@export var at_sea: int = 0
## How far from the vessel's edge they fly, in tiles, and how high over the water in pixels.
@export var sea_gap_tiles: float = 2.0
@export var sea_lift_px: float = 12.0
## Day phases it is out in; empty means always.
@export var phases: Array[DataEnums.DayPhase] = []

@export_group("Left alone")
## la-tierra-viva: seconds it stands between two things it does, from and to; the share of them that are a
## short walk, and that are its `beat_state` (the rest it looks the other way); how fast it walks; how long
## one beat takes and how many it does at most in a row.
@export var rest_s: Vector2 = Vector2(2.0, 5.0)
@export_range(0.0, 1.0) var walk_share: float = 0.4
@export_range(0.0, 1.0) var beat_share: float = 0.35
@export var wander_px_s: float = 14.0
@export var beat_s: float = 0.3
@export var beat_count: int = 0

@export_group("Scatter")
## Tiles per second while it gets away.
@export var flee_speed_tiles_s: float = 6.0
## Seconds from the start of its escape until it is gone (BURROW) or as high as it goes (FLY).
@export var flee_s: float = 1.2
## BURROW: the last seconds of the escape are the digging in.
@export var burrow_s: float = 0.4
## FLY: pixels it climbs while it flies off.
@export var flee_lift_px: float = 24.0
## Seconds with no threat near its spot before it comes back, and seconds a burrower takes to come out.
@export var return_s: float = 12.0
@export var fade_in_s: float = 0.6
## It sidesteps a player this near (tiles) without leaving; 0 means it ignores players.
@export var shy_tiles: float = 1.0
## SoundBank id heard near one as it scatters (WorldSounds); its bank interval makes a flock one sound. Empty is silent.
@export var scatter_sound_id: StringName = &""
## a-su-tiempo: heard as one comes down on its spot again, or digs itself into the sand.
@export var settle_sound_id: StringName = &""
