class_name Herencia
extends RefCounted
## la-herencia (endings-progression "Experiencia carry-over"): what a player learned in a run that the
## next run keeps, in this install's profile.
## - Skills (la-practica): a lost run keeps half of the XP it earned per skill (rounded down), a
##   landing all of it, added to what was carried before; carried XP never lifts a skill past level
##   2 (experiencia_tuning.tres `carry_cap_level`; 3 before la-medida), only a run's own practice does.
## - Recipes a run taught (an NPC's favour, a found text): kept for good, known from the next run's
##   start. A loan (el-manual) is not kept, and neither is a recipe of a background (oficio-cierto:
##   Ramón's salting, the caulking page): what an oficio makes stays that oficio's, so a run teaches
##   it for that run only. A profile kept before still lists them; `apply` passes them over.
## The owning peer reads its own player's copy at the run's end (`keep`) and sends the profile's
## carry when its player appears (with the keepsakes, `CoopSession.ask_carried`); the host clamps it
## (`apply`). A client's profile is its own: the host cannot check it, only bound it. The same with
## exactly one player offline.


## Host: puts a profile's carry on `body`: the skill row through Practica.carry, then each recipe id
## that may carry through Oficio.learn (which drops an id that is no recipe or one already known).
static func apply(body: PlayerBody, row: PackedInt32Array, recipes: PackedStringArray) -> void:
	var oficio := Oficio.of(body)
	if oficio == null:
		return
	if oficio.practica != null:
		oficio.practica.carry(row, Experiencia.tuning().carry_cap_level)
	for id: String in recipes.slice(0, Perfil.MAX_TAUGHT):
		if id.length() <= GameSettings.MAX_BACKGROUND_LENGTH and carries(StringName(id)):
			oficio.learn(StringName(id))


## oficio-cierto: whether a taught recipe `id` carries to the next run: a recipe file that names no
## background. An id that is no recipe carries nothing.
static func carries(id: StringName) -> bool:
	if GameState.content == null:
		return false
	var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
	return recipe != null and not recipe.is_oficio()


## The run is over for this peer: `body`'s skills and taught recipes go to `perfil` (half the XP
## earned after a loss, all after a landing). Does not save. Returns, per skill whose carried level
## this run raised, {skill, level} with the level the next run starts at, in the tuning's order
## (el-premio-en-la-mano: a level carried before is no news; `carried_levels` has them all).
## aunque-se-caiga: `paid` is the XP by skill this same run left carried when it was counted as it stood: the
## run is weighed again whole, without it, and takes nothing away.
static func keep(perfil: Perfil, body: PlayerBody, landed: bool, paid: Dictionary = {}) -> Array[Dictionary]:
	var kept: Array[Dictionary] = []
	var oficio := Oficio.of(body)
	if perfil == null or oficio == null or oficio.practica == null or oficio.practica.tuning == null:
		return kept
	var practica: Practica = oficio.practica
	var tuning: ExperienciaTuning = Experiencia.tuning()
	var share: float = tuning.carry_share_win if landed else tuning.carry_share_loss
	for skill: DataEnums.Skill in practica.tuning.skills:
		var had: int = perfil.carried_xp.get(int(skill), 0)
		var before: int = maxi(had - paid.get(int(skill), 0), 0)
		var earned: int = maxi(practica.xp(skill) - practica.start_xp(skill, before, tuning.carry_cap_level), 0)
		var after: int = maxi(mini(before + int(floor(earned * share)), practica.tuning.xp_for(tuning.carry_cap_level)), had)
		if after > 0:
			perfil.carried_xp[int(skill)] = after
		var level: int = practica.tuning.level_for(after, tuning.carry_cap_level)
		if level > practica.tuning.level_for(before, tuning.carry_cap_level):
			kept.append({"skill": skill, "level": level})
	for id: String in oficio.learned_ids():
		if carries(StringName(id)) and not perfil.taught_recipes.has(id) and perfil.taught_recipes.size() < Perfil.MAX_TAUGHT:
			perfil.taught_recipes.append(id)
	return kept


## aunque-se-caiga: the XP by skill a run counted as it stood has left carried: what it added to `before` to make
## `after`, and what it had left the time before (`paid`).
static func paid_by(before: Dictionary, after: Dictionary, paid: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for skill: int in after:
		var left: int = after[skill] - before.get(skill, 0) + paid.get(skill, 0)
		if left > 0:
			out[skill] = left
	return out


## The summary's line for `kept` (Herencia.keep's rows) in Spanish: "Pes 1 · Con 2"; "" for none.
static func kept_line(kept: Array[Dictionary]) -> String:
	var tuning := PracticaTuning.standard()
	if tuning == null:
		return ""
	var parts := PackedStringArray()
	for row: Dictionary in kept:
		parts.append(tuning.row_entry % [tuning.short_name(row["skill"], Habla.locale), row["level"]])
	return tuning.row_separator.join(parts)


## el-premio-en-la-mano: `raised` (Herencia.keep's rows) in whole words: "Pesca 1, Construcción 2"; "" for
## none.
static func raised_line(raised: Array[Dictionary]) -> String:
	var tuning := PracticaTuning.standard()
	if tuning == null:
		return ""
	var parts := PackedStringArray()
	for row: Dictionary in raised:
		parts.append(tuning.row_entry % [tuning.skill_name(row["skill"], Habla.locale), row["level"]])
	return ", ".join(parts)


## The rows `perfil` carries now ({skill, level}, levels above 0), in the tuning's order.
static func carried_levels(perfil: Perfil) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var tuning := PracticaTuning.standard()
	if perfil == null or tuning == null:
		return rows
	var cap: int = Experiencia.tuning().carry_cap_level
	for skill: DataEnums.Skill in tuning.skills:
		var level: int = tuning.level_for(perfil.carried_xp.get(int(skill), 0), cap)
		if level > 0:
			rows.append({"skill": skill, "level": level})
	return rows
