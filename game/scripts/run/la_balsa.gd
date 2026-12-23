class_name LaBalsa
extends RefCounted
## la-balsa-con-nombre (endings-progression "A name for the raft"): what can be painted on the raft and what can
## fly from its pole (raft_wares.tres), and the name that the raft of a run carries. It is for fun: no rule of the
## run reads it. The name is the host's, on every peer: the host marks the run with a flag, which every client and
## joiner hears and a kept run keeps (`call_raft`, `name_in`). A raft built after the first one was lost has a
## number ("La Insumergible II"). What flies is each player's own and goes with their look (Pinta.flag_of).
## Buying is RaftShop's: this script names no profile, because the raft and the session load it.

const WARES_PATH: String = "res://resources/raft_wares.tres"
## One frame per thing that flies, by its ware's `look`, waving in two.
const FLAG_ART_PATH: String = "res://assets/art/structures/raft_flags_frames.tres"
## The longest name on the list, its article and spaces counted: rows and signs are measured for it.
const MAX_NAME: int = 18
## Run flags: the ware the raft is named with, and how many rafts were built when it is not the first.
const NAMED_FLAG: String = "balsa_se_llama_%s"
const BUILT_FLAG: String = "balsa_num_%d"
## The HudText line of a raft built.
const BUILT_LINE: StringName = &"raft_named"
const NUMERALS: PackedStringArray = ["", "", " II", " III", " IV", " V", " VI", " VII", " VIII", " IX", " X"]

static var _wares: RaftWareList = null


static func wares() -> RaftWareList:
	if _wares == null:
		_wares = load(WARES_PATH) as RaftWareList
	return _wares


## The ware `id`, or null.
static func ware(id: StringName) -> RaftWare:
	for entry: RaftWare in wares().all():
		if entry.id == id:
			return entry
	return null


## The name with this id, or null.
static func name_ware(id: StringName) -> RaftWare:
	var found := ware(id)
	return found if found != null and found.is_name() else null


## The thing that flies with this id, or null.
static func flag_ware(id: StringName) -> RaftWare:
	var found := ware(id)
	return found if found != null and not found.is_name() else null


## Host: names the run's raft with ware `id` ("" for none), in place of the name it had.
static func call_raft(record: RunRecord, id: String) -> void:
	for entry: RaftWare in wares().names:
		var flag := StringName(NAMED_FLAG % entry.id)
		if String(entry.id) == id:
			record.set_flag(flag)
		else:
			record.clear_flag(flag)


## Host: the raft of a run gone on with has the name and the number it left with, already in the lobby. `flags` are
## the kept run's.
static func call_as_kept(record: RunRecord, flags: Dictionary) -> void:
	for id: StringName in flags:
		if flags[id] and (is_built_flag(id) or String(id).begins_with(NAMED_FLAG.trim_suffix("%s"))):
			record.set_flag(id)


## Host: the party built a raft: the next number.
static func count_built(record: RunRecord) -> void:
	var before: int = number(record)
	if before >= NUMERALS.size() - 1:
		return
	record.set_flag(StringName(BUILT_FLAG % (before + 1)))
	record.clear_flag(StringName(BUILT_FLAG % before))


static func is_built_flag(id: StringName) -> bool:
	return String(id).begins_with(BUILT_FLAG.trim_suffix("%d"))


## What every HUD says when a raft with a name is built, "" when it has none.
static func built_line(record: RunRecord, locale: String) -> String:
	var called: String = name_in(record)
	var words := HudText.load_default()
	return words.line(BUILT_LINE, locale) % called if not called.is_empty() and words != null else ""


## How many rafts the party has built this run.
static func number(record: RunRecord) -> int:
	for count: int in range(NUMERALS.size() - 1, 0, -1):
		if record.has_flag(StringName(BUILT_FLAG % count)):
			return count
	return 0


## The id of the name the run's raft carries, "" for none.
static func painted_on(record: RunRecord) -> String:
	for entry: RaftWare in wares().names:
		if record.has_flag(StringName(NAMED_FLAG % entry.id)):
			return String(entry.id)
	return ""


## The run's raft by name, with its number when the party has built more than one: "La Insumergible II". `built`
## asks for an earlier raft, one still at sea while those ashore built another; 0 for the last one built. "" when it has no name. The same on every
## peer, offline too.
static func name_in(record: RunRecord, built: int = 0) -> String:
	var entry := name_ware(StringName(painted_on(record))) if record != null else null
	if entry == null:
		return ""
	return entry.name_es + NUMERALS[clampi(built if built > 0 else number(record), 0, NUMERALS.size() - 1)]
