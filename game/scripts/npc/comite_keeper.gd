class_name ComiteKeeper
extends NpcRole
## comite-del-cayo (npcs-dialogue "The Comité's post", "The porch light"): a standing NPC with a
## ComiteData file keeps a neighbourhood watch post.
## - By day the post is a shop and a gossip: the keeper's own talk (NpcTalk) and, with a trader
##   file, the trade panel through the trade role. Nothing here runs.
## - From dusk to dawn the porch lamp is lit and the post is the watch. It does not trade
##   (`closes_trade`). Host, each physics tick: a living, visible player inside the light is
##   seen by the informer's own rules (InformerWatch, el-chivato): the keeper calls out, the
##   grace runs with its warnings, and at its end the patrol is brought sooner by the informer
##   role's own call (`InformerKeeper.hurry_patrol`) and the keeper signals with a noise the
##   patrol's own rule hears. Whoever leaves the light and stays out of it for `forget_s` before
##   the grace ends is let go. A hidden or submerged player, or one who goes round the light,
##   is never seen. A talk at night is being seen. Dawn puts the lamp out and clears the night.
## - Every peer: the post and its light are drawn beside the keeper (ComitePost) and the calls
##   show over the keeper; `set_alarm` only colours the light.
## Solo is the same: one player trades by day and skirts the light at night.

## Host: keeper `npc_id` informed on the party.
signal informed(npc_id: StringName)

const NODE_NAME: StringName = &"Comite"
## The keeper's dialogue states of the night.
const NIGHT: StringName = &"night"
const CALL_NOTICE: StringName = &"call_notice"
const CALL_TELL: StringName = &"call_tell"
const CALL_INFORM: StringName = &"call_inform"
const CALL_FORGET: StringName = &"call_forget"
const NOISE_SOURCE: StringName = &"comite"
## The run flag set when a post informed.
const INFORMED_FLAG: StringName = &"comite_informed"

## Host: each post's night, by NPC id.
var watches: Dictionary[StringName, InformerWatch] = {}
## Host: how many boats were hurried and how many signals were made (a test).
var hurried: int = 0
var signals: int = 0
# Host: keeper id -> seconds nobody has stood in the light since somebody was seen.
var _dark_s: Dictionary[StringName, float] = {}
# Every peer: keeper id -> somebody was seen tonight, as the host said.
var _alarms: Dictionary[StringName, bool] = {}


func node_name() -> StringName:
	return NODE_NAME


func _ready() -> void:
	keeper.placed.connect(_on_placed)


func post_of(id: StringName) -> ComiteData:
	return ComiteData.of(id)


## Host: the watch of keeper `id` (made on first use).
func watch_of(id: StringName) -> InformerWatch:
	if not watches.has(id):
		watches[id] = InformerWatch.new()
	return watches[id]


## Whether keeper `id`'s lamp is lit now (every peer reads the same clock).
func lit(id: StringName) -> bool:
	var data := post_of(id)
	return data != null and data.lit(sky().clock.phase())


## Whether this peer was told somebody has been seen by keeper `id` tonight.
func alarmed(id: StringName) -> bool:
	return _alarms.get(id, false)


## Where keeper `id`'s lamp hangs (session pixels), or its body's place with no post.
func lamp_at(id: StringName) -> Vector2:
	var body := keeper.body_of(id)
	var data := post_of(id)
	if body == null or data == null:
		return Vector2.ZERO
	return body.global_position + data.lamp_offset_tiles * float(IslandLayout.TILE)


func closes_trade(id: StringName) -> bool:
	return lit(id)


func _physics_process(delta: float) -> void:
	if is_host():
		step(delta)


