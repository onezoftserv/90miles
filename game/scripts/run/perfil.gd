class_name Perfil
extends RefCounted
## The player's profile across runs (la-travesia "Runs talk to each other"): a tiny versioned file,
## `user://perfil.cfg`, that keeps the last libreta line of the last finished run, in both languages,
## so the next run's sandbar can show it. It never holds a name. A missing file reads as an empty
## profile; a broken one reads as the save before it, and with none, or one of a newer version, as an
## empty profile that never writes over it (lo-guardado, SafeConfig). Tests pass their own path, never the real file.

const DEFAULT_PATH: String = "user://perfil.cfg"
const FILE_NAME: String = "perfil.cfg"
const VERSION: int = 1
const META: String = "perfil"
const SECTION: String = "libreta"
## te-conozco: a sanity bound on the lines remembered: the libreta's, and since la-misma-piedra and ese-ya-me-lo-se
## the summary's (the deaths', the ways off and the tips). There are about 330.
const MAX_READ: int = 480
## la-cruz: the cross the last lone balsero left (the island, the cell and the epitaph's id).
const CRUZ_SECTION: String = "cruz"
const NO_CELL: Vector2i = Vector2i(-1, -1)
## el-recomendado: what the player has earned across runs (a landing opens the hard background).
const LOGROS_SECTION: String = "logros"
## el-album: the creature kinds this install's player has ever seen, written down (apuntes) and seen
## killed, kept for good (Don't Starve Together's scrapbook).
const ALBUM_SECTION: String = "album"
## la-experiencia: the world's easing level and the runs that made it.
const EXPERIENCIA_SECTION: String = "experiencia"
## los-recuerdos: the keepsakes opened, the ones chosen for the next run, and lifetime counts.
const RECUERDOS_SECTION: String = "recuerdos"
const COUNTS_SECTION: String = "cuentas"
## la-herencia: skill XP carried to the next run (keys "skill_<DataEnums.Skill value>") and the
## recipes a run taught.
const HERENCIA_SECTION: String = "herencia"
const SKILL_KEY: String = "skill_%d"
## A sanity bound on the recipes kept.
const MAX_TAUGHT: int = 64
## los-puntos: the banked Experiencia points and the boost ranks bought.
const PUNTOS_SECTION: String = "puntos"
## fruta-roja: the plants this install's player has seen identified, kept for good (endings-progression
## "Identified plants are kept").
const PLANTAS_SECTION: String = "plantas"
## A sanity bound on the plants kept (there are nine).
const MAX_PLANTS: int = 32
## la-bitacora: the last runs, newest first: {number, islands, days, landed, end} ("end" is how the
## run ended, as the summary said it; the key is not "cause", which la-cruz keeps out of the file).
const BITACORA_SECTION: String = "bitacora"
## la-bitacora-larga: the Recuerdos page shows the newest few; the rest is kept for later versions (v2's daily
## run and its records), which cannot ask for what was never written.
const MAX_LOG: int = 100
## la-bitacora-larga: what a run's entry also says when it is known (`RecuerdosKeeper.log_details`), whole
## numbers from 0 up and short texts:
##   at: when it ended (seconds since 1970, UTC); version: the game's; oficio: this peer's player's;
##   party: how many players the summary listed; level: the Experiencia level it was played at;
##   seconds: how long it lasted; mile: the furthest from Cuba the party got;
##   seed: the run's number (que-viaje-es: "run" is its name since then).
## la-bitacora-en-tu-idioma: died_of: the id of what ended this peer's player (DeathCause), so the page names
##   it in the language of now; "end" stays the word of then, for a run written before and an id since gone.
const LOG_NUMBERS: Array[String] = ["at", "party", "level", "seconds", "mile", "seed"]
const LOG_TEXTS: Array[String] = ["version", "oficio", "died_of", "raft"]
## aunque-se-caiga, irse-tambien-cuenta: the run may go on without this player, who was counted as it stood (the line
## fell, they left it, or its host left it for later; never a run given up). Should they come back into it and see
## it end, that count takes this one's place.
const LOG_CUT: String = "cut"
## se-acabo-pa-todos: on the entry of a guest whose host called the run off. It is over, and the host's own entry of it
## (another window on this computer) says so better.
const LOG_CALLED_OFF: String = "called_off"
## aunque-se-caiga: on such an entry, what that count has paid beside its islands: the XP it left carried (a
## DataEnums.Skill number to XP), what it added to the counts, the best mile before the run, and
## (irse-tambien-cuenta) the points it banked, fewer than its islands when the bank was full.
const LOG_PAID: String = "paid"
const PAID_XP: String = "xp"
const PAID_COUNTS: String = "counts"
const PAID_BEST: String = "best"
const PAID_POINTS: String = "points"
## A sanity bound on a cause label read from the file.
const MAX_CAUSE: int = 40
## Count keys: crossings finished alive by route ("route_raft"), times stood up, times caught.
const ROUTE_COUNT: String = "route_%s"
const STOOD_UP_COUNT: String = "stood_up"
const CAPTURED_COUNT: String = "captured"
## los-recuerdos-que-faltan: islands reached by chain family (a DataEnums.ChainFamily number), landings
## by the background this install played, and landings by the companion who came ashore.
const FAMILY_COUNT: String = "family_%d"
## lo-visto: the same islands, each variant apart ("isle_<island or chain id>[.<variant id>]", LoVisto).
const ISLE_COUNT: String = "isle_%s"
const LANDED_AS_COUNT: String = "landed_as_%s"
const NPC_LANDED_COUNT: String = "npc_landed_%s"
## cada-llegada-su-cuento: how many times a telling of an ending was read (its dialogue id, and 1 for the first).
const READ_COUNT: String = "read_%s_%d"
## pelos-ganados: the hairs and hats this install has won for Tu pinta.
const PINTA_SECTION: String = "pinta"
## lo-ganado: the endings this install's player has read (Finales, by dialogue id).
const FINALES_SECTION: String = "finales"
## A sanity bound on them.
const MAX_ENDINGS: int = 32
## las-paginas-claras: a sanity bound on the marks of what was won and not looked at yet.
const MAX_UNSEEN: int = 64
## A sanity bound on the looks.
const MAX_LOOKS: int = 64
## A sanity bound on a count key read from the file.
const MAX_COUNT_KEY: int = 48
## tu-parte-del-viaje: this player's part of the last run they were a guest in and did not see end (GuestBook).
const GUEST_SECTION: String = "viaje_ajeno"
## la-balsa-con-nombre: what was bought for the raft, and what is on.
const BALSA_SECTION: String = "balsa"
## guardado-entero: the sections this build writes; any other one in the file is a newer build's and is
## saved back as it was. A new section of the profile goes here too.
const SECTIONS: Array[String] = [META, SECTION, CRUZ_SECTION, LOGROS_SECTION, ALBUM_SECTION, EXPERIENCIA_SECTION, RECUERDOS_SECTION, COUNTS_SECTION, HERENCIA_SECTION, PUNTOS_SECTION, PLANTAS_SECTION, BITACORA_SECTION, PINTA_SECTION, FINALES_SECTION, GUEST_SECTION, BALSA_SECTION]
## dos-ventanas: what the profile keeps, by name (PerfilMerge says how each is put together). A new field of
## the profile goes here too.
const FIELDS: Array[StringName] = [
	&"last_line_es", &"last_line_en", &"read_lines", &"heard_lines", &"cruz_layout", &"cruz_index", &"cruz_cell", &"cruz_line", &"won",
	&"album_seen", &"album_noted", &"album_killed", &"places", &"experiencia_level", &"runs", &"landings", &"best_island",
	&"best_mile",
	&"keepsakes", &"chosen_keepsakes", &"counts", &"carried_xp", &"taught_recipes", &"puntos", &"boost_ranks",
	&"run_log", &"plants", &"looks", &"endings", &"unseen", &"run_key", &"guest_run",
	&"raft_wares", &"raft_name", &"raft_flag", &"goal", &"goal_run",
]

