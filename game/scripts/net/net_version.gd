class_name NetVersion
extends RefCounted
## net-platform "Versions meet before the session": what one copy of the game tells another the
## moment their sockets meet, before any of the session's own messages (SceneMultiplayer's
## authentication step). Two copies play together only when the version, the network messages and
## the content names are the same; anything else would break half way in, with nothing on screen.
##
## The stamp is made of what both sides must agree on by name, never of file bytes, so a copy run
## from the editor and an exported one of the same version agree. A change of numbers alone (a
## crab's health) keeps the stamp: the host's numbers rule. la-jaba-aparte: what is sent of a player outside the
## messages (each value the player's scene synchronizes, in order, and the form of the steps a client packs) is
## in it too.
##
## el-paquete: a build's version ends in its commit count ("0.1.863"), written by tools/build/build.py. A
## copy run from the source has no count ("0.1"), so it meets any build of that number and the stamp decides.
##
## nos-entendemos: a copy already handed out can learn nothing, so the newer of two builds decides for both. Its
## hello names the older releases it was tried with, and each side reads both lists, so both answer the same.

const VERSION_SETTING: String = "application/config/version"
## nos-entendemos: the older releases a build may meet, newest first (a PackedStringArray). tools/build/build.py
## writes them into the one build they were tried with; the source names none, so none is left behind by mistake.
const MEETS_SETTING: String = "application/config/meets"
## Only the game's own scripts: tests, addons and playgrounds are not in an exported copy.
const CODE_ROOTS: PackedStringArray = ["res://scenes/", "res://scripts/"]
const NOT_SHIPPED: String = "res://scenes/dev/"
const PLAYER_SCENE_PATH: String = "res://scenes/player/player.tscn"
## A hello longer than this is not one of ours. Every copy handed out keeps the limit it was made with, so it
## has room for more than today's hello says.
const MAX_HELLO_BYTES: int = 4096
## The most releases a hello names.
const MAX_MEETS: int = 64
const MAX_VERSION_CHARS: int = 16
## How long a socket may stay connected without a hello before it is closed.
const HELLO_TIMEOUT_S: float = 10.0

static var _stamp: String = ""


## This copy's version as the title shows it, without the "v".
static func version() -> String:
	return String(ProjectSettings.get_setting(VERSION_SETTING, ""))


## This copy's stamp, made once (about a tenth of a second the first time).
static func stamp() -> String:
	if _stamp.is_empty():
		_stamp = "\n".join(stamp_lines()).sha256_text().left(16)
	return _stamp


## Everything the stamp is made of, a line each.
static func stamp_lines() -> PackedStringArray:
	var lines: PackedStringArray = messages()
	lines.append_array(content_names())
	lines.append_array(player_state(load(PLAYER_SCENE_PATH) as PackedScene))
	return lines


## The older releases this copy may meet.
static func meets() -> PackedStringArray:
	var named: Variant = ProjectSettings.get_setting(MEETS_SETTING, PackedStringArray())
	return (named as PackedStringArray).slice(0, MAX_MEETS) if named is PackedStringArray else PackedStringArray()


## The hello sent to the other side.
static func hello(own_version: String = version(), own_stamp: String = stamp(), own_meets: PackedStringArray = meets()) -> PackedByteArray:
	return JSON.stringify({"version": own_version, "stamp": own_stamp, "meets": own_meets}).to_utf8_buffer()


## Why the two copies cannot play together, reading the other side's `data`: NONE when they can,
## VERSION_DIFFERS when the numbers differ and neither names the other, BUILD_DIFFERS when only the
## contents do (or the hello cannot be read). A release named is believed: its stamp is not compared.
static func compare(data: PackedByteArray, own_version: String = version(), own_stamp: String = stamp(), own_meets: PackedStringArray = meets()) -> NetFailure.Reason:
	var theirs: Dictionary = _read(data)
	if theirs.is_empty():
		return NetFailure.Reason.BUILD_DIFFERS
	if same_version(theirs["version"], own_version):
		return NetFailure.Reason.NONE if theirs["stamp"] == own_stamp else NetFailure.Reason.BUILD_DIFFERS
	if own_meets.has(theirs["version"]) or (theirs["meets"] as PackedStringArray).has(own_version):
		return NetFailure.Reason.NONE
	return NetFailure.Reason.VERSION_DIFFERS


