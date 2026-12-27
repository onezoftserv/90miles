class_name WornWatch
extends Node
## equipment "A squall takes a worn hat": what this peer's own player says about what they wear and
## the weather. When a weather is warned that would knock off something they wear (the yarey hat
## before a squall), they say so once, while there is time to take it off; when it does take it,
## they say that too. In a bubble only this peer sees, or on the notice row when the player cannot
## speak. It reads the sky and the inventory this peer already holds and writes nothing to the run,
## so it is the same on the host, a client and a solo player, and never changes the simulation.
## un-texto-a-la-vez: the warning waits for a talk or another bubble to end, while there is still time, and for whatever
## hunts them to let go (las-letras-en-su-sitio).

## las-manos-suenan: a falling weather took this from what the player wore (HandSounds). Sound only.
signal blown_off(item_id: StringName)

const LINE_S: float = 4.0
## A weather due within this many seconds counts as falling, for a client whose sky lags the host's.
const DUE_S: float = 2.0
## un-texto-a-la-vez: with less than this to go the warning waits for nobody.
const HURRY_S: float = 15.0

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var text: HudText = HudText.load_default()
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## The line said last ("" before the first), for tests.
var last_line: String = ""

# The pending weather already warned about (so one warning is said once), and the items worn at the
# last step that some weather can take, by id, with how many of that id the inventory held then.
var _warned_for: WeatherData = null
var _worn_last: Dictionary[StringName, int] = {}


func _init() -> void:
	name = "WornWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session` as `peer_id`'s player from now on, writing on `row` when that player
## cannot speak.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_warned_for = null
	_worn_last.clear()
	step()


## One frame of reading.
func step() -> void:
	var player: PlayerBody = session.body(local_peer) if is_instance_valid(session) else null
	var sky: WorldSky = session.sky if is_instance_valid(session) else null
	if player == null or sky == null or player.inventory == null:
		_worn_last.clear()
		return
	var locale: String = CoopSession.locale_of(session)
	# Warned: a weather on its way would take something worn.
	var pending: WeatherData = sky.weather.pending if sky.weather.pending_in_s > 0.0 else null
	if pending != null and pending != _warned_for and not (OwnVoice.must_wait(session, local_peer) and sky.weather.pending_in_s > HURRY_S):
		var risky: Array[ItemData] = Equipo.at_risk(player.inventory, pending.id)
		if not risky.is_empty():
			_warned_for = pending
			_say(player, text.line(&"worn_blow_warn", locale) % risky[0].get_display_name(locale).to_lower())
	elif pending == null:
		_warned_for = null
	# Taken: an item worn at the last step is worn no more, one fewer is carried (one taken off in
	# time stays in the bag), and the weather falling takes it. The host can take it in the same frame
	# the weather turns, before this step sees it fall; a client's sky can lag the host's inventory,
	# so a weather due within DUE_S counts as falling too.
	var falling: StringName = sky.weather.current.id if sky.weather.current != null else &""
	var due: StringName = sky.weather.pending.id if sky.weather.pending != null and sky.weather.pending_in_s <= DUE_S else &""
	var now: Dictionary[StringName, int] = {}
	for slot: InventorySlot in player.inventory.slots:
		if slot.worn and not slot.is_empty():
			var item := player.inventory.item_for(slot.item_id)
			if item != null and not item.drops_in_weather_ids.is_empty():
				now[item.id] = player.inventory.count_id(item.id)
	for id: StringName in _worn_last:
		if now.has(id) or player.inventory.count_id(id) >= _worn_last[id]:
			continue
		var item := player.inventory.item_for(id)
		if item != null and (item.drops_in_weather_ids.has(falling) or item.drops_in_weather_ids.has(due)):
			blown_off.emit(id)
			_say(player, text.line(&"worn_blown_off", locale) % item.get_display_name(locale).to_lower())
	_worn_last = now


func _say(player: PlayerBody, line: String) -> void:
	# quien-mira-se-entera: a dead player reads the notices, and can take no hat off.
	if player.meters != null and player.meters.dead:
		return
	last_line = line
	if screen_shown or line.is_empty():
		return
	if ConditionCheck.can_speak(player):
		session.say_in_turn(player, line, LINE_S, true)
	elif is_instance_valid(notice):
		notice.show_line(line, LINE_S, HudNotice.Priority.ALERT)