var path: String
## The last line of the last finished run; empty before any run has ended with a line.
var last_line_es: String = ""
var last_line_en: String = ""
## te-conozco: the ids of the libreta lines read in the runs before, the last read at the end.
var read_lines: PackedStringArray = []
## nadie-empieza-de-cero: the ids of the lines people said to this player in the runs before, the last heard at the end
## (at most YaDicho.MAX_LINES).
var heard_lines: PackedStringArray = []
## la-cruz: where the last lone balsero fell, for the next run: the id the island's layout was built
## from, the island's number in the run, the cell (NO_CELL when the sea kept them) and the id of the
## epitaph. No name, no cause and no count. Empty layout: no cross waits.
var cruz_layout: StringName = &""
var cruz_index: int = 0
var cruz_cell: Vector2i = NO_CELL
var cruz_line: StringName = &""
## el-recomendado: a run of this install has landed at least once. Never a count.
var won: bool = false
## el-album: creature ids ever seen, noted and killed, in the order first kept.
var album_seen: PackedStringArray = []
var album_noted: PackedStringArray = []
var album_killed: PackedStringArray = []
## este-lugar: the places told so far, by POI id.
var places: PackedStringArray = []
## la-experiencia: the Experiencia level the next run starts at (0..max), and the runs this install
## counted (every player dead, returned, landed, stayed, cut short or given up), the landings among them and
## the furthest island any of them reached.
var experiencia_level: int = 0
var runs: int = 0
var landings: int = 0
var best_island: int = 0
## hasta-donde-llegaste: the furthest mile from Cuba any run of this install got to.
var best_mile: int = 0
## los-recuerdos: keepsake ids opened on this install, in the order opened; the ones chosen for the
## next run (at most Recuerdos.MAX_CHOSEN, each opened); lifetime counts by key.
var keepsakes: PackedStringArray = []
var chosen_keepsakes: PackedStringArray = []
var counts: Dictionary[String, int] = {}
## la-herencia: skill -> XP the next run starts with; recipe ids a run taught, kept for good.
var carried_xp: Dictionary[int, int] = {}
var taught_recipes: PackedStringArray = []
## los-puntos: points banked, and boost id -> rank bought.
var puntos: int = 0
var boost_ranks: Dictionary[String, int] = {}
## la-bitacora: the last MAX_LOG runs, newest first.
var run_log: Array[Dictionary] = []
## fruta-roja: plant ids identified in any run, in the order first kept.
var plants: PackedStringArray = []
## pelos-ganados: LookPart ids won, in the order won.
var looks: PackedStringArray = []
## lo-ganado: ending dialogue ids read, in the order first read.
var endings: PackedStringArray = []
## las-paginas-claras: keepsake and ending ids won and not looked at yet on the Recuerdos page.
var unseen: PackedStringArray = []
## guardado-entero: the last save could not be written (a full disk): what was won is only in memory.
var unsaved: bool = false
## dos-ventanas: the run being closed (its name, RunKind.run_id), so two copies of the game that played it together count
## it once; 0 before any.
var run_key: int = 0
## tu-parte-del-viaje: see GUEST_SECTION; empty with none.
var guest_run: Dictionary = {}
## la-balsa-con-nombre: what was bought for the raft (RaftShop), in the order bought, and what is on: the name painted
## and the thing that flies ("" for none).
var raft_wares: PackedStringArray = []
var raft_name: String = ""
var raft_flag: String = ""
## algo-que-querer: the id of what is in turn among the things left to win (Recuerdos.turn_goal); "" before any.
var goal: String = ""
## The run (`run_key`) whose end moved it last: two windows, or a guest cut off and back, close one run twice.
var goal_run: int = 0
# The file as it was read, for what this build does not know in it.
var _read_file: ConfigFile = null
# dos-ventanas: this profile as last read or saved (its fields by name), and which save that was. Empty for
# one never read from its file, which saves over what is there.
var _base: Dictionary[StringName, Variant] = {}
var _stamp: String = ""
# Whether the file holds what another copy saved and this object has not taken in; and the run (its seed)
# that another copy was seen closing too.
var _apart: bool = false
var _shared_run: int = 0


