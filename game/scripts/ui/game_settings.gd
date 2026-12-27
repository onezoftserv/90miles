class_name GameSettings
extends RefCounted
## ui-shell "Settings": what each install keeps across launches (player name, fullscreen,
## scale, pixel filter, volume), in one ConfigFile. Nothing here is synced to other players. Values read from the file are checked; anything malformed falls
## back to its default.

## el-mando-entero: F11 switched fullscreen, so an open Ajustes shows it.
signal fullscreen_switched

const DEFAULT_PATH: String = "user://settings.cfg"
const DEFAULT_NAME: String = "Balsero"
const DEFAULT_NAME_HER: String = "Balsera"
const MAX_NAME_LENGTH: int = 16
## Code points a name never keeps: zero-width spaces and joiners, direction marks, bidi
## embeddings and overrides, invisible operators and isolates, and the BOM.
const HIDDEN_RANGES: Array[Vector2i] = [
	Vector2i(0x200B, 0x200F), Vector2i(0x202A, 0x202E), Vector2i(0x2060, 0x206F),
	Vector2i(0xFEFF, 0xFEFF),
]
## cual-es-cual: the accents that come as a piece of their own after the letter, as some computers and phones copy them,
## and by each the letters it goes on and those letters with it, which the fonts have.
const IN_PIECES: Dictionary[String, Array] = {
	"\u0301": ["aeiouAEIOU", "áéíóúÁÉÍÓÚ"], "\u0303": ["naoNAO", "ñãõÑÃÕ"], "\u0308": ["aeiouAEIOU", "äëïöüÄËÏÖÜ"],
	"\u0300": ["aeiouAEIOU", "àèìòùÀÈÌÒÙ"], "\u0302": ["aeiouAEIOU", "âêîôûÂÊÎÔÛ"], "\u030a": ["aA", "åÅ"], "\u0327": ["cC", "çÇ"],
}
## cual-es-cual: the letters that only an accent tells from the plain one, and the plain ones in the same order. The ñ is
## a letter of its own: Ñico is not Nico.
const ACCENTED: String = "áàâäãåéèêëíìîïóòôöõúùûü"
const PLAIN: String = "aaaaaaeeeeiiiiooooouuuu"
## 0 is automatic; 1 to MAX_SCALE is fixed.
const MAX_SCALE: int = 4
## sound-pass "Volume level" (owner Q1 A): steps of 10 %, 80 % on a fresh install.
const MAX_VOLUME: int = 10
const DEFAULT_VOLUME: int = 8
## cada-cosa-a-su-volumen: the volumes under `volume`, by their names here and in the file.
const VOLUME_PARTS: Array[StringName] = [&"music", &"ambience", &"effects", &"voices"]
## cual-es-cual: the section of the file with `crew`, and how many of them are kept.
const CREW: String = "crew"
const MAX_CREW: int = 12
## recetas-de-oficio: the background a fresh install plays (a BackgroundData id), and the longest id
## the file may hold.
const DEFAULT_BACKGROUND: StringName = &"pescador"
const MAX_BACKGROUND_LENGTH: int = 32

var path: String
var player_name: String = DEFAULT_NAME:
	set(value):
		player_name = called(clean_name(value), false)
var fullscreen: bool = false
## como-un-extrano: the file already said window or whole screen, so the first launch chooses nothing.
var fullscreen_stored: bool = false
var ui_scale: int = 0:
	set(value):
		ui_scale = clampi(value, 0, MAX_SCALE)
var pixel_filter: PixelFilter.Mode = PixelFilter.Mode.SHARP
## "Reducir destellos" (damage-feedback): cues, creatures, lightning and lamps without flashes or blinks.
var reduce_flashes: bool = false
## comodidad: how much the camera shakes, the size of the letters, in a run and in the menus, and whether holding the
## key breaks free of a grip as tapping it does.
enum Shake { FULL, SOFT, NONE }
var screen_shake: Shake = Shake.FULL
var text_size: Letra.Size = Letra.Size.NORMAL
var hold_to_break_free: bool = false
## sin-apretar: one press does what holding a key does, and crouch and run turn on and off with one.
var one_press: bool = false
var toggles_pace: bool = false
## el-mando-tiembla: a gamepad in hand shakes with what happens to the player.
var vibration: bool = true
## a-su-paso, on a phone alone: half the pictures a second, for the battery.
var saves_battery: bool = false
## la-zurda, on a phone alone: the stick under the right thumb and the buttons under the left one.
var left_handed: bool = false
## The volume (sound-pass), 0 to MAX_VOLUME, shown as 0 to 100 % in Ajustes; AudioManager plays at
## volume / MAX_VOLUME. Never synced.
var volume: int = DEFAULT_VOLUME:
	set(value):
		volume = clampi(value, 0, MAX_VOLUME)
