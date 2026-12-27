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
## la-ultima-lectura: the first page of each way of the opening (es, en, es, en, ...) on a vessel whose course
## somebody aboard holds: the current drags whoever lets it.
@export var held_opening: PackedStringArray = PackedStringArray()
## al-pasar-la-ola: those first pages, the plain one's and the held one's, for a crossing with no squall still to come (the
## short ones, some with a motor or a tow, and whoever has it behind them).
@export var calm_opening: PackedStringArray = PackedStringArray()
@export var calm_held_opening: PackedStringArray = PackedStringArray()

@export_group("Caridad's beam")
## la-farera (crossing "Caridad's beam on the final crossing"): the run flag that lights the beam
## (Caridad's lamp, El queroseno). Every peer reads its own copy of the run's flags.
@export var beam_flag: StringName = &"caridad_lamp"
## la-luz-de-caridad: the other run flag that lights it: the lamp the party lit by itself on the dark
## lighthouse, where Caridad has died. Empty: none.
@export var beam_flag_unkept: StringName = &"faro_prendido"
## While the beam shows, the current the vessel rides, the Strait's or its own, is times this.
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

@export_group("The Miami fisherman")
## el-canal-68 (crossing "The Miami fisherman on the Strait"): any of these run flags brings him, in the
## last patrol's place: `pescador_radio` (his answer on the VHF), `pescador_farol` (the buoy's lamp seen
## at night). Every peer reads its own copy of the run's flags; the host decides the plan.
@export var fisherman_flags: Array[StringName] = []
## Seconds of the last stretch (`extra_s`) he tows the vessel over: they never come, so the reef line
## and the end come that much sooner. No more than `extra_s`.
@export var fisherman_tow_s: float = 20.0
## When he comes, these pages stand in place of `opening`'s (es, en, es, en, ...), each fitting the line
## row, sharing `line_s` in turn.
@export var fisherman_opening: PackedStringArray = PackedStringArray()
## con-mas-cuento: other ways of all of `opening`'s pages, and of `fisherman_opening`'s in the same order, as many
## pages in each (add at the end: each player's game remembers by its place which it has shown).
@export var opening_more: Array[PackedStringArray] = []
@export var fisherman_opening_more: Array[PackedStringArray] = []
## His pages from his beat (es, en, ...), in turn, together lasting `fisherman_line_s`.
@export var fisherman_pages: PackedStringArray = PackedStringArray()
## lo-que-trae-el-mar: other ways of all his pages, as many of them (add at the end: each player's game
## remembers by its place which it has shown).
@export var fisherman_more: Array[PackedStringArray] = []
@export var fisherman_line_s: float = 8.0
## el-bote-del-68: seconds his boat is seen and heard coming before his beat, and leaving once he
## has let go (`fisherman_let_go_s`).
@export var fisherman_lead_s: float = 8.0
@export var fisherman_leave_s: float = 6.0
## recien-llegao: what he talks with, and how high (SeaSigns). Sound only.
@export var fisherman_talk_sound_id: StringName = &"habla_armonica"
@export var fisherman_talk_pitch: float = 1.0

static var _standard: EstrechoTuning = null


## The game's tuning, loaded once.
static func standard() -> EstrechoTuning:
	if _standard == null:
		_standard = load(PATH) as EstrechoTuning
		if _standard == null:
			_standard = EstrechoTuning.new()
	return _standard


## letra-entera: the number of pages the opening has (la-farera: one more with the beam, `lit`, when
## it has a page; el-canal-68: the fisherman's opening in place of the standard one when he comes, `met`).
func opening_pages(lit: bool = false, met: bool = false) -> int:
	return _pages_of(lit, met).size() / 2