func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path


## The profile file that sits beside the settings file at `settings_path`, so a shell given a
## scratch settings path (every test) never touches the real profile. The game's own settings file
## has `perfil.cfg` beside it; any other settings file has its own profile, named after it
## (`x_settings.cfg` -> `x_settings_perfil.cfg`), so two scratch shells never share one (los-recuerdos:
## a profile now carries levels, skills and boosts into the next run).
static func path_beside(settings_path: String) -> String:
	var folder: String = settings_path.get_base_dir()
	if settings_path.get_file() == GameSettings.DEFAULT_PATH.get_file():
		return folder.path_join(FILE_NAME)
	return folder.path_join("%s_%s" % [settings_path.get_file().get_basename(), FILE_NAME])


static func load_from(file_path: String = DEFAULT_PATH) -> Perfil:
	SafeConfig.hold(file_path)
	var made := _load(file_path)
	SafeConfig.let_go(file_path)
	return made


static func _load(file_path: String) -> Perfil:
	var made := Perfil.new(file_path)
	var config := SafeConfig.open(file_path, _is_ours)
	if config == null:
		made._base = made._fields()
		return made
	made._read_file = config
	made._stamp = SafeConfig.stamp(file_path, _is_ours)
	var es: Variant = config.get_value(SECTION, "last_line_es", "")
	var en: Variant = config.get_value(SECTION, "last_line_en", "")
	made.last_line_es = es if es is String else ""
	made.last_line_en = en if en is String else ""
	made.read_lines = _ids(config.get_value(SECTION, "read", PackedStringArray())).slice(-MAX_READ)
	made.heard_lines = _ids(config.get_value(SECTION, "heard", PackedStringArray())).slice(-YaDicho.MAX_LINES)
	var layout: Variant = config.get_value(CRUZ_SECTION, "layout", "")
	var index: Variant = config.get_value(CRUZ_SECTION, "index", 0)
	var cell: Variant = config.get_value(CRUZ_SECTION, "cell", NO_CELL)
	var line: Variant = config.get_value(CRUZ_SECTION, "line", "")
	if layout is String and index is int and cell is Vector2i and line is String and index >= 1:
		made.cruz_layout = StringName(layout)
		made.cruz_index = index
		made.cruz_cell = cell
		made.cruz_line = StringName(line)
	var landed: Variant = config.get_value(LOGROS_SECTION, "won", false)
	made.won = landed is bool and landed
	made.album_seen = _ids(config.get_value(ALBUM_SECTION, "seen", PackedStringArray()))
	made.album_noted = _ids(config.get_value(ALBUM_SECTION, "noted", PackedStringArray()))
	made.album_killed = _ids(config.get_value(ALBUM_SECTION, "killed", PackedStringArray()))
	made.places = _ids(config.get_value(ALBUM_SECTION, "places", PackedStringArray()))
	made.experiencia_level = Experiencia.clamp_level(_count(config.get_value(EXPERIENCIA_SECTION, "level", 0)))
	made.runs = _count(config.get_value(EXPERIENCIA_SECTION, "runs", 0))
	made.landings = mini(_count(config.get_value(EXPERIENCIA_SECTION, "landings", 0)), made.runs)
	made.best_island = _count(config.get_value(EXPERIENCIA_SECTION, "best_island", 0))
	# A profile from before the miles were kept: its furthest island's, or all of them once it landed.
	var known_mile: int = Journey.total_miles() if made.landings > 0 else Journey.mile_at(made.best_island)
	# los-viajes-del-grupo: the last mile is a landing's, also in a profile that kept one from the breakers.
	var last_mile: int = Journey.total_miles() - (0 if made.landings > 0 else 1)
	made.best_mile = clampi(_count(config.get_value(EXPERIENCIA_SECTION, "best_mile", 0)), known_mile, last_mile)
	made.keepsakes = _ids(config.get_value(RECUERDOS_SECTION, "opened", PackedStringArray()))
	made.chosen_keepsakes = _ids(config.get_value(RECUERDOS_SECTION, "chosen", PackedStringArray()))
	made.unseen = _ids(config.get_value(RECUERDOS_SECTION, "unseen", PackedStringArray())).slice(0, MAX_UNSEEN)
	if config.has_section(COUNTS_SECTION):
		for key: String in config.get_section_keys(COUNTS_SECTION):
			if key.length() <= MAX_COUNT_KEY:
				made.counts[key] = _count(config.get_value(COUNTS_SECTION, key, 0))
	for skill: int in Practica.SKILL_COUNT:
		var xp: int = _count(config.get_value(HERENCIA_SECTION, SKILL_KEY % skill, 0))
		if xp > 0:
			made.carried_xp[skill] = xp
	var taught: PackedStringArray = _ids(config.get_value(HERENCIA_SECTION, "recipes", PackedStringArray()))
	made.taught_recipes = taught.slice(0, MAX_TAUGHT)
	made.puntos = _count(config.get_value(PUNTOS_SECTION, "banked", 0))
	if config.has_section(PUNTOS_SECTION):
		for key: String in config.get_section_keys(PUNTOS_SECTION):
			if key != "banked" and key.length() <= MAX_COUNT_KEY:
				var ranks: int = _count(config.get_value(PUNTOS_SECTION, key, 0))
				if ranks > 0:
					made.boost_ranks[key] = ranks
	made.plants = _ids(config.get_value(PLANTAS_SECTION, "known", PackedStringArray())).slice(0, MAX_PLANTS)
	made.looks = _ids(config.get_value(PINTA_SECTION, "won", PackedStringArray())).slice(0, MAX_LOOKS)
	made.endings = _ids(config.get_value(FINALES_SECTION, "seen", PackedStringArray())).slice(0, MAX_ENDINGS)
	var logged: Variant = config.get_value(BITACORA_SECTION, "runs", [])
	if logged is Array:
		for raw: Variant in (logged as Array).slice(0, MAX_LOG):
			var entry: Dictionary = _log_entry(raw)
			if not entry.is_empty():
				made.run_log.append(entry)
	var key_value: Variant = config.get_value(META, "run", 0)
	made.run_key = key_value if key_value is int else 0
	var guest: Variant = config.get_value(GUEST_SECTION, "part", {})
	made.guest_run = guest if guest is Dictionary else {}
	made.raft_wares = _ids(config.get_value(BALSA_SECTION, "bought", PackedStringArray())).slice(0, MAX_LOOKS)
	var painted: Variant = config.get_value(BALSA_SECTION, "name", "")
	made.raft_name = painted if painted is String else ""
	var flown: Variant = config.get_value(BALSA_SECTION, "flag", "")
	made.raft_flag = flown if flown is String else ""
	var next_goal: Variant = config.get_value(RECUERDOS_SECTION, "goal", "")
	made.goal = (next_goal as String).left(MAX_COUNT_KEY) if next_goal is String else ""
	var turned: Variant = config.get_value(RECUERDOS_SECTION, "goal_run", 0)
	made.goal_run = turned if turned is int else 0
	made._base = made._fields()
	return made


