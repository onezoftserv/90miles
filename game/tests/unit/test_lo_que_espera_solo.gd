extends GutTest
## lo-que-espera (crafting-inventory "What a food or water structure waits for"), with exactly 1 player,
## offline, on the sandbar with its HUD: a trap, a drying line, a rain catcher and a still with nothing
## to give say what they wait for, over themselves; with no key where a press would do nothing, so the
## press stays free; and nothing once they have something to give. The prompt is ticked by hand.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TILE: float = 16.0
const STEP_S: float = 0.1
## Open sand west of the hut, away from its sign.
const OPEN_SAND: Vector2i = Vector2i(45, 18)
const FISH: StringName = &"fish_raw"

var island: SandbarIsland
var session: CoopSession
var hud: RunHud
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A solo run on the sandbar with its HUD and no creatures; the body is stepped by hand, its bags empty.
func _ashore() -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)

func _beside(id: StringName) -> Node2D:
	var built := session.spawn_structure(GameState.content.get_entry(&"recipes", id) as RecipeData, IslandLayout.cell_center(OPEN_SAND)) as Node2D
	assert_not_null(built)
	built.set_physics_process(false)
	body.global_position = built.global_position + Vector2(TILE, 0.0)
	return built


# What stands on the prompt now, as one sentence.
func _shown() -> String:
	hud.prompt.tick(STEP_S)
	return " ".join(hud.prompt.lines())


func test_solo_an_empty_trap_asks_for_bait_with_no_key() -> void:
	_ashore()
	var trap := _beside(&"nasa") as Nasa
	assert_eq(_shown(), "Nasa vacía: tráele carnada en la mano.")
	assert_null(hud.prompt.target, "a press here goes nowhere")
	body.inventory.add(FISH, 1)
	body.held_slot = 0
	assert_string_starts_with(_shown(), "[E] Cebar la nasa con")
	trap.state = Nasa.State.BAITED
	trap.bait_id = FISH
	assert_string_ends_with(_shown(), "Déjala la noche entera: al amanecer se sabe.")
	trap.state = Nasa.State.ROBBED
	body.held_slot = 5
	assert_string_contains(_shown(), "Te robaron la carnada.")
	trap.state = Nasa.State.FULL
	trap.catch_id = &"crab_raw"
	trap.catch_count = 1
	assert_false(_shown().contains("Nasa vacía"))


func test_solo_the_drying_line_says_what_it_lacks() -> void:
	_ashore()
	var rack := _beside(&"tendedero") as Tendedero
	assert_eq(_shown(), "Tendedero vacío: trae pesca cruda en la mano.")
	rack.item_id = FISH
	rack.count = 1
	rack.climate.phase = DataEnums.DayPhase.NIGHT
	assert_string_ends_with(_shown(), "Sin sol del día no se seca.")
	rack.climate.phase = DataEnums.DayPhase.DAY
	assert_string_ends_with(_shown(), "Se 'tá secando al sol.")
	rack.dried = true
	assert_false(_shown().contains("secando"))


func test_solo_water_waits_for_rain_or_sun() -> void:
	_ashore()
	var catcher := _beside(&"rain_catcher") as RainCatcher
	assert_string_ends_with(_shown(), "Vacío hasta que llueva.")
	catcher.climate.weather_id = catcher.recipe.produce_on_weather_id
	assert_string_ends_with(_shown(), "Vacío: se 'tá llenando.")
	catcher.cups = 1
	assert_false(_shown().contains("Vacío"))
	catcher.free()
	var still := _beside(&"destilador") as SolarStill
	assert_string_ends_with(_shown(), "No gotea: quiere sol, sin sombra ni lluvia.")
	still.dripping = true
	assert_string_ends_with(_shown(), "Vacío, pero gotea: vuelve en un rato.")
	still.cups = 1
	assert_false(_shown().contains("gotea"))
