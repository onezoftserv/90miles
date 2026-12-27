class_name KeepsakeData
extends ItemData
## A between-run memory and a real item (cuchillo_abuelo is an unbreakable knife), saved flat in
## game/resources/items/. Always bound to its owner (one slot, lost only on death), so no flag.
## Adds perks, run-event effects and the profile unlock; content sets category and tags KEEPSAKE.
## Sources: ITEMS.md Keepsakes, endings-progression spec.

## una-meta-a-tu-alcance: `try_from_island` past any island: only once a run has landed.
const ONCE_LANDED: int = 7

## Profile event that unlocks the keepsake.
enum UnlockKind {
	NONE,
	FINISH_RUN,
	KILL_CREATURE,
	KILL_CREATURE_WITH_TAG,
	QUEST_COMPLETED,
	CROSSINGS_BY_ROUTE,
	REACH_CHAIN_FAMILY,
	FINISH_WITH_BACKGROUND,
	NPC_REACHES_LAND,
	## los-recuerdos: a run of this install landed (unlock_count landings, LIFETIME).
	LAND,
	## los-recuerdos: the player got up again from being downed or from a solo last stand.
	STOOD_UP,
	## los-recuerdos: the coast guard caught the player.
	CAPTURED,
}

## Whether unlock_count is counted within one run or across the profile.
enum CountScope {
	SINGLE_RUN,
	LIFETIME,
}

@export_group("Perks and Events")
## Perks granted to the holder while perk_conditions hold.
@export var granted_perks: Array[DataEnums.Perk] = []
## Conditions for granted_perks (cassette: radio and a power source).
@export var perk_conditions: Array[ConditionData] = []
## Fired when the holder would go down (medalla: one free revive per run).
@export var holder_downed_effects: Array[EffectData] = []
## Fired on arrival at an island, gated by each effect's conditions.
@export var island_arrival_effects: Array[EffectData] = []
## los-recuerdos: free revives the holder gets each run (the medalla: 1). SurvivalMeters spends them.
@export var free_revives_per_run: int = 0
## los-recuerdos: what it does, one short line for the Recuerdos page, in Spanish.
@export var effect_es: String = ""
## The same in English.
@export var effect_en: String = ""
## la-medalla-avisa: what its card says once its free revive stood the holder up, in Spanish.
@export var spent_es: String = ""
## The same in English.
@export var spent_en: String = ""
## los-recuerdos-hablan: what the notice row says the first time in a run it does its work, for one whose work
## nothing else shows, in Spanish.
@export var acted_es: String = ""
## The same in English.
@export var acted_en: String = ""
## letra-fresca: more ways of the same, Spanish then English of each: in another run whoever carries it reads the
## one they have not. Add at the end.
@export var acted_more: PackedStringArray = PackedStringArray()

@export_group("Unlock")
## Profile event that unlocks it in user://profile.cfg; NONE: unlocked from the start. Seeded runs never unlock.
@export var unlock: UnlockKind = UnlockKind.NONE
## Ids the trigger matches (any): creatures, quest ids, routes, backgrounds or NPCs, by unlock.
@export var unlock_ref_ids: Array[StringName] = []
## For KILL_CREATURE_WITH_TAG.
@export var unlock_creature_tag: DataEnums.CreatureTag = DataEnums.CreatureTag.SHARK
## For REACH_CHAIN_FAMILY.
@export var unlock_chain_family: DataEnums.ChainFamily = DataEnums.ChainFamily.SANDBAR
## How many times the trigger must happen.
@export var unlock_count: int = 1
## Count within one run or across the profile.
@export var unlock_count_scope: CountScope = CountScope.LIFETIME
## For FINISH_* kinds: endings that count; empty means any.
@export var unlock_endings: Array[DataEnums.Ending] = []
## Every player in the session unlocks it.
@export var unlock_for_party: bool = false
## una-meta-a-tu-alcance: how far a player must have got before the run summary names this keepsake as what
## to try next: the furthest island any run of theirs reached (0: at once), or ONCE_LANDED for one that asks
## for a landing first. It opens by its own rule all the same.
@export var try_from_island: int = 0
## algo-que-querer: it comes with a bad moment, by itself: once the player has landed, the game sends nobody after
## it while there is anything else to try.
@export var comes_unasked: bool = false
## Profile-screen unlock hint in Spanish.
@export var unlock_hint_es: String = ""
## Profile-screen unlock hint in English.
@export var unlock_hint_en: String = ""


## What the keepsake does, for its card. la-medalla-avisa: with `revive_spent`, one whose free revive stood
## its holder up this run says so instead.
func effect_text(locale: String, revive_spent: bool = false) -> String:
	if revive_spent and free_revives_per_run > 0 and not spent_es.is_empty():
		return Habla.both(spent_es, spent_en, locale)
	return Habla.both(effect_es, effect_en, locale)


## ItemData's references plus unlock_ref_ids, whose folder depends on unlock. Quest ids are not
## a content folder, so QUEST_COMPLETED adds nothing.
func get_reference_fields() -> Dictionary[StringName, StringName]:
	var refs: Dictionary[StringName, StringName] = {}
	refs.merge(super.get_reference_fields())
	match unlock:
		UnlockKind.KILL_CREATURE:
			refs[&"unlock_ref_ids"] = &"creatures"
		UnlockKind.CROSSINGS_BY_ROUTE:
			refs[&"unlock_ref_ids"] = &"routes"
		UnlockKind.FINISH_WITH_BACKGROUND:
			refs[&"unlock_ref_ids"] = &"backgrounds"
		UnlockKind.NPC_REACHES_LAND:
			refs[&"unlock_ref_ids"] = &"npcs"
	return refs