## cada-cosa-a-su-volumen: the music's, the ambience's, the effects' and the voices' own volume, 0 to MAX_VOLUME, under
## `volume`; whole on a fresh install, so the mix is the game's own.
var music: int = MAX_VOLUME:
	set(value):
		music = clampi(value, 0, MAX_VOLUME)
var ambience: int = MAX_VOLUME:
	set(value):
		ambience = clampi(value, 0, MAX_VOLUME)
var effects: int = MAX_VOLUME:
	set(value):
		effects = clampi(value, 0, MAX_VOLUME)
var voices: int = MAX_VOLUME:
	set(value):
		voices = clampi(value, 0, MAX_VOLUME)
## sonidos-por-escrito "Escribir los sonidos": the run's HUD names what is heard, and from which side.
var written_sounds: bool = false
## con-el-telefono-callao: the box above was touched once. Until then a phone with its sound off decides.
var written_chosen: bool = false
## las-malas-palabras "Sin malas palabras": handwritten lines and found texts show their clean
## variants on this install's screen (Habla.soft). Off on a fresh install: the swearing is intended.
var soft_speech: bool = false
## la-pinta "Tu pinta": the look this install's player picked (Pinta), "" for the slot's own.
var pinta: String = ""
## se-ve-el-cambio: the hair each body had when the player last changed from it in "Tu pinta". Not saved: it
## lasts while the game is open, however often the window is.
var hair_left: Dictionary[StringName, StringName] = {}
## cual-es-cual: the look slot each friend had the last time they played in a game this install hosted, by player id,
## the latest last: their clothes keep their colour from one evening to the next (CoopSession.looks_away).
var crew: Dictionary[String, int] = {}
## el-ingles "Idioma": "es" or "en" (Habla.LOCALES); Spanish on a fresh install.
var language: String = "es"
## recetas-de-oficio: the background this install's player plays (a BackgroundData id), picked on the
## oficio screen. Sent to the host when a run starts; the host checks it names a background.
var background_id: StringName = DEFAULT_BACKGROUND
## las-teclas-tuyas: the keys and the gamepad buttons this install's player chose (action id -> KeyBinds
## code); empty for the game's own.
var keys: Dictionary[StringName, String] = {}
var pads: Dictionary[StringName, String] = {}
## el-mando-a-la-mano: whose names the gamepad's buttons go by: 0 the gamepad's own, else an InputLabels.Pad
## and one.
var pad_names: int = 0:
	set(value):
		pad_names = clampi(value, 0, InputLabels.Pad.size())
## letras-con-el-mando: the address this install tried to join last, "" before the first; it never
## leaves this computer (a phone's own backup takes it along with the rest: telefono-nuevo).
var last_address: String = ""
## toc-toc: what the last invitation said of that host's house (HouseNote), "" for an address alone.
var last_house: String = ""
## la-invitacion: the public address this install's player wrote for friends in other houses, "" before
## the first. It leaves this computer only inside the invitation or the "Toc, toc" they copy.
var public_address: String = ""
## The first-launch name window was shown on this install (run-menu design D7): it never opens
## again, whether a name was given or Esc skipped it. A file without it reads false.
var name_asked: bool = false
## This install's player id and key (PlayerIdentity). Made fresh until the file has them.
var identity: PlayerIdentity = PlayerIdentity.create()
## Whether `identity` came from the file or has been saved (false: made now, not kept yet).
var identity_stored: bool = false
# Who they are for as long as the game is open when the disk will not keep a key, and whether they went to a door so.
var _for_now: PlayerIdentity = PlayerIdentity.create()
var _went_for_now: bool = false
# guardado-entero: the file as it was read, for what this build does not know in it.
var _read_file: ConfigFile = null
# dos-ventanas: this copy's own options as last read or saved, and which save that was.
var _base: ConfigFile = null
var _stamp: String = ""
var _apart: bool = false


func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path


