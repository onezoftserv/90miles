class_name Pinta
extends RefCounted
## la-pinta: the look a player picks for themself (body, skin and hair), carried as one short
## string, "body:skin:hair" (e.g. "body_woman:1:hair_3"), so it fits a join request and the
## player spawner's data. Empty means the slot's own look (art-pass "Four slots, four looks"). The
## clothing keeps the slot's colour, so players are still told apart, in the body's own cut (`CLOTHES`: a man
## and a woman in the same clothes were two pixels apart, se-ve-el-cambio). Drawing only: a pinta never
## changes the simulation. pelos-ganados: beside the pack's eight hairs there are heads to win
## (`LookPart.is_won`): an install offers the ones its profile holds (`Estrenos`, `Perfil.looks`). The host takes any
## of them from a client, as it takes a keepsake: a profile is its owner's, and a hat changes nothing.
## la-balsa-con-nombre: a fourth part may follow, the thing the player flies on the raft (LaBalsa), so it goes wherever
## the look goes: "body_woman:1:hair_3:flag_jaba", or ":::flag_jaba" for one in the slot's own look.

const SEPARATOR: String = ":"
## The bodies a player may pick, in the order the picker steps through them.
const BODIES: Array[StringName] = [&"body_man", &"body_woman"]
## Names of each body in Ajustes, Spanish (English through en.po).
const BODY_NAMES: PackedStringArray = ["Hombre", "Mujer"]
## se-ve-el-cambio: what a player wears on each body, both cuts in the clothing key ramp.
const CLOTHES: Dictionary[StringName, StringName] = {&"body_man": &"outfit_tee_shorts", &"body_woman": &"outfit_tee_saya"}
## se-ve-el-cambio: the hairs the seats' looks (BodyArt.slot_looks) give each body, each beside the one that
## takes its place on the other body.
const USUAL_HAIRS: Dictionary[StringName, Array] = {&"body_man": [&"hair_0", &"hair_3"], &"body_woman": [&"hair_6", &"hair_2"]}
## Rows of palette/skin_ramps.png: claro, trigueño, moreno.
const SKIN_NAMES: PackedStringArray = ["Clara", "Trigueña", "Morena"]
## The hairs a player may pick: the pack's eight, numbered in the picker. The companions' heads and
## the olive cap (worn by Yusnavy and Tomás, and read as a soldier's colour) stay theirs.
const HAIRS: Array[StringName] = [&"hair_0", &"hair_1", &"hair_2", &"hair_3", &"hair_4", &"hair_5", &"hair_6", &"hair_7"]
const HAIR_NAME: String = "Peinado %d"
## pelos-ganados: the run flag of an item anyone put on this run.
const WORN_FLAG: String = "puesto_%s"
## A pinta is never longer than this (the longest valid one is well under it).
const MAX_LENGTH: int = 72

# The parts to win, by id in the order they are offered; read once.
static var _won_parts: Array[LookPart] = []
# guardar-sin-tirones: the parts not yet looked at for _won_parts, and what reads them (null: not begun, or done).
static var _unread: Array[StringName] = []
static var _reading: ContentCatalog = null
static var _all_read: bool = false


## `body`, `skin` and `hair` as a pinta string, or "" when any is not on the lists.
static func make(body: StringName, skin: int, hair: StringName) -> String:
	if not BODIES.has(body) or skin < 0 or skin >= SKIN_NAMES.size() or not (HAIRS.has(hair) or part_of(hair) != null):
		return ""
	return "%s%s%d%s%s" % [body, SEPARATOR, skin, SEPARATOR, hair]


## pelos-ganados: every head there is to win, in id order.
static func won_parts() -> Array[LookPart]:
	while read_one():
		pass
	return _won_parts


## guardar-sin-tirones: reads one more of the look's parts for `won_parts`, and returns whether any is left. All of
## them at once hold the game for more than half a second, so the title reads one a frame.
static func read_one() -> bool:
	if _all_read:
		return false
	if _reading == null:
		_reading = ContentCatalog.new(LookComposer.DEFAULT_ROOT, {LookComposer.PARTS: LookPart})
		_unread = _reading.list_ids(LookComposer.PARTS)
	if not _unread.is_empty():
		var part := _reading.get_entry(LookComposer.PARTS, _unread.pop_back()) as LookPart
		if part != null and part.is_won():
			_won_parts.append(part)
	if not _unread.is_empty():
		return true
	_won_parts.sort_custom(func(a: LookPart, b: LookPart) -> bool: return String(a.id) < String(b.id))
	_reading = null
	_all_read = true
	return false


## The head to win with this id, or null.
static func part_of(hair: StringName) -> LookPart:
	for part: LookPart in won_parts():
		if part.id == hair:
			return part
	return null


## The run flag that says `item_id` was put on.
static func worn_flag(item_id: StringName) -> StringName:
	return StringName(WORN_FLAG % String(item_id))


## `raw` when it is a valid pinta, else "" (the slot's look). The host checks every pinta it is
## sent with this before it spawns or keeps it.
static func checked(raw: String) -> String:
	return with_flag(look_of(raw), flag_of(raw))


