class_name EstrechoTuning
extends Resource
## el-estrecho (crossing "The Strait"): game/resources/estrecho_tuning.tres. Every number and line of
## the final crossing's set piece lives there.

const PATH: String = "res://resources/estrecho_tuning.tres"

## Seconds of the last stretch put in before the reef line; it holds the cutter's last pass.
@export var extra_s: float = 30.0
## The Gulf Stream's push, tiles a second east, for a vessel with less current of its own.
@export var current_tiles_per_s: float = 1.0
## At least this many shark passes in the plan.
@export var min_shark_passes: int = 2
## A squall is added when the sky brought none, its hit near this share of the rolled plan.
@export var add_squall: bool = true
@export_range(0.0, 1.0) var squall_share: float = 0.55
## How long the opening line shows, all its pages together.
@export var line_s: float = 8.0
## What the HUD says as the final crossing starts, in pages of Spanish then English (es, en, es, en,
## ...); letra-entera: each page fits the crossing's line row (two rows of 40 glyphs) and the pages
## share `line_s` in turn.
@export var opening: PackedStringArray = PackedStringArray()

static var _standard: EstrechoTuning = null


## The game's tuning, loaded once.
static func standard() -> EstrechoTuning:
	if _standard == null:
		_standard = load(PATH) as EstrechoTuning
		if _standard == null:
			_standard = EstrechoTuning.new()
	return _standard


## letra-entera: the number of pages the opening has.
func opening_pages() -> int:
	return opening.size() / 2


## letra-entera: the opening's page showing `elapsed_s` into the final crossing, in `locale`, or "" once
## `line_s` has passed (or with no opening).
func opening_line(elapsed_s: float, locale: String = Habla.locale) -> String:
	var pages: int = opening_pages()
	if pages <= 0 or elapsed_s < 0.0 or elapsed_s >= line_s:
		return ""
	var page: int = clampi(floori(elapsed_s / (line_s / float(pages))), 0, pages - 1)
	return CrossingText.pick(opening.slice(page * 2, page * 2 + 2), locale)
