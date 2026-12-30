class_name RunTrail
extends Node
## contar-un-fallo: what the game's log keeps so that a fault can be told and found again: the version and
## the computer as the game opens, each screen, island and crossing, how the run stands once a minute, and
## a last line as it closes. A log without that last line is of a game that died (FaultReport).
## It prints, and Godot writes what is printed (`user://logs/godot.log`, the last five sessions, each line
## on the disk at once: `application/run/flush_stdout_on_print`). Never a player's name nor an address.
## A child of the GameShell. In plain English, like the rest of the log.
## un-fallo-en-el-telefono: a phone may end a program that is out of sight, and tells it nothing: the last line is
## written as it goes out of sight, and another opens the trail again when it comes back.

## Every line of the trail begins so.
const MARK: String = "[90] "
const OPENED: String = "opened"
const AGAIN: String = OPENED + " again"
const CLOSED: String = "closed"
const STANDS: String = "run: "
const EVERY_S: float = 60.0

## Off in a shell that a test, a bot or a recording holds: only the game itself leaves a trail.
static var enabled: bool = false
static var _live: RunTrail = null

var shell: GameShell = null
## Writes one line. Tests replace it.
var write: Callable = func(line: String) -> void: print(line)
# What the last line was written for: a change in any of it writes another.
var _seen: Array = []
var _left_s: float = EVERY_S
var _on: bool = false
var _told: bool = false


static func attach(to: GameShell) -> RunTrail:
	var trail := RunTrail.new()
	trail.name = "Trail"
	trail.shell = to
	# A solo run stops behind its menu; the trail goes on.
	trail.process_mode = Node.PROCESS_MODE_ALWAYS
	to.add_child(trail)
	return trail


## Writes how the run stands now and what has happened in it, for a report about to be read.
static func note_now() -> void:
	if is_instance_valid(_live):
		_live._say(_live.standing())
		_live._say(_live.happened())


## ultima-vuelta: the picture was fitted again, to a window of `real` px.
static func say_refitted(fitted: Vector2i, real: Vector2i) -> void:
	if is_instance_valid(_live):
		_live._say("picture fitted to %dx%d, window %dx%d: fitted again" % [fitted.x, fitted.y, real.x, real.y])


## The names in the party, for FaultReport to take out of whatever anyone else wrote.
static func party_names() -> PackedStringArray:
	var names := PackedStringArray()
	if is_instance_valid(_live) and is_instance_valid(_live.shell.session):
		names.append_array(PackedStringArray(_live.shell.session.roster.values()))
	return names


## The computer, in one line: what a fault may depend on and nothing that tells whose it is. Not the graphics
## driver: asking Windows for it can take seconds, and Godot's own first lines name it.
static func machine() -> String:
	var window: Vector2i = DisplayServer.window_get_size() if DisplayServer.get_name() != "headless" else Vector2i.ZERO
	var system: String = "%s %s" % [OS.get_distribution_name(), OS.get_version()]
	if TouchNames.on:
		system += ", " + OS.get_model_name()
	return "%s, %d cores, %s, %s, window %dx%d, %d gamepads" % [system, OS.get_processor_count(),
			RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_driver_name(), window.x, window.y, Input.get_connected_joypads().size()]


## Whether the session before this one died, asked once: the title tells it once.
func tells_of_a_crash() -> bool:
	if not _on or _told:
		return false
	_told = true
	return FaultReport.crashed(FaultReport.log_before())


func _enter_tree() -> void:
	_on = enabled or get_tree().current_scene == shell
	if not _on:
		return
	_live = self
	_say("%s %s series %d %s" % [OPENED, ProjectSettings.get_setting("application/config/version", ""), Serie.NUMBER, Time.get_datetime_string_from_system(true)])
	_say("computer: " + machine())


func _exit_tree() -> void:
	if _on:
		_say(CLOSED)
	if _live == self:
		_live = null


# Only a phone tells a program these two.
func _notification(what: int) -> void:
	if _on and what == NOTIFICATION_APPLICATION_PAUSED:
		_say(standing())
		_say(CLOSED)
	elif _on and what == NOTIFICATION_APPLICATION_RESUMED:
		_say(AGAIN)


