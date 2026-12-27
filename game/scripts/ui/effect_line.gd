class_name EffectLine
extends RefCounted
## inventory-hud "Effect line" (damage-feedback design D11): what a use does, said before it is used,
## built from that use's own effects by the rules the host applies, so the text never drifts from
## them: "Sed +15 · Hambre +5 · Energía +10" (a hunger gain at once is a meal), "Sed +15 (cabían 6)"
## when only part fits (Brogue's food check), "Salud -50 en 60 s", "Cura quemadura y sangrado",
## "Levanta", "Hace ruido", "Navegación +2" (la-leccion). It knows exactly the kinds EffectApplier
## interprets (HANDLED, kept equal by a test);
## flags, keepsakes opened by a favour, a route granted by one (las-nasas), the ways out one shows (la-gente-del-cayo) and the capture scene's kinds
## (taking fire sources, the two travels: no item uses them) say nothing, and kinds the host skips are left out. Words come from hud_text.tres.

## The room of one row of the notice (HudNotice.TEXT_PX, held equal by a test).
const MAX_PX: float = 392.0
const SEPARATOR: String = " · "
const SURVIVAL: SurvivalTuning = preload("res://resources/survival_tuning.tres")
## Comma between all but the last two cured statuses.
const LIST_COMMA: String = ", "
const HANDLED: Array[EffectData.Kind] = [
	EffectData.Kind.METER_ADD, EffectData.Kind.CURE_STATUS, EffectData.Kind.REVIVE,
	EffectData.Kind.GIVE_ITEM, EffectData.Kind.TAKE_ITEM, EffectData.Kind.START_ROUTE,
	EffectData.Kind.SET_FLAG, EffectData.Kind.CLEAR_FLAG, EffectData.Kind.NOISE, EffectData.Kind.SMOKE,
	EffectData.Kind.TAKE_ITEMS_WITH_CAPABILITY, EffectData.Kind.TRAVEL_NEXT_ISLAND,
	EffectData.Kind.TRAVEL_PREVIOUS_ISLAND, EffectData.Kind.APPLY_STATUS, EffectData.Kind.TEACH_RECIPE,
	EffectData.Kind.DECOY, EffectData.Kind.IDENTIFY_ITEM, EffectData.Kind.UNLOCK_KEEPSAKE,
	EffectData.Kind.GRANT_ROUTE, EffectData.Kind.ADD_SKILL_LEVEL,
	EffectData.Kind.DRAIN_MULTIPLIER, EffectData.Kind.REVEAL_ROUTES,
]


## The line for `action` by `actor` on `target` (null: on themself), or "" with no action.
static func text(action: ItemUseData, actor: PlayerBody, target: PlayerBody, words: HudText, locale: String = Habla.locale) -> String:
	var line: String = SEPARATOR.join(parts(action, actor, target, words, locale))
	if HudStyle.text_px(line) > MAX_PX:
		line = SEPARATOR.join(parts(action, actor, target, words, locale, false, true))
	if HudStyle.text_px(line) > MAX_PX:
		line = SEPARATOR.join(parts(action, actor, target, words, locale, false, true, false))
	return cut(line)