static func load_from(file_path: String = DEFAULT_PATH) -> GameSettings:
	SafeConfig.hold(file_path)
	var settings := _load(file_path)
	SafeConfig.let_go(file_path)
	return settings


static func _load(file_path: String) -> GameSettings:
	var settings := GameSettings.new(file_path)
	var config := SafeConfig.open(file_path, _is_ours)
	if config == null:
		return settings
	settings._read_file = config
	var name_value: Variant = config.get_value("player", "name", DEFAULT_NAME)
	if name_value is String:
		settings.player_name = name_value
	var asked_value: Variant = config.get_value("player", "name_asked", false)
	if asked_value is bool:
		settings.name_asked = asked_value
	var background_value: Variant = config.get_value("player", "background", String(DEFAULT_BACKGROUND))
	if background_value is String and is_background_id(background_value):
		settings.background_id = StringName(background_value)
	settings.identity_stored = settings._take_identity(config)
	var fullscreen_value: Variant = config.get_value("display", "fullscreen", false)
	if fullscreen_value is bool:
		settings.fullscreen = fullscreen_value
		settings.fullscreen_stored = config.has_section_key("display", "fullscreen")
	var scale_value: Variant = config.get_value("display", "ui_scale", 0)
	if scale_value is int and scale_value >= 0 and scale_value <= MAX_SCALE:
		settings.ui_scale = scale_value
	var filter_value: Variant = config.get_value("display", "pixel_filter", PixelFilter.Mode.SHARP)
	if filter_value is int and PixelFilter.Mode.values().has(filter_value):
		settings.pixel_filter = filter_value as PixelFilter.Mode
	var flashes_value: Variant = config.get_value("display", "reduce_flashes", false)
	if flashes_value is bool:
		settings.reduce_flashes = flashes_value
	# Before "Temblor de pantalla" was its own, "Reducir destellos" stopped the shake too: a file without
	# it keeps what that player chose.
	var shake_value: Variant = config.get_value("display", "screen_shake", Shake.NONE if settings.reduce_flashes else Shake.FULL)
	if shake_value is int and Shake.values().has(shake_value):
		settings.screen_shake = shake_value as Shake
	var size_value: Variant = config.get_value("text", "size", Letra.Size.NORMAL)
	if size_value is int and Letra.Size.values().has(size_value):
		settings.text_size = size_value as Letra.Size
	var hold_value: Variant = config.get_value("play", "hold_to_break_free", false)
	if hold_value is bool:
		settings.hold_to_break_free = hold_value
	var press_value: Variant = config.get_value("play", "one_press", false)
	if press_value is bool:
		settings.one_press = press_value
	var pace_value: Variant = config.get_value("play", "toggles_pace", false)
	if pace_value is bool:
		settings.toggles_pace = pace_value
	var vibration_value: Variant = config.get_value("play", "vibration", true)
	if vibration_value is bool:
		settings.vibration = vibration_value
	var battery_value: Variant = config.get_value("play", "saves_battery", false)
	if battery_value is bool:
		settings.saves_battery = battery_value
	var left_value: Variant = config.get_value("play", "left_handed", false)
	if left_value is bool:
		settings.left_handed = left_value
	var language_value: Variant = config.get_value("text", "language", "es")
	if language_value is String and Habla.is_locale(language_value):
		settings.language = language_value
	var pinta_value: Variant = config.get_value("player", "pinta", "")
	if pinta_value is String:
		settings.pinta = Pinta.checked(pinta_value)
	var soft_value: Variant = config.get_value("text", "soft_speech", false)
	if soft_value is bool:
		settings.soft_speech = soft_value
	var volume_value: Variant = config.get_value("audio", "volume", DEFAULT_VOLUME)
	if volume_value is int and volume_value >= 0 and volume_value <= MAX_VOLUME:
		settings.volume = volume_value
	for part: StringName in VOLUME_PARTS:
		var part_value: Variant = config.get_value("audio", part, MAX_VOLUME)
		if part_value is int and part_value >= 0 and part_value <= MAX_VOLUME:
			settings.set(part, part_value)
	var written_value: Variant = config.get_value("audio", "written", false)
	if written_value is bool:
		settings.written_sounds = written_value
	var chosen_value: Variant = config.get_value("audio", "written_chosen", false)
	if chosen_value is bool:
		settings.written_chosen = chosen_value
	var names_value: Variant = config.get_value("play", "pad_names", 0)
	if names_value is int and names_value >= 0 and names_value <= InputLabels.Pad.size():
		settings.pad_names = names_value
	var address_value: Variant = config.get_value("play", "last_address", "")
	if address_value is String and NetPeers.read_address(address_value)["slip"] == NetPeers.Slip.NONE:
		settings.last_address = address_value
	var house_value: Variant = config.get_value("play", "last_house", "")
	if house_value is String and HouseNote.find(house_value) != null:
		settings.last_house = house_value
	var public_value: Variant = config.get_value("play", "public_address", "")
	if public_value is String:
		settings.public_address = public_value
	var crew_kept: Dictionary = _section(config, CREW)
	for id: String in crew_kept:
		if crew_kept[id] is int:
			settings.remember_seat(id, crew_kept[id])
	settings.keys = KeyBinds.checked(_section(config, "keys"), true)
	settings.pads = KeyBinds.checked(_section(config, "pad"), false)
	settings._base = settings._to_config()
	settings._stamp = SafeConfig.stamp(file_path, _is_ours)
	return settings


