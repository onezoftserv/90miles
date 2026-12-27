class_name RaftWork
extends RefCounted
## pa-que-sirve (inventory-hud "What raft work does"): what a mend, a fitting or the tie brings to a raft,
## in the few words of a list row, read from the recipe's own numbers, so a new one is a data file. A
## mend's row says how much of it would be of use on this raft. Reads only; the same with exactly 1
## player, offline.

## The line of each vessel stat a fitting may carry: a share off, a share, a count or plain words.
const STAT_KEYS: Dictionary[ModifierData.Stat, StringName] = {
	ModifierData.Stat.VESSEL_HAZARD_DAMAGE: &"raft_does_hazard",
	ModifierData.Stat.VESSEL_SQUALL_DAMAGE: &"raft_does_squall",
	ModifierData.Stat.VESSEL_LEAK_RATE: &"raft_does_leak",
	ModifierData.Stat.VESSEL_CROSSING_PACE: &"raft_does_pace",
	ModifierData.Stat.VESSEL_LOCKER_SLOTS: &"raft_does_locker",
	ModifierData.Stat.VESSEL_MOTOR_SHARE: &"raft_does_motor",
	ModifierData.Stat.VESSEL_DECK_SHADE: &"raft_does_shade",
	ModifierData.Stat.VESSEL_STOVE: &"raft_does_stove",
}


## What `recipe` brings to `raft` (null: to a raft not known), one line each; none for other recipes.
static func does_lines(recipe: RecipeData, raft: Raft, words: HudText, locale: String) -> PackedStringArray:
	var shown := PackedStringArray()
	if not Raft.is_job_recipe(recipe):
		return shown
	var added: int = roundi(recipe.integrity_delta)
	match recipe.output_kind:
		RecipeData.OutputKind.VESSEL_REPAIR:
			var line: String = words.line(&"raft_does_mend", locale) % added
			var useful: int = roundi(gain(recipe, raft)) if raft != null else added
			if useful < added:
				# cada-loco-con-su-tema: of a raft that needs none, "(no cabe)" would say that it does not fit.
				line = words.useful(line, useful, locale) if useful > 0 else words.line(&"raft_does_whole", locale) % line
			shown.append(line)
		RecipeData.OutputKind.VESSEL_TIE:
			shown.append(words.line(&"raft_does_tie", locale))
		_:
			if added != 0:
				shown.append(words.line(&"raft_does_max", locale) % added)
			for modifier: ModifierData in recipe.vessel_modifiers:
				if modifier != null and STAT_KEYS.has(modifier.stat):
					shown.append(_stat_line(modifier, words, locale))
			if recipe.id == LightTuning.standard().raft_fitting_id:
				shown.append(words.line(&"raft_does_light", locale))
	return shown


## The integrity `raft` would gain, or gains, from `recipe` as it stands.
static func gain(recipe: RecipeData, raft: Raft) -> float:
	if recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR:
		return clampf(raft.max_integrity - raft.integrity, 0.0, recipe.integrity_delta)
	return recipe.integrity_delta if recipe.output_kind == RecipeData.OutputKind.VESSEL_UPGRADE else 0.0


## The notice when `recipe` is done with `gained` integrity: "Listo: Clavazón (Balsa +20)".
static func done_line(recipe: RecipeData, gained: float, words: HudText, locale: String) -> String:
	var made: String = recipe.get_display_name(locale)
	if roundi(gained) > 0:
		made = "%s (%s)" % [made, words.line(&"raft_does_mend", locale) % roundi(gained)]
	return words.line(&"raft_work_done", locale) % made


# The pace is how fast the crossing's clock runs, so the time saved is what is left of one over it.
static func _stat_line(modifier: ModifierData, words: HudText, locale: String) -> String:
	var form: String = words.line(STAT_KEYS[modifier.stat], locale)
	match modifier.stat:
		ModifierData.Stat.VESSEL_HAZARD_DAMAGE, ModifierData.Stat.VESSEL_SQUALL_DAMAGE, ModifierData.Stat.VESSEL_LEAK_RATE:
			return form % roundi((1.0 - modifier.value) * 100.0)
		ModifierData.Stat.VESSEL_CROSSING_PACE:
			return form % roundi((1.0 - 1.0 / maxf(modifier.value, 0.01)) * 100.0)
		ModifierData.Stat.VESSEL_MOTOR_SHARE:
			return form % roundi(modifier.value * 100.0)
		ModifierData.Stat.VESSEL_LOCKER_SLOTS:
			return form % roundi(modifier.value)
	return form