## item-card: the line's parts, one per thing the use does, uncut ("Sed +15", "Calor -20"); empty
## with no action. The item card wraps them over its own rows. `plain` leaves out how much of a
## gain would land now ("(cabían 6)"): the card says what the item is worth, whoever holds it.
## `brief` (detalles-de-la-fauna: a line too long for the notice row) names one cured status, the
## first the taker has or else the first of all, and "y más" for the rest; and it says the harm first
## (el-ingles-al-dia), and what the use takes from you (lo-que-dice-la-tarjeta), so what a raw or a
## rotten fish does to you is never the part the row cuts. lo-que-cuesta: `how_bad` says what a harm takes
## ("veneno (Salud -20 en 30 s)"), and the card how often it comes; a row with no room for it leaves it out.
static func parts(action: ItemUseData, actor: PlayerBody, target: PlayerBody, words: HudText, locale: String = Habla.locale, plain: bool = false, brief: bool = false, how_bad: bool = true) -> PackedStringArray:
	if action == null:
		return PackedStringArray()
	var gains: Array[Vector2] = UseOutcome.useful_gains(action, actor, target)
	var parts := PackedStringArray()
	var cures: Array[DataEnums.Status] = []
	var cure_at: int = -1
	var harms := PackedStringArray()
	# lo-que-cuesta: the harms told, so a second way to the same one is not told again.
	var harm_told: Dictionary[String, bool] = {}
	var losses := PackedStringArray()
	# la-botija: the part of each meter's gain at once, and its (amount, useful) so far.
	var gain_at: Dictionary[int, int] = {}
	var gain_sum: Dictionary[int, Vector2] = {}
	for index: int in action.effects.size():
		var effect: EffectData = action.effects[index]
		# lo-que-dice-la-tarjeta: a gain that comes once a day is not promised again that day.
		if not HANDLED.has(effect.kind) or not EffectApplier.still_to_be_had(effect, actor, target):
			continue
		match effect.kind:
			EffectData.Kind.METER_ADD:
				var gain: Vector2 = gains[index] if index < gains.size() else Vector2.ZERO
				var shown: float = effect.amount if plain else gain.x
				# la-botija: a gain for the players nearby that lands only under a condition (the
				# Músico's +5) is said only while it holds now, read as the host reads it; gains of one
				# meter at once are said together ("Ánimo +10"). A meal keeps its own energy part.
				if actor != null and EffectApplier.reaches_players_nearby(effect) and not effect.conditions.is_empty() \
						and not EffectApplier.holds_for(effect, actor, EffectApplier.players_nearby(actor, effect.radius_tiles)):
					continue
				# lo-que-dice-la-tarjeta: one outcome of a roll is a chance, gains too, a meal with its energy
				# ("A veces Hambre +10 y Energía +10"), and is never added up with what is sure.
				var rolled: bool = effect.roll_group > 0 and effect.chance < 1.0
				var at_once: bool = UseOutcome.tried(effect) and effect.meter != DataEnums.Meter.HUNGER and not rolled
				if at_once and gain_at.has(effect.meter):
					var sum: Vector2 = gain_sum[effect.meter] + Vector2(effect.amount, shown)
					gain_sum[effect.meter] = sum
					parts[gain_at[effect.meter]] = _change(effect.meter, sum.x, sum.y, words, locale)
					continue
				if at_once:
					gain_at[effect.meter] = parts.size()
					gain_sum[effect.meter] = Vector2(effect.amount, shown)
				var changes: PackedStringArray = [_meter_part(effect, shown, words, locale)]
				if UseOutcome.tried(effect) and effect.meter == DataEnums.Meter.HUNGER:
					var subject := EffectApplier.subject_of(effect, actor, target)
					var meal: float = subject.meters.tuning.meal_energy if subject != null else 0.0
					changes.append(_change(DataEnums.Meter.ENERGY, meal, meal if plain else gain.y, words, locale))
				if rolled:
					changes = [words.line(&"effect_maybe", locale) % words.line(&"effect_and", locale).join(changes)]
				# A loss is told after the harms, so a long line never cuts it: the rum's thirst later on.
				if brief and effect.amount < 0.0 and not UseOutcome.cools(effect):
					losses.append_array(changes)
				else:
					parts.append_array(changes)
			EffectData.Kind.CURE_STATUS:
				if not cures.has(effect.status):
					cures.append(effect.status)
				if cure_at < 0:
					cure_at = parts.size()
					parts.append("")
			EffectData.Kind.REVIVE:
				parts.append(words.line(&"effect_revive", locale))
			EffectData.Kind.GIVE_ITEM:
				parts.append(words.line(&"effect_give", locale) % _item(effect, words, locale))
			EffectData.Kind.TAKE_ITEM:
				parts.append(words.line(&"effect_take", locale) % _item(effect, words, locale))
			EffectData.Kind.NOISE:
				parts.append(words.line(&"effect_noise", locale))
			EffectData.Kind.SMOKE:
				parts.append(words.line(&"effect_smoke", locale))
			EffectData.Kind.IDENTIFY_ITEM:
				# fruta-roja: "Dice qué es: Noni".
				var named: String = HudText.item_name(effect.ref_id, locale)
				if not named.is_empty():
					parts.append(words.line(&"effect_identify", locale) % named)
			EffectData.Kind.TEACH_RECIPE:
				# recetas-de-oficio: "Enseña: Calafateo".
				var taught := GameState.content.get_entry(&"recipes", effect.ref_id)
				if taught != null and effect.param == Oficio.LEND_PARAM:
					# el-manual: "Presta: Amarre marinero (2 usos)".
					parts.append(words.line(&"effect_lend", locale) % [taught.get_display_name(locale), effect.count])
				elif taught != null:
					parts.append(words.line(&"effect_teach", locale) % taught.get_display_name(locale))
			EffectData.Kind.ADD_SKILL_LEVEL:
				# la-leccion: "Navegación +2".
				var skill: String = PracticaTuning.standard().skill_name(effect.skill, locale)
				if not skill.is_empty() and roundi(effect.amount) > 0:
					parts.append(words.line(&"effect_skill", locale) % [skill, roundi(effect.amount)])
			EffectData.Kind.START_ROUTE:
				var route := GameState.content.get_entry(&"routes", effect.ref_id)
				if route != null:
					parts.append(words.line(&"effect_route", locale) % route.get_display_name(locale))
			EffectData.Kind.DRAIN_MULTIPLIER:
				# efecto-entero: "Sed ×2".
				parts.append(words.line(&"effect_drain", locale) % [words.meter_word(effect.meter, locale), _times(effect.multiplier)])
			EffectData.Kind.APPLY_STATUS:
				# cae-mal: the harm a draining status does is said: "veneno", or "A veces veneno" when
				# it is a chance (raw fish). lo-que-dice-la-tarjeta: so are the visions, with the doses they
				# take when it is more than one ("2 seguíos: visiones": the rum).
				# por-encima-de-lo-dicho: once, however many ways there are to it (raw fish and the red tide),
				# and never one that can't happen to who takes it now (the Pescador's raw fish).
				var visions: bool = effect.status == DataEnums.Status.HALLUCINATING
				var taker := EffectApplier.subject_of(effect, actor, target)
				if (visions or EffectApplier.DRAINING.has(effect.status)) and (taker == null or ConditionCheck.all_hold(effect.conditions, taker)):
					var status: String = words.status_word(effect.status, locale)
					if visions and effect.count > 1:
						status = words.line(&"effect_doses", locale) % [effect.count, status]
					var harm: String = words.line(&"effect_maybe", locale) % status if effect.chance < 1.0 else status
					if harm_told.has(harm):
						continue
					harm_told[harm] = true
					if how_bad and not visions:
						harm = _with_cost(harm, effect, _odds(action, effect.status, taker) if plain else 1.0, words, locale)
					if brief:
						harms.append(harm)
					else:
						parts.append(harm)
	if cure_at >= 0:
		var cured: String = _list(cures, words, locale)
		if brief and cures.size() > 1:
			cured = words.status_word(_first_borne(cures, target if target != null else actor), locale) + words.line(&"effect_more", locale)
		parts[cure_at] = words.line(&"effect_cure", locale) % cured
		# What it cures comes before what it feeds: on a long line the noni is still the noni.
		if brief:
			losses.append(parts[cure_at])
			parts.remove_at(cure_at)
	return harms + losses + parts


