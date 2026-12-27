class_name MareaWatch
extends Node
## la-marea-roja: this peer's own player says that the water smells of the red tide, once on each island
## that has it (palabra-de-balsero): the run flag MareaRoja.FLAG is on (the host sets it on a covered reef;
## it reaches every client), and stays on from one reef to the next,
## and (la-marea-viva) once before each king tide comes in on this peer's island (TideKeeper).
## la-cueva-avisa (weather-daynight "The cave's tide is told"): near a cave with an inner chamber the
## player says, once an island each, that it is under water or that the low tide opened it; in there, that
## the water is coming in; and, caught by it, what it took. hueco-entre-piedras: where there is no cave (the
## coast cay, the lighthouse) the chamber is told as what it is there, a hollow in the rocks.
## In a bubble only this peer sees, or on the notice row when the player cannot speak. Drawing only:
## it writes nothing to the run.

const LINE_S: float = 5.0
## How near the chamber is told, in tiles.
const CAVE_TILES: float = 5.0

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var text: HudText = HudText.load_default()
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## The line said last ("" before the first), for tests.
var last_line: String = ""

## The island the smell was told on last (its terrain's instance id), 0 before the first.
var _smelled: int = 0
var _viva_was: bool = false
## la-cueva-avisa: the island's keeper heard now, and what was said of its cave.
var _keeper: TideKeeper = null
var _cave_shut_said: bool = false
var _cave_open_said: bool = false
var _get_out_said: bool = false


func _init() -> void:
	name = "MareaWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session` as `peer_id`'s player from now on, writing on `row` when that player
## cannot speak.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_smelled = 0
	step()


## One frame of reading.
func step() -> void:
	if not is_instance_valid(session) or session.run_record == null:
		return
	_smell()
	# la-marea-viva: once before each king tide comes in, on this peer's island.
	var keeper := TideKeeper.of(session)
	var coming: bool = keeper != null and keeper.king_coming()
	if coming and not _viva_was:
		var body: PlayerBody = session.body(local_peer)
		if body != null:
			_say(body, text.line(&"marea_viva_coming", CoopSession.locale_of(session)), &"marea_viva_coming")
	_viva_was = coming
	_follow_cave(keeper)


# A client may stand on a clean island for a moment before the host's word that the tide is over: the island's own
# family tells.
func _smell() -> void:
	if not session.run_record.has_flag(MareaRoja.FLAG) or session.terrain == null or session.off_island(local_peer):
		return
	var island: int = session.terrain.get_instance_id()
	var player: PlayerBody = session.body(local_peer)
	if player == null or island == _smelled:
		return
	var family: int = ConditionCheck.chain_family_of(player)
	if family != WeatherCycle.NO_FAMILY and not MareaRoja.standard().families.has(family):
		return
	_smelled = island
	_say(player, text.line(&"marea_roja_smell", CoopSession.locale_of(session)), &"marea_roja_smell")


func _follow_cave(keeper: TideKeeper) -> void:
	if keeper != _keeper:
		_keeper = keeper
		_cave_shut_said = false
		_cave_open_said = false
		_get_out_said = false
		if keeper != null:
			keeper.caught_me.connect(_on_caught)
	if keeper == null or keeper.chamber.is_empty() or keeper.cache == null:
		return
	if not keeper.low:
		_get_out_said = false
	var player: PlayerBody = session.body(local_peer)
	if player == null or session.off_island(local_peer) or not ConditionCheck.can_speak(player):
		return
	var locale: String = CoopSession.locale_of(session)
	if keeper.low and keeper.warn_fraction() > 0.0:
		if not _get_out_said and keeper.chamber.has(player.cell()):
			_get_out_said = true
			_say(player, text.line(&"cave_get_out", locale), &"", true)
		return
	if keeper.cache.opened or player.position.distance_to(keeper.cache.position) > CAVE_TILES * float(IslandLayout.TILE):
		return
	if keeper.low and not _cave_open_said:
		_cave_open_said = true
		var open: StringName = &"cave_open" if keeper.in_cave else &"hollow_open"
		_say(player, text.line(open, locale), open)
	elif not keeper.low and not _cave_shut_said and not _cave_open_said:
		_cave_shut_said = true
		var shut: StringName = &"cave_shut" if keeper.in_cave else &"hollow_shut"
		_say(player, text.line(shut, locale), shut)


# The flood caught this peer's player in the chamber: said with what it took from their hand.
func _on_caught(swept: StringName) -> void:
	# Whoever it caught needs no telling that the chamber floods.
	_cave_shut_said = true
	var player: PlayerBody = session.body(local_peer) if is_instance_valid(session) else null
	if player == null:
		return
	var locale: String = CoopSession.locale_of(session)
	var item := GameState.content.get_entry(&"items", swept) as ItemData if not swept.is_empty() else null
	_say(player, text.line(&"cave_caught", locale) if item == null else text.line(&"cave_caught_took", locale) % item.get_display_name(locale), &"", true)


# con-otros-ojos: `key` names the line where it has other ways; &"" for one with none. acaba-de-decirlo: it
# waits for what the player is saying, unless the water is at their neck (`urgent`).
func _say(player: PlayerBody, line: String, key: StringName = &"", urgent: bool = false) -> void:
	last_line = line
	if screen_shown or line.is_empty():
		return
	if ConditionCheck.can_speak(player):
		last_line = OtrosOjos.say(session, key, line, CoopSession.locale_of(session))
		if urgent:
			session.show_bubble(player, last_line, null, LINE_S)
		else:
			session.say_in_turn(player, last_line, LINE_S)
	elif is_instance_valid(notice):
		notice.show_line(line, LINE_S, HudNotice.Priority.ALERT)
