extends GutTest
## dos-tocayos: two players of one name are told apart, alone nobody's name changes, and a friend who
## just came into the lobby does not leave it with one press too many.

const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	NetManager.leave()


func _named(player_name: String) -> Callable:
	return func(session: CoopSession) -> void: session.local_name = player_name


func test_a_name_already_aboard_gets_a_number() -> void:
	var roster: Dictionary[int, String] = {1: "Balsero"}
	assert_eq(CoopSession.free_name("Papo", roster), "Papo")
	assert_eq(CoopSession.free_name("Balsero", roster), "Balsero 2")
	roster[5] = "Balsero 2"
	assert_eq(CoopSession.free_name("Balsero", roster), "Balsero 3")
	assert_eq(CoopSession.free_name("  ", roster), "Balsero 3", "a blank one is still a balsero")


func test_the_number_fits_in_a_long_name() -> void:
	var roster: Dictionary[int, String] = {1: "Maria de la Cari"}
	var given := CoopSession.free_name("Maria de la Cari", roster)
	assert_eq(given, "Maria de la Ca 2")
	assert_true(given.length() <= GameSettings.MAX_NAME_LENGTH)


func test_solo_the_name_is_left_as_it_is() -> void:
	var host := net.add_host(_named("Balsero"))
	assert_eq(host.roster.values(), ["Balsero"])


func test_two_friends_who_kept_the_name_the_game_offers() -> void:
	var host := net.add_host(_named("Balsero"))
	var friend := await net.join_lobby("Balsero")
	assert_not_null(friend)
	if friend == null:
		return
	assert_eq(host.roster.values(), ["Balsero", "Balsero 2"])
	assert_eq(friend.roster.values(), ["Balsero", "Balsero 2"], "both read the same")


func test_a_friend_who_came_in_is_not_on_the_way_out() -> void:
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	lobby.is_host = false
	lobby.settings = GameSettings.new()
	add_child_autofree(lobby)
	assert_eq(get_viewport().gui_get_focus_owner(), lobby.oficio_button)