static func _section(config: ConfigFile, section: String) -> Dictionary:
	var found: Dictionary = {}
	if config.has_section(section):
		for key: String in config.get_section_keys(section):
			found[key] = config.get_value(section, key)
	return found


# lo-guardado: a settings file has something in it (it carries no version).
static func _is_ours(config: ConfigFile) -> bool:
	return not config.get_sections().is_empty()


## Saves the settings. An option another copy of the game changed since, and this one did not, keeps the
## other's value (dos-ventanas).
func save() -> Error:
	SafeConfig.hold(path)
	# Two copies opened at once on a file that had none each made one: the first to save has it.
	if not identity_stored:
		var first := SafeConfig.current(path, _is_ours)
		if first != null:
			_take_identity(first)
	var mine := _to_config()
	var out: ConfigFile = mine
	if _base != null and (_apart or SafeConfig.stamp(path, _is_ours) != _stamp):
		_apart = true
		var theirs := SafeConfig.current(path, _is_ours)
		if theirs != null:
			out = SafeConfig.merged(mine, _base, theirs)
			# Who they are goes whole: a key made here is in nobody's file yet.
			out.set_value("player", "id", identity.id)
			out.set_value("player", "key", identity.key)
	var saved := SafeConfig.save(out, path, _is_ours, "%d-%d" % [OS.get_process_id(), get_instance_id()])
	if saved == OK:
		identity_stored = true
		_base = mine
		_stamp = SafeConfig.stamp(path, _is_ours)
	SafeConfig.let_go(path)
	return saved


## la-firma: who this player says they are at a friend's door. A host keeps what they brought under the key they
## came with, and one the disk would not keep is gone the next time: that evening they come as somebody new, and
## what is theirs waits. They stay that somebody until the game closes, also when the disk is well again: the body
## they left on the sand answers to no other.
func identity_at_a_door() -> PlayerIdentity:
	if not identity_stored and not _went_for_now:
		_went_for_now = save() != OK
	return _for_now if _went_for_now else identity


# Who `config` says this install's player is. False when it does not say it whole. A file from before la-firma has
# the id and no key, and the player is the same one, with a key from now on. One whose key is spoiled is somebody
# new: whoever knew that id by its key would not know it by another.
func _take_identity(config: ConfigFile) -> bool:
	var id: Variant = config.get_value("player", "id", "")
	var key: Variant = config.get_value("player", "key", "")
	var has_key: bool = key is String and PlayerIdentity.is_key(key)
	if not id is String or not PlayerIdentity.is_hex(id, PlayerIdentity.ID_LENGTH) or config.has_section_key("player", "key") and not has_key:
		return false
	identity.id = id
	if has_key:
		identity.key = key
	return has_key


