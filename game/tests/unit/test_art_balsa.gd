extends GutTest
## art-balsa ("The raft, its fittings and its sail are drawn as themselves"; "The title screen shows
## a raft"): each raft fitting draws its own frame of the fittings sheet, not the icon of the item it
## is made from, the right fender mirrored; the tarp sail draws a frame per state (set, furled,
## ripped) and nothing without a sail; the title screen's raft bobs between its two frames on its
## own copy of the texture, clear of the menu and the description; and with exactly 1 player,
## offline, a raft crosses with its fittings and sail drawn from their frames while drawing changes
## nothing.

const TITLE_SCENE: PackedScene = preload("res://scenes/shell/title_screen.tscn")
const TOLDO: StringName = &"raft_toldo"
const DEFENSAS: StringName = &"raft_defensas"
const CLAVAZON: StringName = &"raft_clavazon"
const TANQUE: StringName = &"raft_tanque"
const RELLENO: StringName = &"raft_relleno"
const VELA: StringName = &"raft_vela"
const FITTING_CELL: Vector2 = Vector2(80, 48)
const SAIL_CELL: Vector2 = Vector2(64, 72)


## A stand-in for a beached raft: the look reads only its `fittings`.
class StandInRaft:
	extends Node2D
	var fittings: Array[StringName] = []


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _fit(ids: Array) -> Array[StringName]:
	var fitted: Array[StringName] = []
	fitted.assign(ids)
	return fitted


func _still(frames: SpriteFrames, look: StringName, cell: Vector2) -> void:
	assert_true(frames.has_animation(look), "%s has a frame" % look)
	if not frames.has_animation(look):
		return
	assert_eq(frames.get_frame_count(look), 1, "%s is one still frame" % look)
	assert_false(frames.get_animation_loop(look), String(look))
	assert_eq(frames.get_frame_texture(look, 0).get_size(), cell, String(look))
	var used: Rect2i = frames.get_frame_texture(look, 0).get_image().get_used_rect()
	assert_true(used.size.x > 0 and used.size.y > 0, "%s draws something" % look)


func test_every_fitting_and_sail_look_is_one_still_frame_of_its_sheet() -> void:
	for id: StringName in RaftFittingsLook.PIECES:
		_still(RaftFittingsLook.ART, (RaftFittingsLook.PIECES[id] as Array)[0], FITTING_CELL)
	# la-balsa-de-verdad: the mast stands before the crew and its cloth behind them, a frame each.
	for look: StringName in [&"set", &"furled", &"ripped", &"burnt"]:
		_still(SailPoint.ART, look, SAIL_CELL)
		_still(SailPoint.ART, StringName("%s_cloth" % look), SAIL_CELL)
	assert_true(RaftFittingsLook.PIECES.has(RELLENO), "every fitting that showed still shows")
	assert_false(RaftFittingsLook.PIECES.has(VELA), "at sea the mast point draws the sail")


func test_the_fittings_draw_their_own_frames_with_the_right_fender_mirrored() -> void:
	var raft := StandInRaft.new()
	add_child_autofree(raft)
	var look := RaftFittingsLook.create()
	raft.add_child(look)
	raft.fittings = _fit([TOLDO, DEFENSAS, CLAVAZON, TANQUE, RELLENO])
	look.step()
	assert_eq(look.sprite_count(), 7, "the tarp, two fenders, two planks, the drum and the tube")
	var tarp := GameState.content.get_entry(&"items", &"tarp") as ItemData
	var fenders: Array[Sprite2D] = []
	for child: Node in look.get_children():
		var sprite := child as Sprite2D
		if sprite == null or sprite.is_queued_for_deletion():
			continue
		var frame := sprite.texture as AtlasTexture
		assert_not_null(frame, "a frame of the sheet")
		if frame != null:
			assert_eq(frame.atlas.resource_path, "res://assets/art/structures/raft_fittings.png")
		if tarp != null:
			assert_ne(sprite.texture, tarp.sprite, "the item icon no longer stands in")
		if sprite.texture == PropLook.frame_of(RaftFittingsLook.ART, &"defensa"):
			fenders.append(sprite)
		else:
			assert_false(sprite.flip_h, "only the right fender is mirrored")
	assert_eq(fenders.size(), 2)
	for fender: Sprite2D in fenders:
		assert_eq(fender.flip_h, fender.position.x > 0.0, "the fender on the right faces the other way")
	raft.fittings = _fit([])
	look.step()
	assert_eq(look.sprite_count(), 0, "a bare raft shows none")