## la-balsa-con-nombre: `raw` without what its player flies: "body:skin:hair" when that much is valid, else ""
## (the slot's look).
static func look_of(raw: String) -> String:
	var parts: PackedStringArray = _parts(raw)
	if parts.size() < 3 or parts.size() > 4 or not parts[1].is_valid_int():
		return ""
	return make(StringName(parts[0]), parts[1].to_int(), StringName(parts[2]))


## la-balsa-con-nombre: the id of the thing `raw`'s player flies on the raft, or "" for none.
static func flag_of(raw: String) -> String:
	var parts: PackedStringArray = _parts(raw)
	return parts[3] if parts.size() == 4 and LaBalsa.flag_ware(StringName(parts[3])) != null else ""


## la-balsa-con-nombre: `pinta` flying `flag` instead of what it flew ("" for nothing).
static func with_flag(pinta: String, flag: String) -> String:
	var look: String = look_of(pinta)
	if LaBalsa.flag_ware(StringName(flag)) == null:
		return look
	return (look if not look.is_empty() else SEPARATOR + SEPARATOR) + SEPARATOR + flag


static func _parts(raw: String) -> PackedStringArray:
	return raw.split(SEPARATOR) if not raw.is_empty() and raw.length() <= MAX_LENGTH else PackedStringArray()


static func body_of(pinta: String) -> StringName:
	return StringName(pinta.get_slice(SEPARATOR, 0)) if not look_of(pinta).is_empty() else &""


## mijo-y-mija: whether `pinta` in look slot `slot` is a woman's; an empty one is the slot's own look.
static func is_woman(pinta: String, slot: int = 0) -> bool:
	var body: StringName = body_of(pinta)
	return (body if not body.is_empty() else BodyArt.standard().look_for_slot(clampi(slot, 0, 3)).body_id) == BODIES[1]


static func skin_of(pinta: String) -> int:
	return pinta.get_slice(SEPARATOR, 1).to_int() if not look_of(pinta).is_empty() else -1


static func hair_of(pinta: String) -> StringName:
	return StringName(pinta.get_slice(SEPARATOR, 2)) if not look_of(pinta).is_empty() else &""


## The pinta that starts from `base` (a slot's look): its body, skin and hair, each moved onto the
## lists when it is not on them.
static func from_look(base: PlayerLookData) -> String:
	if base == null:
		return make(BODIES[0], 0, HAIRS[0])
	var body: StringName = base.body_id if BODIES.has(base.body_id) else BODIES[0]
	var hair: StringName = base.hair_id if HAIRS.has(base.hair_id) else HAIRS[0]
	return make(body, clampi(base.skin_row, 0, SKIN_NAMES.size() - 1), hair)


## `base` with `pinta`'s body, skin and hair, its clothes in that body's cut (any other outfit and the item
## are kept), or `base` itself when the pinta is empty or not valid. A new resource: the slot looks are never
## changed.
static func apply(base: PlayerLookData, pinta: String) -> PlayerLookData:
	if look_of(pinta).is_empty() or base == null:
		return base
	var look := base.duplicate() as PlayerLookData
	look.id = StringName("pinta_" + look_of(pinta).replace(SEPARATOR, "_"))
	look.body_id = body_of(pinta)
	look.skin_row = skin_of(pinta)
	look.hair_id = hair_of(pinta)
	if CLOTHES.values().has(base.outfit_id):
		look.outfit_id = CLOTHES[look.body_id]
	return look


## `pinta` with its body (`part` 0), skin (1) or hair (2) stepped by `step` around its list; the hairs
## are `hairs` (what this install is `offered`). A hair not on it steps as the first one does.
static func stepped(pinta: String, part: int, step: int, hairs: Array[StringName] = HAIRS) -> String:
	if look_of(pinta).is_empty():
		return pinta
	var body: int = BODIES.find(body_of(pinta))
	var skin: int = skin_of(pinta)
	var hair_id: StringName = hair_of(pinta)
	match part:
		0:
			body = posmod(body + step, BODIES.size())
		1:
			skin = posmod(skin + step, SKIN_NAMES.size())
		2:
			hair_id = hairs[posmod(maxi(hairs.find(hair_id), 0) + step, hairs.size())]
	return make(BODIES[body], skin, hair_id)


## se-ve-el-cambio: the hair that comes with changing from body `from` to body `to` in `hair`: a usual one of
## the first gives way to the second's, any other was picked and stays.
static func hair_on(to: StringName, from: StringName, hair: StringName) -> StringName:
	var usual: int = (USUAL_HAIRS.get(from, []) as Array).find(hair)
	return USUAL_HAIRS[to][usual] if usual >= 0 and USUAL_HAIRS.has(to) else hair


## The words the picker shows for `pinta`'s body, skin and hair, in this install's language.
static func words(pinta: String) -> PackedStringArray:
	if look_of(pinta).is_empty():
		return PackedStringArray(["", "", ""])
	var own := part_of(hair_of(pinta))
	var hair_word: String = Habla.field(own, "name") if own != null else Habla.t(HAIR_NAME) % (HAIRS.find(hair_of(pinta)) + 1)
	return PackedStringArray([Habla.t(BODY_NAMES[BODIES.find(body_of(pinta))]), Habla.t(SKIN_NAMES[skin_of(pinta)]), hair_word])
