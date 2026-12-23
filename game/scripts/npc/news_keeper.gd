class_name NewsKeeper
extends NpcRole
## se-corrio-la-bola (npcs-dialogue "Word gets round"): what just happened to the party, and who talks about
## it. The words are data: one state `noticias` in a person's dialogue, whose lines each name their topic
## (`slot`) and when it holds (`conditions`); NpcTalk picks the one to say and tells each player a topic
## once a run.
## - Host: keeps the run's flags about the party itself (a player dead, one who came back, a companion lost
##   or left behind, a vessel that broke), which those lines and any other data can test.
## - Host: ashore, now and then, one companion says over its head what it has to say to a player near it, so
##   nobody needs to press a button to hear that they noticed. Everybody on the island reads it, so it has
##   told them all. After a loss, ashore or on the way there, they give it a while.
##   lo-que-hicimos: one companion a topic on each island; the others have theirs on the next one, or when asked.
## - Host (hablando-se-entiende, npcs-dialogue "Two companions talk"): with no news, two companions who
##   stand together near a player say their exchange, once a run: the opener's state `con_<other>` holds
##   both lines, the second in the other's voice and over the other's head. Nobody jokes on an island where
##   the party lost somebody, and an exchange every player near knows from an earlier run is not told again.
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
## hablando-se-entiende: how near two companions stand to talk to each other; the answer comes once the
## opening line can be read, at this pace and no sooner than this.
const TOGETHER_TILES: float = 8.0
const READ_CHARS_PER_S: float = 15.0
const ANSWER_MIN_S: float = 2.5

## Host: companion id -> how many times it spoke up this run; whoever spoke least goes first.
var spoken: Dictionary[StringName, int] = {}
## Host, lo-que-hicimos: the topics a companion has called out on this island: nobody calls out the same thing here.
var aired: Array[StringName] = []
## Host: the pairs who have had their exchange this run, "opener|other".
var chatted: Array[String] = []
## Host: the party lost somebody on this island or on the way to it, so no two companions joke before the
## next one.
var mourning: bool = false
## Host: whose loss the companions have already kept quiet for: a dead player's name, "@" and a dead companion's id.
var gone: Array[String] = []
var _wait_s: float = FIRST_S
# Host: who opened and who is to answer, and in how long (0: nobody).
var _answer: Array[StringName] = []
var _answer_s: float = 0.0


func node_name() -> StringName:
	return NODE_NAME


## The island is loaded: on the host, what the crossing did, and a while to look round before anybody talks.
func island_ready() -> void:
	if not is_host():
		return
	_wait_s = FIRST_S
	_answer_s = 0.0
	mourning = false
	aired.clear()
	_look_round()
	_hush()
	var broke: bool = keeper.travel != null and keeper.travel.landed_results.any(func(each: CrossingResult) -> bool: return each.broken)
	_mark(BROKE_FLAG, broke)


func _physics_process(delta: float) -> void:
	if not is_host():
		return
	if _answer_s > 0.0:
		_answer_s = maxf(_answer_s - delta, 0.0)
		if _answer_s <= 0.0:
			_say_answer()
	_wait_s -= delta
	if _wait_s > 0.0:
		return
	_wait_s = LOOK_S
	_look_round()
	# With everybody at sea the loss waits for the beach: that is where they keep quiet for it.
	if not session().peer_ids().any(_is_ashore):
		return
	if not _hush() and (speak_up() or talk_together()):
		_wait_s = GAP_S


## Host: the companion with news for a player near it, the one who spoke up least first, says it over its
## head, and every player on the island has read it (CallWindows). Returns whether anybody spoke.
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
		var line := keeper.talk_of(id).fresh_news(near[0].get_instance_id(), near[0], aired)
		if line != null:
			speaker = id
			words = line
	if words == null:
		return false
	spoken[speaker] = spoken.get(speaker, 0) + 1
	aired.append(words.slot)
	var talk := keeper.talk_of(speaker)
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if player != null and not session().off_island(peer_id):
			talk.mark_told(words, player.get_instance_id())
	companions.call_out.rpc(String(speaker), String(NpcTalk.NEWS), talk.news_index(words))
	return true