## Host: one step of every post on the island the party is on.
func step(delta: float) -> void:
	var clock: DayClock = sky().clock
	# la-ultima-lectura: as Eusebio's: with the launch tied up by a squall there is nobody to tell.
	var tied_up: bool = LaunchSight.tied_up(session())
	for id: StringName in keeper.cells_placed():
		var data := post_of(id)
		if data == null or data.watch == null or keeper.body_of(id) == null:
			continue
		var watch := watch_of(id)
		var before: InformerWatch.State = watch.state
		var tiles: float = data.light_tiles(clock.phase())
		# Dawn puts the lamp out: whatever the night held is over, grace and signals too.
		if tiles <= 0.0:
			watch.state = InformerWatch.State.IDLE
			watch.day = clock.day
			_tell_if_changed(id, before)
			continue
		var in_light: bool = not NpcSight.seen(session(), lamp_at(id), tiles).is_empty()
		for event: StringName in watch.step(delta, _night_of(clock), in_light, data.watch, tied_up):
			match event:
				InformerWatch.EVENT_NOTICED:
					_dark_s[id] = 0.0
					_call(id, CALL_NOTICE, 0)
				InformerWatch.EVENT_TELL:
					# lo-que-acaba-de-pasar: whoever has left the light already is not told to.
					if in_light:
						_call(id, CALL_TELL, watch.tells - 1)
				InformerWatch.EVENT_INFORMED:
					_call(id, CALL_INFORM, 0)
					_inform(id)
				InformerWatch.EVENT_SIGNAL:
					signals += 1
					session().events.make_noise(lamp_at(id), data.watch.signal_noise_tiles, NOISE_SOURCE)
		if watch.state == InformerWatch.State.SEEN:
			_dark_s[id] = 0.0 if in_light else _dark_s.get(id, 0.0) + delta
			if _dark_s[id] >= data.forget_s:
				watch.state = InformerWatch.State.IDLE
				_call(id, CALL_FORGET, 0)
		_tell_if_changed(id, before)


func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	var data := post_of(id)
	if data == null or data.watch == null or not lit(id):
		return {}
	# At night the keeper is the watch, and whoever talks to the watch has been seen.
	var key: int = player.get_instance_id()
	var watch := watch_of(id)
	var before: InformerWatch.State = watch.state
	watch.day = _night_of(sky().clock)
	if watch.state == InformerWatch.State.IDLE:
		_dark_s[id] = 0.0
	watch.notice(data.watch)
	_tell_if_changed(id, before)
	return {"lines": npc_talk.state_lines(NIGHT, key), "first": false, "paid": false}


func npc_placed(id: StringName, _index: int, _cell: Vector2i) -> void:
	if post_of(id) != null:
		set_alarm.rpc(String(id), watch_of(id).state != InformerWatch.State.IDLE)


func tell_joiner(peer_id: int) -> void:
	for id: StringName in watches:
		set_alarm.rpc_id(peer_id, String(id), watches[id].state != InformerWatch.State.IDLE)


## Every peer, from the host: keeper `npc_id` has seen somebody tonight, or not.
@rpc("authority", "call_local", "reliable")
func set_alarm(npc_id: String, on: bool) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or post_of(id) == null:
		return
	_alarms[id] = on
	var post := _post_node(id)
	if post != null:
		post.alarmed = on


# The watch's "day" is the night: a night runs through midnight on one clock day (the day
# starts at dawn), so the clock's day names it.
func _night_of(clock: DayClock) -> int:
	return clock.day


func _tell_if_changed(id: StringName, before: InformerWatch.State) -> void:
	var now: InformerWatch.State = watch_of(id).state
	if (now == InformerWatch.State.IDLE) != (before == InformerWatch.State.IDLE):
		set_alarm.rpc(String(id), now != InformerWatch.State.IDLE)


func _call(id: StringName, state_name: StringName, index: int) -> void:
	keeper.call_out.rpc(String(id), String(state_name), index)


# Host: the post tells the patrol by the informer's own call, and the run records it.
func _inform(id: StringName) -> void:
	session().run_record.set_flag(INFORMED_FLAG)
	hurried += keeper.informers.hurry_patrol()
	informed.emit(id)


# Every peer: a keeper was stood; a post keeper gets its post beside it (drawing only).
func _on_placed(id: StringName) -> void:
	var data := post_of(id)
	var body := keeper.body_of(id)
	if data == null or body == null or _post_node(id) != null:
		return
	var post := ComitePost.new()
	post.data = data
	post.sky = sky()
	post.alarmed = alarmed(id)
	body.add_child(post)
	# The keeper stands before the porch.
	body.move_child(post, 0)


func _post_node(id: StringName) -> ComitePost:
	var body := keeper.body_of(id)
	return body.get_node_or_null(NodePath(ComitePost.NODE_NAME)) as ComitePost if body != null else null
