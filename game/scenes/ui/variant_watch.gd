class_name VariantWatch
extends Node
## el-faro-apagado (ui-shell "Telling a chain variant"): how this peer learns that its island is a chain
## variant. When the island this peer stands on turns out to be a variant with a landing line (the
## dark lighthouse), or a standard island whose chain has one (un-barco-a-la-vista: the freighter, out
## of sight of the landing), this peer's own player says it once, a moment after the landing, in a
## bubble only this peer sees (or, with no standing player of its own, the notice row shows it). A peer
## that joins on such an island hears it on joining; any other island says nothing. It reads the island
## by name (ChainVariants.layout_on), never the island's classes, writes nothing to the run, and is the
## same on the host, a client and a solo player.

## Seconds the island stands before the line, so the landing has settled (the fork's words wait 3 s).
const DELAY_S: float = 1.5
## The least the bubble or the notice shows, in seconds; a longer line shows for its reading time.
const LINE_S: float = 4.0

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
## Nothing is said while a screen is over the run; the line waits for it to go.
var screen_shown: bool = false
## The variants told so far, in order (a standard island by its chain's id), and the line said last (""
## before the first), for tests.
var told: Array[StringName] = []
var last_line: String = ""

var _layout_id: int = 0
var _pending: IslandLayoutData = null
var _left_s: float = 0.0


func _init() -> void:
	name = "VariantWatch"


func _process(delta: float) -> void:
	step(delta)


## Follows `run_session`'s island from now on as `peer_id`'s player, writing on `row` when that player
## cannot speak. The island it finds now is told as a landing (a joiner hears it).
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_layout_id = 0
	_pending = null


## `delta` seconds of reading: a new island's line is told once, DELAY_S after it stands and once no
## screen is over the run.
func step(delta: float) -> void:
	# The run's session goes before its HUD when a run ends.
	if not is_instance_valid(session):
		return
	var layout: IslandLayoutData = ChainVariants.layout_on(session)
	var id: int = layout.get_instance_id() if layout != null else 0
	if id != _layout_id:
		_layout_id = id
		_pending = layout if not ChainVariants.landing_line(layout, "es").is_empty() else null
		_left_s = DELAY_S
	if _pending == null:
		return
	_left_s -= delta
	if _left_s > 0.0 or screen_shown:
		return
	var landed: IslandLayoutData = _pending
	_pending = null
	_announce(landed)


## Seconds a landing line shows: its reading time, as a page of the libreta, and never under LINE_S.
static func show_s(line: String) -> float:
	return maxf(LINE_S, Libreta.reading_time(line))


func _announce(landed: IslandLayoutData) -> void:
	var variant: StringName = ChainVariants.variant_id(landed)
	told.append(variant if not variant.is_empty() else IslandSource.source_id(landed))
	var line: String = ChainVariants.landing_line(landed, CoopSession.locale_of(session))
	var player: PlayerBody = session.body(local_peer)
	if player != null and ConditionCheck.can_speak(player):
		last_line = line
		session.show_bubble(player, line, null, show_s(line))
	elif is_instance_valid(notice):
		last_line = line
		notice.show_line(line, show_s(line))
