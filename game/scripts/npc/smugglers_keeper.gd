class_name SmugglersKeeper
extends NpcRole
## los-lancheros (npcs-dialogue "The smugglers", "The deal", "The robbery"): a standing NPC with a
## SmugglersData file is the crew of a go-fast boat. They turn up on some runs (one roll from the
## run seed), stand on a far island's beach and are there only while their boat is beached (by
## night); by day nobody stands there.
## - Host, each physics tick while they are ashore: the first time they see a visible player, the
##   island's roll says what they are tonight. The deal when the party holds someone they deal with
##   (a Músico, or El Chino with the party), else the run's roll: half the runs the deal, half the
##   robbery.
## - The deal: they call it, and a player who talks to them and then pays (a second talk) hands over
##   everything they carry but keepsakes and secret things. The run's tow flag is set (LancheroTow
##   tows the next crossing a long way) and they shove off.
## - The robbery: they call it; some seconds later each player they saw who is still within reach
##   is robbed of everything but keepsakes and secret things, and they shove off. A player who has
##   got far enough away keeps it all. Once nobody is left to rob they go.
## - Hiding is the way round both: they see nobody hidden or under water, and at dawn they go; la-ultima-lectura: a
##   little later when somebody has just heard their offer, for the answer they asked for (SmugglersData.offer_wait_s).
## - Every peer: the host tells whether they are ashore (the figure and its talk point show), and
##   when they have gone.
## Solo is the same: one player can hide, run, or pay, and a Músico always gets the deal.
## gente-con-memoria: they tell the whole deal once a run to each player and in short after that, and a second
## robbery comes with other words.
## el-fardo (npcs-dialogue "The bale's owners come looking", "The bale's owners: rob or trade"): a
## crew whose file names a `comes_for_flag` turns up only once that run flag is set (the bale taken)
## and until its `met_flag` is (set as they leave after meeting the party), on every island it may
## stand on; a `price_item` makes the deal's price one of that item; a talk with `arrive_notice` lines
## tells every player on the island when their boat comes ashore, once a night.

## Every peer: smugglers `npc_id` came ashore or put out again.
signal ashore_changed(npc_id: StringName, ashore: bool)
## Host: smugglers `npc_id` robbed a player of `units` things.
signal robbed(npc_id: StringName, units: int)
## Every peer: smugglers `npc_id` have gone from the island; `dealt` when they took a party's pay.
signal left(npc_id: StringName, dealt: bool)

const NODE_NAME: StringName = &"Lancheros"
## Their dialogue states.
const OFFER: StringName = &"offer"
const OFFER_EMPTY: StringName = &"offer_empty"
## gente-con-memoria: the deal for a player they already told it to in this run (on another night, or before the
## guard brought them back). A crew with no such lines says the whole of it again.
const OFFER_AGAIN: StringName = &"offer_again"
const DEAL_DONE: StringName = &"deal_done"
const ROB_TALK: StringName = &"rob_talk"
const CALL_DEAL: StringName = &"call_deal"
const CALL_ROB: StringName = &"call_rob"
const CALL_ROBBED: StringName = &"call_robbed"
## un-si-es-un-si: the robbery of somebody with nothing on them but keepsakes.
const CALL_ROBBED_EMPTY: StringName = &"call_robbed_empty"
const CALL_GOT_AWAY: StringName = &"call_got_away"
const PAY_PROMPT: StringName = &"pay_prompt"
const LEFT_NOTICE: StringName = &"left_notice"
## que-cuadre: what the others read, in the HUD's texts.
const MATE_STRIPPED_NOTICE: StringName = &"mate_stripped"
const LEFT_DEALT_NOTICE: StringName = &"left_dealt_notice"
## el-fardo: the notice of their boat coming ashore (a crew whose talk has none comes ashore silent).
const ARRIVE_NOTICE: StringName = &"arrive_notice"
## What they are tonight.
enum Mood { UNSEEN, DEAL, ROB }
## Run flags: they robbed somebody; somebody paid them.
const ROBBED_FLAG: StringName = &"lancheros_robbed"
const DEALT_FLAG: StringName = &"lancheros_dealt"
## la-gente-tambien: a crew stood on this peer less than this long ago was there already: it makes no trip.
const JUST_STOOD_MS: int = 1000