# lo-que-cuesta: `harm` with what `effect` takes while it lasts, and how often it comes when `odds` is under 1
# (a card says it): "A veces veneno (Salud -20 en 30 s)", "A veces veneno (30 %: Salud -20 en 30 s)". A cut with
# no drain of its own takes what any wound does.
static func _with_cost(harm: String, effect: EffectData, odds: float, words: HudText, locale: String) -> String:
	var meter: DataEnums.Meter = effect.meter
	var takes: float = effect.amount
	var lasts_s: float = effect.duration_s
	if effect.status == DataEnums.Status.BLEEDING and takes == 0.0:
		meter = DataEnums.Meter.HEALTH
		lasts_s = lasts_s if lasts_s > 0.0 else SURVIVAL.bleeding_s
		takes = -SURVIVAL.bleeding_health_per_s * lasts_s
	if meter == DataEnums.Meter.NONE or takes == 0.0 or lasts_s <= 0.0:
		return harm
	var cost: String = words.line(&"effect_over", locale) % [_signed(meter, takes, words, locale), roundi(lasts_s)]
	if odds < 1.0:
		cost = "%s: %s" % [words.line(&"percent", locale) % roundi(odds * 100.0), cost]
	return "%s (%s)" % [harm, cost]


# How likely `action` is to give `status` to `taker`, by every way there is to it now (raw fish, and the red tide).
static func _odds(action: ItemUseData, status: DataEnums.Status, taker: PlayerBody) -> float:
	var spared: float = 1.0
	for effect: EffectData in action.effects:
		if effect != null and effect.kind == EffectData.Kind.APPLY_STATUS and effect.status == status and (taker == null or ConditionCheck.all_hold(effect.conditions, taker)):
			spared *= 1.0 - clampf(effect.chance, 0.0, 1.0)
	return 1.0 - spared


