class_name DiveWatch
extends Node
## el-hoyo-azul (island-generation "Diving for the outboard"): the party's counted dives into a hole,
## and the prize they raise, on this peer's notice row as news: "Un tirón más al motor de Chicho
## (1/3)", then "¡Salió el motor! Quedó en el borde del hoyo." A POI may give the lines its own words
## (`hole_dive.<poi id>` and `hole_raised.<poi id>` in the HUD's lines), else the general ones show. It
## follows every hole the session stands (HoleDive.GROUP; the island stands them before it is loaded),
## so a new island's hole is followed as it comes; a count a joiner hears with the join state is no
## news. It writes nothing to the run, and is the same on the host, a client and a solo player.
## aguanta-abajo (island-generation "The dive says how it is done"): a viewer who swims over what lies there is
## told which button takes them down and to hold it, and one who came up before it gave is told that; the same at
## a yacht's shut hatch (SunkenVaults). sin-soga-pero-zarpa: whoever goes down with one press is told to press
## once; whoever has not the strength, to float first; and whoever stayed until the air ran out, to go down again.

const LINE_S: float = 3.0
const HOW_LINE: StringName = &"dive_how"
const SHORT_LINE: StringName = &"dive_short"
const NO_AIR_LINE: StringName = &"dive_out_of_air"
const TIRED_LINE: StringName = &"dive_tired"
## What the lines that name the button end in where one press keeps the player down.
const ONCE: String = "_once"
## A dive this close to the longest one ended because the air did, not the player's hand.
const AIR_SPARE_S: float = 0.15
const DIVE_ACTION: StringName = &"crouch"
## Seconds before a viewer who stays, or comes back, is told again how to go down, until a dive has worked here.
const HOW_AGAIN_S: float = 12.0

var session: CoopSession = null
var notice: HudNotice = null
## The peer this HUD is for: whose dives it speaks of (the connection may be gone while the HUD still runs).
var peer_id: int = CoopSession.HOST_ID
var words: HudText = HudText.load_default()
## The line shown last ("" before the first), for tests.
var last_line: String = ""
# aguanta-abajo: the seconds until the how may be told again; and of the viewer's dive under way over something:
# whether there is one, and what had been brought up or opened as it began.
var _how_wait_s: float = 0.0
var _down: bool = false
var _done_before: int = 0
# The seconds the viewer's dive has lasted, wherever it began.
var _under_s: float = 0.0


func _init() -> void:
	name = "DiveWatch"


func _process(delta: float) -> void:
	step()
	guide(delta)


## Follows `run_session`'s holes from now on, writing on `row`.
func bind(run_session: CoopSession, row: HudNotice, own_peer: int = CoopSession.HOST_ID) -> void:
	peer_id = own_peer
	session = run_session
	notice = row


## Follows any hole the session stands that it does not follow yet.
func step() -> void:
	if not is_instance_valid(session) or not session.is_inside_tree():
		return
	for node: Node in session.get_tree().get_nodes_in_group(HoleDive.GROUP):
		var dive := node as HoleDive
		if dive == null or not session.is_ancestor_of(dive) or dive.dive_counted.is_connected(_on_dive_counted):
			continue
		dive.dive_counted.connect(_on_dive_counted.bind(dive))
		dive.prize_raised.connect(_on_prize_raised.bind(dive))


## `delta` seconds of what the viewer is told of the button that dives: over something that still takes dives, and
## when they come up before it gave.
func guide(delta: float) -> void:
	_how_wait_s = maxf(_how_wait_s - delta, 0.0)
	var body: PlayerBody = session.body(peer_id) if is_instance_valid(session) and session.is_inside_tree() else null
	if body == null or body.meters.dead or body.downed or body.left_island:
		_down = false
		_under_s = 0.0
		return
	var under: bool = body.movement_state == MovementStep.Move.DIVE
	var stayed_s: float = _under_s
	_under_s = _under_s + delta if under else 0.0
	if _down and not under:
		_down = false
		if _waits_under(body.global_position) and _done_so_far() == _done_before:
			_tell(TIRED_LINE if _worn_out(body) else NO_AIR_LINE if stayed_s >= MovementModel.DIVE_MAX_S - AIR_SPARE_S else SHORT_LINE)
		return
	if not _waits_under(body.global_position):
		_down = false
		return
	if under and not _down:
		_down = true
		_done_before = _done_so_far()
	elif not under and _how_wait_s <= 0.0 and _done_so_far() == 0 and body.movement_state in [MovementStep.Move.SWIM, MovementStep.Move.FLOAT]:
		_tell(TIRED_LINE if _worn_out(body) else HOW_LINE)


# Whether `body` has not the strength a dive starts with.
func _worn_out(body: PlayerBody) -> bool:
	return body.winded or body.meters.energy - MovementModel.DIVE_ENERGY_COST <= MovementModel.EXHAUSTED_EPSILON


# Whether a dive at `position` (the session's) would work at something: a prize still down, or a shut hatch.
func _waits_under(position: Vector2) -> bool:
	var dive := HoleDive.of(session)
	if dive != null and not dive.raised and dive.in_reach(position):
		return true
	var vaults := SunkenVaults.of(session)
	return vaults != null and vaults.left() > 0 and vaults.in_reach(position) >= 0


# The dives counted and the hatches opened on this island so far.
func _done_so_far() -> int:
	var dive := HoleDive.of(session)
	var vaults := SunkenVaults.of(session)
	return (dive.count if dive != null else 0) + (vaults.opened_count() if vaults != null else 0)


func _tell(key: StringName) -> void:
	_how_wait_s = HOW_AGAIN_S
	var locale: String = CoopSession.locale_of(session)
	if key == TIRED_LINE:
		_show(words.line(key, locale))
		return
	var said: StringName = StringName(key + ONCE) if PlayerInput.toggles_pace or TouchNames.glass() else key
	_show(words.line(said, locale) % InputLabels.label_for(DIVE_ACTION, InputLabels.current, words, locale))


## The counted-dive line of `dive` in `locale`, with the count.
func dive_line(dive: HoleDive, count: int, needed: int, locale: String) -> String:
	return _own(&"hole_dive", dive, locale) % [count, needed]


## The raised-prize line of `dive` in `locale`.
func raised_line(dive: HoleDive, locale: String) -> String:
	return _own(&"hole_raised", dive, locale)


func _on_dive_counted(count: int, needed: int, dive: HoleDive) -> void:
	if count >= needed or not is_instance_valid(dive):
		return
	_show(dive_line(dive, count, needed, CoopSession.locale_of(session)))


func _on_prize_raised(_item_id: StringName, dive: HoleDive) -> void:
	if is_instance_valid(dive):
		_show(raised_line(dive, CoopSession.locale_of(session)))


func _show(line: String) -> void:
	last_line = line
	if is_instance_valid(notice):
		notice.show_line(line, maxf(LINE_S, HudNotice.read_s(line)), HudNotice.Priority.NEWS)


# The POI's own words for `key` (`<key>.<poi id>`), else the general line.
func _own(key: StringName, dive: HoleDive, locale: String) -> String:
	if dive.poi != null:
		var own: String = words.line(StringName("%s.%s" % [key, dive.poi.id]), locale)
		if not own.is_empty():
			return own
	return words.line(key, locale)