# Whether `config` is a profile this build can read.
static func _is_ours(config: ConfigFile) -> bool:
	var version: Variant = config.get_value(META, "version", 0)
	return version is int and version >= 1 and version <= VERSION


# One saved bitácora entry, checked; empty when malformed.
static func _log_entry(raw: Variant) -> Dictionary:
	if not raw is Dictionary:
		return {}
	var d: Dictionary = raw
	for key: String in ["number", "islands", "days"]:
		if not d.get(key) is int or d[key] < 0:
			return {}
	if not d.get("landed") is bool or not d.get("end") is String:
		return {}
	var entry: Dictionary = {"number": d["number"], "islands": d["islands"], "days": d["days"], "landed": d["landed"], "end": (d["end"] as String).left(MAX_CAUSE)}
	# lo-ganado: the ending read, when there was one.
	if d.get("ending") is String:
		entry["ending"] = (d["ending"] as String).left(MAX_COUNT_KEY)
	if d.get("run") is int:
		entry["run"] = d["run"]
	entry.merge(_log_details(d))
	return entry


# la-bitacora-larga: what `d` says of a run beyond its line, checked; anything malformed is left out.
static func _log_details(d: Dictionary) -> Dictionary:
	var kept: Dictionary = {}
	for key: String in LOG_NUMBERS:
		if d.get(key) is int and d[key] >= 0:
			kept[key] = d[key]
	for key: String in LOG_TEXTS:
		if (d.get(key) is String or d.get(key) is StringName) and not String(d[key]).is_empty():
			kept[key] = String(d[key]).left(MAX_COUNT_KEY)
	if d.get(LOG_CUT) is bool and d[LOG_CUT]:
		kept[LOG_CUT] = true
		if d.get(LOG_PAID) is Dictionary:
			kept[LOG_PAID] = _paid(d[LOG_PAID])
	if d.get(LOG_CALLED_OFF) is bool and d[LOG_CALLED_OFF]:
		kept[LOG_CALLED_OFF] = true
	return kept