func test_the_sail_draws_a_frame_for_its_state_and_nothing_without_one() -> void:
	var mast := SailPoint.new()
	add_child_autofree(mast)
	assert_eq(mast.look(), &"", "no sail yet")
	mast.sail = CrossingSail.new()
	var expected: Dictionary = {
		CrossingSail.State.NONE: &"",
		CrossingSail.State.SET: &"set",
		CrossingSail.State.FURLED: &"furled",
		CrossingSail.State.RIPPED: &"ripped",
	}
	for state: CrossingSail.State in expected:
		mast.sail.state = state
		assert_eq(mast.look(), expected[state], "state %d" % state)
	assert_null(PropLook.frame_of(SailPoint.ART, &""), "no sail draws nothing")
	assert_eq(mast.z_index, SailPoint.MAST_Z, "below the riders, above the deck")


func test_the_title_raft_bobs_on_its_own_copy_clear_of_the_menu() -> void:
	var title := TITLE_SCENE.instantiate() as TitleScreen
	add_child_autofree(title)
	var other := TITLE_SCENE.instantiate() as TitleScreen
	add_child_autofree(other)
	title.set_process(false)
	other.set_process(false)
	var window := title.raft.texture as AtlasTexture
	assert_not_null(window)
	if window == null:
		return
	assert_eq(window.atlas.get_size(), TitleScreen.RAFT_FRAME * Vector2(2, 1), "two frames side by side")
	title.raft_frame(0)
	assert_eq(window.region, Rect2(Vector2.ZERO, TitleScreen.RAFT_FRAME))
	var first := window.get_image()
	title.raft_frame(1)
	assert_eq(window.region, Rect2(Vector2(TitleScreen.RAFT_FRAME.x, 0), TitleScreen.RAFT_FRAME))
	assert_ne(window.get_image().get_data(), first.get_data(), "the raft rides a pixel higher")
	assert_eq((other.raft.texture as AtlasTexture).region.position, Vector2.ZERO, "the other title keeps its own frame")
	var raft_rect := Rect2(title.raft.position, title.raft.size)
	var menu := title.get_node(^"%Menu") as Control
	assert_false(raft_rect.intersects(Rect2(menu.position, menu.size)), "clear of the menu")
	for button: Button in title.buttons():
		button.grab_focus()
		await wait_process_frames(1)
		assert_false(raft_rect.intersects(title.hint.get_global_rect()), "clear of the description of '%s'" % button.text)
	assert_eq(title.raft.mouse_filter, Control.MOUSE_FILTER_IGNORE, "it never takes a click")


func test_solo_offline_the_raft_crosses_with_its_fittings_and_sail_drawn_from_frames() -> void:
	NetManager.start_solo()
	assert_false(NetManager.is_online(), "one player, offline: no host, no port, no second peer")
	assert_eq(multiplayer.get_peers().size(), 0)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [], _fit([TOLDO, DEFENSAS, VELA]))
	assert_eq(crossing.peers().size(), 1)
	var look := crossing.get_node_or_null(NodePath(RaftFittingsLook.NODE_NAME)) as RaftFittingsLook
	assert_not_null(look)
	assert_not_null(crossing.sail.mast, "a raft with the tarp sail leaves with its mast")
	if look == null or crossing.sail.mast == null:
		return
	look.step()
	assert_eq(look.sprite_count(), 3, "the tarp and the two fenders")
	var mast := crossing.sail.mast
	assert_eq(mast.look(), &"set", "it leaves with the sail set")
	assert_not_null(PropLook.frame_of(SailPoint.ART, mast.look()))
	crossing.sail.state = CrossingSail.State.FURLED
	mast._physics_process(CrossingRig.STEP_S)
	assert_eq(mast.look(), &"furled")
	var integrity_before: float = crossing.integrity.value
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(crossing.sail.state, CrossingSail.State.FURLED, "drawing changes nothing")
	assert_eq(crossing.integrity.value, integrity_before)
	assert_eq(crossing.fittings, _fit([TOLDO, DEFENSAS, VELA]))
	crossing.integrity.hit(100.0)
	look.step()
	assert_eq(look.sprite_count(), 0, "nothing once the raft sank")
