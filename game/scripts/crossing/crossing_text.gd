class_name CrossingText
extends Resource
## The crossing HUD's words (crossing "Crossing HUD and telegraphs"; design.md D11), Spanish then
## English in each pair, only in res://resources/crossing_text.tres. The warning lines are drafts
## for the owner's voice pass: characters shouting on the raft, so Cuban speech.

const STANDARD_PATH: String = "res://resources/crossing_text.tres"

static var _standard: CrossingText = null

## Shown this many seconds before a squall's hit: the far line, then the near one.
@export var squall_far_s: float
@export var squall_near_s: float
## How long each warning line has the row to itself; one that asks something of the reader stays past
## it until it lands or is done (el-aviso-primero).
@export var line_s: float
## la-ola-manda: how long before it lands a swell takes the row back from any newer call, for whoever is loose.
@export var grip_s: float = 1.5
## con-los-ojos-en-el-mar: how long a line of two rows must have been up to count as read: one cut shorter by a
## danger comes back whole after it, one read this long does not come back.
@export var read_s: float = 2.5
@export var squall_far: PackedStringArray
@export var squall_near: PackedStringArray
## aguanta-ahi: the same call for a rider who is tied down already.
@export var squall_near_tied: PackedStringArray
## lo-que-dice-la-mar (CrossingCalls): on a board, where nobody ties down and everybody goes in; and on a
## vessel no squall throws riders from (a boat).
@export var squall_board: PackedStringArray
@export var squall_boat: PackedStringArray
@export var fin_west: PackedStringArray
@export var fin_east: PackedStringArray
## la-jefa-avisa: the tiger's pass, by side, in place of a fin's line.
@export var boss_west: PackedStringArray
@export var boss_east: PackedStringArray
## cada-tabla-su-aleta: the same on a board of one's own, where the shark is shooed without a step, and what is read of
## one that circles somebody else's.
@export var fin_board_west: PackedStringArray
@export var fin_board_east: PackedStringArray
@export var boss_board_west: PackedStringArray
@export var boss_board_east: PackedStringArray
@export var fin_board_other: PackedStringArray
@export var boss_board_other: PackedStringArray
## lo-que-dice-la-mar: the same fins to a rider in the water, who cannot shoo: with their vessel afloat
## beside them, and with nothing left to climb on.
@export var fin_swim_west: PackedStringArray
@export var fin_swim_east: PackedStringArray
@export var fin_adrift_west: PackedStringArray
@export var fin_adrift_east: PackedStringArray
@export var boss_swim_west: PackedStringArray
@export var boss_swim_east: PackedStringArray
@export var boss_adrift_west: PackedStringArray
@export var boss_adrift_east: PackedStringArray
## lo-que-no-responde: the same to a swimmer who bleeds or is spent, the one it does take.
@export var fin_wants_west: PackedStringArray
@export var fin_wants_east: PackedStringArray
@export var boss_wants_west: PackedStringArray
@export var boss_wants_east: PackedStringArray
@export var leak: PackedStringArray
## a-flote: the line when a raft breaks and can float again (a %d for the wood it takes), and the
## line when it floats again.
@export var broke_refloat: PackedStringArray
@export var refloated: PackedStringArray
## a-bordo-no: the break of a raft to a rider alone without the wood (a %d for what they lack).
@export var broke_no_wood: PackedStringArray
## The same of a raft with a name (a %s for it, then the %d).
@export var broke_named_no_wood: PackedStringArray
## la-balsa-con-nombre: the same two for a raft with a name.
@export var broke_named: PackedStringArray
@export var refloated_named: PackedStringArray
## lo-que-dice-la-mar: the vessel broke for good under a rider with empty hands (what a hand held has its
## own line, OverboardTuning.dropped_broken).
@export var broke_swim: PackedStringArray
## The same when what carried them is alive (the turtle) and dived.
@export var dived_swim: PackedStringArray
## coop-hands "Vigía": the line when a lookout takes the bow.
@export var lookout_on: PackedStringArray
## a-bordo-con-nombre: the same to whoever is not the lookout (a %s for their name).
@export var lookout_friend: PackedStringArray
## piedra-al-frente: a rock or debris on the vessel's course, with the way to paddle, and the word after
## a rock has hit.
@export var rock_go_east: PackedStringArray
@export var rock_go_west: PackedStringArray
@export var debris_go_east: PackedStringArray
@export var debris_go_west: PackedStringArray
@export var rock_struck: PackedStringArray
## a-bordo-no: a rider in the water about to run out of strength (`drown_lead_s` before it), and one who has and is
## drowning: with a vessel to climb and with none.
@export var drown_lead_s: float
@export var weak_climb: PackedStringArray
@export var weak_adrift: PackedStringArray
@export var drowning_climb: PackedStringArray
@export var drowning_adrift: PackedStringArray
## a-bordo-no: they fell in with empty hands (what a hand held has its own line, OverboardTuning.dropped).
@export var fell_in: PackedStringArray
## a-bordo-con-nombre: another rider fell in, to whoever is aboard and can pull them out (a %s for their name).
@export var friend_fell_in: PackedStringArray
## a-nado: the same dangers called to a rider in the water, whom they cut: the way to swim out of their lane,
## and the cutter's light, which does not find a head in the water.
@export var rock_swim_east: PackedStringArray
@export var rock_swim_west: PackedStringArray
@export var debris_swim_east: PackedStringArray
@export var debris_swim_west: PackedStringArray
@export var spout_swim_east: PackedStringArray
@export var spout_swim_west: PackedStringArray
@export var squall_swim: PackedStringArray
@export var cutter_swim_east: PackedStringArray
@export var cutter_swim_west: PackedStringArray
## lo-que-dice-la-mar: the cutter has seen the vessel, to a rider in the water beside it.
@export var cutter_swim_spotted: PackedStringArray
## The same to a rider whose own board broke: the light is on a mate's.
@export var cutter_adrift_spotted: PackedStringArray
## detalles-de-la-fauna: a navigator aboard reads a jellyfish bloom still beyond the north edge: on the
## vessel's own course, to its west, to its east.
@export var bloom_ahead: PackedStringArray
@export var bloom_west: PackedStringArray
@export var bloom_east: PackedStringArray
## deriva-a-la-vista: the warning while the current or the wind carries the vessel toward its
## overshoot line, and the tell when a navigator aboard holds the course.
@export var drift_warn: PackedStringArray
@export var drift_held: PackedStringArray
## un-texto-a-la-vez: the same once a navigator who had been off the vessel is back aboard.
@export var drift_held_again: PackedStringArray
## la-corriente: the line a crossing in the Gulf Stream (one that leaves a mid or far island) opens
## with, shown from its start for `stream_line_s`: two rows, so longer than a warning's `line_s`.
@export var stream_opening: PackedStringArray
## un-texto-a-la-vez: the same with the course already held, to the navigator and to anybody else aboard.
@export var stream_opening_yours: PackedStringArray
@export var stream_opening_crew: PackedStringArray
@export var stream_line_s: float = 6.0
## las-manos-libres: a rider with free hands and a quiet row for `job_quiet_s` is told a job nobody is
## at, for `job_show_s`: the paddle, the watch at the bow, or the hand line at the stern.
@export var job_quiet_s: float = 8.0
@export var job_show_s: float = 5.0
@export var job_paddle: PackedStringArray
@export var job_bow: PackedStringArray
@export var job_stern: PackedStringArray
@export var job_rope: PackedStringArray
## The vessel's name before its integrity on the strip, by DataEnums.Vessel.
@export var vessel_names: Dictionary[int, PackedStringArray]
## What the strip says for a rider with no vessel (swimming).
@export var swimming: PackedStringArray
## la-travesia "Las amarras": the launch prompt's line while the raft is refused.
@export var raft_refused: PackedStringArray


## una-sola-lectura: read from disk once and kept, for it is asked for many times a second.
static func standard() -> CrossingText:
	if _standard == null:
		_standard = load(STANDARD_PATH) as CrossingText
	return _standard


## `pair` in `locale`: the Spanish line, or the English one for "en". mijo-y-mija: as it is said to this
## install's own player.
static func pick(pair: PackedStringArray, locale: String) -> String:
	return Habla.of_pair(pair, locale)