## Host, hablando-se-entiende: two companions who stand together near a player to whom their exchange is new
## have it; the one who spoke up least opens. Returns whether anybody spoke.
func talk_together() -> bool:
	if mourning or session().climate == null or session().climate.weather_id == QUIET_WEATHER:
		return false
	var members := keeper.companions.members
	var pair: Array[StringName] = []
	for id: StringName in members:
		if not pair.is_empty() and spoken.get(id, 0) >= spoken.get(pair[0], 0):
			continue
		if not _can_talk(members[id]):
			continue
		var near: Array[PlayerBody] = _near(members[id].body)
		for other: StringName in members:
			if other != id and not chatted.has(_pair_key(id, other)) and _together(members[id], members[other]) \
					and _is_new(keeper.talk_of(id).exchange_with(other), near):
				pair = [id, other]
				break
	if pair.is_empty():
		return false
	chatted.append(_pair_key(pair[0], pair[1]))
	spoken[pair[0]] = spoken.get(pair[0], 0) + 1
	keeper.companions.call_out.rpc(String(pair[0]), NpcTalk.EXCHANGE % pair[1], 0)
	_answer = pair
	_answer_s = maxf(Habla.said(keeper.talk_of(pair[0]).exchange_with(pair[1])[0].text_es, false).length() / READ_CHARS_PER_S, ANSWER_MIN_S)
	return true


# Host: the second line of the exchange, unless either of the two is no longer there to talk.
func _say_answer() -> void:
	var members := keeper.companions.members
	if _answer.all(func(id: StringName) -> bool: return members.has(id) and _can_talk(members[id])):
		keeper.companions.call_out.rpc(String(_answer[0]), NpcTalk.EXCHANGE % _answer[1], 1)


# Whether there is an exchange (its two lines) and somebody in `near` has not heard it in an earlier run.
static func _is_new(lines: Array[DialogueLineData], near: Array[PlayerBody]) -> bool:
	return lines.size() == 2 and near.any(func(player: PlayerBody) -> bool:
		return YaDicho.place_for(player.get_instance_id(), lines[0].id) == 0)


static func _pair_key(opener: StringName, other: StringName) -> String:
	return "%s|%s" % [opener, other]


# Whether both can chat and stand near each other.
func _together(one: CompanionKeeper.Member, other: CompanionKeeper.Member) -> bool:
	return _can_talk(other) and one.body.global_position.distance_to(other.body.global_position) <= TOGETHER_TILES * PlayerBody.TILE_SIZE


# Host: sets the flags about the party.
func _look_round() -> void:
	var record := session().run_record
	var dead: bool = false
	var back: bool = false
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if player != null:
			dead = dead or player.meters.dead
			back = back or (player.meters.came_back and not player.meters.dead)
	_mark(DIED_FLAG, dead)
	_mark(BACK_FLAG, back)
	for id: StringName in keeper.companions.members:
		match keeper.companions.members[id].fate:
			EndingRoleData.NpcEndState.DIED:
				record.set_flag(MATE_DIED_FLAG)
			EndingRoleData.NpcEndState.LEFT_BEHIND:
				record.set_flag(MATE_LEFT_FLAG)


# Host: when somebody was lost since the last time, nobody chats for a while nor jokes on this island.
# Whoever comes back and dies again is lost again. Returns whether somebody was.
func _hush() -> bool:
	var now: Array[String] = []
	for peer_id: int in session().peer_ids():
		if session().body(peer_id) != null and session().body(peer_id).meters.dead:
			now.append(session().player_name(peer_id))
	for id: StringName in keeper.companions.members:
		if keeper.companions.members[id].fate == EndingRoleData.NpcEndState.DIED:
			now.append("@%s" % id)
	var lost: bool = now.any(func(who: String) -> bool: return not gone.has(who))
	gone = now
	if lost:
		mourning = true
		_answer_s = 0.0
		_wait_s = MOURN_S
	return lost


# Whether player `peer_id` is alive and on the island.
func _is_ashore(peer_id: int) -> bool:
	return session().body(peer_id) != null and CoopSession.is_alive(session().body(peer_id)) and not session().off_island(peer_id)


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
