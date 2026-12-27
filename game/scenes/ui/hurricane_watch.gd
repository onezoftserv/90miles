class_name HurricaneWatch
extends Node
## el-ciclon (ui-shell "Telling the hurricane"): how this peer learns of the storm key's hurricane.
## This peer's own player says the tuning's line in a bubble only this peer sees when the hurricane
## is warned (on landing), when it comes in and when it passes (or, with no standing player of its
## own, the notice row shows that moment's hint). While it is warned, `hint()` gives the weather
## window its countdown ("Ciclón 2:00"); while it blows the window shows the weather's own name. It
## reads the island's keeper and the sky this peer already holds and writes nothing to the run, so it
## is the same on the host, a client and a solo player, and never changes the simulation.
## el-parte-del-ciclon: a moment that comes while this peer's screen is covered (the crossing's black, a
## screen over the run, a sleeper's closed eyes) is told as soon as they can see again.
## un-texto-a-la-vez: that it passed is no danger: it waits for a talk or another bubble to end.
## a-su-hora: the warning says what is left to do. With the raft tied already it sends them to a roof alone, also when it
## still waits its turn behind another bubble as the raft gets tied.
## lo-que-el-ciclon-se-lleva: the line that says the storm is in waits while the storm is seen taking something
## (StormTaken), under two seconds, and the joke about the storm waits for it (`owes`, AlbumKeeper).
## primero-lo-que-pasa: so does everything else this player has to say, and what they were saying as it came in ends,
## unless it warns: it lay over the raft the storm took, and the order to take cover waited behind it.

const WARNED: StringName = &"warned"
const STARTED: StringName = &"started"
const PASSED: StringName = &"passed"
## dicho-como-es: how STARTED is said by a player who already stands under a roof or in a dry pit.
const COVERED: StringName = &"covered"
## a-su-hora: how WARNED is said with the raft tied.
const TIED: StringName = &"warned_tied"
## cada-loco-con-su-tema: and with no raft on the beach: it came apart on landing, or something else brought them.
const NO_RAFT: StringName = &"warned_no_raft"
const GROUP: StringName = &"hurricane_watches"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
## Nothing is said while a screen is over the run; the moment waits for it to go.
var screen_shown: bool = false
## el-parte-del-ciclon: whether this peer's screen is anything but clear now (RunHud answers).
var covered: Callable = func() -> bool: return false
## The moments told so far, in order, and the line said last ("" before the first), for tests.
var told: Array[StringName] = []
var last_line: String = ""

var _moment: StringName = &""
# a-su-hora: the way the last moment was said in.
var _way: StringName = &""
var _keeper_id: int = 0
# primero-lo-que-pasa: whether the storm that is still to be told has had the player's head cleared.
var _cleared: bool = false


func _init() -> void:
	name = "HurricaneWatch"
	add_to_group(GROUP)


func _process(_delta: float) -> void:
	if not covered.call():
		step()


## Follows `run_session`'s island from now on as `peer_id`'s player, writing on `row` when that player
## cannot speak. A moment already reached when it binds (a rejoin mid-storm) is not told again; quien-fue: but for the
## warning, which whoever joins before the storm is in time to heed.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	var keeper: HurricaneKeeper = _keeper()
	_keeper_id = keeper.get_instance_id() if keeper != null else 0
	_moment = moment()
	if _moment == WARNED:
		_moment = &""


## The hurricane's moment on this peer's island: &"" where there is none, then WARNED, STARTED and
## PASSED.
func moment() -> StringName:
	var keeper: HurricaneKeeper = _keeper()
	if keeper == null:
		return &""
	if keeper.gone:
		return PASSED
	if keeper.came or keeper.is_blowing():
		return STARTED
	if keeper.is_warned():
		return WARNED
	return &""


## Whether the line that the storm is in is still to be said on `of_session`'s screen.
static func owes(of_session: CoopSession) -> bool:
	if not is_instance_valid(of_session) or not of_session.is_inside_tree():
		return false
	for node: Node in of_session.get_tree().get_nodes_in_group(GROUP):
		var watch := node as HurricaneWatch
		if watch != null and watch.session == of_session:
			return watch.moment() == STARTED and watch._moment != STARTED
	return false


## The weather window's text in `locale` while the hurricane is warned ("Ciclón 2:00"), else "".
func hint(locale: String = Habla.locale) -> String:
	var keeper: HurricaneKeeper = _keeper()
	if keeper == null or keeper.tuning == null or not keeper.is_warned():
		return ""
	return keeper.tuning.window(keeper.warned_left_s(), locale)


