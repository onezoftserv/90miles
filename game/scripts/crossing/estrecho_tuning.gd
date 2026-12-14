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

@export_group("Caridad's beam")
## la-farera (crossing "Caridad's beam on the final crossing"): the run flag that lights the beam
## (Caridad's lamp, El queroseno). Every peer reads its own copy of the run's flags.
@export var beam_flag: StringName = &"caridad_lamp"
## While the beam shows, the Strait's push is `current_tiles_per_s` times this.
@export_range(0.0, 1.0) var beam_current_factor: float = 0.5
## While the beam shows, one more page after the opening's (es, en), lasting as long as each of them.
@export var beam_opening: PackedStringArray = PackedStringArray()
## The beam's swing: seconds for one sweep there and back, and how far either side of north it goes.
@export var beam_period_s: float = 9.0
@export var beam_sweep_deg: float = 22.0
## Half the wedge's width, in degrees, and how far below the sea's south edge its lamp stands (px).
@export var beam_half_width_deg: float = 3.5
@export var beam_lamp_below_px: float = 48.0
## The wedge's opacity (by day it is all that shows; at night it glints, NightDarkness).
@export_range(0.0, 1.0) var beam_alpha: float = 0.16

static var _standard: EstrechoTuning = null


## The game's tuning, loaded once.
static func standard() -> EstrechoTuning:
	if _standard == null:
		_standard = load(PATH) as EstrechoTuning
		if _standard == null:
			_standard = EstrechoTuning.new()
	return _standard


## letra-entera: the number of pages the opening has (la-farera: one more with the beam, `lit`, when
## it has a page).
func opening_pages(lit: bool = false) -> int:
	return _pages_of(lit).size() / 2


## letra-entera: the opening's page showing `elapsed_s` into the final crossing, in `locale`, or "" once
## `line_s` has passed (or with no opening). la-farera: with the beam (`lit`) its page follows the
## others and lasts as long as each, so the opening runs that much longer.
func opening_line(elapsed_s: float, locale: String = Habla.locale, lit: bool = false) -> String:
	var own: int = opening_pages()
	if own <= 0 or elapsed_s < 0.0:
		return ""
	var page_s: float = line_s / float(own)
	var pages: PackedStringArray = _pages_of(lit)
	var count: int = pages.size() / 2
	if elapsed_s >= page_s * float(count):
		return ""
	var page: int = clampi(floori(elapsed_s / page_s), 0, count - 1)
	return CrossingText.pick(pages.slice(page * 2, page * 2 + 2), locale)


## la-farera: whether the run flags of `record` light the beam.
func lit_by(record: RunRecord) -> bool:
	return record != null and not beam_flag.is_empty() and record.has_flag(beam_flag)


# The opening's pages, es then en, with the beam's page after them when `lit` (and it has one).
func _pages_of(lit: bool) -> PackedStringArray:
	var pages: PackedStringArray = opening.slice(0, opening.size() - opening.size() % 2)
	if lit and beam_opening.size() >= 2 and not pages.is_empty():
		pages.append_array(beam_opening.slice(0, 2))
	return pages
