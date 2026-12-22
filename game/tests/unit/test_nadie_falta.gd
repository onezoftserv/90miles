extends GutTest
## nadie-falta (endings-progression "Everyone who came is in the ending"): whoever travelled with the
## party has a page of their own in the ending the run gets, whatever became of them: arrived, in
## every landing they can arrive in; died or left behind, in *Los que llegamos* and in *Solo*, where
## the lone survivor remembers them; aboard, on the cutter's deck in *Devuelto*. Read from the shipped
## NPCs, so a new companion without its pages fails here. Pure, plus one offline player's summary.

const YUNIOR: StringName = &"yunior"
const PAPO: StringName = &"papo"
const DAYANA: StringName = &"dayana"
const ALIVE: String = "companion_%s_alive"
## The longest page there was before (Dayana's calls in English); no page of a companion is longer.
const PAGE_CHARS: int = 240
const PAPO_ALONE_ES: String = "En la gasolinera hay un carro que no arranca. Le das dos palmadas al capó, como hacía Papo, y arranca. «Cosa de na'», dices."
const DAYANA_CALLS_ES: String = "Dayana pide un teléfono prestado y hace primero la llamada mala, sentá y sin apuro. En las buenas grita tanto que ni falta le hacía el teléfono."


# Every NPC of the content who can travel with the party.
func _companions() -> Array[NpcData]:
	var found: Array[NpcData] = []
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if npc != null and npc.companion != null:
			found.append(npc)
	return found


# The pages of `ending` that are there because `id` ended the run as `fate`, in `locale`.
func _own_pages(ending: int, id: StringName, fate: int, locale: String) -> PackedStringArray:
	var flags: Dictionary[StringName, bool] = {}
	if ending == DataEnums.Ending.DEVUELTO:
		flags[StringName(ALIVE % id)] = true
	var fates: Dictionary[StringName, int] = {id: fate}
	var without := PackedStringArray()
	for page: Dictionary in EndingScene.pages(ending, GameState.content, locale):
		without.append(page["text"])
	var scene := GameState.content.get_entry(EndingScene.CONTENT_TYPE, EndingScene.IDS[ending]) as DialogueData
	for line: DialogueLineData in EndingScene.own_lines(scene, EndingScene.LOSS_STATE):
		without.append(line.text_in(locale))
	var own := PackedStringArray()
	for page: Dictionary in EndingScene.pages(ending, GameState.content, locale, fates, EndingScene.NO_VESSEL, 0, flags):
		if not without.has(page["text"]):
			own.append(page["text"])
	return own


func _assert_said(ending: int, npc: NpcData, fate: int, what: String) -> void:
	for locale: String in ["es", "en"]:
		var own: PackedStringArray = _own_pages(ending, npc.id, fate, locale)
		assert_gt(own.size(), 0, "%s, %s, has a page in %s (%s)" % [npc.id, what, EndingScene.IDS[ending], locale])
		for page: String in own:
			assert_lte(page.length(), PAGE_CHARS, "a short page: %s" % page)


func test_there_are_companions_to_check() -> void:
	assert_gte(_companions().size(), 10, "the eight, Yunior and Ramón")


func test_whoever_arrives_is_in_every_landing_they_can_arrive_in() -> void:
	for npc: NpcData in _companions():
		var landings: Array[int] = [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.EL_NINO, DataEnums.Ending.SE_QUEDARON]
		if npc.arrival_ending == DataEnums.Ending.EL_NINO:
			# The kid's arrival always picks his own ending, whose whole scene is his.
			landings = [DataEnums.Ending.SE_QUEDARON]
		for ending: int in landings:
			_assert_said(ending, npc, EndingRoleData.NpcEndState.ARRIVED, "arrived")


func test_whoever_is_lost_is_remembered_by_those_who_land() -> void:
	for npc: NpcData in _companions():
		for ending: int in [DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO] as Array[int]:
			_assert_said(ending, npc, EndingRoleData.NpcEndState.DIED, "dead")
			_assert_said(ending, npc, EndingRoleData.NpcEndState.LEFT_BEHIND, "left behind")


func test_whoever_is_aboard_when_the_cutter_wins_is_on_its_deck() -> void:
	for npc: NpcData in _companions():
		_assert_said(DataEnums.Ending.DEVUELTO, npc, EndingRoleData.NpcEndState.LOST, "aboard")


func test_nobody_who_was_never_met_is_named() -> void:
	for ending: int in EndingScene.IDS:
		for page: Dictionary in EndingScene.pages(ending, GameState.content, "es"):
			for npc: NpcData in _companions():
				if npc.id == YUNIOR and ending == DataEnums.Ending.EL_NINO:
					continue
				assert_false((page["text"] as String).contains(npc.name_es), "%s is not in %s: %s" % [npc.id, EndingScene.IDS[ending], page["text"]])


func test_solo_lands_alone_and_remembers_who_was_lost() -> void:
	var made := RunSummary.new()
	made.landed = true
	made.entries.append({"name": "Yuni", "dead": false})
	made.set_companions({PAPO: EndingRoleData.NpcEndState.DIED} as Dictionary[StringName, int])
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO)
	var texts: Array = made.ending_pages.map(func(page: Dictionary) -> String: return page["text"])
	assert_true(texts.has(PAPO_ALONE_ES), "the lone survivor remembers Papo")
	assert_gt(texts.find(PAPO_ALONE_ES), texts.find("—Mami, llegué."), "after the call home")


func test_solo_lands_with_one_and_without_the_other() -> void:
	var made := RunSummary.new()
	made.landed = true
	made.entries.append({"name": "Yuni", "dead": false})
	made.set_companions({DAYANA: EndingRoleData.NpcEndState.ARRIVED, PAPO: EndingRoleData.NpcEndState.LEFT_BEHIND} as Dictionary[StringName, int])
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.LOS_QUE_LLEGAMOS)
	var texts: Array = made.ending_pages.map(func(page: Dictionary) -> String: return page["text"])
	assert_true(texts.has(DAYANA_CALLS_ES), "Dayana, who arrived, makes the calls")
	assert_false(texts.has(PAPO_ALONE_ES), "Papo has his empty chair here")