## One frame of reading: each new moment is told once; a new island's hurricane is told from its
## warning. Under a screen nothing is read, so what the storm did meanwhile is told after it, as it
## stands then.
func step() -> void:
	if screen_shown:
		return
	var keeper: HurricaneKeeper = _keeper()
	var id: int = keeper.get_instance_id() if keeper != null else 0
	if id != _keeper_id:
		_keeper_id = id
		_moment = &""
	var now: StringName = moment()
	if now == PASSED and _moment != PASSED and OwnVoice.must_wait(session, local_peer):
		return
	if now == STARTED and now != _moment:
		if not _cleared:
			_cleared = true
			_clear_their_head()
		if _sees_a_loss(keeper):
			return
	if now != _moment and not now.is_empty():
		_announce(keeper, now)
	_moment = now
	_cleared = false
	if _way == WARNED and now == WARNED and _raft_tied():
		_leave_the_raft_out(keeper)


func _announce(keeper: HurricaneKeeper, now: StringName) -> void:
	told.append(now)
	if keeper.tuning == null:
		return
	var tuning: HurricaneTuning = keeper.tuning
	var locale: String = CoopSession.locale_of(session)
	var player: PlayerBody = session.body(local_peer)
	if player != null and ConditionCheck.can_speak(player):
		_way = now
		if now == STARTED and _under_cover(player):
			_way = COVERED
		elif now == WARNED and _raft() == null:
			_way = NO_RAFT
		elif now == WARNED and _raft_tied():
			_way = TIED
		last_line = OtrosOjos.say(session, StringName("ciclon_%s" % _way), tuning.line(_way, locale), locale)
		# las-letras-en-su-sitio: that it comes and that it is here are a danger, which no hunt holds back.
		session.say_in_turn(player, last_line, tuning.line_s, now != PASSED)
		# lo-que-acaba-de-pasar: what to do about a hurricane is read whole, whatever comes into view meanwhile.
		var up := player.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
		if now != PASSED and up != null and up.text == last_line:
			up.set_meta(SpeechBubble.ORDER, true)
	elif is_instance_valid(notice):
		notice.show_line(tuning.hint(now, locale), tuning.line_s, HudNotice.Priority.ALERT)


# primero-lo-que-pasa: what this peer's player was saying as the storm comes in gives way to it; what was still to be
# said waits until the storm's line is (HeldThoughts). A line that warns stays its time, and so does what warns behind
# it; a thought that waits there comes after the storm's line like any other.
func _clear_their_head() -> void:
	var player: PlayerBody = session.body(local_peer)
	var up := (player.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) if player != null else null) as SpeechBubble
	if up == null or up.is_queued_for_deletion():
		return
	var later: Array[SpeechBubble.Waiting] = []
	if up.warns:
		later = up.after.filter(func(line: SpeechBubble.Waiting) -> bool: return not line.warns)
		up.after = up.after.filter(func(line: SpeechBubble.Waiting) -> bool: return line.warns)
	else:
		later = up.give_way()
	if not later.is_empty():
		HeldThoughts.of(player, true).lines.append_array(later)


# a-su-hora: the raft was tied with the warning still behind another bubble: it goes on without that order, or not at all
# to somebody who is under a roof as well.
func _leave_the_raft_out(keeper: HurricaneKeeper) -> void:
	_way = TIED
	var player: PlayerBody = session.body(local_peer)
	var up := (player.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) if player != null else null) as SpeechBubble
	if up == null or keeper.tuning == null:
		return
	for waiting: SpeechBubble.Waiting in up.after:
		if waiting.text != last_line:
			continue
		if _under_cover(player):
			up.after.erase(waiting)
			return
		var locale: String = CoopSession.locale_of(session)
		last_line = OtrosOjos.say(session, StringName("ciclon_%s" % TIED), keeper.tuning.line(TIED, locale), locale)
		waiting.text = last_line
		waiting.seen_s = 0.0
		return


func _raft() -> Raft:
	return session.get_node_or_null(RaftChip.RAFT_NAME) as Raft


func _raft_tied() -> bool:
	var raft := _raft()
	return raft != null and raft.tied


# Under a roof, or down where the sea does not come in: a pit or a back room that the surge takes shelters nobody
# (aunque-entre-el-mar holds the rule, for the goal and the rest offer too).
func _under_cover(player: PlayerBody) -> bool:
	var cell: Vector2i = player.cell()
	return player.terrain != null and player.terrain.is_sheltered(cell) and not Objective.cover_goes(session, cell)


# Whether the storm is taking something before this peer's player's eyes. Their bubble goes where the HUD leaves it room,
# over them or down over the raft at their feet, so all of the picture is asked about.
func _sees_a_loss(keeper: HurricaneKeeper) -> bool:
	var player: PlayerBody = session.body(local_peer)
	return player != null and player.is_inside_tree() and StormTaken.waits(player, keeper, player.get_viewport_rect())


func _keeper() -> HurricaneKeeper:
	return HurricaneKeeper.of(session) if is_instance_valid(session) else null