static func _first_borne(cures: Array[DataEnums.Status], taker: PlayerBody) -> DataEnums.Status:
	for status: DataEnums.Status in cures:
		if taker != null and taker.meters.has_status(status):
			return status
	return cures[0]


# "2" for 2.0, "1.5" for 1.5.
static func _times(multiplier: float) -> String:
	return str(int(multiplier)) if is_equal_approx(multiplier, roundf(multiplier)) else str(snappedf(multiplier, 0.1))


## `line` cut to MAX_PX, ending in "…" when cut.
static func cut(line: String) -> String:
	return HudStyle.cut(line, MAX_PX)


static func _meter_part(effect: EffectData, useful: float, words: HudText, locale: String) -> String:
	var part: String
	if effect.duration_s > 0.0:
		part = words.line(&"effect_over", locale) % [_signed(effect.meter, effect.amount, words, locale), roundi(effect.duration_s)]
	elif UseOutcome.tried(effect):
		part = _change(effect.meter, effect.amount, useful, words, locale)
	else:
		part = _signed(effect.meter, effect.amount, words, locale)
	if effect.delay_s > 0.0:
		part = words.line(&"effect_delay", locale) % [part, roundi(effect.delay_s)]
	return part


# "Sed +15", with "(cabían 6)" when less than all of it would land, and "(no cabe)" when none of it would.
static func _change(meter: DataEnums.Meter, amount: float, useful: float, words: HudText, locale: String) -> String:
	var part: String = _signed(meter, amount, words, locale)
	if roundi(useful) < roundi(amount):
		part = words.useful(part, roundi(useful), locale)
	return part


## lo-que-cuesta: what something does to a meter, as every use says it: "Energía -10".
static func change(meter: DataEnums.Meter, amount: float, words: HudText, locale: String = Habla.locale) -> String:
	return _signed(meter, amount, words, locale)


static func _signed(meter: DataEnums.Meter, amount: float, words: HudText, locale: String) -> String:
	return "%s %+d" % [words.meter_word(meter, locale), roundi(amount)]


static func _item(effect: EffectData, words: HudText, locale: String) -> String:
	var name: String = HudText.item_name(effect.ref_id, locale)
	return words.line(&"count", locale) % [name, effect.count] if effect.count > 1 else name


# "quemadura y sangrado"; three or more: "a, b y c".
static func _list(statuses: Array[DataEnums.Status], words: HudText, locale: String) -> String:
	var names := PackedStringArray()
	for status: DataEnums.Status in statuses:
		names.append(words.status_word(status, locale))
	if names.size() <= 1:
		return "".join(names)
	return LIST_COMMA.join(names.slice(0, names.size() - 1)) + words.line(&"effect_and", locale) + names[names.size() - 1]
