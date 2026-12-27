class_name MateWatch
extends Node
## en-la-cosa (ui-shell "A companion's death is told"): a companion died, and the notice row says so once to
## this peer's player. The words wait until they can be read: not over a sleeper's closed eyes, the crossing's
## black, an open talk or a screen over the run, nor at sea while it happened ashore, and not over another
## alert. The ways to say it are data (`se_nos_fue.tres`), the one this player never read first (OtrosOjos).
## The badge ("Ya no 'tá") stays as it was, and so does what the other companions say a while later
## (NewsKeeper). al-caido-lo-suyo: nor over whoever lies on the ground, until they are up; and whoever died reads it in
## words of their own, for nobody up there eats or takes anything along. Reads only. Works the same with exactly 1 player offline.

const PATH: String = "res://resources/dialogue/se_nos_fue.tres"
const STATE: StringName = &"se_nos_fue"
## The words for a reader who died.
const DEAD_STATE: StringName = &"se_nos_fue_arriba"
const NPC_TYPE: StringName = &"npcs"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## Whether this peer's screen is anything but clear now (RunHud answers), and whether a talk is open on it
## (NpcKeeper answers).
var covered: Callable = func() -> bool: return false
var talking: Callable = func() -> bool: return false
## Who is still to be told of, in the order they died.
var waiting: Array[StringName] = []
## The ids of the lines shown so far, for tests.
var told: Array[StringName] = []

var _lines: Array[DialogueLineData] = DeathLines.from_dialogue(load(PATH) as DialogueData).pool(STATE)
var _dead_lines: Array[DialogueLineData] = DeathLines.from_dialogue(load(PATH) as DialogueData).pool(DEAD_STATE)


func _init() -> void:
	name = "MateWatch"


func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	waiting.clear()
	if session != null and not session.companion_died.is_connected(_on_companion_died):
		session.companion_died.connect(_on_companion_died)


func _on_companion_died(npc_id: StringName) -> void:
	waiting.append(npc_id)


func _process(_delta: float) -> void:
	step()


## One frame of reading: whoever died first is told of as soon as it can be read.
func step() -> void:
	if waiting.is_empty() or not is_instance_valid(session) or not is_instance_valid(notice) or not can_read():
		return
	var npc := GameState.content.get_entry(NPC_TYPE, waiting.pop_front()) as NpcData
	var player: PlayerBody = session.body(local_peer)
	var pool: Array[DialogueLineData] = _dead_lines if player != null and player.meters.dead else _lines
	if npc == null or pool.is_empty():
		return
	var ids: Array[StringName] = []
	for line: DialogueLineData in pool:
		ids.append(line.id)
	var at: int = OtrosOjos.next_of(session, ids)
	OtrosOjos.keep(session, ids[at])
	told.append(ids[at])
	var locale: String = CoopSession.locale_of(session)
	notice.show_line(DeathLines.text(pool[at], locale) % npc.get_display_name(locale), HudNotice.AUTO_S, HudNotice.Priority.ALERT)


## Whether this peer's player would see the row now, with no other alert on it.
func can_read() -> bool:
	if screen_shown or covered.call() or talking.call() or notice.shown_priority() >= HudNotice.Priority.ALERT:
		return false
	var player: PlayerBody = session.body(local_peer)
	return player == null or player.meters.dead or not (player.meters.downed or player.meters.last_stand or player.is_asleep() or session.off_island(local_peer))