func _to_config() -> ConfigFile:
	var config := ConfigFile.new()
	config.set_value("player", "name", player_name)
	config.set_value("player", "id", identity.id)
	config.set_value("player", "key", identity.key)
	config.set_value("player", "name_asked", name_asked)
	config.set_value("player", "background", String(background_id))
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "ui_scale", ui_scale)
	config.set_value("display", "pixel_filter", pixel_filter)
	config.set_value("display", "reduce_flashes", reduce_flashes)
	config.set_value("display", "screen_shake", screen_shake)
	config.set_value("text", "size", text_size)
	config.set_value("play", "hold_to_break_free", hold_to_break_free)
	config.set_value("play", "one_press", one_press)
	config.set_value("play", "toggles_pace", toggles_pace)
	config.set_value("play", "vibration", vibration)
	config.set_value("play", "saves_battery", saves_battery)
	config.set_value("play", "left_handed", left_handed)
	config.set_value("play", "pad_names", pad_names)
	config.set_value("play", "last_address", last_address)
	config.set_value("play", "last_house", last_house)
	config.set_value("play", "public_address", public_address)
	config.set_value("audio", "volume", volume)
	for part: StringName in VOLUME_PARTS:
		config.set_value("audio", part, get(part))
	config.set_value("audio", "written", written_sounds)
	config.set_value("audio", "written_chosen", written_chosen)
	config.set_value("text", "soft_speech", soft_speech)
	config.set_value("text", "language", language)
	config.set_value("player", "pinta", pinta)
	for action: StringName in keys:
		config.set_value("keys", action, keys[action])
	for action: StringName in pads:
		config.set_value("pad", action, pads[action])
	for id: String in crew:
		config.set_value(CREW, id, crew[id])
	SafeConfig.keep_unknown(_read_file, config, ["keys", "pad", CREW])
	return config


## Whether `raw` is shaped like a content id (lower-case letters, digits and underscores, not empty,
## at most MAX_BACKGROUND_LENGTH); whether it names a background is the host's check.
static func is_background_id(raw: String) -> bool:
	if raw.is_empty() or raw.length() > MAX_BACKGROUND_LENGTH:
		return false
	for i: int in raw.length():
		var code: int = raw.unicode_at(i)
		var lower: bool = code >= 0x61 and code <= 0x7A
		var digit: bool = code >= 0x30 and code <= 0x39
		if not (lower or digit or code == 0x5F):
			return false
	return true


## mijo-y-mija: `raw` as it is shown: the name of whoever gave none, "Balsero" or "Balsero 3", goes with who
## they are (`her`: a woman). A name somebody wrote stays as it is.
static func called(raw: String, her: bool = Habla.woman) -> String:
	var stem: String = raw.left(DEFAULT_NAME.length())
	var rest: String = raw.substr(DEFAULT_NAME.length())
	if (stem != DEFAULT_NAME and stem != DEFAULT_NAME_HER) or not (rest.is_empty() or (rest.begins_with(" ") and rest.substr(1).is_valid_int())):
		return raw
	return (DEFAULT_NAME_HER if her else DEFAULT_NAME) + rest


## cual-es-cual: `id`'s player has look slot `slot` in a game hosted here. The MAX_CREW who played last are kept.
func remember_seat(id: String, slot: int) -> void:
	if id.is_empty() or slot < 0 or slot >= NetPeers.MAX_PLAYERS:
		return
	crew.erase(id)
	crew[id] = slot
	while crew.size() > MAX_CREW:
		crew.erase(crew.keys()[0])


## cual-es-cual: whether `a` and `b` are one name to whoever reads them: "jose" and "José".
static func same_name(a: String, b: String) -> bool:
	return _plain(a) == _plain(b)


static func _plain(text: String) -> String:
	var plain: String = text.to_lower()
	for i: int in ACCENTED.length():
		plain = plain.replace(ACCENTED[i], PLAIN[i])
	return plain


## A name with control, text-direction and invisible characters removed, trimmed and cut to
## MAX_NAME_LENGTH; `fallback` when nothing printable is left.
static func clean_name(raw: String, fallback: String = DEFAULT_NAME) -> String:
	for accent: String in IN_PIECES:
		var under: String = IN_PIECES[accent][0]
		for i: int in under.length():
			raw = raw.replace(under[i] + accent, (IN_PIECES[accent][1] as String)[i])
	var kept := ""
	for i: int in raw.length():
		if is_printable(raw.unicode_at(i)):
			kept += raw[i]
	kept = kept.strip_edges().left(MAX_NAME_LENGTH).strip_edges()
	return fallback if kept.is_empty() else kept


## False for control characters and for marks that change text direction or draw nothing
## (zero-width spaces and joiners, bidi embeddings, overrides and isolates, the BOM): a name
## must not garble its neighbours or pass for someone else's.
static func is_printable(code: int) -> bool:
	if code < 32 or (code >= 127 and code < 160):
		return false
	for hidden: Vector2i in HIDDEN_RANGES:
		if code >= hidden.x and code <= hidden.y:
			return false
	return true