# aunque-se-caiga: what `d` says a run counted as it stood has paid, checked.
static func _paid(d: Dictionary) -> Dictionary:
	var xp: Dictionary = {}
	if d.get(PAID_XP) is Dictionary:
		for skill: int in Practica.SKILL_COUNT:
			if _count(d[PAID_XP].get(skill, 0)) > 0:
				xp[skill] = d[PAID_XP][skill]
	var added: Dictionary = {}
	if d.get(PAID_COUNTS) is Dictionary:
		for key: Variant in d[PAID_COUNTS]:
			if key is String and key.length() <= MAX_COUNT_KEY and _count(d[PAID_COUNTS][key]) > 0:
				added[key] = d[PAID_COUNTS][key]
	var kept: Dictionary = {PAID_XP: xp, PAID_COUNTS: added, PAID_BEST: _count(d.get(PAID_BEST, 0))}
	if d.get(PAID_POINTS) is int:
		kept[PAID_POINTS] = _count(d[PAID_POINTS])
	return kept


# A saved count, or 0 when the file holds something else or a negative number.
static func _count(value: Variant) -> int:
	return maxi(value, 0) if value is int else 0


# A saved id list, or an empty one when the file holds something else.
static func _ids(value: Variant) -> PackedStringArray:
	if value is PackedStringArray:
		return value
	return PackedStringArray()


func has_line() -> bool:
	return not last_line_es.is_empty()


## Keeps `es` and `en` as the last run's line and saves. An empty line changes nothing: a run that
## wrote no line leaves the one before it.
func keep_line(es: String, en: String) -> bool:
	if es.is_empty():
		return false
	last_line_es = es
	last_line_en = en
	return save()


## te-conozco: keeps `ids` as the libreta lines read last, each once, up to MAX_READ. Does not save.
func keep_read(ids: PackedStringArray) -> void:
	read_lines = last_at_end(read_lines, ids, MAX_READ)


## nadie-empieza-de-cero: keeps `ids` as the lines people said last, each once, up to YaDicho.MAX_LINES. Does not save.
func keep_heard(ids: PackedStringArray) -> void:
	heard_lines = last_at_end(heard_lines, ids, YaDicho.MAX_LINES)


## `list` with `ids` moved or added to its end, each once, and at most `most` of them.
static func last_at_end(list: PackedStringArray, ids: PackedStringArray, most: int) -> PackedStringArray:
	var out: PackedStringArray = list.duplicate()
	for id: String in ids:
		if id.is_empty():
			continue
		var at: int = out.find(id)
		if at >= 0:
			out.remove_at(at)
		out.append(id)
	return out.slice(-most)


## la-cruz: whether a cross waits for the next run.
func has_cruz() -> bool:
	return not cruz_layout.is_empty() and cruz_index >= 1


## la-cruz: keeps the cross of a lone balsero who fell on island number `index` of `layout` at
## `cell` (NO_CELL at sea), with the epitaph `line`, and saves. It replaces the one before.
func keep_cruz(layout: StringName, index: int, cell: Vector2i, line: StringName) -> bool:
	if layout.is_empty() or index < 1:
		return false
	cruz_layout = layout
	cruz_index = index
	cruz_cell = cell
	cruz_line = line
	return save()


## la-cruz: the cross was visited: none waits any more. Saves.
func clear_cruz() -> bool:
	cruz_layout = &""
	cruz_index = 0
	cruz_cell = NO_CELL
	cruz_line = &""
	return save()


## el-recomendado: a run landed: kept for good, and saved. False when it was already kept.
func keep_win() -> bool:
	if won:
		return false
	won = true
	return save()


## Saves the profile. What another copy of the game saved since this one read it stays, with this one's
## changes on top (dos-ventanas, PerfilMerge); this object keeps its own view of a run until `refresh`.
func save() -> bool:
	SafeConfig.hold(path)
	var out: Perfil = self
	if not _base.is_empty() and (_apart or SafeConfig.stamp(path, _is_ours) != _stamp) and SafeConfig.current(path, _is_ours) != null:
		_apart = true
		out = _load(path)
		# aunque-se-caiga: the other copy may have left the run before it ended, and more was saved since.
		if run_key != 0 and ((out.run_key == run_key and not out._stamp.ends_with(_writer())) or (_logged(out.run_log, run_key) and not _logged(_base[&"run_log"], run_key))):
			_shared_run = run_key
		PerfilMerge.merge_into(out, self, _base, run_key != 0 and _shared_run == run_key)
	unsaved = SafeConfig.save(out._to_config(), path, _is_ours, _writer()) != OK
	if not unsaved:
		_stamp = SafeConfig.stamp(path, _is_ours)
		if not _base.is_empty():
			_base = _fields()
	SafeConfig.let_go(path)
	return not unsaved


static func _logged(log: Array, key: int) -> bool:
	return log.any(func(entry: Dictionary) -> bool: return entry.get("run", 0) == key)