## Host: totals of the run (a test reads them).
var robbed_units: int = 0
var paid_units: int = 0
## Host, lo-que-acaba-de-pasar: how long the party has been on this island.
var landed_for_s: float = 0.0
## This peer: the notice said when they went.
var last_notice: String = ""
## This peer (el-fardo): the notice said when a crew last came ashore.
var arrival_notice: String = ""
# Host: NPC id -> their book.
var _books: Dictionary[StringName, Book] = {}
# Host: NPC id -> the island number they left for good.
var _gone: Dictionary[StringName, int] = {}
# Every peer: NPC id -> ashore, as the host said.
var _ashore: Dictionary[StringName, bool] = {}
# Host, gente-con-memoria: "NPC id|player key" -> that player heard their deal in this run, on any island.
var _told: Dictionary[String, bool] = {}
# This peer (la-vuelta): the crews whose offer its own player has heard, as the host said.
var _offered: Dictionary[StringName, bool] = {}
# Every peer: NPC id -> when its crew was stood on this island (engine ms).
var _stood_ms: Dictionary[StringName, int] = {}
var _hud: RunHud = null


## Host: one crew's night.
class Book extends RefCounted:
	var mood: Mood = Mood.UNSEEN
	var ashore: bool = false
	## Peer id -> seconds until that player is robbed.
	var marks: Dictionary[int, float] = {}
	## Peer ids who have talked to them since they offered (a second talk pays).
	var heard: Dictionary[int, bool] = {}
	## Paid: they shove off on the next step, once the talk that paid them has been said.
	var paid: bool = false
	## el-fardo: their coming ashore was told tonight (told again after they put out to sea).
	var told: bool = false
	## la-ultima-lectura: seconds since they last made their offer, and since the dawn they stay past for its answer.
	var offered_ago_s: float = INF
	var past_dawn_s: float = 0.0
	## que-cuadre: the peers they took something from tonight.
	var stripped: PackedInt32Array = PackedInt32Array()


func node_name() -> StringName:
	return NODE_NAME


func _ready() -> void:
	# A crew stood (on the host or from the host's word) shows only while it is ashore; nobody else is touched.
	keeper.placed.connect(_on_stood)


func smugglers_of(id: StringName) -> SmugglersData:
	return SmugglersData.of(id)


## Host: the book of crew `id` (made on first use).
func book_of(id: StringName) -> Book:
	if not _books.has(id):
		_books[id] = Book.new()
	return _books[id]


## Whether crew `id` is ashore now, as this peer knows it.
func is_ashore(id: StringName) -> bool:
	return _ashore.get(id, false)


## Host: what crew `id` is tonight.
func mood_of(id: StringName) -> Mood:
	return book_of(id).mood


## Host: whether the player of `peer_id` is marked to be robbed by crew `id` now.
func marked(id: StringName, peer_id: int) -> bool:
	return _books.has(id) and _books[id].marks.has(peer_id)


## Host: whether the party holds someone crew `id` deals with: a living player of one of their deal
## backgrounds, or one of their deal companions with the party.
func party_deals(id: StringName) -> bool:
	var data := smugglers_of(id)
	if data == null:
		return false
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if is_instance_valid(player) and CoopSession.is_alive(player) and data.deal_backgrounds.has(player.background_id):
			return true
	var companions := keeper.companions
	if companions != null:
		for npc_id: StringName in data.deal_companions:
			if companions.is_with_party(npc_id):
				return true
	return false


## el-fardo: how many things `player` would hand over on crew `data`'s deal: one of its price item
## when it names one (the bale's owners), else every unit but keepsakes and secret things.
static func payable(data: SmugglersData, player: PlayerBody) -> int:
	if data.price_item.is_empty():
		return takings(player)
	return mini(player.inventory.count_id(data.price_item), 1)


## How many things `player` would hand over or lose to them: every unit but keepsakes and secret
## things.
static func takings(player: PlayerBody) -> int:
	var units: int = 0
	for slot: InventorySlot in player.inventory.slots:
		if not slot.is_empty() and _taken(player.inventory, slot.item_id):
			units += slot.count
	return units


func is_gone(id: StringName, index: int) -> bool:
	var data := smugglers_of(id)
	if data == null:
		return false
	if _gone.get(id, -1) == index:
		return true
	if not data.comes_for_flag.is_empty():
		# el-fardo: they come for what the party took, and only until they have met the party.
		var record := session().run_record
		return not record.has_flag(data.comes_for_flag) or (not data.met_flag.is_empty() and record.has_flag(data.met_flag))
	return not data.turns_up(keeper.travel.run_seed(), id)


