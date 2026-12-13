class_name Pinta
extends RefCounted
## la-pinta: the look a player picks for themself (body, skin and hair), carried as one short
## string, "body:skin:hair" (e.g. "body_woman:1:hair_3"), so it fits a join request and the
## player spawner's data. Empty means the slot's own look (art-pass "Four slots, four looks"). The
## clothing keeps the slot's colour, so players are still told apart. Drawing only: a pinta never
## changes the simulation.

const SEPARATOR: String = ":"
## The bodies a player may pick, in the order the picker steps through them.
const BODIES: Array[StringName] = [&"body_man", &"body_woman"]
## Names of each body in Ajustes, Spanish (English through en.po).
const BODY_NAMES: PackedStringArray = ["Hombre", "Mujer"]
## Rows of palette/skin_ramps.png: claro, trigueño, moreno.
const SKIN_NAMES: PackedStringArray = ["Claro", "Trigueño", "Moreno"]
## The hairs a player may pick: the pack's eight, numbered in the picker. The companions' heads and
## the olive cap (worn by Yusnavy and Tomás, and read as a soldier's colour) stay theirs.
const HAIRS: Array[StringName] = [&"hair_0", &"hair_1", &"hair_2", &"hair_3", &"hair_4", &"hair_5", &"hair_6", &"hair_7"]
const HAIR_NAME: String = "Peinado %d"
## A pinta is never longer than this (the longest valid one is well under it).
const MAX_LENGTH: int = 40


## `body`, `skin` and `hair` as a pinta string, or "" when any is not on the lists.
static func make(body: StringName, skin: int, hair: StringName) -> String:
	if not BODIES.has(body) or skin < 0 or skin >= SKIN_NAMES.size() or not HAIRS.has(hair):
		return ""
	return "%s%s%d%s%s" % [body, SEPARATOR, skin, SEPARATOR, hair]


## `raw` when it is a valid pinta, else "" (the slot's look). The host checks every pinta it is
## sent with this before it spawns or keeps it.
static func checked(raw: String) -> String:
	if raw.is_empty() or raw.length() > MAX_LENGTH:
		return ""
	var parts: PackedStringArray = raw.split(SEPARATOR)
	if parts.size() != 3 or not parts[1].is_valid_int():
		return ""
	return make(StringName(parts[0]), parts[1].to_int(), StringName(parts[2]))


static func body_of(pinta: String) -> StringName:
	return StringName(pinta.get_slice(SEPARATOR, 0)) if not checked(pinta).is_empty() else &""


static func skin_of(pinta: String) -> int:
	return pinta.get_slice(SEPARATOR, 1).to_int() if not checked(pinta).is_empty() else -1


static func hair_of(pinta: String) -> StringName:
	return StringName(pinta.get_slice(SEPARATOR, 2)) if not checked(pinta).is_empty() else &""


## The pinta that starts from `base` (a slot's look): its body, skin and hair, each moved onto the
## lists when it is not on them.
static func from_look(base: PlayerLookData) -> String:
	if base == null:
		return make(BODIES[0], 0, HAIRS[0])
	var body: StringName = base.body_id if BODIES.has(base.body_id) else BODIES[0]
	var hair: StringName = base.hair_id if HAIRS.has(base.hair_id) else HAIRS[0]
	return make(body, clampi(base.skin_row, 0, SKIN_NAMES.size() - 1), hair)


## `base` with `pinta`'s body, skin and hair (its outfit and item kept), or `base` itself when the
## pinta is empty or not valid. A new resource: the slot looks are never changed.
static func apply(base: PlayerLookData, pinta: String) -> PlayerLookData:
	if checked(pinta).is_empty() or base == null:
		return base
	var look := base.duplicate() as PlayerLookData
	look.id = StringName("pinta_" + pinta.replace(SEPARATOR, "_"))
	look.body_id = body_of(pinta)
	look.skin_row = skin_of(pinta)
	look.hair_id = hair_of(pinta)
	return look


## `pinta` with its body (`part` 0), skin (1) or hair (2) stepped by `step` around its list.
static func stepped(pinta: String, part: int, step: int) -> String:
	if checked(pinta).is_empty():
		return pinta
	var body: int = BODIES.find(body_of(pinta))
	var skin: int = skin_of(pinta)
	var hair: int = HAIRS.find(hair_of(pinta))
	match part:
		0:
			body = posmod(body + step, BODIES.size())
		1:
			skin = posmod(skin + step, SKIN_NAMES.size())
		2:
			hair = posmod(hair + step, HAIRS.size())
	return make(BODIES[body], skin, HAIRS[hair])


## The words the picker shows for `pinta`'s body, skin and hair, in this install's language.
static func words(pinta: String) -> PackedStringArray:
	if checked(pinta).is_empty():
		return PackedStringArray(["", "", ""])
	var hair_word: String = Habla.t(HAIR_NAME) % (HAIRS.find(hair_of(pinta)) + 1)
	return PackedStringArray([Habla.t(BODY_NAMES[BODIES.find(body_of(pinta))]), Habla.t(SKIN_NAMES[skin_of(pinta)]), hair_word])
