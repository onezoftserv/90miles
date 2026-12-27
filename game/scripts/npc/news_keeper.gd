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
##   told them all. After a loss, ashore or on the way there, they give it a while. en-la-cosa: with everybody
##   ashore asleep all of it waits, that while included.
##   lo-que-hicimos: one companion a topic on each island; the others have theirs on the next one, or when asked.
## - Host (hablando-se-entiende, npcs-dialogue "Two companions talk"): with no news, two companions who
##   stand together near a player say their exchange, once a run: the opener's state `con_<other>` holds
##   both lines, the second in the other's voice and over the other's head. Nobody jokes on an island where
##   the party lost somebody, and an exchange every player near knows from an earlier run is not told again.
## - Host (lo-que-acaba-de-pasar): nobody calls anything out while the guard is on the island, for a while after
##   somebody joined, nor while a player reads what they were just told. Whoever joined does not call out what
##   happened before they came: they tell it when asked, as something they heard.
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
## lo-que-acaba-de-pasar: seconds after a talk, or after somebody joined, before anybody calls anything out.
const TALKED_S: float = 20.0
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
## Host, que-cuadre: "companion|topic" of what each told somebody in a talk on this island: said over their head a
## minute later, whoever heard it read the same words again.
var in_talks: Dictionary[String, bool] = {}
## Host: the pairs who have had their exchange this run, "opener|other".
var chatted: Array[String] = []
## Host: the party lost somebody on this island or on the way to it, so no two companions joke before the
## next one.
var mourning: bool = false
## Host: whose loss the companions have already kept quiet for: a dead player's name, "@" and a dead companion's id.
var gone: Array[String] = []
## Host: "companion id|topic" of what had already happened when it joined.
var known_before: Dictionary[String, bool] = {}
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
	in_talks.clear()
	_look_round()
	_hush()
	var broke: bool = keeper.travel != null and (keeper.travel.came_in_pieces or keeper.travel.landed_results.any(func(each: CrossingResult) -> bool: return each.broken))
	_mark(BROKE_FLAG, broke)
	_forget_the_past()


func _physics_process(delta: float) -> void:
	if not is_host() or _nobody_awake():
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
	if not _hush() and not guard_ashore() and (speak_up() or talk_together()):
		_wait_s = GAP_S


## lo-que-acaba-de-pasar: whether a boat has its people on this island, or rowing in or out.
func guard_ashore() -> bool:
	return LaunchSight.squad_out(session())


## Host: somebody is reading what they were just told: whoever has something to call out waits.
func talked() -> void:
	_wait_s = maxf(_wait_s, TALKED_S)


## Host: companion `id` joined just now: what has already happened is hearsay to it.
func joined(id: StringName) -> void:
	_look_round()
	talked()
	var players := session().peer_ids().map(func(peer_id: int) -> PlayerBody: return session().body(peer_id))
	for line: DialogueLineData in keeper.talk_of(id).news_lines():
		if _is_past(line) and players.any(func(player: PlayerBody) -> bool: return player != null and ConditionCheck.all_hold(line.conditions, player)):
			known_before["%s|%s" % [id, line.slot]] = true


# Whether `line` tells of something that happened, and not of the sky or of the place.
static func _is_past(line: DialogueLineData) -> bool:
	return line.conditions.any(_tells_of_a_deed)


static func _tells_of_a_deed(condition: ConditionData) -> bool:
	return not condition.negate and (condition.kind == ConditionData.Kind.FLAG_SET or condition.children.any(func(each: DataPart) -> bool: return _tells_of_a_deed(each as ConditionData)))


# Host: what somebody knew only from hearsay, and is over (they let the party go, there is another raft), is not
# kept from what may happen next, with them there.
func _forget_the_past() -> void:
	for each: String in known_before.keys():
		var talk := keeper.talk_of(StringName(each.get_slice("|", 0)))
		var topic := StringName(each.get_slice("|", 1))
		if talk == null or not talk.news_lines().any(func(line: DialogueLineData) -> bool: return line.slot == topic and _has_happened(line)):
			known_before.erase(each)


# Whether what `line` tells of has happened, for any player of the run.
func _has_happened(line: DialogueLineData) -> bool:
	var deeds: Array[ConditionData] = line.conditions.filter(_tells_of_a_deed)
	return not deeds.is_empty() and session().peer_ids().any(func(peer_id: int) -> bool:
		return session().body(peer_id) != null and ConditionCheck.all_hold(deeds, session().body(peer_id)))


## Host: companion `id` told `topic` to somebody in a talk just now.
func told_in_talk(id: StringName, topic: StringName) -> void:
	in_talks["%s|%s" % [id, topic]] = true


# The topics companion `id` does not call out: those called out on this island, those it told in a talk and those
# from before it came.
func _not_for(id: StringName) -> Array[StringName]:
	var out: Array[StringName] = aired.duplicate()
	for each: String in known_before.keys() + in_talks.keys():
		if each.get_slice("|", 0) == String(id):
			out.append(StringName(each.get_slice("|", 1)))
	return out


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
		var line := keeper.talk_of(id).fresh_news(near[0].get_instance_id(), near[0], _not_for(id))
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
		if player != null and not session().off_island(peer_id) and not player.is_asleep():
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
	if not guard_ashore() and _answer.all(func(id: StringName) -> bool: return members.has(id) and _can_talk(members[id])):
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


# en-la-cosa: whether whoever is ashore has their eyes closed. The clock runs many times faster over a sleeper, so
# a loss would be mourned, and what the others have to say said, before anybody wakes up: it all waits.
func _nobody_awake() -> bool:
	var ashore: Array = session().peer_ids().filter(_is_ashore)
	return not ashore.is_empty() and ashore.all(func(peer_id: int) -> bool: return session().body(peer_id).is_asleep())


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


# The players who can hear `body`, awake, the nearest first.
func _near(body: CompanionBody) -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if can_act(player) and not player.is_asleep() and player.global_position.distance_to(body.global_position) <= EARSHOT_TILES * PlayerBody.TILE_SIZE:
			found.append(player)
	found.sort_custom(func(a: PlayerBody, b: PlayerBody) -> bool:
		return a.global_position.distance_squared_to(body.global_position) < b.global_position.distance_squared_to(body.global_position))
	return found