## letra-entera: the opening's page showing `elapsed_s` into the final crossing, in `locale`, or "" once
## `line_s` has passed (or with no opening). la-farera: with the beam (`lit`) its page follows the
## others and lasts as long as each, so the opening runs that much longer. con-mas-cuento: of way number
## `way` (0: `opening`). la-ultima-lectura: with the course `held`, its first page is `held_opening`'s.
## al-pasar-la-ola: with no `squall` to come, `calm_opening`'s or `calm_held_opening`'s.
func opening_line(elapsed_s: float, locale: String = Habla.locale, lit: bool = false, met: bool = false, way: int = 0, held: bool = false, squall: bool = true) -> String:
	var own: int = opening_pages(false, met)
	if own <= 0 or elapsed_s < 0.0:
		return ""
	var page_s: float = line_s / float(own)
	var pages: PackedStringArray = _pages_of(lit, met, way, held, squall)
	var count: int = pages.size() / 2
	if elapsed_s >= page_s * float(count):
		return ""
	var page: int = clampi(floori(elapsed_s / page_s), 0, count - 1)
	return CrossingText.pick(pages.slice(page * 2, page * 2 + 2), locale)


## la-farera: whether the run flags of `record` light the beam.
func lit_by(record: RunRecord) -> bool:
	if record == null:
		return false
	for flag: StringName in [beam_flag, beam_flag_unkept]:
		if not flag.is_empty() and record.has_flag(flag):
			return true
	return false


## el-canal-68: whether the run flags of `record` bring the fisherman: any of `fisherman_flags`.
func met_by(record: RunRecord) -> bool:
	if record == null:
		return false
	for flag: StringName in fisherman_flags:
		if not flag.is_empty() and record.has_flag(flag):
			return true
	return false


## el-canal-68: the seconds of the last stretch he tows over, within it.
func tow_s() -> float:
	return clampf(fisherman_tow_s, 0.0, maxf(extra_s, 0.0))


## el-canal-68: his page showing `since_s` after his beat, in `locale`, or "" before it, once
## `fisherman_line_s` has passed, or with no pages; of way number `way` (0: `fisherman_pages`).
func fisherman_line(since_s: float, locale: String = Habla.locale, way: int = 0) -> String:
	var count: int = fisherman_pages.size() / 2
	if count <= 0 or since_s < 0.0 or since_s >= fisherman_line_s:
		return ""
	var page: int = clampi(floori(since_s / (fisherman_line_s / float(count))), 0, count - 1)
	var pages: PackedStringArray = fisherman_more[way - 1] if way > 0 and way <= fisherman_more.size() else fisherman_pages
	return CrossingText.pick(pages.slice(page * 2, page * 2 + 2), locale)


## el-bote-del-68: seconds after his beat he lets go of the vessel: when the last of his pages, which
## says so, comes up.
func fisherman_let_go_s() -> float:
	var count: int = fisherman_pages.size() / 2
	return fisherman_line_s * float(count - 1) / float(count) if count > 1 else fisherman_line_s


## con-mas-cuento: how many ways the opening has, the plain one included.
func opening_ways() -> int:
	return opening_more.size() + 1


# The opening's pages, es then en (el-canal-68: the fisherman's when `met` and it has pages), with the
# beam's page after them when `lit` (and it has one); con-mas-cuento: of way number `way`; la-ultima-lectura: the first
# one in its words for a course that is `held`; al-pasar-la-ola: and for a sky with no `squall`.
func _pages_of(lit: bool, met: bool = false, way: int = 0, held: bool = false, squall: bool = true) -> PackedStringArray:
	var with_him: bool = met and fisherman_opening.size() >= 2
	var source: PackedStringArray = fisherman_opening if with_him else opening
	var more: Array[PackedStringArray] = fisherman_opening_more if with_him else opening_more
	if way > 0 and way <= more.size():
		source = more[way - 1]
	var pages: PackedStringArray = source.slice(0, source.size() - source.size() % 2)
	var first: PackedStringArray = held_opening if held else PackedStringArray()
	if not squall:
		first = calm_held_opening if held else calm_opening
	if way * 2 + 1 < first.size() and not pages.is_empty():
		pages[0] = first[way * 2]
		pages[1] = first[way * 2 + 1]
	if lit and beam_opening.size() >= 2 and not pages.is_empty():
		pages.append_array(beam_opening.slice(0, 2))
	return pages
