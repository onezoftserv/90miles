class_name NewsKeeper
extends NpcRole
## se-corrio-la-bola (npcs-dialogue "Word gets round"): what just happened to the party, and who talks about
## it. The words are data: one state `noticias` in a person's dialogue, whose lines each name their topic
## (`slot`) and when it holds (`conditions`); NpcTalk picks the one to say and tells each player a topic
## once a run.
## - Host: keeps the run's flags about the party itself (a player dead, one who came back, a companion lost
##   or left behind, a vessel that broke), which those lines and any other data can test.
## - Host: ashore, now and then, one companion says over its head what it has to say to the players near it,
##   so nobody needs to press a button to hear that they noticed. After a loss they give it a while.
## Words only: nothing in the run changes. Works the same with exactly one player offline.

const NODE_NAME: StringName = &"Noticias"
## Run flags: a player lies dead; the last one to die came back; a companion died; a companion was left on
## an island; the last crossing broke its vessel.
const DIED_FLAG: StringName = &"alguien_murio"
const BACK_FLAG: StringName = &"alguien_volvio"
const MATE_DIED_FLAG: StringName = &"murio_un_companero"
const MATE_LEFT_FLAG: StringName = &"se_quedo_un_companero"
const BROKE_FLAG: StringName = &"se_partio_la_balsa"
## Seconds ashore before the first word, between two, after a loss, and between two looks.
const FIRST_S: float = 10.0
const GAP_S: float = 100.0
const MOURN_S: float = 60.0
const LOOK_S: float = 2.0
## Nobody chats while this blows.
const QUIET_WEATHER: StringName = &"huracan"
## Who is near enough to be told.
const EARSHOT_TILES: float = 7.0

## Host: companion id -> how many times it spoke up this run; whoever spoke least goes first.
var spoken: Dictionary[StringName, int] = {}
var _wait_s: float = FIRST_S


func node_name() -> StringName:
	return NODE_NAME


## The island is loaded: on the host, what the crossing did, and a while to look round before anybody talks.
func island_ready() -> void:
	if not is_host():
		return
	_wait_s = FIRST_S
	var broke: bool = keeper.travel != null and keeper.travel.landed_results.any(func(each: CrossingResult) -> bool: return each.broken)
	_mark(BROKE_FLAG, broke)
	_look_round()


func _physics_process(delta: float) -> void:
	if not is_host():
		return
	_wait_s -= delta
	if _wait_s > 0.0:
		return
	_wait_s = LOOK_S
	if _look_round():
		_wait_s = MOURN_S
	elif speak_up():
		_wait_s = GAP_S


## Host: the companion with news for a player near it, the one who spoke up least first, says it over its
## head, and every player near has heard it. Returns whether anybody spoke.
func speak_up() -> bool:
	var companions := keeper.companions
	if session().climate == null or session().climate.weather_id == QUIET_WEATHER:
		return false
	var speaker: StringName = &""
	var words: DialogueLineData = null
	for id: StringName in companions.members:
		if not speaker.is_empty() and spoken.get(id, 0) >= spoken.get(speaker, 0):
			continue
		if not _can_talk(companions.members[id]):
			continue
		var near: Array[PlayerBody] = _near(companions.members[id].body)
		if near.is_empty():
			continue
		var line := keeper.talk_of(id).fresh_news(near[0].get_instance_id(), near[0])
		if line != null:
			speaker = id
			words = line
	if words == null:
		return false
	spoken[speaker] = spoken.get(speaker, 0) + 1
	var talk := keeper.talk_of(speaker)
	for player: PlayerBody in _near(companions.members[speaker].body):
		talk.mark_told(words, player.get_instance_id())
	companions.call_out.rpc(String(speaker), String(NpcTalk.NEWS), talk.news_index(words))
	return true


# Host: sets the flags about the party; whether somebody was lost since the last look.
func _look_round() -> bool:
	var record := session().run_record
	var dead: bool = false
	var back: bool = false
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if player != null:
			dead = dead or player.meters.dead
			back = back or (player.meters.came_back and not player.meters.dead)
	var lost: bool = dead and not record.has_flag(DIED_FLAG)
	_mark(DIED_FLAG, dead)
	_mark(BACK_FLAG, back)
	for id: StringName in keeper.companions.members:
		match keeper.companions.members[id].fate:
			EndingRoleData.NpcEndState.DIED:
				lost = lost or not record.has_flag(MATE_DIED_FLAG)
				record.set_flag(MATE_DIED_FLAG)
			EndingRoleData.NpcEndState.LEFT_BEHIND:
				record.set_flag(MATE_LEFT_FLAG)
	return lost


func _mark(flag: StringName, on: bool) -> void:
	if on:
		session().run_record.set_flag(flag)
	else:
		session().run_record.clear_flag(flag)


# Whether `member` stands ashore in a state to chat: not hiding in the water, nor frightened.
func _can_talk(member: CompanionKeeper.Member) -> bool:
	return member.where == CompanionKeeper.Where.ISLAND and is_instance_valid(member.body) and not member.body.is_queued_for_deletion() \
			and member.state != null and member.state.alive and not member.state.fled and not member.state.afraid


# The players who can hear `body`, the nearest first.
func _near(body: CompanionBody) -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if can_act(player) and player.global_position.distance_to(body.global_position) <= EARSHOT_TILES * PlayerBody.TILE_SIZE:
			found.append(player)
	found.sort_custom(func(a: PlayerBody, b: PlayerBody) -> bool:
		return a.global_position.distance_squared_to(body.global_position) < b.global_position.distance_squared_to(body.global_position))
	return found