func island_ready() -> void:
	_books.clear()
	_offered.clear()
	landed_for_s = 0.0


func npc_placed(id: StringName, _index: int, _cell: Vector2i) -> void:
	var data := smugglers_of(id)
	if data == null:
		return
	var book := book_of(id)
	book.ashore = data.ashore(sky().clock.phase())
	_tell(id, book.ashore)


func tell_joiner(peer_id: int) -> void:
	for id: StringName in _books:
		set_ashore.rpc_id(peer_id, String(id), _books[id].ashore)


func open(hud: RunHud) -> void:
	_hud = hud


func _physics_process(delta: float) -> void:
	if is_host():
		step(delta)


## Host: one step of every crew placed on the island the party is on.
func step(delta: float) -> void:
	var phase: DataEnums.DayPhase = sky().clock.phase()
	landed_for_s += delta
	for id: StringName in keeper.cells_placed():
		var data := smugglers_of(id)
		var body := keeper.body_of(id)
		if data == null or body == null:
			continue
		var book := book_of(id)
		if book.paid:
			_leave(id, true)
			continue
		book.offered_ago_s += delta
		var now: bool = data.ashore(phase)
		# la-ultima-lectura: they asked for an answer, and there has been no time to give it.
		if book.ashore and not now and book.mood == Mood.DEAL and maxf(book.offered_ago_s, book.past_dawn_s) < data.offer_wait_s:
			book.past_dawn_s += delta
			continue
		if now != book.ashore:
			if book.ashore and book.mood != Mood.UNSEEN:
				# Dawn after a night they were seen: they have gone for good.
				_leave(id, false)
				continue
			book.ashore = now
			book.told = book.told and now
			_tell(id, now)
		if not book.ashore:
			continue
		if not book.told:
			book.told = true
			_arrive(id)
		if book.mood == Mood.UNSEEN:
			if landed_for_s < data.landing_s or not data.has_time(sky().clock.time_of_day_s):
				continue
			var seen: Array[PlayerBody] = NpcSight.seen(session(), body.global_position, data.sight_tiles)
			if seen.is_empty():
				continue
			var index: int = keeper.travel.history.current_index()
			var deal: bool = party_deals(id) or data.rolls_deal(keeper.travel.run_seed(), id, index)
			book.mood = Mood.DEAL if deal else Mood.ROB
			if deal:
				_call(id, CALL_DEAL)
				continue
			for player: PlayerBody in seen:
				book.marks[session().peer_of(player)] = data.rob_s
			_call(id, CALL_ROB)
		if book.mood == Mood.ROB:
			_step_robbery(id, data, book, body, delta)


func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	var data := smugglers_of(id)
	if data == null:
		return {}
	var key: int = player.get_instance_id()
	var first: bool = npc_talk.mark_met(key)
	var book := book_of(id)
	if book.mood == Mood.UNSEEN:
		# Talked to before they saw anyone (in the dark at arm's length): the roll falls now.
		var index: int = keeper.travel.history.current_index()
		book.mood = Mood.DEAL if party_deals(id) or data.rolls_deal(keeper.travel.run_seed(), id, index) else Mood.ROB
		if book.mood == Mood.ROB:
			book.marks[session().peer_of(player)] = data.rob_s
			_call(id, CALL_ROB)
	if book.mood == Mood.ROB:
		return {"lines": npc_talk.state_lines(ROB_TALK, key), "first": first, "paid": false}
	var peer_id: int = session().peer_of(player)
	if payable(data, player) <= 0:
		return {"lines": npc_talk.state_lines(OFFER_EMPTY, key), "first": first, "paid": false}
	if not book.heard.has(peer_id):
		book.heard[peer_id] = true
		book.offered_ago_s = 0.0
		if peer_id != session().multiplayer.get_unique_id() and session().multiplayer.get_peers().has(peer_id):
			offered.rpc_id(peer_id, String(id))
		return {"lines": _offer_lines(id, key, player, npc_talk), "first": first, "paid": false}
	paid_units += _pay(data, player)
	session().run_record.set_flag(data.tow_flag)
	session().run_record.set_flag(DEALT_FLAG)
	book.paid = true
	return {"lines": npc_talk.state_lines(DEAL_DONE, key), "first": first, "paid": false}