## dos-ventanas: takes in what another copy of the game saved since this profile was read. Nothing when
## none did, or while this one has something it has not saved.
func refresh() -> void:
	var now: String = SafeConfig.stamp(path, _is_ours)
	if _base.is_empty() or _base != _fields() or now.is_empty() or (now == _stamp and not _apart):
		return
	var there := load_from(path)
	for field: StringName in FIELDS:
		set(field, there.get(field))
	_read_file = there._read_file
	_stamp = there._stamp
	_apart = false
	_base = _fields()


# Every field a copy of the game may change, by name, as they are now.
func _fields() -> Dictionary[StringName, Variant]:
	var now: Dictionary[StringName, Variant] = {}
	for field: StringName in FIELDS:
		var value: Variant = get(field)
		if value is Array or value is Dictionary:
			value = value.duplicate(true)
		elif value is PackedStringArray:
			value = (value as PackedStringArray).duplicate()
		now[field] = value
	return now


func _writer() -> String:
	return "%d-%d" % [OS.get_process_id(), get_instance_id()]


func _to_config() -> ConfigFile:
	var config := ConfigFile.new()
	config.set_value(META, "version", VERSION)
	if run_key != 0:
		config.set_value(META, "run", run_key)
	config.set_value(SECTION, "last_line_es", last_line_es)
	config.set_value(SECTION, "last_line_en", last_line_en)
	if not read_lines.is_empty():
		config.set_value(SECTION, "read", read_lines)
	if not heard_lines.is_empty():
		config.set_value(SECTION, "heard", heard_lines)
	if has_cruz():
		config.set_value(CRUZ_SECTION, "layout", String(cruz_layout))
		config.set_value(CRUZ_SECTION, "index", cruz_index)
		config.set_value(CRUZ_SECTION, "cell", cruz_cell)
		config.set_value(CRUZ_SECTION, "line", String(cruz_line))
	if won:
		config.set_value(LOGROS_SECTION, "won", true)
	if not album_seen.is_empty():
		config.set_value(ALBUM_SECTION, "seen", album_seen)
	if not album_noted.is_empty():
		config.set_value(ALBUM_SECTION, "noted", album_noted)
	if not album_killed.is_empty():
		config.set_value(ALBUM_SECTION, "killed", album_killed)
	if not places.is_empty():
		config.set_value(ALBUM_SECTION, "places", places)
	if runs > 0 or experiencia_level > 0:
		config.set_value(EXPERIENCIA_SECTION, "level", experiencia_level)
		config.set_value(EXPERIENCIA_SECTION, "runs", runs)
		config.set_value(EXPERIENCIA_SECTION, "landings", landings)
		config.set_value(EXPERIENCIA_SECTION, "best_island", best_island)
		config.set_value(EXPERIENCIA_SECTION, "best_mile", best_mile)
	if not keepsakes.is_empty():
		config.set_value(RECUERDOS_SECTION, "opened", keepsakes)
	if not chosen_keepsakes.is_empty():
		config.set_value(RECUERDOS_SECTION, "chosen", chosen_keepsakes)
	if not unseen.is_empty():
		config.set_value(RECUERDOS_SECTION, "unseen", unseen)
	if not goal.is_empty():
		config.set_value(RECUERDOS_SECTION, "goal", goal)
	if goal_run != 0:
		config.set_value(RECUERDOS_SECTION, "goal_run", goal_run)
	for key: String in counts:
		config.set_value(COUNTS_SECTION, key, counts[key])
	for skill: int in carried_xp:
		if carried_xp[skill] > 0:
			config.set_value(HERENCIA_SECTION, SKILL_KEY % skill, carried_xp[skill])
	if not taught_recipes.is_empty():
		config.set_value(HERENCIA_SECTION, "recipes", taught_recipes)
	if not run_log.is_empty():
		config.set_value(BITACORA_SECTION, "runs", run_log)
	if not plants.is_empty():
		config.set_value(PLANTAS_SECTION, "known", plants)
	if not looks.is_empty():
		config.set_value(PINTA_SECTION, "won", looks)
	if not endings.is_empty():
		config.set_value(FINALES_SECTION, "seen", endings)
	if puntos > 0 or not boost_ranks.is_empty():
		config.set_value(PUNTOS_SECTION, "banked", puntos)
		for key: String in boost_ranks:
			config.set_value(PUNTOS_SECTION, key, boost_ranks[key])
	if not guest_run.is_empty():
		config.set_value(GUEST_SECTION, "part", guest_run)
	if not raft_wares.is_empty():
		config.set_value(BALSA_SECTION, "bought", raft_wares)
		config.set_value(BALSA_SECTION, "name", raft_name)
		config.set_value(BALSA_SECTION, "flag", raft_flag)
	SafeConfig.keep_unknown(_read_file, config, SECTIONS)
	return config


## fruta-roja: adds every id of `ids` not kept yet, up to MAX_PLANTS. Does not save. Returns how
## many were added.
func keep_plants(ids: PackedStringArray) -> int:
	var added: int = 0
	for id: String in ids:
		if plants.size() >= MAX_PLANTS:
			break
		if not id.is_empty() and not plants.has(id):
			plants.append(id)
			added += 1
	return added