func _process(delta: float) -> void:
	if not _on:
		return
	_left_s -= delta
	var now: Array = _changes()
	if now == _seen and (_left_s > 0.0 or not _runs()):
		return
	_left_s = EVERY_S
	if _seen.is_empty() or now[0] != _seen[0]:
		_say("screen %s, language %s" % [GameShell.Flow.keys()[shell.flow], Habla.locale])
	_seen = now
	_say(standing())


# A new screen, island or crossing, and the player caught, down or dead.
func _changes() -> Array:
	if not _runs():
		return [shell.flow]
	var body := _body()
	return [shell.flow, shell.travel.journey_index(), _island(), shell.crossings.size(),
			body != null and body.captive, body != null and body.meters.downed, body != null and body.meters.dead]


func _runs() -> bool:
	return is_instance_valid(shell.session) and is_instance_valid(shell.travel)


func _body() -> PlayerBody:
	return shell.session.body(shell.session.multiplayer.get_unique_id())


## How the run stands, in one line; "" with none. The seed, the island and its number open the same island
## again; the rest is where and how the player was.
func standing() -> String:
	if not _runs():
		return ""
	var session: CoopSession = shell.session
	var clock: DayClock = session.sky.clock
	var parts := PackedStringArray([
		STANDS + _party(), "seed %d" % shell.travel.run_seed(), "island %d %s" % [shell.travel.journey_index(), _island()],
		"day %d %02d:%02d %s" % [clock.day, clock.hour(), clock.minute(), session.sky.weather.current.id],
	])
	# que-viaje-es: whoever reads this would otherwise look for that island at their own level, with their own bag.
	if RunKind.of(session) != RunKind.Kind.NORMAL:
		var kind: int = RunKind.of(session)
		parts.append("kind %s date %d" % [RunKind.Kind.keys()[kind] if kind >= 0 and kind < RunKind.Kind.size() else str(kind), RunKind.date(session)])
	for crossing: Node in shell.crossings:
		if is_instance_valid(crossing):
			parts.append("at sea on %s, %d %%" % [(crossing as Crossing).route.id, roundi((crossing as Crossing).progress() * 100.0)])
	var body := _body()
	if body != null:
		parts.append(_player(body))
	parts.append("%d min played" % (maxf(shell._run_age(), 0.0) / 60.0))
	parts.append("%d fps" % Engine.get_frames_per_second())
	return ", ".join(parts)


## The run's flags and where its party has been, in one line; "" with no run.
func happened() -> String:
	if not _runs():
		return ""
	var been := PackedStringArray()
	for entry: IslandHistory.Entry in shell.travel.history.entries:
		been.append(String(entry.layout_id))
	return "so far: islands %s; flags %s" % [" ".join(been), " ".join(PackedStringArray(shell.session.run_record.flags.keys()))]


func _party() -> String:
	if shell.session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return "solo"
	return "%s of %d" % ["host" if shell.session.multiplayer.is_server() else "guest", shell.session.peer_ids().size()]


# The island by its id, its chain and its variant: "reef_4 (REEF, dark)".
func _island() -> String:
	if not is_instance_valid(shell.island) or shell.island.layout == null:
		return "none"
	var layout: IslandLayoutData = shell.island.layout
	var variant := String(ChainVariants.variant_id(layout))
	return "%s (%s%s)" % [layout.id, DataEnums.ChainFamily.keys()[layout.chain_family], "" if variant.is_empty() else ", " + variant]


func _player(body: PlayerBody) -> String:
	var meters: SurvivalMeters = body.meters
	var bag := PackedStringArray()
	for slot: InventorySlot in body.inventory.slots:
		if slot.count > 0:
			bag.append("%s %d" % [slot.item_id, slot.count])
	var how := PackedStringArray()
	for word: String in ["captive", "left_island"]:
		if body.get(word):
			how.append(word)
	for word: String in ["downed", "dead", "last_stand"]:
		if meters.get(word):
			how.append(word)
	var tile: Vector2i = Vector2i(body.global_position / PlayerBody.TILE_SIZE)
	return "tile %d,%d, health %d water %d food %d energy %d morale %d, %s%s" % [tile.x, tile.y, meters.health, meters.thirst, meters.hunger, meters.energy, meters.morale,
			"empty bag" if bag.is_empty() else "bag: " + " ".join(bag), "" if how.is_empty() else ", " + " ".join(how)]


func _say(line: String) -> void:
	if not line.is_empty():
		write.call(MARK + line)
