extends GutTest
## el-precio-dicho (island-generation "A choice says what it costs"; inventory-hud "Refused uses"):
## what a set piece takes from the lone player who picks is in the words they pick from, in both
## languages, and a long notice stays up long enough to be read, without holding an alert back.

const P := HudNotice.Priority
const FRAME: float = 1.0 / 60.0
const LONG: String = "Hace falta una botella de ron. Y al que robó a los otros balseros no lo convidan."
## The word of each item a choice takes, as its label says it.
const WORDS: Dictionary[StringName, PackedStringArray] = {
	&"rum": ["ron", "rum"], &"vhf": ["radio de mano", "handheld radio"],
}


func _notice() -> HudNotice:
	var notice := (load("res://scenes/ui/hud_notice.tscn") as PackedScene).instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	return notice


func test_solo_every_choice_names_what_it_takes_from_who_picks() -> void:
	var priced: int = 0
	for id: StringName in GameState.content.list_ids(&"set_pieces"):
		var piece := GameState.content.get_entry(&"set_pieces", id) as SetPieceData
		for choice: ChoiceData in piece.choices:
			for effect: EffectData in choice.effects:
				if effect.kind == EffectData.Kind.TAKE_ITEM:
					priced += 1
					var words: PackedStringArray = WORDS.get(effect.ref_id, PackedStringArray(["?", "?"]))
					assert_string_contains(choice.label_es, words[0], "%s/%s takes %s" % [id, choice.id, effect.ref_id])
					assert_string_contains(choice.label_en, words[1], "%s/%s takes %s" % [id, choice.id, effect.ref_id])
				elif effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.HEALTH and effect.amount < 0.0:
					priced += 1
					assert_string_contains(choice.label_es, "Salud", "%s/%s hurts" % [id, choice.id])
					assert_string_contains(choice.label_en, "Health", "%s/%s hurts" % [id, choice.id])
	assert_gte(priced, 3, "the queue, the wedding's rum and the contest's radio")


func test_solo_a_long_refusal_stays_until_it_is_read() -> void:
	var notice := _notice()
	assert_eq(HudNotice.read_s("No puedes."), HudNotice.SHOW_S, "a short one is as quick as before")
	notice.show_line(LONG)
	notice._process(HudNotice.SHOW_S + 1.0)
	assert_eq(notice.shown_text(), LONG, "two rows take longer")
	notice.show_line("Receta nueva: soga", 2.0, P.NEWS)
	assert_eq(notice.shown_text(), LONG, "and news waits for them")
	notice._process(HudNotice.read_s(LONG))
	assert_eq(notice.shown_text(), "Receta nueva: soga")


func test_solo_an_alert_does_not_wait_longer_than_before() -> void:
	var notice := _notice()
	notice.show_line(LONG)
	notice.show_line("Vienen los cangrejos.", 3.0, P.ALERT)
	assert_eq(notice.shown_text(), LONG, "the answer to the press shows first")
	notice._process(HudNotice.SHOW_S + FRAME)
	assert_eq(notice.shown_text(), "Vienen los cangrejos.", "then the alert, though the refusal had time left")
	assert_eq(notice.waiting_text(), "", "and the refusal does not come back")
	notice.show_line(LONG)
	notice._process(HudNotice.SHOW_S + FRAME)
	notice.show_line("¡Suelta amarras!", 3.0, P.ALERT)
	assert_eq(notice.shown_text(), "¡Suelta amarras!", "an alert that comes late covers it at once")


## Every verb and label of the prompt, in both languages: no word lost, beside a hold's ring or not.
func test_solo_every_prompt_shows_its_words_whole() -> void:
	var words := HudText.load_default()
	var ringed: int = floori((InteractPrompt.MAX_WIDTH - InteractPrompt.RING_SPACE) / InteractPrompt.GLYPH_PX)
	for id: StringName in words.prompt_verbs:
		for locale: String in ["es", "en"]:
			var said := PackedStringArray(["[E] " + words.prompt_verb(id, locale)])
			if words.prompt_labels.has(id):
				said.append(words.prompt_label(id, locale))
			var rows: PackedStringArray = InteractPrompt.rows_of(said, ringed)
			assert_eq(" ".join(rows), " ".join(said), "%s (%s)" % [id, locale])
			assert_lte(rows[0].length(), ringed)
			for row: String in rows:
				assert_lte(row.length(), InteractPrompt.FITTING_LINE_CHARS)
			assert_lte(rows.size(), 4, "%s (%s)" % [id, locale])


func test_solo_the_shore_says_it_is_a_drink() -> void:
	var words := HudText.load_default()
	var spot := autofree(DrinkSpot.new()) as DrinkSpot
	assert_eq(InteractPrompt.head_text(spot, null, "E", words, "es"), "[E] Beber agua salobre")
	assert_eq(InteractPrompt.head_text(spot, null, "E", words, "en"), "[E] Drink brackish water")
	assert_gt(_notice().z_index, 0, "a refusal is drawn over the panel's foot")
