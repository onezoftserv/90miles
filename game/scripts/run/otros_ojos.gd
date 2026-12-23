class_name OtrosOjos
extends RefCounted
## con-otros-ojos (ui-shell "The same news in other words"): the ways this peer's own player has to say what
## they say on every run: the kind of island they reach, the norte, the last tide, a squall, a hurricane. The
## first way stays where it always was (the island's, the sky's or the HUD's own text); the others are in
## `voz_propia.tres`, one state per thing said. The one this install's player never said comes first, in that
## order, and then the one said longest ago; what is said is kept with the lines people told them
## (RecuerdosKeeper, `Perfil.heard_lines`). Each peer picks for its own screen: nothing is sent and the run
## does not change. Works the same with exactly 1 player offline.

const PATH: String = "res://resources/dialogue/voz_propia.tres"
## The id a first way is remembered by; the others have their own.
const FIRST_ID: String = "propia_%s_1"

static var _ways: DeathLines = null


## Every way beyond the first, by the thing said.
static func ways() -> DeathLines:
	if _ways == null:
		_ways = DeathLines.from_dialogue(load(PATH) as DialogueData)
	return _ways


## What this peer's player says about `key` now, in `locale`: `first`, its first way, or another one. It
## counts as said, so ask only when it shows. `her`: whoever says it, when a teammate does.
static func say(session: CoopSession, key: StringName, first: String, locale: String, her: bool = Habla.woman) -> String:
	if first.is_empty() or ways().count(key) == 0:
		return first
	var others: Array[DialogueLineData] = ways().pool(key)
	var ids: Array[StringName] = [StringName(FIRST_ID % key)]
	for line: DialogueLineData in others:
		ids.append(line.id)
	var at: int = next_of(session, ids)
	keep(session, ids[at])
	return first if at == 0 else DeathLines.text(others[at - 1], locale, false, her)


## Which of `ids` this peer's player says next: one never said, else the one said longest ago, looking from
## `from` on (0 with none, or in a run with no profile).
static func next_of(session: CoopSession, ids: Array[StringName], from: int = 0) -> int:
	var keeper: RecuerdosKeeper = RecuerdosKeeper.of(session) if is_instance_valid(session) else null
	var best: int = posmod(from, ids.size()) if not ids.is_empty() else 0
	if keeper == null:
		return best
	for step: int in ids.size():
		var at: int = posmod(from + step, ids.size())
		if keeper.said_place(ids[at]) < keeper.said_place(ids[best]):
			best = at
	return best


## This peer's player said the line `id`.
static func keep(session: CoopSession, id: StringName) -> void:
	var keeper: RecuerdosKeeper = RecuerdosKeeper.of(session) if is_instance_valid(session) else null
	if keeper != null:
		keeper.note_said([id])