# Host, gente-con-memoria: crew `id`'s deal for `player` (`key` their body's instance id): the whole of it the
# first time in a run, in other words for whoever they told it to before.
func _offer_lines(id: StringName, key: int, player: PlayerBody, npc_talk: NpcTalk) -> Array[StringName]:
	var told: String = "%s|%d" % [id, key]
	var again: bool = _told.has(told) and not npc_talk.ways(OFFER_AGAIN).is_empty()
	_told[told] = true
	return npc_talk.state_lines(OFFER_AGAIN if again else OFFER, key, player)


func prompt(id: StringName, by: PlayerBody, npc_talk: NpcTalk, locale: String, _met: bool) -> String:
	if smugglers_of(id) == null or not is_instance_valid(by):
		return ""
	if not is_host():
		# la-vuelta: a client's own player who heard the offer reads that the next talk pays.
		return npc_talk.form_text(PAY_PROMPT, locale) if _offered.has(id) and payable(smugglers_of(id), by) > 0 else ""
	if not _books.has(id):
		return ""
	var book := _books[id]
	if book.mood != Mood.DEAL or not book.heard.has(session().peer_of(by)) or payable(smugglers_of(id), by) <= 0:
		return ""
	return npc_talk.form_text(PAY_PROMPT, locale)


## Every peer, from the host: crew `npc_id` is ashore (their figure and talk point show) or not.
@rpc("authority", "call_local", "reliable")
func set_ashore(npc_id: String, ashore: bool) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or smugglers_of(id) == null:
		return
	var crew := keeper.body_of(id)
	var was: bool = crew != null and crew.visible
	_ashore[id] = ashore
	_show(id)
	if crew != null and crew.visible != was and Time.get_ticks_msec() - _stood_ms.get(id, -JUST_STOOD_MS) > JUST_STOOD_MS:
		LanchaTrip.go(crew, ashore)
	ashore_changed.emit(id, ashore)


## One client, from the host (la-vuelta): crew `npc_id` made this peer's player their offer, so the
## next talk pays and the prompt says so.
@rpc("authority", "call_remote", "reliable")
func offered(npc_id: String) -> void:
	var id := StringName(npc_id)
	if _is_from_host() and smugglers_of(id) != null:
		_offered[id] = true


## Every peer, from the host: crew `npc_id` shoved off and will not come back to this island;
## `dealt` when they took the party's pay. que-cuadre: whoever was not among the `stripped` reads who was, in place
## of the crew's own notice: a friend with an empty bag is the news. Not at sea nor across.
@rpc("authority", "call_local", "reliable")
func leave(npc_id: String, dealt: bool, stripped: PackedInt32Array = PackedInt32Array()) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or smugglers_of(id) == null:
		return
	var npc_talk := keeper.talk_of(id)
	if is_ashore(id):
		LanchaTrip.go(keeper.body_of(id), false)
	keeper.withdraw(id)
	_ashore.erase(id)
	_offered.erase(id)
	var locale: String = CoopSession.locale_of(session())
	last_notice = npc_talk.form_text(LEFT_DEALT_NOTICE if dealt else LEFT_NOTICE, locale) if npc_talk != null else ""
	if not stripped.is_empty() and not stripped.has(multiplayer.get_unique_id()):
		var names := PackedStringArray()
		for peer_id: int in stripped:
			names.append(session().player_name(peer_id))
		var line: String = HudText.load_default().line(MATE_STRIPPED_NOTICE, locale)
		# Whoever died, lies on the ground, was caught or has an empty bag too has nothing to share here.
		var own: int = multiplayer.get_unique_id()
		if not Objective.hands(session()).has(own) or session().body(own).inventory.totals().is_empty():
			line = line.left(line.find(". ") + 1)
		last_notice = "" if session().off_island(own) else line % RouteStay.said(names, locale)
	if not last_notice.is_empty() and _hud != null and is_instance_valid(_hud) and _hud.notice != null:
		_hud.notice.show_line(last_notice, HudNotice.AUTO_S, HudNotice.Priority.ALERT)
	left.emit(id, dealt)


## Every peer, from the host (el-fardo): crew `npc_id`'s boat came ashore; their talk's arrival
## notice shows on the HUD.
@rpc("authority", "call_local", "reliable")
func arrived(npc_id: String) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or smugglers_of(id) == null:
		return
	var npc_talk := keeper.talk_of(id)
	arrival_notice = npc_talk.form_text(ARRIVE_NOTICE, CoopSession.locale_of(session())) if npc_talk != null else ""
	if not arrival_notice.is_empty() and _hud != null and is_instance_valid(_hud) and _hud.notice != null:
		_hud.notice.show_line(arrival_notice, HudNotice.AUTO_S, HudNotice.Priority.ALERT)