## la-herencia: the carried XP as one row, one count per DataEnums.Skill value (Practica.to_net's
## shape, never negative).
func carried_row() -> PackedInt32Array:
	var row := PackedInt32Array()
	row.resize(Practica.SKILL_COUNT)
	for skill: int in carried_xp:
		if skill >= 0 and skill < Practica.SKILL_COUNT:
			row[skill] = carried_xp[skill]
	return row


## los-recuerdos: whether keepsake `id` is opened on this install.
func has_keepsake(id: StringName) -> bool:
	return keepsakes.has(String(id))


## los-recuerdos: the lifetime count under `key` (0 with none).
func count_of(key: String) -> int:
	return counts.get(key, 0)


## los-recuerdos: adds `amount` to the lifetime count under `key`. Does not save.
func add_count(key: String, amount: int = 1) -> void:
	if amount <= 0 or key.is_empty() or key.length() > MAX_COUNT_KEY:
		return
	counts[key] = count_of(key) + amount


## los-recuerdos: the keepsakes chosen for the next run that are still opened, in order.
func chosen() -> Array[StringName]:
	var found: Array[StringName] = []
	for id: String in chosen_keepsakes:
		if has_keepsake(StringName(id)) and not found.has(StringName(id)):
			found.append(StringName(id))
	return found


## los-recuerdos: chooses or puts back keepsake `id` for the next run and saves. A keepsake not
## opened, or a third one, changes nothing. Returns whether it is chosen now.
func toggle_chosen(id: StringName, most: int = 2) -> bool:
	refresh()
	var at: int = chosen_keepsakes.find(String(id))
	if at >= 0:
		chosen_keepsakes.remove_at(at)
		save()
		return false
	if not has_keepsake(id) or chosen().size() >= most:
		return false
	chosen_keepsakes.append(String(id))
	save()
	return true


## la-bitacora: writes the run just counted (`runs` is its number) at the top of the log, keeping
## the last MAX_LOG. `cause` is what ended this peer's player ("" for one who lived). Does not save.
## la-bitacora-larga: `details` holds the rest of what is known of it (LOG_NUMBERS, LOG_TEXTS).
func log_run(islands_reached: int, days: int, landed: bool, cause: String, details: Dictionary = {}) -> void:
	run_log.push_front({"number": runs, "islands": maxi(islands_reached, 0), "days": maxi(days, 0), "landed": landed, "end": cause.left(MAX_CAUSE)})
	if run_key != 0:
		run_log[0]["run"] = run_key
	run_log[0].merge(_log_details(details))
	if run_log.size() > MAX_LOG:
		run_log.resize(MAX_LOG)


## otra-conga: which of this install's runs the one being played, `key` (its name, RunKind.run_id), is, from 1: the number it was logged
## with if it was counted as it stood before and goes on, else the next. One hardly begun and given up counts as none.
func run_number(key: int) -> int:
	for entry: Dictionary in run_log:
		if key != 0 and entry.get("run", 0) == key and entry.get(LOG_CUT, false):
			return entry["number"]
	return runs + 1


## aunque-se-caiga: takes the run being closed (`run_key`) out of the log and the count when it was counted as
## it stood before, the runs after it moving up one, and returns its entry: its islands and its LOG_PAID are paid
## already. Empty when it was not. Does not save.
func recount_cut_run() -> Dictionary:
	for i: int in run_log.size():
		if run_key != 0 and run_log[i].get("run", 0) == run_key and run_log[i].get(LOG_CUT, false):
			var entry: Dictionary = run_log[i]
			run_log.remove_at(i)
			for newer: int in i:
				run_log[newer]["number"] = maxi(run_log[newer]["number"] - 1, 0)
			runs = maxi(runs - 1, 0)
			return entry
	return {}


## en-la-cosa: what run `key`, counted as it stood and not closed since, has added to the counts already.
func counts_paid(key: int) -> Dictionary:
	for entry: Dictionary in run_log:
		if key != 0 and entry.get("run", 0) == key and entry.get(LOG_CUT, false):
			return entry.get(LOG_PAID, {}).get(PAID_COUNTS, {})
	return {}


## aunque-se-caiga: this peer's player is in run `key` again, but not in the body that was counted: what that one
## learned is carried like anything learned before, and this one starts from there.
func forget_counted_body(key: int) -> void:
	for entry: Dictionary in run_log:
		if entry.get("run", 0) == key and entry.has(LOG_PAID) and not entry[LOG_PAID][PAID_XP].is_empty():
			entry[LOG_PAID][PAID_XP] = {}
			save()


## cada-llegada-su-cuento: how many times this install's player has read telling `telling` (0 for the first) of
## ending `id`. An ending read before tellings were counted was read once, in its first.
func times_read(id: String, telling: int = 0) -> int:
	if telling == 0 and endings.has(id) and not _counts_tellings(id):
		return 1
	return count_of(READ_COUNT % [id, telling + 1])


# Whether any telling of ending `id` was counted.
func _counts_tellings(id: String) -> bool:
	return counts.keys().any(func(key: String) -> bool: return key.begins_with("read_%s_" % id))