## Whether two versions may meet: the same one, or one is a copy run from the source, whose number is the
## start of the other's.
static func same_version(one: String, other: String) -> bool:
	return one == other or _is_source_of(one, other) or _is_source_of(other, one)


## The version named in the other side's `data`, short enough to show; "?" when there is none.
static func version_in(data: PackedByteArray) -> String:
	var theirs: Dictionary = _read(data)
	var named: String = String(theirs.get("version", "")).left(MAX_VERSION_CHARS)
	return named if not named.is_empty() else "?"


## One line per network message: its script, its name, how many arguments it takes and its rules.
static func messages() -> PackedStringArray:
	var lines: PackedStringArray = []
	for row: Dictionary in ProjectSettings.get_global_class_list():
		var path: String = row["path"]
		if path.begins_with(NOT_SHIPPED) or not _is_game_code(path):
			continue
		var script := load(path) as Script
		if script == null:
			continue
		var rules: Dictionary = script.get_rpc_config()
		if rules.is_empty():
			continue
		var arguments: Dictionary[String, int] = {}
		for method: Dictionary in script.get_script_method_list():
			arguments[String(method["name"])] = (method["args"] as Array).size()
		for message: Variant in rules:
			var rule: Dictionary = rules[message]
			lines.append("%s %s %d %d %d" % [row["class"], message, arguments.get(String(message), -1),
					int(rule.get("rpc_mode", 0)), int(rule.get("transfer_mode", 0))])
	lines.sort()
	return lines


## One line per content entry (items, creatures, islands...): its type and its name.
static func content_names() -> PackedStringArray:
	var lines: PackedStringArray = []
	var catalog: ContentCatalog = GameState.content if GameState.content != null else ContentCatalog.new()
	for type: StringName in catalog.types():
		for entry_id: StringName in catalog.list_ids(type):
			lines.append("%s/%s" % [type, entry_id])
	lines.sort()
	return lines


## la-jaba-aparte: one line per value of a player the host sends, in the order it goes in, and one for the form
## of a client's steps. Both sides read these by their place, so a value more or less on one side breaks the rest.
static func player_state(player: PackedScene) -> PackedStringArray:
	var lines: PackedStringArray = ["IntentRuns %d %d" % [IntentRuns.HEAD_BYTES, IntentRuns.RUN_BYTES]]
	var scene: SceneState = player.get_state()
	for node: int in scene.get_node_count():
		for property: int in scene.get_node_property_count(node):
			var value: Variant = scene.get_node_property_value(node, property)
			if not value is SceneReplicationConfig:
				continue
			var config: SceneReplicationConfig = value
			for path: NodePath in config.get_properties():
				lines.append("%s %s %s %d" % [scene.get_node_name(node), path, config.property_get_spawn(path),
						config.property_get_replication_mode(path)])
	return lines


# "0.1" is the source of "0.1.863" and of nothing in "0.10".
static func _is_source_of(source: String, build: String) -> bool:
	return source.count(".") == 1 and build.begins_with(source + ".")


static func _is_game_code(path: String) -> bool:
	for root: String in CODE_ROOTS:
		if path.begins_with(root):
			return true
	return false


# {version, stamp, meets}: two texts and the releases named (none in a hello that names none); empty when `data`
# is not a hello.
static func _read(data: PackedByteArray) -> Dictionary:
	if data.is_empty() or data.size() > MAX_HELLO_BYTES:
		return {}
	var parser := JSON.new()
	if parser.parse(data.get_string_from_utf8()) != OK or not parser.data is Dictionary:
		return {}
	var said: Dictionary = parser.data
	if not said.get("version") is String or not said.get("stamp") is String:
		return {}
	var named: PackedStringArray = []
	if said.get("meets") is Array:
		for release: Variant in (said["meets"] as Array).slice(0, MAX_MEETS):
			if release is String and not (release as String).is_empty():
				named.append(release)
	return {"version": said["version"], "stamp": said["stamp"], "meets": named}
