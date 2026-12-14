extends GutTest
## el-celular (endings-progression "Yunior's empty chair"): in Los que llegamos, Yunior's empty chair
## holds his phone with the cracked screen: dead when his charger errand was not done, lit beside its
## little solar panel when it was, the same role as the line the scene reads. A chair role whose
## conditions do not hold against the run's flags leaves nothing on the chair. Drawing only.

const YUNIOR: StringName = &"yunior"
const PAPO: StringName = &"papo"
const DEAD_PHONE := "res://assets/art/endings/celular.png"
const CHARGED_PHONE := "res://assets/art/endings/celular_cargado.png"
const PHONE_DONE: StringName = &"yunior_el_telefono_done"
const RAFT_ROUTE: StringName = &"raft"
## Words of each chair line, in Spanish, as yunior_talk.tres writes them.
const DEAD_WORDS := "puesto al sol pa' que cargue"
const CHARGED_WORDS := "con su cargador solar al sol"


func _yunior() -> NpcData:
	return GameState.content.get_entry(&"npcs", YUNIOR) as NpcData


func _role(npc: NpcData, state: StringName) -> EndingRoleData:
	for role: EndingRoleData in npc.ending_roles:
		if role != null and role.dialogue_state == state:
			return role
	return null


# The summary one living player leaves by raft with: Papo arrived with them and Yunior did not.
func _solo_summary(phone_done: bool) -> RunSummary:
	var made := RunSummary.new()
	made.landed = true
	made.ending = true
	made.entries.append({"name": "P1", "dead": false, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": 1, "route": "Balsa", "route_id": RAFT_ROUTE})
	made.looks[1] = {"slot": 0, "pinta": ""}
	var fates: Dictionary[StringName, int] = {PAPO: EndingRoleData.NpcEndState.ARRIVED, YUNIOR: EndingRoleData.NpcEndState.DIED}
	made.set_companions(fates)
	if phone_done:
		made.flags[PHONE_DONE] = true
	return made


func _icon_on_chair(picture: EndingPicture, index: int) -> Texture2D:
	var stage := picture.get_node(NodePath(EndingPicture.STAGE_NAME))
	var chair := stage.get_node_or_null(NodePath("Chair%d" % index))
	if chair == null:
		return null
	var icon := chair.get_node_or_null(^"Icon") as Sprite2D
	return icon.texture if icon != null else null


func _pages_say(summary: RunSummary, words: String) -> bool:
	for page: Dictionary in summary.ending_pages:
		if String(page.get("text", "")).contains(words):
			return true
	return false


func test_his_two_chair_roles_name_the_dead_and_the_charged_phone() -> void:
	var npc := _yunior()
	assert_not_null(npc)
	if npc == null:
		return
	var dead_role := _role(npc, &"ending_chair")
	var charged_role := _role(npc, &"ending_chair_charged")
	assert_not_null(dead_role, "the chair while the phone is dead")
	assert_not_null(charged_role, "the chair once the charger errand is done")
	if dead_role == null or charged_role == null:
		return
	assert_eq(dead_role.chair_icon.resource_path if dead_role.chair_icon != null else "", DEAD_PHONE)
	assert_eq(charged_role.chair_icon.resource_path if charged_role.chair_icon != null else "", CHARGED_PHONE)
	for icon: Texture2D in [dead_role.chair_icon, charged_role.chair_icon]:
		if icon == null:
			continue
		assert_eq(Vector2i(icon.get_size()), Vector2i(16, 16), "an item-sized icon")
		var image: Image = icon.get_image()
		var opaque: int = 0
		for y: int in image.get_height():
			for x: int in image.get_width():
				var pixel: Color = image.get_pixel(x, y)
				if pixel.a <= 0.0:
					continue
				opaque += 1
				var open: bool = x == 0 or y == 0 or x == image.get_width() - 1 or y == image.get_height() - 1
				for side: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var at := Vector2i(x, y) + side
					if at.x >= 0 and at.y >= 0 and at.x < image.get_width() and at.y < image.get_height() and image.get_pixel(at.x, at.y).a <= 0.0:
						open = true
				if open:
					assert_eq(pixel.to_html(false), "000000", "%s: its edge is outlined in black at %d,%d" % [icon.resource_path.get_file(), x, y])
		assert_gt(opaque, 60, "%s draws a phone, not a speck" % icon.resource_path.get_file())
	if dead_role.chair_icon != null and charged_role.chair_icon != null:
		assert_ne(dead_role.chair_icon.get_image().get_data(), charged_role.chair_icon.get_image().get_data(), "dead and charged look apart")


func test_the_phone_lies_dead_until_the_charger_errand_is_done() -> void:
	var npc := _yunior()
	var ending: int = DataEnums.Ending.LOS_QUE_LLEGAMOS
	for fate: int in [EndingRoleData.NpcEndState.DIED, EndingRoleData.NpcEndState.LEFT_BEHIND, EndingRoleData.NpcEndState.LOST]:
		var dead: Texture2D = EndingPicture.chair_icon_of(npc, ending, fate)
		assert_eq(dead.resource_path if dead != null else "", DEAD_PHONE, "no errand done: the dead phone")
		var done: Dictionary[StringName, bool] = {PHONE_DONE: true}
		var charged: Texture2D = EndingPicture.chair_icon_of(npc, ending, fate, done)
		assert_eq(charged.resource_path if charged != null else "", CHARGED_PHONE, "the errand done: the charged phone")
	assert_null(EndingPicture.chair_icon_of(npc, ending, EndingRoleData.NpcEndState.ARRIVED), "an arrived boy has no chair")
	assert_null(EndingPicture.chair_icon_of(npc, DataEnums.Ending.TODOS, EndingRoleData.NpcEndState.DIED), "only in Los que llegamos")


func test_a_chair_role_whose_conditions_fail_leaves_nothing() -> void:
	var gate := ConditionData.new()
	gate.kind = ConditionData.Kind.FLAG_SET
	gate.ref_id = &"el_celular_test_flag"
	var role := EndingRoleData.new()
	role.endings.append(DataEnums.Ending.LOS_QUE_LLEGAMOS)
	role.npc_state = EndingRoleData.NpcEndState.LOST
	role.slot = &"empty_chair"
	role.conditions = [gate] as Array[ConditionData]
	role.chair_icon = load(DEAD_PHONE) as Texture2D
	var npc := NpcData.new()
	npc.ending_roles = [role] as Array[EndingRoleData]
	assert_null(EndingPicture.chair_icon_of(npc, DataEnums.Ending.LOS_QUE_LLEGAMOS, EndingRoleData.NpcEndState.DIED), "the flag unset: a bare chair")
	var flags: Dictionary[StringName, bool] = {&"el_celular_test_flag": true}
	assert_eq(EndingPicture.chair_icon_of(npc, DataEnums.Ending.LOS_QUE_LLEGAMOS, EndingRoleData.NpcEndState.DIED, flags), role.chair_icon, "the flag set: its icon")


func test_solo_lands_with_papo_and_the_chair_shows_what_the_line_says() -> void:
	for phone_done: bool in [false, true]:
		var summary := _solo_summary(phone_done)
		EndingScene.fill(summary, false, GameState.content, "es")
		assert_eq(summary.ending_id, DataEnums.Ending.LOS_QUE_LLEGAMOS, "one player and Papo landed, Yunior lost")
		assert_eq(_pages_say(summary, CHARGED_WORDS), phone_done, "the charged chair line only with the errand done")
		assert_eq(_pages_say(summary, DEAD_WORDS), not phone_done, "the dead phone's line otherwise")
		var picture := EndingPicture.new()
		picture.build(EndingArtData.of(summary.ending_id), summary, GameState.content)
		add_child_autofree(picture)
		await wait_process_frames(1)
		assert_eq(picture.chairs.size(), 1, "one empty chair: Yunior's")
		var icon: Texture2D = _icon_on_chair(picture, 0)
		assert_eq(icon.resource_path if icon != null else "", CHARGED_PHONE if phone_done else DEAD_PHONE, "the chair holds the phone the line names")
