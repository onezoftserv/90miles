class_name WildlifeKind
extends Resource
## creature-tells "La desbandada": one kind of ambient wildlife (a gull on the sand, a small crab),
## listed in res://resources/wildlife_tuning.tres. Drawing only: these animals are not creatures,
## are on no peer's simulation and are placed by each peer for itself. A new kind is a new entry in
## that file, with frames the game already has.

## How it gets away from a threat.
enum Escape {
	## It lifts and flies off, fading with height.
	FLY,
	## It runs a few steps and digs itself into the ground.
	BURROW,
}

@export var id: StringName = &""
## The frames it is drawn with (a creature's own frames).
@export var frames: SpriteFrames = null
## The state names CreatureAnim picks its animations by: standing, and getting away.
@export var idle_state: StringName = &"idle"
@export var flee_state: StringName = &"move"
@export var escape: Escape = Escape.FLY
## Drawn size (1 is the frames' own) and colour, so it is not taken for the creature whose frames it borrows.
@export var draw_scale: float = 1.0
@export var tint: Color = Color.WHITE
## The feet's row under the frame's middle, as in CreatureArtEntry.foot_px.
@export var foot_px: float = 5.0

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

@export_group("Scatter")
## Tiles per second while it gets away.
@export var flee_speed_tiles_s: float = 6.0
## Seconds from the start of its escape until it is gone.
@export var flee_s: float = 1.2
## BURROW: the last seconds of the escape are the digging in.
@export var burrow_s: float = 0.4
## FLY: pixels it climbs while it flies off.
@export var flee_lift_px: float = 24.0
## Seconds with no threat near its spot before it comes back, and seconds it takes to show again.
@export var return_s: float = 12.0
@export var fade_in_s: float = 0.6
## It sidesteps a player this near (tiles) without leaving; 0 means it ignores players.
@export var shy_tiles: float = 1.0
## SoundBank id heard near one as it scatters (WorldSounds); its bank interval makes a flock one sound. Empty is silent.
@export var scatter_sound_id: StringName = &""