# Host: the robbery's clock for each marked player; the robbery falls on those still within reach.
func _step_robbery(id: StringName, data: SmugglersData, book: Book, body: NpcBody, delta: float) -> void:
	var fell: bool = false
	var took: bool = false
	for peer_id: int in book.marks.keys():
		var player := session().body(peer_id)
		if not NpcRole.can_act(player) or session().is_dropped(peer_id):
			book.marks.erase(peer_id)
			continue
		if player.global_position.distance_to(body.global_position) > data.run_tiles * IslandLayout.TILE:
			book.marks.erase(peer_id)
			_call(id, CALL_GOT_AWAY)
			continue
		book.marks[peer_id] -= delta
		if book.marks[peer_id] > 0.0:
			continue
		book.marks.erase(peer_id)
		var units: int = _strip(player)
		if units > 0:
			book.stripped.append(peer_id)
		robbed_units += units
		robbed.emit(id, units)
		fell = true
		took = took or units > 0
	# un-si-es-un-si: with nothing to take there was no robbery to boast of, or to talk about later.
	if took:
		session().run_record.set_flag(ROBBED_FLAG)
	if fell:
		_call(id, CALL_ROBBED if took else CALL_ROBBED_EMPTY)
	if book.marks.is_empty():
		_leave(id, false)


# Host: everything `player` carries but keepsakes and secret things goes; how many units went.
func _strip(player: PlayerBody) -> int:
	var units: int = 0
	for slot: InventorySlot in player.inventory.slots:
		if not slot.is_empty() and _taken(player.inventory, slot.item_id):
			units += slot.count
			slot.clear()
	player.inventory.changed.emit()
	return units


# Host: the deal's price leaves `player`: one of crew `data`'s price item when it names one, else
# everything but keepsakes and secret things; how many units went.
func _pay(data: SmugglersData, player: PlayerBody) -> int:
	if data.price_item.is_empty():
		return _strip(player)
	return 1 if player.inventory.remove_id(data.price_item, 1) else 0


static func _taken(inventory: Inventory, item_id: StringName) -> bool:
	var item := inventory.item_for(item_id)
	return item != null and not item.tags.has(DataEnums.ItemTag.KEEPSAKE) and not item.tags.has(DataEnums.ItemTag.SECRET)


# Host: they go, and the island number is remembered so a reload does not stand them again.
func _leave(id: StringName, dealt: bool) -> void:
	_gone[id] = keeper.travel.history.current_index()
	var stripped: PackedInt32Array = book_of(id).stripped
	_books.erase(id)
	# el-fardo: a crew that came for something has met the party and comes no more.
	var data := smugglers_of(id)
	if data != null and not data.met_flag.is_empty():
		session().run_record.set_flag(data.met_flag)
	leave.rpc(String(id), dealt, stripped)


# Host (el-fardo): crew `id`'s boat came ashore; every peer is told when their talk has the words.
func _arrive(id: StringName) -> void:
	var npc_talk := keeper.talk_of(id)
	if npc_talk == null or npc_talk.form_text(ARRIVE_NOTICE, "es").is_empty():
		return
	arrived.rpc(String(id))


func _tell(id: StringName, ashore: bool) -> void:
	if is_host():
		set_ashore.rpc(String(id), ashore)


# A crew has just been stood, on the host or from the host's word.
func _on_stood(id: StringName) -> void:
	if smugglers_of(id) != null:
		_stood_ms[id] = Time.get_ticks_msec()
	_show(id)


# This peer: crew `id`'s figure and talk point show only while they are ashore.
func _show(id: StringName) -> void:
	if smugglers_of(id) == null:
		return
	var body := keeper.body_of(id)
	if body == null:
		return
	# The boat they came in lies beached beside them, a child of their figure, so it shows and goes
	# with them (drawing only).
	var island: SandbarIsland = keeper.travel.island if keeper.travel != null else null
	LanchaLook.beside(body, island.built if is_instance_valid(island) else null)
	var shown: bool = is_ashore(id)
	body.visible = shown
	if body.interactable != null:
		body.interactable.enabled = shown


func _call(id: StringName, state_name: StringName) -> void:
	keeper.call_out.rpc(String(id), String(state_name), 0)