## lo-ganado: this peer's player read ending `id` in telling `telling`: the newest run in the log is named after
## it, and it is kept for good, with how many times. Saves. Returns whether it is new.
func keep_ending(id: String, telling: int = 0) -> bool:
	if id.is_empty():
		return false
	if not run_log.is_empty():
		run_log[0]["ending"] = id
	# An ending read before tellings were counted: its first, once.
	if endings.has(id) and not _counts_tellings(id):
		add_count(READ_COUNT % [id, 1])
	add_count(READ_COUNT % [id, telling + 1])
	var fresh: bool = not endings.has(id) and endings.size() < MAX_ENDINGS
	if fresh:
		endings.append(id)
		mark_unseen(id)
	save()
	return fresh


## las-paginas-claras: `id` was just won: the Recuerdos page marks it until it is looked at. Does not save.
func mark_unseen(id: String) -> void:
	if not unseen.has(id) and unseen.size() < MAX_UNSEEN:
		unseen.append(id)


## las-paginas-claras: the ids of `shown` won and not looked at yet, which from now on have been. Saves when
## there were any.
func look_at(shown: Array[StringName]) -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in shown:
		var at: int = unseen.find(String(id))
		if at >= 0:
			unseen.remove_at(at)
			found.append(id)
	if not found.is_empty():
		save()
	return found


## la-experiencia: a run of this install ended, `landed` or not, having reached island
## `islands_reached`: it is counted, the level moves (a landing takes levels away, anything else
## adds one) and the profile is saved. Returns the new level. los-que-se-quedan: a run whose party
## `stayed` with the family is counted, but moves no level: it is neither a landing nor a loss.
func keep_run(landed: bool, islands_reached: int, stayed: bool = false) -> int:
	runs += 1
	if landed:
		landings += 1
	best_island = maxi(best_island, islands_reached)
	if not stayed:
		experiencia_level = Experiencia.next_level(experiencia_level, landed)
	save()
	return experiencia_level


## otra-vez-de-este-lado: the landings this install's player lived to see. `landings` also counts the ones
## their party made without them, which the log tells apart.
func landings_seen() -> int:
	return maxi(landings - run_log.filter(func(entry: Dictionary) -> bool: return entry["landed"] and entry["end"] != "").size(), 0)


## tu-mejor-viaje: the seconds of the shortest trip this install's player lived to see land, as the log keeps them; 0
## for none.
func best_trip_s() -> int:
	var best: int = 0
	for entry: Dictionary in run_log:
		var took: int = entry.get("seconds", 0)
		if entry["landed"] and entry["end"] == "" and not entry.get(LOG_CUT, false) and took > 0 and (best == 0 or took < best):
			best = took
	return best


## tu-mejor-viaje: whether anybody picked up on a cay has ever landed with this install's player.
func has_landed_with_people() -> bool:
	return counts.keys().any(func(key: String) -> bool: return key.begins_with(NPC_LANDED_COUNT.trim_suffix("%s")) and counts[key] > 0)


## hasta-donde-llegaste: a run got `mile` miles from Cuba (below 0: not told). Returns the best before it.
## Does not save.
func keep_mile(mile: int) -> int:
	var before: int = best_mile
	best_mile = maxi(best_mile, mini(mile, Journey.total_miles()))
	return before


## el-album: keeps `id` as seen and saves. False when it was already kept (nothing is saved).
func keep_seen(id: StringName) -> bool:
	return _keep(&"album_seen", id)


## el-album: keeps `id` as written down in a run's apuntes, and saves.
func keep_noted(id: StringName) -> bool:
	return _keep(&"album_noted", id)


## el-album: keeps every id of `ids` as killed, and saves once. Returns how many were new.
func keep_killed(ids: Array[StringName]) -> int:
	var fresh: int = 0
	for id: StringName in ids:
		if not id.is_empty() and not album_killed.has(String(id)):
			album_killed.append(String(id))
			fresh += 1
	if fresh > 0:
		save()
	return fresh


## este-lugar: keeps the place `id` as told and saves. False when it was already kept.
func keep_place(id: StringName) -> bool:
	return _keep(&"places", id)


func knows_place(id: StringName) -> bool:
	return places.has(String(id))


func has_seen(id: StringName) -> bool:
	return album_seen.has(String(id))


func has_noted(id: StringName) -> bool:
	return album_noted.has(String(id))


# Packed arrays are values in GDScript: the list is read, grown and written back by name.
func _keep(list_name: StringName, id: StringName) -> bool:
	var list: PackedStringArray = get(list_name)
	if id.is_empty() or list.has(String(id)):
		return false
	list.append(String(id))
	set(list_name, list)
	save()
	return true


## The album page (el-album-page): one row per kind that has a sight line, in catalog order. A row
## is {id, seen, killed, name, line}; a kind never seen keeps its name and line hidden (empty).
func album_listing(locale: String = Habla.locale, catalog: ContentCatalog = null) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	if source == null:
		return rows
	for id: StringName in source.list_ids(&"creatures"):
		var data := source.get_entry(&"creatures", id) as CreatureData
		if data == null or data.sight_line_es.is_empty():
			continue
		var seen: bool = has_seen(id)
		var shown: String = ""
		var line: String = ""
		if seen:
			shown = data.get_display_name(locale)
			line = Habla.both(data.sight_line_es, data.sight_line_en, locale)
		rows.append({"id": id, "seen": seen, "killed": album_killed.has(String(id)), "name": shown, "line": line})
	return rows
