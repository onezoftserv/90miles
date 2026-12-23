class_name SummaryArt
extends Resource
## en-que-paro: the run summary's pictures, saved as res://resources/summary_art.tres and painted by
## tools/art/journey.py: the Strait the raft sails, a mark beside each total and each line about the next
## run, and what each player died of. Drawing only. A creature's end is its own figure, so a new creature
## needs nothing here.

const STANDARD_PATH: String = "res://resources/summary_art.tres"
## The marks the summary asks for.
const MARKS: Array[StringName] = [
	&"islands", &"days", &"time", &"company", &"texts", &"album", &"bag", &"points", &"learned", &"sea", &"ending", &"next", &"unsaved",
]
## The size of one stop on the isles' sheet: a column a stop, the first row reached and the second not yet.
const ISLE: Vector2 = Vector2(22.0, 12.0)
## Where an animal that hides shows itself, the first it has; the last frame of the one that rises.
const SHOWN: Array[StringName] = [&"hold", &"hunt", &"rise", &"idle_side", &"idle"]
## The most of an animal that is drawn: a whale's head is enough.
const BEAST_MOST: Vector2 = Vector2(72.0, 34.0)

@export var strait: Texture2D = null
@export var isles: Texture2D = null
@export var raft: Texture2D = null
@export var flag: Texture2D = null
@export var marks: Dictionary[StringName, Texture2D] = {}
## A death's cause (DeathCause's fixed ids, and the creatures with no figure of their own) to its picture.
@export var ends: Dictionary[StringName, Texture2D] = {}


## What `cause` looks like: its picture here, or the creature itself; "other" when nobody knows.
func end_of(cause: StringName, catalog: ContentCatalog) -> Texture2D:
	if ends.has(cause):
		return ends[cause]
	var creature := catalog.get_entry(&"creatures", cause) as CreatureData if catalog != null and catalog.has_entry(&"creatures", cause) else null
	var figure: Texture2D = figure_of(creature.sprite_frames) if creature != null else null
	return figure if figure != null else ends.get(DeathCause.OTHER)


## The first frame that shows an animal whole, cut to what is drawn of it; null with no frames.
static func figure_of(frames: SpriteFrames) -> Texture2D:
	if frames == null:
		return null
	for shown: StringName in SHOWN:
		if frames.has_animation(shown) and frames.get_frame_count(shown) > 0:
			var frame: Texture2D = frames.get_frame_texture(shown, frames.get_frame_count(shown) - 1 if shown == &"rise" else 0)
			var image: Image = frame.get_image()
			if image == null:
				return frame
			var used: Rect2 = Rect2(image.get_used_rect())
			var cut := AtlasTexture.new()
			cut.atlas = frame
			cut.region = Rect2(used.position, used.size.min(BEAST_MOST))
			return cut
	return null


func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if strait == null or isles == null or raft == null or flag == null:
		found.append("the journey needs its strait, its isles, its raft and its flag")
	elif isles.get_size() != ISLE * Vector2(Journey.island_count(), 2.0):
		found.append("the isles' sheet needs a column for each of the journey's islands")
	for id: StringName in MARKS:
		if marks.get(id) == null:
			found.append("marks[%s] needs a picture" % id)
	for cause: StringName in DeathCause.FIXED:
		if ends.get(cause) == null:
			found.append("ends[%s] needs a picture" % cause)
	return found
