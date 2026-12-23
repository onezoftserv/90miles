extends GutTest
## el-recogido, with exactly 1 player, offline: taking an item from the ground draws its icon flying
## into the taker's hands, shrinking, and the drawing frees itself; the item is in the bag at once.

var settings_path: String = UserTmp.path("test_el_recogido_settings.cfg")
var reef: FoodReef


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _flies(session: CoopSession) -> Array[TakeFly]:
	var found: Array[TakeFly] = []
	for child: Node in session.get_children():
		if child is TakeFly and not child.is_queued_for_deletion():
			found.append(child as TakeFly)
	return found


func test_a_taken_item_flies_into_the_hands() -> void:
	await reef.land(self, settings_path)
	var session := reef.session
	var at: Vector2 = session.to_local(reef.body.global_position) + Vector2(10, 0)
	var item := session.spawn_pickup(&"crab_raw", 1, at)
	await wait_process_frames(1)
	var before: int = reef.body.inventory.count_id(&"crab_raw")
	item.interactable.interacted.emit(reef.body)
	assert_eq(reef.body.inventory.count_id(&"crab_raw"), before + 1, "in the bag at once")
	var flies := _flies(session)
	assert_eq(flies.size(), 1, "one icon in flight")
	var fly := flies[0]
	assert_not_null(fly.texture, "the item's own icon")
	assert_eq(fly.target, reef.body)
	fly.step(TakeFly.LIFE_S * 0.5)
	assert_eq(fly.scale, Vector2.ONE, "whole on its way, so it is seen (las-manos-en-la-obra)")
	fly.step(TakeFly.LIFE_S * 0.4)
	assert_lt(fly.scale.x, 1.0, "half its size as the hands close on it")
	fly.step(TakeFly.LIFE_S)
	assert_true(fly.is_queued_for_deletion(), "and is gone")
