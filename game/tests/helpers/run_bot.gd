class_name RunBot
extends RefCounted
## run-bot: a deterministic whole-run player. It plays the real game shell offline, from the title's
## "solo" to the run summary, and steps the simulation by hand in 0.1 s steps (the calls the engine's
## physics frame makes: the sky, each body's `advance` and meters, the island's creature spawner and
## creatures, the capture scene, each crossing's `advance`), so a 50-minute run takes seconds and
## never depends on the frame rate. Engine frames pass only where the game defers work (the first
## spawn, an island travel, a queued free), with the tree paused so nothing steps twice.
##
## Each body is an agent with one task at a time (walk a real AStarGrid2D path at the body's own
## speed, then press or hold interact on the real interactable). What it decides is the policy:
## - ATTENTIVE: drinks and eats by thresholds, tops up and carries spares before leaving, mends the
##   raft up to a target, stands in the shallows during a crab raid, waits for a launch the patrol
##   does not see, and at sea dodges, plugs, shoos and ties down with `skill` odds per event.
## - RUSHER: the same hands at sea and the same thresholds for a need that is urgent, but it never
##   tops up, never carries spares and mends only a raft the HUD warns about (under the crossing
##   tuning's `launch_warn_below`, 50: tuning-pass-1; it was "never, unless the launch refuses").
## - IDLE: the minimum to launch, a drink or a meal only at the edge, nothing at sea, nothing in a
##   raid, and it tries to launch whether or not it is seen.
## With 2 to 4 players the extra bodies are spawned on the host in the same offline session (no
## second peer): they share by one rule, the thirstiest (or hungriest) claims a source first.
##
## agua-dulce (2026-12-12): a player who `knows_water` (the careful one by default; `--water=`) picks
## up the nailon by a reef's empty raft and a plastic jug, sets a solar still in the sun as soon as a
## long stay starts (the raft to build again), takes its cups as drinks, and, with nothing else to
## drink, distils seawater with the jug over the pot on a fire, lighting a fogatica for it when it
## has to. The novice does not know any of it.
##
## la-pesca-del-bot (2026-12-14): a player who `knows_fish` (the careful one and the rusher by default;
## `--fish=`) fishes from the shore when it wants food and nothing else is in reach: with a line in its
## bags it stands where deep water lies within the line's reach and holds the work, with a spear it
## stands in the wading water and strikes. A need ends at the first fish; the careful player also
## fishes for its spare food, but only beside its ready raft while the launch waits out a squall, and
## never once the norte has spoken, and each island gives it a few
## minutes of fishing at most. The careful player picks up a line or a spear lying where it knows, or
## makes a spear at the island's bench with its knife and a driftwood the raft does not need. Raw fish
## and crab go on the sticks of a burning fire (a-la-brasa) before they are eaten, roasted ones before
## raw ones; the careful player lights a fogatica just for them only with wood to spare and no patrol's
## light near, and roasts spares only on a fire already burning (smoke draws the boats).
## el-hotel (2026-12-14): pool water (a drink that names a boiled form) is raw to every player but the
## novice: it goes on a burning fire's sticks, a fogatica lit for it when there is none, and comes off
## boiled before it is drunk; only a thirst in the red drinks it raw. The novice drinks it as drawn.
##
## bien-comio-y-dormio (2026-12-22): a hurt player who `knows_rest` (the careful one by default;
## `--rest=`) eats hot food it carries for the health in it, takes a siesta in shade and sleeps by a
## fire at night (one lit for it when there is wood to spare) before it puts to sea again, and lies
## down in the siesta's hours for a smaller hurt while the launch has to wait anyway.
##
## Not modelled (see openspec/changes/archive/2026-12-10-run-bot/design.md): exploring an island the player has not
## seen (the bot knows where everything lies), reading time, menus, human aim and reaction beyond
## the `skill` roll and the fixed answer delays, crouching and hiding from a patrol's cone, fire
## (other than lighting one to distil, to roast or to boil water), rain catchers, fittings, the secret cay, trading and talking
## to NPCs.

enum Policy { ATTENTIVE, RUSHER, IDLE, NOVICE }

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
## The step at sea (the crossing tests' 0.1 s) and ashore (0.2 s: walking lands exactly on each
## waypoint whatever the step, and every hold in the game is a multiple of it).
const SEA_STEP_S: float = 0.1
const LAND_STEP_S: float = 0.2
## The meters, the build work and the mend advance in steps of this long (they are rates per second).
const METER_STEP_S: float = 1.0
const TILE: float = 16.0
const AT_PX: float = 1.0
const ROOM_EPSILON: float = 0.0001
## Food is eaten this far from a gulls' nest palm (the island-pressure bot's 9.5 tiles).
const GULL_SAFE_TILES: float = 9.5
## Under this much energy a path never crosses water (with none, a body in water only drifts).
const WADE_ENERGY: float = 15.0
## Times the still-water cost of a swim the bot wants in hand before it sets out.
const SWIM_MARGIN: float = 1.3
## A crab this near is stepped away from (it pinches within 1.5 tiles).
const EVADE_TILES: float = 2.2
## los-erizos: how close an urchin field turns the agent away (it pricks within 0.55 tiles).
const URCHIN_EVADE_TILES: float = 1.2
## la-iguana-no-manda: how far past the reach of its bite prey at bay is stepped away from (it comes after nobody).
const BAY_MARGIN_TILES: float = 0.2
## la-iguana-no-manda: what a cell near one that has risen from its hole (a boa) costs, in times, on the walking grids.
const GO_ROUND_FACTOR: float = 6.0
## la-iguana-no-manda: seconds of stepping back from something that never leaves its place before what it guards is left.
const DODGE_LIMIT_S: float = 10.0
## los-gemelos: what a hazard in the water multiplies the swimming grid's cost by, on its cell and the
## ring round it.
const SWIM_ROUND_FACTOR: float = 4.0
## Tiles past its searchlight's reach at which a lit patrol boat sends the bot to cover.
const COVER_MARGIN_TILES: float = 4.0
const RAFT: StringName = &"raft"
## la-lancha-de-las-seis: the passing launch's report flag (its data's `report_flag`), which radios the
## cutter onto the next crossing.
const LANCHA_FLAG: StringName = &"lancha_seis_aviso"
const MEND: StringName = &"raft_mend"
## la-que-no-salio: what the bot takes from each thing left inland, the fittings it makes of the tubes, how
## far round it what it took lies, and the thirst and energy it wants before the walk.
const INLAND_PICKS: Dictionary[StringName, StringName] = {&"la_que_no_salio": &"camaras", &"la_maleta": &"suero", &"la_capsula": &"cartas"}
const INLAND_FITTINGS: Dictionary[StringName, StringName] = {&"raft_defensas": &"inner_tube", &"raft_relleno": &"inner_tube"}
const INLAND_LAY_TILES: float = 3.0
const INLAND_THIRST: float = 45.0
const INLAND_ENERGY: float = 30.0
const DRIFTWOOD: StringName = &"driftwood"
const ROPE: StringName = &"rope"
const KNIFE: StringName = &"knife"
## What the bot never puts down to make room, and what only when nothing else can go.
const KEEPS: Array[StringName] = [&"knife", &"fishing_line", &"nailon", &"plastic_jug"]
const WORKS_WITH: Array[StringName] = [&"driftwood", &"rope", &"dry_grass", &"inner_tube"]
## A teammate's blade is fetched from this near; farther, a coconut is cracked without one.
const BLADE_FETCH_TILES: float = 8.0
const COCO: StringName = &"coco"
## vale-la-pena: a companion asks at this thirst or hunger (the badge's lines), the errands a bot runs for
## its companions on an island, how near it stands to hand something over, and how near the raft and for
## how long (seconds an island) a launch waits for one.
const MATE_ASKS_AT: float = 30.0
const MATE_ERRANDS: int = 8
## With a raft on the sand and the way clear, a long errand for them (a fish, a palm, the still) waits for
## the next island unless they are this low: a badge that has just lit leaves them minutes, and a night
## missed for it costs a day on the sand.
const MATE_DIRE_AT: float = 10.0
const MATE_REACH_TILES: float = 2.5
const MATE_BOARD_TILES: float = 3.0
const MATE_WAIT_S: float = 60.0
## agua-dulce: the water techniques' items and recipes.
const NAILON: StringName = &"nailon"
const JUG: StringName = &"plastic_jug"
const POT: StringName = &"caldero"
const STILL_RECIPE: StringName = &"destilador"
const STILL_TUNING: CraftingTuning = preload("res://resources/crafting_tuning.tres")
const FIRE_RECIPE: StringName = &"small_fire"
## la-sequia: a still stands this far from the raft, its site and every other structure but a still,
## so no interact hold there (a deposit, a mend, the launch, the pot) is in reach of the still's
## take-down point, which outranks them (1 against 0) and would take it down for whoever held.
const STILL_CLEAR_PX: float = 3.5 * TILE
## And this far from anything else a press goes to (a pick-up, a palm, a pot): two reaches, so a
## press made from any side of it never reaches the still.
const STILL_PRESS_CLEAR_PX: float = 2.0 * InteractionPicker.REACH_PX + 4.0
## The tasks that go to a ground cell to make something there: a cell one of them is headed for is
## taken for the others, so two never plan the same cell.
const GROUND_TASKS: Array[StringName] = [&"still", &"fire", &"fish", &"dig"]
## A run that is still going after this much game time is reported as stalled.
const DEADLINE_S: float = 7200.0
## A task that takes longer than this is dropped and its target is not tried again on this island.
const TASK_LIMIT_S: float = 240.0
const EXPLORE_SPARE_S: float = 10.0
## At sea (the attentive rider of tests/unit/test_crossing_balance.gd, with odds).
const LOOK_AHEAD_S: float = 4.0
const ANSWER_S: float = 2.5
const TIE_BEFORE_S: float = 2.0
const UNTIE_AFTER_S: float = 1.0
## golpe-de-mar (2026-12-10): the rider holds on at the lashings this long before a swell lands.
const BRACE_BEFORE_S: float = 1.5
const SAFE_TILES: float = 0.3
## The tasks that work on a node of the island.
# agua-dulce: how long a leader's "ready but for a still" call stands for the still's owner.
const LAUNCH_WANTED_S: float = 10.0
## la-sequia: what a pasado stack weighs over a fresh one when the careful player picks what to use.
const PASADO_FIRST: float = 1000.0
const TARGET_TASKS: Array[StringName] = [&"pickup", &"palm", &"spot", &"blade", &"revive", &"work", &"mend", &"launch", &"still_take", &"still_down", &"distil", &"well", &"well_fix", &"heading", &"tie", &"boil", &"roast", &"craft", &"bed", &"inland"]
const POLICY_NAMES: PackedStringArray = ["attentive", "rusher", "idle", "novice"]
## la-huida (2026-12-12): a body a shore soldier chases runs to the nearest scrub or mangrove and
## crouches. Once the chase breaks the careful bot gets up and runs on to cover past the soldier's
## track reach (its patrol's `track_tiles` plus this margin) and hides there; the novice stays where
## it hid. Either then hides for HIDE_S before going back to its errands.
const SLIP_MARGIN_TILES: float = 2.0
const HIDE_S: float = 20.0
## los-cuatro: a hiding place is this many tiles clear of a point search's reach; it is checked
## again this often; under these meters the bot leaves its hiding place to drink or eat.
const LIE_LOW_MARGIN_TILES: float = 1.0
const LIE_LOW_NEAR_TILES: float = 4.0
const LIE_LOW_CHECK_S: float = 1.0
## los-cuatro: from the open, the nearest cover of any kind is taken over a clear one this many steps
## farther (out of sight first).
const LIE_LOW_DETOUR_TILES: int = 6
## los-cuatro: a bot hidden in cover the squad will search, with no clear cover to sneak to, looks again
## this often.
const LIE_LOW_RETRY_S: float = 5.0
const NO_CELL: Vector2i = Vector2i(-1, -1)
const RED_THIRST: float = 20.0
const RED_HUNGER: float = 15.0
## The novice explores in blocks of this many tiles a side.
const BLOCK_TILES: int = 10
const PATCH_TILES: int = 4
## la-medida: the two keepsakes a max-meta run carries (the ones that save a run most: a
## stand-up once a crossing, and 25% less raft damage).
const META_KEEPSAKES: Array[StringName] = [&"medalla_caridad", &"nudo_pescador"]
## la-pesca-del-bot: the spear the careful player makes at a bench to fish with.
const SPEAR_RECIPE: StringName = &"spear"
## Seconds of fishing an island gives at most, and seconds without a fish that end it there.
const FISH_BUDGET_S: float = 150.0
const FISH_DRY_S: float = 60.0
## Energy a spear strike wants in hand (the strike's own and a margin); the line costs none.
const SPEAR_ENERGY_AT: float = 10.0
## A fishing spot keeps this far from a creature that stings or pinches (an urchin field, a man o' war).
const FISH_HAZARD_TILES: float = 2.5
# Fishing for spares happens only by the raft: the bot stands within this many tiles of it and fishes
# from a cell as close, so it puts to sea the moment the wait ends. Measured on the careful veteran
# (`--meta=0`, seeds 1-40): spares fished across the island cost the walk back (12/40, against 25/40
# without fishing), and even 10 tiles away the launch came seconds late, after a patrol boat's sight
# or the night's raid (19/40).
const SPARES_NEAR_RAFT_TILES: float = 4.0
## A burning fire farther than this is not walked to just to roast.
const ROAST_FIRE_TILES: float = 20.0
## el-ciclon: the careful bot is in shelter this long before the storm key's hurricane comes in, on
## top of the walk there, and sets out no later than SHELTER_LEAD_S before it whatever the walk.
const SHELTER_MARGIN_S: float = 20.0
const SHELTER_LEAD_S: float = 40.0
## la-cama D9: a careful bot lies in the family's bed below this share of its maximum health, or with
## thirst, hunger or energy below this; after a no (a raid on) or a hit in the bed, it tries again this
## much later.
const BED_HEALTH_SHARE: float = 0.6
const BED_METER_BELOW: float = 50.0
const BED_AGAIN_S: float = 30.0
## bien-comio-y-dormio: a careful bot rests before the raft leaves below this share of its maximum
## health; below the second one it rests only while the launch has to wait. It gets up at the third, or
## with less night left than this (the launch wants the dark). After a no, it tries again this much later.
const HURT_SHARE: float = 0.6
const SCRATCHED_SHARE: float = 0.9
const MENDED_SHARE: float = 0.85
const REST_NIGHT_LEFT_S: float = 60.0
const REST_AGAIN_S: float = 20.0
## A bed for the night is made this near the fire.
const BED_FIRE_TILES: float = 3.0
const TIE_RECIPE: StringName = &"raft_amarrar"
const PIT_RECIPE: StringName = &"hueco_a_mano"
## el-ciclon: a pit by hand is dug only where no water lies within this many tiles: the surge climbs
## three rings and fills a pit it reaches.
const PIT_DRY_TILES: int = 3
## los-rayos: a strike marked this near sends every bot but the novice down in place until it falls
## (the bolt's splash is a tile; one more for the steps taken before it sees the mark).
const STRIKE_DUCK_TILES: float = 2.0
## el-hotel: a burning fire farther than this is not walked to just to boil water.
const BOIL_FIRE_TILES: float = 20.0


class Agent extends RefCounted:
	var peer: int = 1
	var body: PlayerBody
	var task: StringName = &""
	var target: Node2D = null
	var goal: Vector2 = Vector2.ZERO
	var path: Array[Vector2] = []
	var task_s: float = 0.0
	## A walk into a block nobody has walked is given up after this many seconds (0: no such walk).
	var explore_limit_s: float = 0.0
	var hold_s: float = 0.0
	## The game second until which a drink that could not be had is not tried for again mid-task.
	var dry_until_s: float = 0.0
	var arrived: bool = false
	var slot_id: StringName = &""
	var use_index: int = 0
	var count_before: int = 0
	var wait_s: float = 0.0
	var other: int = 0
	# At sea.
	var busy_until_s: float = 0.0
	var tied_for: float = -1.0
	var swim_since_s: float = -1.0
	var repath: bool = false
	var meter_s: float = 0.0
	## la-huida: walks its path at a run (a slip from a soldier).
	var running: bool = false
	## los-cuatro: walks its path crouched (sneaking through cover to a hiding place).
	var sneaking: bool = false
	## los-cuatro: the game second its hiding place is checked again.
	var check_at_s: float = 0.0
	## el-ciclon: the walk to the nearest roof in seconds, looked at again at `storm_check_s`.
	var storm_walk_s: float = INF
	var storm_check_s: float = -100.0
	## los-rayos: down in place for a strike marked near.
	var ducking: bool = false
	## el-hotel, la-pesca-del-bot: what a task is for (a fire lit to boil water or to roast rather than to
	## distil, fishing for spares rather than a need).
	var purpose: StringName = &""
	## la-cama: the game second the family's bed may be tried again after the keeper said no or a hit.
	var bed_again_s: float = -100.0
	## The recipe the raft job under way was opened for (a mend unless it is a fitting).
	var job_recipe: StringName = MEND
	## la-que-no-salio: how many of the things it took inland it has gone to pick up.
	var inland_picks: int = 0
	## bien-comio-y-dormio: the game second a rest may be tried again.
	var rest_again_s: float = -100.0
	## vale-la-pena: the task it does for a companion, dropped when the raft can leave.
	var mate_task: StringName = &""
	## la-iguana-no-manda: seconds it has stepped back, in this task, from something that never leaves its place.
	var dodge_s: float = 0.0


var policy: Policy = Policy.ATTENTIVE
## agua-dulce: -1 plays the policy's own knowledge of the water techniques (the careful player knows
## them, a first run does not), 0 never uses them, 1 always does (`--water=0|1`).
var water: int = -1
## Whether this run uses the still and distilling (set from `water` and the policy).
var knows_water: bool = false
## el-norte: false (the default), a careful player keeps waiting for its still's next cup while the
## sun is on it, and the norte's grey sky ends the wait (SolarStill.sunny). true (`--norte-hurry=1`,
## an experiment): it stops waiting for the cup as soon as the norte's first level comes (it still
## drinks, eats and picks up what is at hand).
var norte_hurry: bool = false
## el-recado: true (the default), a careful player that has heard the norte's first line sets no still
## whose first cup would come after the grey sky, and only waits for a cup due before it
## (NorteTuning.seconds_to_clouds), as a person who reads that line would. false (`--norte-read=0`,
## el-norte's old bot) waits for any cup due before nightfall.
var norte_read: bool = true
## la-pesca-del-bot: -1 plays the policy's own knowledge of fishing and roasting (the careful player
## and the rusher), 0 never fishes or roasts, 1 always does (`--fish=0|1`).
var fish: int = -1
## Whether this run fishes and roasts (set from `fish` and the policy).
var knows_fish: bool = false
## bien-comio-y-dormio: -1 plays the policy's own knowledge of resting a hurt off (the careful
## player), 0 never rests, 1 always does (`--rest=0|1`).
var rest: int = -1
## Whether this run rests (set from `rest` and the policy).
var knows_rest: bool = false
## la-que-no-salio: -1 the careful player walks to what somebody left far inland, takes one thing of it and
## fits it on the raft; 0 nobody does, 1 every policy (`--inland=0|1`).
var inland: int = -1
var players: int = 1
var run_seed: int = 1
## el-faro: the heading at a fork (the table's --heading): "first" keeps the deal's first offer and
## never turns the post, "main" turns to the stop's main line, a chain id turns to that chain when the
## fork offers it, "random" turns to an offer of its own dice, once per fork. el-manglar: choices
## joined by "+" are tried in order at each fork ("mangrove_maze+main": the mangrove at island 3,
## the main line at island 4); a fork none of them answers keeps the deal's first offer.
var heading: String = "first"
## el-canal-68: run flags the host sets as the run starts (the table's --flags), so a band measures
## what they change (pescador_radio: the Miami fisherman on the Strait).
var run_flags: PackedStringArray = []
## el-aire-de-todos: the oficio every player of the run has (a BackgroundData id). Empty: the first
## player is what a fresh install is, a Pescador, and the others have none.
var oficio: StringName = &""
## The odds that the rider answers one event at sea (a rock or debris, a leak, a fin, a squall, a
## piece of flotsam): the attentive and the rusher 0.85, the idle 0.
var skill: float = 0.85
var drink_at: float = 50.0
var eat_at: float = 40.0
var top_thirst: float = 85.0
var top_hunger: float = 70.0
## Energy under which a meal is fetched, and the energy the attentive leaves an island with.
var energy_at: float = 25.0
var top_energy: float = 50.0
## el-respiro: the energy a bot with nothing to eat stands still for.
var breathe_to: float = 20.0
## Above this in both hunger and thirst, food is not eaten for energy alone (the breather is free).
var spare_food_above: float = 70.0
var spare_drinks: int = 4
## Above 0 the bot knows only what has been within this many tiles of a player (about a screen):
## pick-ups, palms and drink spots it has not seen do not exist for it, and it walks to ground it
## has not seen when it wants something it knows no source of. 0: it knows the whole island.
var sight_tiles: float = 0.0
var spare_food: int = 2
## vale-la-pena: the companions who travel with the bot, by NPC id (the table's --companions): each joins
## beside it as the run starts, or on landing on an island of its own with "id:island" ("papo:3").
## The bot looks after them as a player who reads their badges does (`_care`).
var companions: PackedStringArray = []
var mend_to: float = 80.0
## Stops the run on arriving past this many islands (0: the whole run); the report's cause is
## "stopped" and `won` stays false.
var islands_limit: int = 0
## la-medida (2026-12-12): with `meta`, the run starts with the most the between-runs layer can
## give: Experiencia at its top level, every keepsake opened and the two in META_KEEPSAKES chosen,
## every skill carried to la-herencia's cap and every boost bought to its top rank. Written as the
## run's profile, so the shell applies it like a real install; the extra bodies of a party (no peer
## of their own offline) get the same carry straight from the host.
var meta: bool = false
## la-medida: the Experiencia level of a `meta` run; -1 is the top level. A careful player who
## lands loses two levels a landing, so a veteran's run is all the keepsakes, carry and boosts at a
## low level, and only a player who keeps losing reaches the top.
var meta_level: int = -1
## la-medida: the parts of the between-runs layer a `meta` run carries ("keepsakes", "carry",
## "boosts"); all three by default.
var meta_parts: PackedStringArray = ["keepsakes", "carry", "boosts"]
## la-medida: above -1, replaces the policy's `sight_tiles` (the table's --sight).
var sight: float = -1.0
## la-misma-mar: 0 the seas the run's seed deals, as in the game; any other number, the same islands with other
## seas (the table's --sea), so a count can tell the islands' share from the seas'.
var another_sea: int = 0
var log_events: bool = false
## With `log_events`: every task an agent starts is logged too.
var trace: bool = false
## The language the run is played in, "es" or "en": its settings file says so, as a player's does.
var language: String = "es"
## una-vuelta-mas: played with "Letra: grande", from the same file.
var large_letters: bool = false
## mijo-y-mija: the look the player picked ("body_woman:1:hair_6"), in that file too; "" is the seat's own.
var look: String = ""
## run-bot-movie: above 0, one engine frame is drawn (with the tree paused, like `_pump`) every this
## many game seconds, so Godot's movie writer records the run (tests/manual/run_bot_movie.tscn).
## 0 (the table's default) draws nothing between the bot's own pumps.
var frame_every_s: float = 0.0
## de-corrido: with frames drawn, the game waits after a frame while this answers true (a talk or a sign that
## whoever lent the shell opened is being read): frames go on, nothing simulates.
var reading: Callable = Callable()
## de-corrido: the people who only talk (the news, what is said at sea, the signs), and the ones the bot leaves
## out (the informer, the inspector, the smugglers...), step too: a diary of the screen is read with them.
var with_everybody: bool = false
## run-bot-movie: frames drawn on the run's last screen before the bot leaves it.
var hold_end_frames: int = 0
## a-dos-pantallas: the lent shell is already in a run, with a second game joined to it, and the engine steps that run as
## it steps any player's: the bot only decides, every `dt` of its seconds, and touches nobody's clock. Whoever holds
## the bot gives a friend's steps the intent it set on their body, for those steps are made in the friend's own game.
var live: bool = false
## a-dos-pantallas: whether the player of a peer (its argument) has something open to read, and so stands still.
var stands_still: Callable = Callable()

var shell: GameShell
## aguante: a shell to play in, on its title or its summary, instead of one made for this run. The
## bot starts the run as that screen does and leaves the shell as the run left it.
var lent_shell: GameShell = null
## aguante: halfway through this crossing (1 the first) the bot stops and leaves the run under way
## (0: never).
var quit_crossing: int = 0
## jalen-parejo: whether riders with nothing else to do pull the raft's ropes.
var pull_ropes: bool = true
var session: CoopSession
var sky: WorldSky
var agents: Array[Agent] = []
var game_s: float = 0.0
## The step now: LAND_STEP_S ashore, SEA_STEP_S on a crossing.
var dt: float = LAND_STEP_S
var report: Dictionary = {}

var _host: Node
var _land: AStarGrid2D
var _dry: AStarGrid2D
var _built: IslandLayout
var _claims: Dictionary[int, int] = {}
var _bad: Dictionary[int, bool] = {}
# la-jaba-llena: those of `_bad` that were only left because the bag had no room for them.
var _no_room: Dictionary[int, bool] = {}
var _useless: Dictionary[StringName, bool] = {}
var _stop: Dictionary = {}
var _stops: Array[Dictionary] = []
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _steps: int = 0
var _raid_was: bool = false
var _had_raft: bool = false
var _pinchers: Array[Creature] = []
var _pinchers_at: int = -100
# las-gaviotas: the posted gulls' nests (the lighthouse garden's pair), the step and island they were
# looked up on.
var _gull_nests: Array[Vector2] = []
var _gull_nests_at: int = -100
var _gull_nests_island: int = 0
# la-cantera: the hidden hazards that have come out on this island (instance id), kept clear of after.
var _shown_hazards: Dictionary[int, bool] = {}
# los-gemelos: the hazards standing in the water that the swimming grid already goes round (instance id).
var _swum_round: Dictionary[int, bool] = {}
## la-iguana-no-manda: the boas and crocodiles the walks already go round.
var _gone_round: Dictionary[int, bool] = {}
var _over: bool = false
var _stalled: String = ""
var _launch_tries_s: float = 0.0
var _leak_seen: Dictionary[int, float] = {}
var _rolled: Dictionary[String, bool] = {}
var _settings_path: String = ""
var _captures: int = 0
var _pump_wanted: bool = false
# The island the bot's grids were built for. A capture's scene runs on real frames, so its travel
# can land before or after `_settle` looks: the island itself is compared, not the index.
var _entered_id: int = 0
# The novice's knowledge of the island it stands on: nodes seen, blocks walked, and when it last looked.
var _known: Dictionary[int, bool] = {}
var _walked: Dictionary[Vector2i, bool] = {}
## el-novato: the patches of PATCH_TILES cells the bot has had in sight on this island.
var _sighted: Dictionary[Vector2i, bool] = {}
var _looked_at_s: float = -100.0
var _skipped_at_s: float = -100.0
var _stopped: bool = false
var _was_captive: Dictionary[int, bool] = {}
var _events: PackedStringArray = []
## los-cuatro (trace): what the patrol trace last saw of each boat's squad and each soldier, by
## instance id, and the boats whose alerts it listens to.
var _squad_was: Dictionary[int, int] = {}
var _leaving_was: Dictionary[int, bool] = {}
var _soldier_was: Dictionary[int, int] = {}
var _alert_heard: Dictionary[int, bool] = {}
## The use `_carried_source` chose for the slot it returned.
var _source_use: int = -1
# agua-dulce: the fires the bot lit (stepped by hand, like the stills), the game second before which
# no still is tried again after one could not be set, and what the techniques gave this run.
var _bot_fires: Array[Fire] = []
var _still_after_s: float = 0.0
# agua-dulce: each agent's own still on this island (peer -> still), taken down before the launch;
# when the launch's leader last found everything ready but a still standing.
var _still_of: Dictionary[int, SolarStill] = {}
# Where each agent's still stands, for the note when it is gone.
var _still_at: Dictionary[int, Vector2] = {}
var _launch_wanted_s: float = -100.0
# agua-dulce: thirst points restored by item id over the run.
var _drank: Dictionary[StringName, float] = {}
var _water_counts: Dictionary[String, int] = {"stills": 0, "still_cups": 0, "distilled": 0, "fires": 0, "well_cups": 0, "wells_fixed": 0, "boil_fires": 0, "boiled": 0, "raw_cups": 0, "sick": 0}
# los-rayos: each island's lightning as last read (keeper instance id -> strikes, hits), and how many
# times a bot went down for a strike marked near.
var _lightning: Dictionary[int, Vector2i] = {}
var _ducks: int = 0
# el-dron: each far island's drone as last read (keeper instance id -> passes, waves seen). No bot rule
# waves (design D11): the counts show it flew.
var _drones: Dictionary[int, Vector2i] = {}
## la-avioneta: per plane keeper, its passes and whether it saw the party.
var _planes: Dictionary[int, Vector2i] = {}
# el-concurso: each rocky key's radio contest as last read (keeper instance id -> shows aired, calls
# won). No bot rule calls (design D11): the counts show it aired.
var _contests: Dictionary[int, Vector2i] = {}
# la-cama: the stays whose family's bed a careful bot looked at after the storm (bed instance ids), the
# times a bot lay down in it and the whole days slept (each a restore).
var _beds: Dictionary[int, bool] = {}
var _cama_counts: Dictionary[StringName, int] = {&"slept": 0, &"restored": 0}
# la-lancha-de-las-seis: each lighthouse stay's passing launch as last read (creature instance id ->
# laps it came into sight for, reports), whether it was on its lap at the last step, whether its report
# stood at the last step on an island, the crossings launched on a standing report (radioed: they meet
# the cutter) and those the cutter ended caught. No bot rule is new (design D9): the bot takes cover from
# its lit beam as from any patrol's.
var _lanchas: Dictionary[int, Vector2i] = {}
# los-otros-balseros: each camp as last noted (camp instance id -> item id -> units its mates took).
var _camps_noted: Dictionary[int, Dictionary] = {}
# el-domino: whether the note of the run's box of dominoes was written.
var _domino_noted: bool = false
var _lancha_lapping: Dictionary[int, bool] = {}
var _aviso_stood: bool = false
var _radioed_at_sea: bool = false
var _lancha_counts: Dictionary[StringName, int] = {&"radioed": 0, &"caught": 0}
# la-jauria: the cells round the feral dogs' dens kept off the walking grids while their pack is
# unbroken, the dens already ringed (dog instance id), each dog's darts, bites and meals in the stay
# (dog instance id -> counts; a dog counts its bites afresh each dawn, so the bot adds them up from
# the last count it read, by dog), the hunts on a bot, the bots' waits in the shallows for them, and
# who was hunted last step (peer).
var _den_cells: Dictionary[Vector2i, bool] = {}
var _dens_ringed: Dictionary[int, bool] = {}
var _dog_counts: Dictionary[int, Vector3i] = {}
var _dog_bites_read: Dictionary[int, int] = {}
var _dog_hunts: int = 0
var _dog_waits: int = 0
var _was_hunted: Dictionary[int, bool] = {}
# la-desembocadura: the run's bull sharks (shark instance id -> its strikes), the circles they began
# on a bot, the bots' runs for land from them, and who was circled last step (peer).
var _bull_strikes: Dictionary[int, int] = {}
var _bull_circles: int = 0
var _bull_escapes: int = 0
var _bull_circled: Dictionary[int, bool] = {}
# la-balsa-en-la-sala: the run's set-piece sites that stood (site instance id -> closed), and the
# set-piece panels the host's HUD opened (no bot rule uses one: a press there is a stray).
var _set_pieces: Dictionary[int, bool] = {}
var _set_piece_panels: int = 0
## el-canal-68: the crossings whose plan held the Miami fisherman.
var _fisherman_crossings: int = 0
## el-apagon: the generators that stood this run (instance id -> [starts, cuts, fixes], the host's
## counters); no bot rule starts one, so a start is news.
var _generators: Dictionary[int, Array] = {}
# el-faro: the offer the "random" heading drew at each fork, by the stop's index.
var _random_heading: Dictionary[int, StringName] = {}
var _next_frame_s: float = 0.0
# la-pesca-del-bot: what fishing and roasting gave this run; the seconds fished on this island, the
# seconds since its last fish, the game second before which it is not tried again, the cells where
# the hand did nothing, and the ids that came off the sticks roasted.
## cada-cosa-sirve: per item id, units laid on the islands' ground as the party landed, taken into a bag,
## spent out of one, and still lying as the party left ({id: {laid, taken, spent, lying}}).
var _items: Dictionary[StringName, Dictionary] = {}
var _bags: Dictionary[int, Dictionary] = {}
var _food_counts: Dictionary[String, int] = {"spears": 0, "fish_line": 0, "fish_spear": 0, "fish_s": 0, "roasted": 0, "roast_fires": 0, "ate_raw": 0, "ate_roasted": 0}
var _fish_s: float = 0.0
var _fished_s: float = 0.0
var _fish_dry_s: float = 0.0
var _fish_after_s: float = 0.0
var _bad_cells: Dictionary[Vector2i, bool] = {}
var _roasted_ids: Dictionary[StringName, bool] = {}
var _roast_after_s: float = 0.0
# la-que-no-salio: things stood inland, taken from, and fittings made of them.
var _inland_counts: Dictionary[StringName, int] = {&"taken": 0, &"fitted": 0}
# vale-la-pena: the companions still to join (NPC id -> island), what the run did with each (NPC id ->
# counts and how it ended), the errands run for them on this island and the seconds a launch waited.
var _mates_due: Dictionary[StringName, int] = {}
var _mate_counts: Dictionary[StringName, Dictionary] = {}
var _mate_errands: int = 0
var _mate_wait_s: float = 0.0
# bien-comio-y-dormio: what resting gave this run: times it lay down, seconds of it, the health that
# came back lying down, hot food eaten for a hurt, and fires lit to sleep by.
var _rest_counts: Dictionary[String, float] = {"siestas": 0.0, "nights": 0.0, "rest_s": 0.0, "healed": 0.0, "meals": 0.0, "fires": 0.0}


static func policy_of(name: String) -> Policy:
	return maxi(POLICY_NAMES.find(name), 0) as Policy


## Plays one whole run under `host` (a node in the tree) and returns the report:
## {seed, policy, players, won, cause, game_s, islands, stops: [{index, id, ashore_s, sea_s,
## min_thirst, min_hunger, min_health, raft_in, raft_out, mends, built, raids, seen}], mends,
## builds, captures, left: {item id: units}, alive, stalled}.
func play(host: Node, with_seed: int, with_policy: Policy, with_players: int = 1) -> Dictionary:
	_host = host
	run_seed = with_seed
	policy = with_policy
	players = clampi(with_players, 1, NetPeers.MAX_PLAYERS)
	_apply_policy()
	if sight >= 0.0:
		sight_tiles = sight
	knows_water = policy == Policy.ATTENTIVE if water < 0 else water == 1
	knows_fish = (policy == Policy.ATTENTIVE or policy == Policy.RUSHER) if fish < 0 else fish == 1
	knows_rest = policy == Policy.ATTENTIVE if rest < 0 else rest == 1
	await _start()
	while not _over:
		await _ashore()
		if _over:
			break
		await _pump(2)
		if _over:
			break
		await _at_sea()
		await _settle()
	_finish()
	if hold_end_frames > 0:
		await _pump(hold_end_frames)
	await _end()
	return report


func _apply_policy() -> void:
	match policy:
		Policy.RUSHER:
			energy_at = 10.0
			top_energy = 0.0
			drink_at = 30.0
			eat_at = 20.0
			top_thirst = 0.0
			top_hunger = 0.0
			spare_drinks = 0
			spare_food = 0
			# tuning-pass-1: the rusher heeds the raft's orange warning (under 50), no more.
			mend_to = CrossingTuning.standard().launch_warn_below
		Policy.NOVICE:
			# A first run, as a guess: the player reacts when the HUD shouts (a meter in its red, the
			# raft's orange warning), carries nothing spare, misses more at sea, and knows only the
			# ground they have walked. They are not careless: they hide from a patrol and wait out a raid.
			energy_at = 10.0
			top_energy = 0.0
			drink_at = 35.0
			eat_at = 25.0
			top_thirst = 0.0
			top_hunger = 0.0
			spare_drinks = 0
			spare_food = 0
			skill = 0.6
			mend_to = CrossingTuning.standard().launch_warn_below
			sight_tiles = 11.0
		Policy.IDLE:
			energy_at = 0.0
			top_energy = 0.0
			skill = 0.0
			drink_at = 15.0
			eat_at = 5.0
			top_thirst = 0.0
			top_hunger = 0.0
			spare_drinks = 0
			spare_food = 0
			mend_to = 0.0


# --- the run ------------------------------------------------------------------------------------

func _start() -> void:
	seed(run_seed)
	_dice.seed = hash([run_seed, "run-bot", int(policy), players])
	_settings_path = UserTmp.path("run_bot_%d_%d_%d.cfg" % [run_seed, int(policy), players])
	var perfil: Perfil = null
	if lent_shell != null:
		shell = lent_shell
	else:
		var config := ConfigFile.new()
		config.set_value("player", "name", "Yuni")
		config.set_value("player", "name_asked", true)
		if not oficio.is_empty():
			config.set_value("player", "background", String(oficio))
		config.set_value("display", "fullscreen", false)
		config.set_value("text", "language", language)
		if large_letters:
			config.set_value("text", "size", Letra.Size.LARGE)
		config.set_value("player", "pinta", look)
		config.save(_settings_path)
		perfil = _meta_profile()
		shell = SHELL_SCENE.instantiate() as GameShell
		shell.settings_path = _settings_path
		_host.add_child(shell)
	if live:
		_start_live()
		return
	shell.seed_source = func() -> int: return run_seed
	shell.clock = func() -> float: return game_s
	if shell.screen is SummaryScreen:
		(shell.screen as SummaryScreen).restart_requested.emit()
	elif (shell.screen as TitleScreen).go_on.visible:
		# la-pausa-larga: a lent shell that keeps its runs goes on with the one it has, in this call once its
		# islands are made (en-un-dos-por-tres).
		IslandSource.settle()
		(shell.screen as TitleScreen).go_on_requested.emit()
	else:
		(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	sky = WeatherManager.sky
	sky.weather.set(&"_rng", _seeded("weather"))
	shell.another_sea = another_sea
	session = shell.session
	session.clock = func() -> float: return game_s
	for flag: String in run_flags:
		session.run_record.set_flag(StringName(flag))
	for who: String in companions:
		_mates_due[StringName(who.get_slice(":", 0))] = maxi(int(who.get_slice(":", 1)), 1) if who.contains(":") else 1
	for peer: int in range(2, players + 1):
		session.call(&"_add_player", peer)
	for peer: int in session.peer_ids():
		var agent := Agent.new()
		agent.peer = peer
		agent.body = session.body(peer)
		agent.body.player_input.enabled = false
		agent.body.auto_advance = false
		agents.append(agent)
		if not oficio.is_empty() and peer != 1:
			Oficio.of(agent.body).set_background(oficio)
		if perfil != null and peer != 1:
			Recuerdos.equip(agent.body, Recuerdos.checked(perfil.chosen()))
			Herencia.apply(agent.body, perfil.carried_row(), perfil.taught_recipes)
			Puntos.apply(agent.body, Puntos.checked(Puntos.to_list(perfil)))
	shell.island.call(&"_on_party_check")
	shell.hud.set_piece_panel.opened.connect(func() -> void: _set_piece_panels += 1)
	await _pump(2)
	_enter_island()


# a-dos-pantallas: the run began on the lobby's own screen, with everybody in it.
func _start_live() -> void:
	sky = WeatherManager.sky
	session = shell.session
	for flag: String in run_flags:
		session.run_record.set_flag(StringName(flag))
	_call_the_roll()
	_enter_island()


# a-dos-pantallas: who plays now: a friend who came in is one more, one who left is none.
func _call_the_roll() -> void:
	for agent: Agent in agents.duplicate():
		if not is_instance_valid(agent.body) or session.body(agent.peer) != agent.body:
			agents.erase(agent)
	for peer: int in session.peer_ids():
		if _agent_of(peer) != null or session.body(peer) == null:
			continue
		var agent := Agent.new()
		agent.peer = peer
		agent.body = session.body(peer)
		agent.body.player_input.enabled = false
		agents.append(agent)
	players = maxi(players, agents.size())


# a-dos-pantallas: the game goes on by itself until `dt` of its seconds have passed since the bot last decided.
func _let_it_run() -> void:
	var until_s: float = game_s + dt - 0.000001
	while game_s < until_s and not _over:
		await _one_of_its_steps()


func _one_of_its_steps() -> void:
	await _host.get_tree().physics_frame
	game_s += _host.get_physics_process_delta_time()
	if is_instance_valid(shell):
		session = shell.session
	_over = _over or not is_instance_valid(shell) or shell.flow != GameShell.Flow.RUN or session == null


# la-medida: with `meta`, writes the run's profile at the top of every between-runs layer and
# returns it (null without `meta`).
func _meta_profile() -> Perfil:
	if not meta:
		return null
	var perfil := Perfil.new(Perfil.path_beside(_settings_path))
	perfil.experiencia_level = Experiencia.tuning().max_level if meta_level < 0 else Experiencia.clamp_level(meta_level)
	perfil.runs = 1
	if meta_parts.has("keepsakes"):
		for keepsake: KeepsakeData in Recuerdos.all():
			perfil.keepsakes.append(String(keepsake.id))
		for id: StringName in META_KEEPSAKES:
			perfil.chosen_keepsakes.append(String(id))
	if meta_parts.has("carry"):
		var practica := PracticaTuning.standard()
		var top_xp: int = practica.xp_for(Experiencia.tuning().carry_cap_level)
		for skill: DataEnums.Skill in practica.skills:
			perfil.carried_xp[int(skill)] = top_xp
		# fruta-roja: a veteran's profile has named every plant.
		for plant: ItemData in PlantLooks.plants():
			perfil.plants.append(String(plant.id))
	if meta_parts.has("boosts"):
		var puntos := Puntos.tuning()
		for boost: StringName in puntos.boosts:
			perfil.boost_ranks[String(boost)] = puntos.max_rank.get(boost, 0)
	perfil.save()
	return perfil


func _seeded(what: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([run_seed, what])
	return rng


# run-bot-movie: draws a frame when the game time has reached the next one.
func _watch() -> void:
	if frame_every_s <= 0.0 or game_s < _next_frame_s:
		return
	_next_frame_s = game_s + frame_every_s - 0.000001
	await _pump(1)
	while not _over and reading.is_valid() and reading.call():
		await _pump(1)


# Engine frames with the tree paused: deferred calls and queued frees run, nothing simulates.
func _pump(frames: int) -> void:
	if live:
		for i: int in frames:
			await _one_of_its_steps()
		return
	var tree := _host.get_tree()
	for i: int in frames:
		tree.paused = true
		await tree.process_frame
		tree.paused = false
	if is_instance_valid(shell):
		session = shell.session
	_over = _over or not is_instance_valid(shell) or shell.flow != GameShell.Flow.RUN or session == null


func _finish() -> void:
	_close_stop()
	var travel: IslandTravel = shell.travel if is_instance_valid(shell) else null
	var won: bool = travel != null and travel.landed
	var alive: int = 0
	var cause: String = ""
	var left: Dictionary = {}
	for agent: Agent in agents:
		if not is_instance_valid(agent.body):
			continue
		if agent.body.meters.dead:
			cause = String(agent.body.meters.death_cause)
		else:
			alive += 1
			if won:
				for slot: InventorySlot in agent.body.inventory.slots:
					if not slot.item_id.is_empty():
						left[slot.item_id] = int(left.get(slot.item_id, 0)) + slot.count
	if won:
		cause = "landed"
	elif cause.is_empty() and is_instance_valid(shell) and not shell.crossing_results.is_empty() and (shell.crossing_results.back() as CrossingResult).caught:
		# el-estrecho: caught on the final crossing, the run ends sent back (devuelto).
		cause = "devuelto"
	elif not _stalled.is_empty():
		cause = "stalled: " + _stalled
	elif _stopped:
		cause = "stopped"
	_food_counts["fish_s"] = roundi(_fished_s)
	var mends: int = 0
	var builds: int = 0
	for stop: Dictionary in _stops:
		mends += int(stop["mends"])
		builds += int(stop["built"])
	report = {
		"seed": run_seed, "policy": POLICY_NAMES[int(policy)], "players": players, "won": won,
		"cause": cause, "game_s": game_s, "islands": _stops.size(), "stops": _stops, "mends": mends,
		"builds": builds, "captures": _captures, "left": left, "alive": alive,
		"stalled": not _stalled.is_empty(), "events": _events, "water": _water_counts.duplicate(), "drank": _drank.duplicate(),
		"food": _food_counts.duplicate(), "items": _items.duplicate(true),
		"lightning": _lightning_counts(), "dogs": _dog_report(), "bull": _bull_report(),
		"set_pieces": _set_piece_report(), "generators": _generator_report(), "drones": _drone_report(), "planes": _plane_report(), "contests": _contest_report(), "cama": _cama_report(), "rest": _rest_counts.duplicate(), "inland": _inland_counts.duplicate(), "lancha": _lancha_report(),
		"mates": _mate_counts.duplicate(true),
		"fisherman": {"flags": ",".join(run_flags), "crossings": _fisherman_crossings},
	}


# cada-cosa-sirve: what lies on the island's ground now, added to one column of the tally.
func _tally_ground(column: StringName) -> void:
	if not is_instance_valid(session) or not is_instance_valid(session.pickups):
		return
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion():
			_tally(item.item_id, column, item.count)


# One player's bag against the last step's: what it gained is `taken` (picked up, made or given),
# what it lost is `spent` (used, built with, dropped or lost).
func _tally_bag(peer: int, bag: Inventory) -> void:
	var now: Dictionary[StringName, int] = {}
	for slot: InventorySlot in bag.slots:
		if not slot.item_id.is_empty():
			now[slot.item_id] = now.get(slot.item_id, 0) + slot.count
	var before: Dictionary = _bags.get(peer, {})
	for id: StringName in now:
		_tally(id, &"taken", maxi(now[id] - int(before.get(id, 0)), 0))
	for id: StringName in before:
		_tally(id, &"spent", maxi(int(before[id]) - now.get(id, 0), 0))
	_bags[peer] = now


func _tally(id: StringName, column: StringName, count: int) -> void:
	if count <= 0:
		return
	var row: Dictionary = _items.get_or_add(id, {})
	row[column] = int(row.get(column, 0)) + count


func _end() -> void:
	if lent_shell != null:
		return
	if is_instance_valid(shell):
		shell.back_to_title()
		shell.queue_free()
	var tree := _host.get_tree()
	await tree.process_frame
	await tree.process_frame
	WeatherManager.stop()
	if FileAccess.file_exists(_settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_settings_path))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(_settings_path)))
	var perfil: String = Perfil.path_beside(_settings_path)
	if FileAccess.file_exists(perfil):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil))


func _note(text: String) -> void:
	if log_events:
		_events.append("%6.0f %s" % [game_s, text])


# --- one step of the simulation -----------------------------------------------------------------

func _step() -> void:
	var delta: float = dt
	_steps += 1
	if live:
		_read_lanchas()
		_bot_fires = _bot_fires.filter(func(fire: Variant) -> bool: return is_instance_valid(fire) and not (fire as Fire).is_queued_for_deletion())
		_measure(delta)
		return
	game_s += delta
	sky.advance(delta)
	for agent: Agent in agents:
		var body := agent.body
		if not is_instance_valid(body):
			continue
		body.advance(delta)
		# The meters and the work (PlayerBody._tick_meters) once a second: their rules are rates.
		agent.meter_s += delta
		if agent.meter_s >= METER_STEP_S - 0.000001:
			body.call(&"_tick_meters", agent.meter_s)
			agent.meter_s = 0.0
		# cada-oficio-cumple: the Músico's meter and his songs (their own frame is paused with the tree).
		var sabor := Sabor.of(body)
		if sabor != null:
			sabor.step(delta)
		body.spot_shown = body.spot_fraction()
	var spawner := session.get_node_or_null(^"Creatures")
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature != null and not creature.is_queued_for_deletion():
			creature.advance(delta)
	if spawner != null:
		spawner.call(&"_physics_process", delta)
	_read_lanchas()
	# agua-dulce: the stills and the fires the bot lit, stepped like the creatures (the tree is
	# paused); a pot's hot flag follows its fire, as the host's physics frame sets it.
	for node: Node in session.entities.get_children():
		var still := node as SolarStill
		if still != null and not still.is_queued_for_deletion():
			still.advance(delta)
	# el-faro: the wells' buckets, stepped the same way.
	for node: Node in session.get_children():
		var well := node as Well
		if well != null and not well.is_queued_for_deletion():
			well.advance(delta)
	# los-rayos: the storm key's lightning, stepped the same way (its marks fall, then a new one).
	var lightning := LightningKeeper.of(session)
	if lightning != null and not lightning.is_queued_for_deletion():
		lightning.step(delta)
		_lightning[lightning.get_instance_id()] = Vector2i(lightning.strikes, lightning.hits)
	# el-dron: the drone over a far island, stepped the same way; the bot never waves at it.
	var drone := DroneKeeper.of(session)
	if drone != null and not drone.is_queued_for_deletion():
		drone.step(delta)
		var drone_counts := Vector2i(drone.passes, drone.waves_seen)
		if _drones.get(drone.get_instance_id(), Vector2i.ZERO) != drone_counts:
			_note("drone passes %d seen %d" % [drone_counts.x, drone_counts.y])
		_drones[drone.get_instance_id()] = drone_counts
	# las-noventa-millas: the last tide over the final bar, whose clock the paused tree holds. Without
	# it a loose raft there never floated off and the bar stood for good (el-novato, 2026-12-22).
	var tide := TideKeeper.of(session)
	if tide != null and not tide.is_queued_for_deletion():
		var stood: int = tide.bar_step
		tide.advance_bar(delta)
		if tide.bar_step != stood:
			_note("the bar floods, step %d of %d" % [tide.bar_step, tide.bar_steps()])
	# la-avioneta: the patrol plane over a mid or far island, stepped the same way; the bot does not hide.
	var plane := AvionetaKeeper.of(session)
	if plane != null and not plane.is_queued_for_deletion():
		plane.step(delta)
		var plane_counts := Vector2i(plane.passes, 1 if plane.seen else 0)
		if _planes.get(plane.get_instance_id(), Vector2i.ZERO) != plane_counts:
			_note("plane passes %d seen %d" % [plane_counts.x, plane_counts.y])
		_planes[plane.get_instance_id()] = plane_counts
	# el-concurso: the radio contest at El Loco's cave, stepped the same way; the bot never calls.
	var contest := ConcursoKeeper.of(session)
	if contest != null and not contest.is_queued_for_deletion():
		contest.step(delta)
		var contest_counts := Vector2i(contest.shows, contest.calls_won)
		if _contests.get(contest.get_instance_id(), Vector2i.ZERO) != contest_counts:
			_note("contest aired %d won %d" % [contest_counts.x, contest_counts.y])
		_contests[contest.get_instance_id()] = contest_counts
	# la-humareda: someone else's signal fire, stepped the same way, its fire burning down with the bot's
	# own; the bot never puts it out, and launches whenever no boat sees it (a squad out for the fire).
	var humareda := Humareda.of(session)
	if humareda != null and not humareda.is_queued_for_deletion():
		var humo_before := Vector4i(int(humareda.was_lit()), int(humareda.busy), int(humareda.went_unseen), humareda.hurried)
		humareda.step(delta)
		var humo_now := Vector4i(int(humareda.was_lit()), int(humareda.busy), int(humareda.went_unseen), humareda.hurried)
		if humo_before.x == 0 and humo_now.x == 1 and humareda.fire != null:
			_bot_fires.append(humareda.fire)
		if humo_now != humo_before:
			_note("humareda lit %d busy %d unseen %d hurried %d at %s" % [humo_now.x, humo_now.y, humo_now.z, humo_now.w, Vector2i(humareda.fire_px / 16.0)])
	# la-chalupa: the patrol dinghy left alone while its squad searches, stepped the same way; the bot
	# never steals it (it launches only its raft), so its notes count how often the chance comes.
	var chalupa := Chalupa.of(session)
	if chalupa != null and not chalupa.is_queued_for_deletion():
		var dinghy_before := Vector3i(int(chalupa.was_left()), int(chalupa.back), int(chalupa.stolen))
		chalupa.step(delta)
		var dinghy_now := Vector3i(int(chalupa.was_left()), int(chalupa.back), int(chalupa.stolen))
		if dinghy_now != dinghy_before:
			_note("chalupa left %d back %d stolen %d at %s" % [dinghy_now.x, dinghy_now.y, dinghy_now.z, Vector2i(chalupa.dinghy_px / 16.0)])
	# el-chapuzon: the patrol that stops, stepped the same way; the bot is not taught to rob the boat, so
	# its notes count how often the boat anchors, how it ends and whether the crew saw a bot.
	var chapuzon := Chapuzon.of(session)
	if chapuzon != null and not chapuzon.is_queued_for_deletion():
		var anchor_before := Vector3i(int(chapuzon.was_anchored()), int(chapuzon.over), int(chapuzon.robbed))
		chapuzon.step(delta)
		var anchor_now := Vector3i(int(chapuzon.was_anchored()), int(chapuzon.over), int(chapuzon.robbed))
		if anchor_now != anchor_before:
			_note("chapuzon anchored %d over %d robbed %d ended %s at %s" % [anchor_now.x, anchor_now.y, anchor_now.z, String(chapuzon.ending), Vector2i(chapuzon.anchor_px / 16.0) if chapuzon.was_anchored() else Vector2i(-1, -1)])
	# los-otros-balseros: the camp's mates, stepped the same way (its role steps in _physics_process); the
	# bot neither trades, helps nor robs, so its notes count the camps and what they took from the island.
	var keeper := NpcKeeper.of(session)
	_step_mates(keeper, delta)
	if with_everybody:
		_step_everybody(keeper, delta)
	if keeper != null and not keeper.is_queued_for_deletion() and keeper.balseros != null:
		keeper.balseros.step(delta)
		for id: StringName in keeper.cells_placed():
			var camp := keeper.balseros.camp_of(id)
			if camp != null and (not _camps_noted.has(camp.get_instance_id()) or _camps_noted[camp.get_instance_id()] != camp.taken):
				_camps_noted[camp.get_instance_id()] = camp.taken.duplicate()
				_note("balseros camp on island %d of %d took %s" % [camp.index, camp.looks.size() + 1, camp.taken])
	# el-domino: the bot never deals (it picks up only what serves its meters and its raft), so the box
	# of dominoes only lies at camp; its note says which runs had one, and on which island.
	if not _domino_noted and session.run_record != null and session.run_record.has_flag(DominoTuning.standard().flag):
		_domino_noted = true
		_note("dominoes box laid on island %d" % (shell.travel.history.current_index() if is_instance_valid(shell) and shell.travel != null else -1))
	# la-cama: the rest keeper, stepped the same way while a bot lies in the family's bed (no other rule
	# rests, so every other stay steps as before). bien-comio-y-dormio: and on every step of a run whose
	# player rests its hurts off.
	_step_bed_rest(delta)
	# el-norte: the list is pruned through an untyped loop first. A fire freed with the island
	# (a crossing under way) cannot be assigned to a typed loop variable, and the script error
	# repeated every frame without ever reaching the crossing's own step (seed 11, at sea).
	var lit: Array[Fire] = []
	for item: Variant in _bot_fires:
		if is_instance_valid(item) and not (item as Fire).is_queued_for_deletion():
			lit.append(item as Fire)
	_bot_fires = lit
	for fire: Fire in lit.duplicate():
		if not is_instance_valid(fire) or fire.is_queued_for_deletion():
			continue
		fire.advance(delta)
		if is_instance_valid(fire) and not fire.is_queued_for_deletion() and fire.pot != null:
			fire.pot.hot = fire.pot.is_hot()
	# a-la-brasa: the sticks over every burning fire roast (their own frame is paused with the tree).
	# el-hotel: and boil the pool water put on them.
	for node: Node in session.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var burning := node as Fire
		if burning != null and not burning.is_queued_for_deletion() and burning.roast != null:
			burning.roast.advance(delta)
	if session.capture != null:
		session.capture.call(&"_physics_process", delta)
	# sin-gasolina: who was rowed away waits to be set ashore again.
	SinGasolina.of(session).call(&"_physics_process", delta)
	for node: Node in shell.crossings.duplicate():
		if is_instance_valid(node):
			(node as Crossing).advance(delta)
	_measure(delta)
	if trace:
		_trace_patrol()
	if trace and _steps % 300 == 0:
		var sp := session.get_node_or_null(^"Creatures") as CreatureSpawner
		if sp != null and sp.raid.state != RaidDirector.Stage.IDLE:
			var states: PackedStringArray = []
			for r: Creature in sp.raid.raiders():
				states.append("%s@%s" % [r.state_id, Vector2i(r.position / 16.0)])
			_note("RAIDERS state %d home %s nest %s: %s" % [sp.raid.state, sp.raid.get(&"_called_home"), Vector2i(sp.raid.nest.position / 16.0), ",".join(states)])
		for still: SolarStill in _stills():
			_note("STILL %s cell %s cups %d sun %.0f sunny %s phase %d rain %s" % [still.name, still.cell(), still.cups, still.sun_s, still.sunny(), still.climate.phase if still.climate != null else -1, still.climate.rain if still.climate != null else false])
		for agent: Agent in agents:
			var b := agent.body
			_note("STATUS %d task %s arrived %s hold %.1f thirst %.0f hunger %.0f health %.0f energy %.0f downed %s captive %s left %s seen %s phase %d raid %s cell %s terrain %d" % [agent.peer, agent.task, agent.arrived, agent.hold_s, b.meters.thirst, b.meters.hunger, b.meters.health, b.meters.energy, b.downed, b.captive, session.has_left(agent.peer), LaunchSight.seen_in(session, b.global_position) != null, sky.clock.phase(), _raid_on(), b.cell(), session.terrain.terrain_at(b.cell())])
	if game_s >= DEADLINE_S and _stalled.is_empty():
		_stalled = "deadline on island %d (%s)" % [int(_stop.get("index", 0)), _describe()]
		_over = true
	if shell.flow != GameShell.Flow.RUN:
		_over = true


# los-cuatro (trace): the patrol's side of a raid, for reading why a party is caught: each alert
# (cause, where, the nearest body and what it was doing), each squad landing and leaving (its search
# time, latest capture and the free players left), and each soldier's chase (whom, what they were
# doing, on what ground, hidden or not, found by a point search or seen).
func _trace_patrol() -> void:
	for boat: Creature in LaunchSight.boats_of(session):
		var route := boat.brain as PatrolRoute
		if route == null:
			continue
		var id: int = boat.get_instance_id()
		if not _alert_heard.has(id):
			_alert_heard[id] = true
			boat.patrol_alerted.connect(func(cause: StringName, at_px: Vector2) -> void:
				_note("ALERT boat %d cause %s at %s state %d %s" % [route.member_index, cause, _cell(at_px), boat.state_id, _nearest_body(at_px)]))
		var was: int = _squad_was.get(id, PatrolRoute.Squad.NONE)
		if boat.squad_state != was:
			_squad_was[id] = boat.squad_state
			var world := boat.world
			match boat.squad_state:
				PatrolRoute.Squad.ROWING_IN:
					_note("SQUAD boat %d rows in (cause %s) boats %d vigilance %d phase %d age %.0f stay %.0f landing %s" % [route.member_index, route.get(&"_dock_cause"), LaunchSight.boats_of(session).size(), boat.vigilance, sky.clock.phase(), world.island_age_s if world != null else -1.0, world.stay_s if world != null else -1.0, boat.landing])
				PatrolRoute.Squad.ASHORE:
					_note("SQUAD boat %d ashore: search %.0f s, %d points" % [route.member_index, route.plan.search_duration_s if route.plan != null else 0.0, route.plan.points.size() if route.plan != null else 0])
				PatrolRoute.Squad.ROWING_OUT:
					_note("SQUAD boat %d rows out with %d" % [route.member_index, route.seated.size()])
				PatrolRoute.Squad.NONE:
					_note("SQUAD boat %d back aboard" % route.member_index)
		var leaving: bool = route.squad_leaving()
		if leaving and not _leaving_was.get(id, false) and route.plan != null:
			_note("SQUAD boat %d leaves at %.0f s (last capture %.0f s, %d free)" % [route.member_index, route.plan.elapsed_s, route.plan.last_capture_s, route.free_on_island()])
		_leaving_was[id] = leaving
		for soldier: Creature in route.soldiers:
			if not is_instance_valid(soldier):
				continue
			var brain := soldier.brain as SearchCapture
			var sid: int = soldier.get_instance_id()
			if brain.state != _soldier_was.get(sid, -1):
				_soldier_was[sid] = brain.state
				if brain.state == SearchCapture.State.CHASE and is_instance_valid(brain.target):
					var agent := _agent_of_body(brain.target)
					_note("SPOT soldier %d -> peer %d task %s terrain %d stealth %d gap %.1f found %s" % [brain.index, agent.peer if agent != null else 0, agent.task if agent != null else &"?", session.terrain.terrain_at(brain.target.cell()), brain.target.stealth_state, soldier.position.distance_to(brain.target.global_position) / TILE, brain.get(&"_found_px") != SearchCapture.NO_FIND])


# The body nearest `at_px`: "peer N (task, tiles, terrain)".
func _nearest_body(at_px: Vector2) -> String:
	var best: Agent = null
	for agent: Agent in agents:
		if not is_instance_valid(agent.body) or agent.body.left_island or agent.body.meters.dead:
			continue
		if best == null or agent.body.global_position.distance_to(at_px) < best.body.global_position.distance_to(at_px):
			best = agent
	if best == null:
		return "nobody"
	return "peer %d (%s, %.1f tiles, terrain %d, stealth %d)" % [best.peer, best.task, best.body.global_position.distance_to(at_px) / TILE, session.terrain.terrain_at(best.body.cell()), best.body.stealth_state]


func _describe() -> String:
	var parts: PackedStringArray = []
	for agent: Agent in agents:
		parts.append("%d:%s" % [agent.peer, agent.task])
	return ",".join(parts)


func _measure(delta: float) -> void:
	if _stop.is_empty():
		return
	var at_sea: bool = not shell.crossings.is_empty()
	_stop["sea_s" if at_sea else "ashore_s"] += delta
	# bien-comio-y-dormio: the health they put to sea with is the last one read ashore.
	if not at_sea:
		_stop["health_out"] = _lowest_health()
	for agent: Agent in agents:
		var body := agent.body
		if not is_instance_valid(body) or body.meters.dead:
			continue
		var captive: bool = body.captive or body.taken
		if captive and not _was_captive.get(agent.peer, false):
			_captures += 1
			_stop["captures"] += 1
			_note("peer %d captured (%s, terrain %d, stealth %d)" % [agent.peer, agent.task, session.terrain.terrain_at(body.cell()), body.stealth_state])
			# The whole-party check and the capture scene are deferred: give them a frame.
			_pump_wanted = true
		_was_captive[agent.peer] = captive
		_stop["min_thirst"] = minf(_stop["min_thirst"], body.meters.thirst)
		_stop["min_hunger"] = minf(_stop["min_hunger"], body.meters.hunger)
		_stop["min_health"] = minf(_stop["min_health"], body.meters.health)
		if not at_sea:
			_stop["land_thirst"] = minf(_stop["land_thirst"], body.meters.thirst)
			_stop["land_health"] = minf(_stop["land_health"], body.meters.health)
		_tally_bag(agent.peer, body.inventory)


# The lowest health of the living bodies.
func _lowest_health() -> float:
	var lowest: float = 100.0
	for agent: Agent in agents:
		if is_instance_valid(agent.body) and not agent.body.meters.dead:
			lowest = minf(lowest, agent.body.meters.health)
	return lowest


func _enter_island() -> void:
	_close_stop()
	var island: SandbarIsland = shell.island
	_entered_id = island.get_instance_id()
	_built = island.built
	_land = AStarGrid2D.new()
	_land.region = Rect2i(Vector2i.ZERO, _built.size)
	_land.cell_size = Vector2.ONE
	_land.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_land.default_compute_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
	_land.default_estimate_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
	_land.update()
	for y: int in _built.size.y:
		for x: int in _built.size.x:
			var cell := Vector2i(x, y)
			var ground: DataEnums.Terrain = _built.terrain.terrain_at(cell)
			_land.set_point_solid(cell, not IslandLayout.WALKABLE.has(ground))
			# Wading is swimming (3 energy a second): only where there is no way round.
			if TerrainQuery.is_water(ground):
				_land.set_point_weight_scale(cell, 12.0)
			# el-manglar: the roots halve the walk, so a way through them costs what it takes.
			elif MovementModel.ground_factor(ground) < 1.0:
				_land.set_point_weight_scale(cell, 1.0 / MovementModel.ground_factor(ground))
			# el-casco-por-dentro: a rotten plate is crossed crouched, so it costs what that takes.
			elif ground == DataEnums.Terrain.ROTTEN_DECK:
				_land.set_point_weight_scale(cell, MovementModel.WALK_SPEED / MovementModel.CROUCH_SPEED)
	_dry = AStarGrid2D.new()
	_dry.region = _land.region
	_dry.cell_size = Vector2.ONE
	_dry.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_dry.default_compute_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
	_dry.default_estimate_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
	_dry.update()
	for y: int in _built.size.y:
		for x: int in _built.size.x:
			var cell := Vector2i(x, y)
			_dry.set_point_solid(cell, _land.is_point_solid(cell) or TerrainQuery.is_water(_built.terrain.terrain_at(cell)))
			_dry.set_point_weight_scale(cell, _land.get_point_weight_scale(cell))
	_tally_ground(&"laid")
	_claims.clear()
	_bad.clear()
	_no_room.clear()
	_known.clear()
	_walked.clear()
	_sighted.clear()
	_looked_at_s = -100.0
	_pinchers.clear()
	_pinchers_at = -100
	_shown_hazards.clear()
	_swum_round.clear()
	_gone_round.clear()
	_den_cells.clear()
	_dens_ringed.clear()
	_dog_bites_read.clear()
	_was_hunted.clear()
	_launch_tries_s = 0.0
	_bot_fires.clear()
	_still_after_s = 0.0
	_still_of.clear()
	_launch_wanted_s = -100.0
	_fish_s = 0.0
	_fish_dry_s = 0.0
	_fish_after_s = 0.0
	_mate_errands = 0
	_mate_wait_s = 0.0
	_roast_after_s = 0.0
	_bad_cells.clear()
	for agent: Agent in agents:
		agent.inland_picks = 0
	var raft := _raft()
	_stop = {
		"index": shell.travel.history.current_index(), "id": String(shell.travel.history.current_id()),
		"ashore_s": 0.0, "sea_s": 0.0, "min_thirst": 100.0, "min_hunger": 100.0, "min_health": 100.0,
		"health_in": _lowest_health(), "health_out": _lowest_health(), "land_health": 100.0, "land_thirst": 100.0, "raft_in": raft.integrity if raft != null else 0.0, "raft_out": 0.0,
		"mends": 0, "built": 0, "raids": 0, "seen": 0, "captures": 0,
		"clock_in": sky.clock.time_of_day_s, "norte": 0,
	}
	_had_raft = raft != null
	for agent: Agent in agents:
		_clear(agent)
		agent.body.auto_advance = false
		agent.body.player_input.enabled = false
	_note("island %d %s, raft %.0f" % [_stop["index"], _stop["id"], _stop["raft_in"]])
	if log_events:
		# What there is to drink and to build with on landing (tuning reads it off the events).
		var nuts: int = 0
		for palm: Palm in shell.island.palms:
			nuts += palm.coconuts
		var lying: Dictionary[StringName, int] = {}
		for node: Node in session.pickups.get_children():
			var item := node as WorldItem
			if item != null and not item.is_queued_for_deletion():
				lying[item.item_id] = lying.get(item.item_id, 0) + item.count
		var spots: int = 0
		for node: Node in session.get_children():
			if node is DrinkSpot:
				spots += 1
		_note("stock: %d coconuts on %d palms, %d drink spots, lying %s" % [nuts, shell.island.palms.size(), spots, lying])


func _close_stop() -> void:
	if not _stop.is_empty():
		_tally_ground(&"lying")
		_stops.append(_stop)
		_stop = {}


# --- ashore -------------------------------------------------------------------------------------

func _ashore() -> void:
	while not _over:
		if live:
			_call_the_roll()
			if not is_instance_valid(shell.island) or shell.island.get_instance_id() != _entered_id:
				return
		if _everyone_left() or _split_at_sea():
			return
		var has_raft: bool = _raft() != null
		if has_raft and not _had_raft:
			_stop["built"] += 1
			_note("raft built")
		_had_raft = has_raft
		var raid: bool = _raid_on()
		if raid and not _raid_was:
			_stop["raids"] += 1
			_note("raid")
		_raid_was = raid
		# el-norte: the highest level the island's sea reached while the party was on it.
		if sky.norte > int(_stop.get("norte", 0)):
			_stop["norte"] = sky.norte
			_note("norte %d" % sky.norte)
		_look()
		_watch_dogs()
		_watch_bulls()
		_watch_set_pieces()
		_watch_generators()
		for agent: Agent in agents:
			_drive(agent, raid)
		# The capture scene's lines hold on real frames, which the bot's clock outruns: it presses
		# through them as a player does, a line every 2 s of game time.
		if not live and session.capture != null and session.capture.playing and game_s - _skipped_at_s >= 2.0:
			_skipped_at_s = game_s
			session.capture.skip()
			_pump_wanted = true
		_step()
		if live:
			await _let_it_run()
		# The game defers what it frees and loads; a paused frame now and then keeps the tree clean.
		if _steps % 1500 == 0 or _pump_wanted or shell.travel.get(&"_travel_queued"):
			_pump_wanted = false
			return
		# A drawn frame runs deferred work too: never between a launch and the bot's own pumps.
		if not _over and not _everyone_left():
			await _watch()


func _everyone_left() -> bool:
	var living: int = 0
	for agent: Agent in agents:
		if agent.body.meters.dead:
			continue
		living += 1
		if not session.has_left(agent.peer):
			return false
	return living > 0


# los-cuatro (2026-12-12): every free body has put to sea while the rest of the party is held on the
# island (captive in the dinghy, or taken): nobody is left to act ashore, so the bot rides the crossing
# (before, its riders went unsteered until the island emptied, and the cutter rammed them).
func _split_at_sea() -> bool:
	if shell.crossings.is_empty():
		return false
	var gone: int = 0
	for agent: Agent in agents:
		if agent.body.meters.dead:
			continue
		if session.has_left(agent.peer):
			gone += 1
		elif not (agent.body.captive or agent.body.taken):
			return false
	return gone > 0


func _drive(agent: Agent, raid: bool) -> void:
	var body := agent.body
	if body.meters.dead or session.has_left(agent.peer) or body.left_island:
		body.intent = MoveIntent.new()
		return
	# la-huida (2026-12-12): in a solo last stand a body that carries something that stands a downed
	# player up uses it on itself, as the last stand's prompt says. en-el-suelo: and so does one on the
	# ground with nobody left standing.
	if UsePlan.may_stand_self(body, session) and policy != Policy.IDLE:
		_clear(agent)
		body.intent = MoveIntent.new()
		_self_revive(agent)
		return
	if body.downed or body.captive or body.taken or (stands_still.is_valid() and stands_still.call(agent.peer)):
		_clear(agent)
		body.intent = MoveIntent.new()
		return
	# la-cama: asleep in the family's bed, the bot lies still until the keeper gets it up (a whole day,
	# a hit or a raid).
	if body.rest_state == PlayerBody.REST_BED:
		_clear(agent)
		body.intent = MoveIntent.new()
		return
	# bien-comio-y-dormio: in a siesta or asleep by the fire it lies still while there is something to gain.
	if body.rest_state != 0:
		body.intent = MoveIntent.new()
		if _rested(agent):
			_rest_keeper().wake_for(agent.peer, RestKeeper.Note.NONE)
		return
	# la-boa-suelta: held by the boa, every policy but the idle one mashes interact, as the field note
	# and the hint say (a press each other step: the hold reads rising edges).
	if body.pinned:
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, policy != Policy.IDLE and _steps % 2 == 0)
		agent.repath = true
		return
	# los-rayos: a strike marked near sends the bot down in place until it falls, whatever it was doing.
	if _duck(agent):
		return
	if policy != Policy.IDLE and _evade(agent):
		return
	if policy != Policy.IDLE and _slip(agent):
		return
	# la-desembocadura: circled by a bull shark in the water, every policy but the novice (and the idle
	# bot) makes for land.
	if policy != Policy.IDLE and policy != Policy.NOVICE and _bank(agent):
		return
	# el-ciclon: the storm key's hurricane sends the bot into shelter.
	if policy != Policy.IDLE and _weather_storm(agent):
		return
	if policy != Policy.IDLE and not raid and _lie_low(agent):
		return
	if agent.repath:
		agent.repath = false
		agent.arrived = false
		agent.path = _path(body.global_position, agent.goal, body.meters.energy)
	if policy != Policy.IDLE and _boat_near(body):
		# donde-no-hay-monte: out of the light on open ground, it moves on when the light comes after it.
		if agent.task != &"cover" or (agent.arrived and not _hidden_at(_cell(body.global_position)) and game_s >= agent.check_at_s):
			_clear(agent)
			_start_cover(agent)
			agent.check_at_s = game_s + LIE_LOW_CHECK_S
		_run_task(agent)
		return
	if agent.task == &"cover":
		_clear(agent)
	if raid and policy != Policy.IDLE and agent.task != &"shallows" and agent.task != &"use" and body.meters.energy > 5.0:
		_clear(agent)
		_start_shallows(agent)
	# la-jauria: hunted by feral dogs, every policy but the novice (and the idle bot) runs for the
	# shallows and waits there until no dog hunts it, as for a raid (the hunts are counted in
	# `_watch_dogs`, also while a bot ducks or runs from the storm).
	if _was_hunted.get(agent.peer, false) and policy != Policy.IDLE and policy != Policy.NOVICE and agent.task != &"shallows" and agent.task != &"use":
		_clear(agent)
		_start_shallows(agent)
		agent.running = body.meters.energy > WADE_ENERGY
		_dog_waits += 1
	# el-respiro: an errand that ran the bot dry on the way (a wade) is dropped for a breather.
	if not agent.arrived and [&"pickup", &"palm", &"spot", &"work", &"mend", &"blade"].has(agent.task) and _winded(agent):
		_clear(agent)
	# Food in hand and no strength: the crawl to a place out of the gulls' sight waits for a breather.
	if agent.task == &"use" and not agent.arrived and body.meters.energy <= 0.5 and body.meters.tuning.breather_delay_s > 0.0 and body.meters.tuning.breather_energy_per_s > 0.0:
		_clear(agent)
		_begin_wait(agent, body.global_position, body.meters.tuning.breather_delay_s + breathe_to / body.meters.tuning.breather_energy_per_s)
	if agent.task.is_empty():
		_choose(agent)
	_run_task(agent)


# la-huida: the soldier chasing `body`, or null.
func _hunter(body: PlayerBody) -> Creature:
	for boat: Creature in LaunchSight.boats_of(session):
		var route := boat.brain as PatrolRoute
		if route == null:
			continue
		for soldier: Creature in route.soldiers:
			if not is_instance_valid(soldier):
				continue
			var brain := soldier.brain as SearchCapture
			if brain != null and brain.state == SearchCapture.State.CHASE and brain.target == body:
				return soldier
	return null


# la-huida: a chased body runs for cover; a broken chase sends the careful bot on past the soldier's
# track reach. True while this drives the body.
func _slip(agent: Agent) -> bool:
	var body := agent.body
	var hunter: Creature = _hunter(body)
	if hunter != null:
		if agent.task != &"slip" or (agent.arrived and not _hidden_at(_cell(body.global_position)) and game_s >= agent.check_at_s):
			_clear(agent)
			agent.check_at_s = game_s + LIE_LOW_CHECK_S
			_begin_run_to(agent, &"slip", _cover_near(body, body.global_position, 0.0))
			_note("peer %d: slips from a soldier" % agent.peer)
			agent.other = int(hunter.data.patrol.track_tiles + SLIP_MARGIN_TILES) if hunter.data.patrol != null else 0
		_run_task(agent)
		return true
	if agent.task == &"slip":
		var reach: int = agent.other
		_clear(agent)
		if policy == Policy.ATTENTIVE and reach > 0:
			_begin_run_to(agent, &"hide", _cover_near(body, body.global_position, float(reach)))
		else:
			_begin_run_to(agent, &"hide", body.global_position)
		agent.wait_s = HIDE_S
	return false


# Cover (scrub or mangrove) nearest `body` by walking that is at least `away_tiles` from `from`; with none,
# shade or open ground out of the soldiers' sight (donde-no-hay-monte).
func _cover_near(body: PlayerBody, from: Vector2, away_tiles: float) -> Vector2:
	var at: Vector2 = _nearest_cell(body, func(cell: Vector2i) -> bool:
		var terrain: DataEnums.Terrain = _built.terrain.terrain_at(cell)
		return (terrain == DataEnums.Terrain.SCRUB or terrain == DataEnums.Terrain.MANGROVE) and _center(cell).distance_to(from) >= away_tiles * TILE)
	if at != Vector2.INF:
		return at
	var squad: PatrolRoute = _squad_out()
	return _open_refuge(body, func(cell: Vector2i) -> bool: return squad != null and not _squad_at(_center(cell), squad, true))


# los-cuatro (2026-12-12): with a squad rowing in or ashore (its landing call shows to every player,
# pointing at it from the screen's edge), a soldier, or the landing it rows to, coming within its sight
# and a margin sends the bot into hiding until they are well away again: crouched in cover, where no
# soldier's eyes find anyone. Farther off it goes about its errands, the launch included. The careful
# bot picks cover clear of everything the squad searches (each place it still has to search, its
# landing while it rows in, the fires) and gets there through cover when it starts in cover, so it
# stays hidden on the way; it moves when a new place to search comes near its own. The novice crouches
# in the nearest cover. It does not stand up to eat or drink while it hides; a meter in its red (thirst
# under RED_THIRST, hunger under RED_HUNGER) sends it back to its errands, hidden or not.
func _lie_low(agent: Agent) -> bool:
	var squad: PatrolRoute = _squad_out()
	var body := agent.body
	if squad == null or body.meters.thirst < RED_THIRST or body.meters.hunger < RED_HUNGER \
			or not _squad_near(body, squad, agent.task == &"lie_low"):
		if agent.task == &"lie_low":
			_clear(agent)
		return false
	# A use under way is finished; a slip's run on past the soldier's track reach (la-huida) is not cut
	# short.
	if agent.task == &"use" or agent.task == &"hide":
		return false
	if agent.task != &"lie_low" or game_s >= agent.check_at_s:
		agent.check_at_s = game_s + LIE_LOW_CHECK_S
		var avoid: Array[Vector3] = _squad_searches(squad)
		var replan: bool = agent.task != &"lie_low"
		if not replan:
			# Arrived in cover the squad will search: sneak on. On the way to a place chosen clear that is
			# clear no more: choose again. On the way to the nearest cover, out of sight first: keep going.
			var clear: bool = _hides(_cell(agent.goal), avoid, squad) or (not _hidden_at(_cell(agent.goal)) and not _squad_at(agent.goal, squad, true))
			replan = (agent.arrived and not clear) or (not agent.arrived and agent.other == 1 and not clear)
		if replan:
			var was: Vector2 = agent.goal
			var arrived: bool = agent.arrived
			_hide_from(agent, avoid, squad)
			# Nothing better to go to: it stays hidden where it is and looks again in a while.
			if arrived and agent.goal == was:
				agent.arrived = true
				agent.check_at_s = game_s + LIE_LOW_RETRY_S
	_run_task(agent)
	return true


# Picks the bot's hiding place and the way there. In cover already: it stays when the cover is clear
# of the squad's search, else it sneaks through cover to the nearest clear cover (and stays put, still
# hidden, when cover does not lead there). In the open: it makes for the nearest clear cover, or for
# the nearest cover of any kind when that is much nearer (out of sight first, then on through cover),
# at a run when a soldier is near (a run on land carries to no patrol).
func _hide_from(agent: Agent, avoid: Array[Vector3], squad: PatrolRoute) -> void:
	var body := agent.body
	var here: Vector2i = _cell(body.global_position)
	var spot: Vector2i = here
	var sneak: bool = false
	if _covers(here):
		if not _hides(here, avoid, squad) and policy == Policy.ATTENTIVE:
			var through: Vector2i = _nearest_through_cover(here, func(cell: Vector2i) -> bool: return _hides(cell, avoid, squad))
			if through != NO_CELL:
				spot = through
				sneak = true
	else:
		var found: Array[Vector2i] = _cover_ahead(here, avoid, squad)
		if not found.is_empty():
			spot = found[0]
		else:
			spot = _cell(_open_refuge(body, func(cell: Vector2i) -> bool: return not _squad_at(_center(cell), squad, true)))
	_clear(agent)
	agent.task = &"lie_low"
	agent.goal = _center(spot)
	agent.sneaking = sneak
	agent.running = not sneak and _squad_near(body, squad, false)
	agent.other = 1 if _hides(spot, avoid, squad) or (not _hidden_at(spot) and not _squad_at(agent.goal, squad, true)) else 0
	agent.check_at_s = game_s + LIE_LOW_CHECK_S
	agent.path = _path_through_cover(here, spot) if sneak else _path(body.global_position, agent.goal, body.meters.energy)
	if trace:
		_note("peer %d: lie low at %s (%s)" % [agent.peer, spot, "sneak" if sneak else ("run" if agent.running else "walk")])


# From the open: [the cover cell to make for] by walking: the nearest clear one (`_hides`), unless the
# nearest cover of any kind is LIE_LOW_DETOUR_TILES or more steps nearer; empty without cover.
func _cover_ahead(from: Vector2i, avoid: Array[Vector3], squad: PatrolRoute) -> Array[Vector2i]:
	if not _land.is_in_boundsv(from):
		return []
	var depth: Dictionary[Vector2i, int] = {from: 0}
	var queue: Array[Vector2i] = [from]
	var first: Vector2i = NO_CELL
	var at: int = 0
	while at < queue.size():
		var cell: Vector2i = queue[at]
		at += 1
		if first != NO_CELL and depth[cell] > depth[first] + LIE_LOW_DETOUR_TILES:
			return [first]
		if _covers(cell):
			if _hides(cell, avoid, squad):
				return [cell]
			if first == NO_CELL:
				first = cell
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next: Vector2i = cell + step
			if depth.has(next) or not _land.is_in_boundsv(next) or _land.is_point_solid(next) or TerrainQuery.is_water(_built.terrain.terrain_at(next)):
				continue
			depth[next] = depth[cell] + 1
			queue.append(next)
	# An array literal in a conditional expression is not typed by the return type, so the two
	# returns stay apart (a plain Array assigned to Array[Vector2i] is a script error).
	if first != NO_CELL:
		return [first]
	return []


# The nearest cell for which `fits` holds that cover joins to `from` (a crouched body stays hidden on
# the way), or NO_CELL.
func _nearest_through_cover(from: Vector2i, fits: Callable) -> Vector2i:
	var seen: Dictionary[Vector2i, bool] = {from: true}
	var queue: Array[Vector2i] = [from]
	var at: int = 0
	while at < queue.size():
		var cell: Vector2i = queue[at]
		at += 1
		if fits.call(cell):
			return cell
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next: Vector2i = cell + step
			if seen.has(next) or not _covers(next) or _land.is_point_solid(next):
				continue
			seen[next] = true
			queue.append(next)
	return NO_CELL


# Whether a soldier of `squad` (or, while it rows in, its landing) is within the soldiers' day sight
# and LIE_LOW_NEAR_TILES of `body`; twice that margin for a body already hiding, so it does not bob up
# and down at the edge.
func _squad_near(body: PlayerBody, squad: PatrolRoute, hiding: bool) -> bool:
	return _squad_at(body.global_position, squad, hiding)


func _squad_at(at: Vector2, squad: PatrolRoute, hiding: bool) -> bool:
	var patrol: PatrolData = squad.get(&"_patrol")
	var reach: float = ((patrol.soldier_day_sight_tiles if patrol != null else 8.0) + LIE_LOW_NEAR_TILES * (2.0 if hiding else 1.0)) * TILE
	if squad.plan == null:
		var landing: Vector2i = squad.landing_cell()
		return landing != SquadPlan.NO_CELL and _center(landing).distance_to(at) <= reach
	for soldier: Creature in squad.soldiers:
		if is_instance_valid(soldier) and soldier.position.distance_to(at) <= reach:
			return true
	return false


# The squad of this island that is rowing in or ashore and not yet called back, or null.
func _squad_out() -> PatrolRoute:
	for boat: Creature in LaunchSight.boats_of(session):
		var route := boat.brain as PatrolRoute
		if route == null or route.squad_leaving():
			continue
		if boat.squad_state == PatrolRoute.Squad.ROWING_IN or boat.squad_state == PatrolRoute.Squad.ASHORE:
			return route
	return null


# Where `squad` will search, as (x, y, reach) in pixels: each place in its plan it has not searched yet
# (while it rows in, the place it was called to) and every lit fire, each with a point search's reach;
# a place where a player was lost with the soldier's track reach too (el-rastro: the soldier that
# finds nobody there reads the tracks of whoever stands within it). LIE_LOW_MARGIN_TILES on each.
func _squad_searches(squad: PatrolRoute) -> Array[Vector3]:
	var patrol: PatrolData = squad.get(&"_patrol")
	var search: float = ((patrol.point_search_tiles if patrol != null else 3.0) + LIE_LOW_MARGIN_TILES) * TILE
	var tracks: float = maxf(search, ((patrol.track_tiles if patrol != null else 0.0) + LIE_LOW_MARGIN_TILES) * TILE)
	var places: Array[Vector3] = []
	if squad.plan != null:
		for point: SquadPlan.Point in squad.plan.points:
			if not point.searched:
				var at: Vector2 = _center(point.cell)
				places.append(Vector3(at.x, at.y, tracks if point.kind == SquadPlan.PointKind.LAST_KNOWN else search))
	else:
		var called: Vector2i = squad.get(&"_pending_last_known")
		if called != SquadPlan.NO_CELL:
			var at: Vector2 = _center(called)
			places.append(Vector3(at.x, at.y, tracks))
	if session.is_inside_tree():
		for node: Node in session.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
			if node is Node2D:
				var at: Vector2 = (node as Node2D).global_position
				places.append(Vector3(at.x, at.y, search))
	return places


# Whether the bot hides on `cell` (crouched: scrub, mangrove).
func _covers(cell: Vector2i) -> bool:
	if not _land.is_in_boundsv(cell):
		return false
	return HiddenRules.is_hidden_on_land(_built.terrain.terrain_at(cell), true, false)


# Whether `cell` is a hiding place clear of what the squad searches: cover, outside the reach of every
# place in `avoid` (`_squad_searches`), and while the squad rows in, clear of its landing by the
# soldiers' sight. Any cover is clear to the novice.
func _hides(cell: Vector2i, avoid: Array[Vector3], squad: PatrolRoute) -> bool:
	if not _covers(cell):
		return false
	if policy != Policy.ATTENTIVE:
		return true
	var patrol: PatrolData = squad.get(&"_patrol")
	var at: Vector2 = _center(cell)
	for place: Vector3 in avoid:
		if at.distance_to(Vector2(place.x, place.y)) <= place.z:
			return false
	var landing: Vector2i = squad.landing_cell()
	if squad.plan == null and landing != SquadPlan.NO_CELL:
		var sight: float = ((patrol.soldier_day_sight_tiles if patrol != null else 8.0) + LIE_LOW_MARGIN_TILES) * TILE
		if _center(cell).distance_to(_center(landing)) <= sight:
			return false
	return true


# A path from `from` to `to` over cover cells only (a crouched body stays hidden all the way), or an
# empty path when cover does not join them.
func _path_through_cover(from: Vector2i, to: Vector2i) -> Array[Vector2]:
	var points: Array[Vector2] = []
	if from == to:
		return points
	var came: Dictionary[Vector2i, Vector2i] = {from: from}
	var queue: Array[Vector2i] = [from]
	var at: int = 0
	while at < queue.size():
		var cell: Vector2i = queue[at]
		at += 1
		if cell == to:
			break
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next: Vector2i = cell + step
			if came.has(next) or not _covers(next) or _land.is_point_solid(next):
				continue
			came[next] = cell
			queue.append(next)
	if not came.has(to):
		return points
	var cell: Vector2i = to
	while cell != from:
		points.push_front(_center(cell))
		cell = came[cell]
	return points


func _begin_run_to(agent: Agent, task: StringName, at: Vector2) -> void:
	agent.task = task
	agent.target = null
	agent.goal = at
	agent.task_s = 0.0
	agent.arrived = false
	agent.running = true
	agent.path = _path(agent.body.global_position, at, agent.body.meters.energy)


# A pinching crab holds whoever stays within a tile and a half of it, and a man o' war stings whoever
# wades into it: step away onto land and come back. la-boa-suelta: a boa that has shown itself too.
func _evade(agent: Agent) -> bool:
	var body := agent.body
	var threat: Creature = null
	if _steps - _pinchers_at >= 10:
		_pinchers_at = _steps
		_pinchers.clear()
		for node: Node in session.entities.get_children():
			var found := node as Creature
			# la-aguaviva: a man o' war in the shallows is stepped away from the same way (an attentive
			# player sees the blue float).
			if found != null and (found.brain is NightThief or found.brain is DriftTrap) and found.data.damage > 0.0:
				_pinchers.append(found)
			# los-erizos: an urchin field is stepped away from too, close up only (it never moves),
			# unless the agent walks it in sandals.
			elif found != null and found.brain is StaticHazard and found.data.damage > 0.0:
				_pinchers.append(found)
				# los-gemelos: one standing in the water (a stingray, an urchin field) is swum round.
				_swim_round(found)
			# la-boa-suelta: a boa is stepped away from once it has shown itself (rising out of the
			# scrub, or after it has held someone): it cannot be seen before.
			elif found != null and found.brain is HiddenAmbush and found.data.grab != null:
				_pinchers.append(found)
			# la-iguana: shy prey that bites when cornered (the iguana) is stepped away from while it
			# is at bay, as an attentive player backs off from the open jaws.
			elif found != null and found.brain is PassiveFlee and found.data.damage > 0.0:
				_pinchers.append(found)
	for creature: Creature in _pinchers:
		if not is_instance_valid(creature) or creature.is_queued_for_deletion():
			continue
		var reach_tiles: float = EVADE_TILES
		if creature.brain is PassiveFlee:
			if (creature.brain as PassiveFlee).state != PassiveFlee.State.BAY:
				continue
			# la-iguana-no-manda: it stays at bay while anyone is in its sight, so only its bite is stepped away from,
			# and not even that by whoever can put to sea now: a bot stepped back and forth beside its raft for two days.
			if agent.task == &"launch" and not _squall_about() and LaunchSight.seen_in(session, body.global_position) == null:
				continue
			reach_tiles = creature.data.attack_range_tiles + BAY_MARGIN_TILES
		if creature.brain is StaticHazard:
			if CreatureWorld.wears_negator(creature.data, body):
				continue
			# la-cantera: a hidden one (a scorpion under a loose stone) is not seen until it comes out
			# (stepping away from one nobody can see kept the bot from the quarry's pit for good); once
			# it has, the bot remembers where it lies.
			if not _seen_hazard(creature):
				continue
			reach_tiles = URCHIN_EVADE_TILES
		elif creature.brain is HiddenAmbush:
			var lurker := creature.brain as HiddenAmbush
			if lurker.state == HiddenAmbush.State.HIDDEN and lurker.bites == 0:
				continue
			# el-cocodrilo: a crocodile harms nobody by day, nor while it sinks.
			if creature.data.grab.drag_speed_tiles_s > 0.0 and (lurker.state == HiddenAmbush.State.SINK or not lurker.is_awake(creature, creature.world)):
				continue
		if creature.position.distance_to(body.global_position) <= reach_tiles * TILE and (threat == null or creature.position.distance_to(body.global_position) < threat.position.distance_to(body.global_position)):
			threat = creature
	if threat == null:
		return false
	if threat.brain is HiddenAmbush:
		_go_round(threat)
	if (threat.brain is HiddenAmbush or threat.brain is StaticHazard) and _dodged_enough(agent, threat):
		return false
	var away: Vector2 = (body.global_position - threat.position).normalized()
	if away == Vector2.ZERO:
		away = Vector2.UP
	for turn: float in [0.0, 0.8, -0.8, 1.6, -1.6, 2.4, -2.4]:
		var way: Vector2 = away.rotated(turn)
		var ahead: Vector2i = _cell(body.global_position + way * TILE * 1.5)
		if _land.is_in_boundsv(ahead) and not _land.is_point_solid(ahead) and not TerrainQuery.is_water(_built.terrain.terrain_at(ahead)):
			body.intent = MoveIntent.create(way, false, false, false)
			agent.repath = true
			return true
	# los-gemelos: out in a channel a step from a hazard in the water (a stingray), with no land a step
	# away, the agent swims off from it instead of staying on it.
	if threat.brain is StaticHazard:
		for turn: float in [0.0, 0.8, -0.8, 1.6, -1.6, 2.4, -2.4]:
			var way: Vector2 = away.rotated(turn)
			var ahead: Vector2i = _cell(body.global_position + way * TILE * 1.5)
			if _land.is_in_boundsv(ahead) and not _land.is_point_solid(ahead):
				body.intent = MoveIntent.create(way, false, false, false)
				agent.repath = true
				return true
	return false


# la-iguana-no-manda: a boa keeps to its hole, and one that has risen once will rise again: every cell it is stepped away
# from there costs GO_ROUND_FACTOR times on both walking grids, once, so that the way goes round it, as anybody's would.
# Not off the grids: in a narrow place it may be the only way.
func _go_round(lurker: Creature) -> void:
	var id: int = lurker.get_instance_id()
	if _gone_round.has(id):
		return
	_gone_round[id] = true
	var at: Vector2i = _cell(lurker.nest)
	var reach: int = ceili(EVADE_TILES)
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var cell: Vector2i = at + Vector2i(dx, dy)
			if not _land.is_in_boundsv(cell) or _center(cell).distance_to(lurker.nest) > EVADE_TILES * TILE:
				continue
			for grid: AStarGrid2D in [_land, _dry]:
				if not grid.is_point_solid(cell):
					grid.set_point_weight_scale(cell, grid.get_point_weight_scale(cell) * GO_ROUND_FACTOR)
	for agent: Agent in agents:
		agent.repath = true


# la-iguana-no-manda: a step back counted. What the agent went for stands too near something that never goes away: after
# DODGE_LIMIT_S of stepping back and coming again it leaves that one for good, as it does what takes too long. Never the
# raft, nor its site.
func _dodged_enough(agent: Agent, threat: Creature) -> bool:
	agent.dodge_s += dt
	if agent.dodge_s <= DODGE_LIMIT_S or not is_instance_valid(agent.target) or agent.target is Raft or agent.target is BuildSite:
		return false
	_bad[agent.target.get_instance_id()] = true
	_note("peer %d: leaves %s, a %s is beside it" % [agent.peer, agent.task, threat.data.id])
	_clear(agent)
	return true


# los-gemelos: a seen static hazard standing in the water (a stingray, an urchin field) makes its cell
# and the ring round it cost SWIM_ROUND_FACTOR times on the swimming grid, once, so a path through the
# water keeps a cell clear of it, as an attentive swimmer goes round the ray they can see (in a
# channel's middle there is no land to step away to).
func _swim_round(hazard: Creature) -> void:
	var id: int = hazard.get_instance_id()
	if _swum_round.has(id) or not _seen_hazard(hazard):
		return
	var at: Vector2i = _cell(hazard.position)
	if not _land.is_in_boundsv(at) or not TerrainQuery.is_water(_built.terrain.terrain_at(at)):
		return
	_swum_round[id] = true
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var cell: Vector2i = at + Vector2i(dx, dy)
			if _land.is_in_boundsv(cell) and not _land.is_point_solid(cell):
				_land.set_point_weight_scale(cell, _land.get_point_weight_scale(cell) * SWIM_ROUND_FACTOR)
	for agent: Agent in agents:
		agent.repath = true


# la-cantera: whether the bot knows where `hazard` lies: a static hazard that never hides (an urchin
# field), or a hidden one that has come out on this island. The first time one does (it stung someone,
# or was struck), its cell and the ring round it go off the walking grids for good (it never moves), as
# an attentive player keeps clear of the stone a scorpion came out from, and every agent finds a new way.
func _seen_hazard(hazard: Creature) -> bool:
	var brain := hazard.brain as StaticHazard
	if not brain.hides(hazard.data):
		return true
	var id: int = hazard.get_instance_id()
	if _shown_hazards.has(id):
		return true
	if not brain.shows(hazard):
		return false
	_shown_hazards[id] = true
	var at: Vector2i = _cell(hazard.position)
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var cell: Vector2i = at + Vector2i(dx, dy)
			if _land.is_in_boundsv(cell):
				_land.set_point_solid(cell, true)
				_dry.set_point_solid(cell, true)
	for agent: Agent in agents:
		agent.repath = true
	_note("a %s came out at %s: kept clear of it" % [hazard.data.id, at])
	return true


func _clear(agent: Agent) -> void:
	for key: int in _claims.keys():
		if _claims[key] == agent.peer:
			_claims.erase(key)
	agent.task = &""
	agent.target = null
	agent.path.clear()
	agent.task_s = 0.0
	agent.hold_s = 0.0
	agent.arrived = false
	agent.wait_s = 0.0
	agent.other = 0
	agent.repath = false
	agent.running = false
	agent.sneaking = false
	agent.check_at_s = 0.0
	agent.purpose = &""
	agent.mate_task = &""
	agent.dodge_s = 0.0
	if is_instance_valid(agent.body):
		agent.body.intent = MoveIntent.new()
		# agua-dulce: nothing stays in hand between tasks (a jug in hand would offer a still).
		agent.body.held_slot = -1


func _choose(agent: Agent) -> void:
	var body := agent.body
	var meters := body.meters
	# A teammate down: whoever holds something that stands them up goes.
	if policy != Policy.IDLE and _try_revive(agent):
		return
	if _knife_wanted(agent):
		return
	# el-respiro: nothing to eat and no strength left: stand still until the breather has given
	# enough back to walk and run again (the wait, then the climb to `breathe_to`).
	if _winded(agent):
		_note("peer %d: breather (thirst %.0f)" % [agent.peer, meters.thirst])
		_begin_wait(agent, body.global_position, meters.tuning.breather_delay_s + breathe_to / meters.tuning.breather_energy_per_s)
		return
	# vale-la-pena: what is in the bag goes to the companion who is worse off, not into its own mouth.
	if _share(agent):
		return
	if meters.thirst < drink_at:
		if _feed(agent, DataEnums.Meter.THIRST):
			return
		# agua-dulce: nothing to drink lies about: seawater through the pot over a fire.
		if knows_water and _distil(agent):
			return
		# The novice knows no water: it goes to look for some before anything else.
		if _explore(agent):
			return
		# Nothing to drink can be had now: no task is dropped for it again for a while.
		agent.dry_until_s = game_s + 20.0
	if meters.hunger < eat_at and _feed(agent, DataEnums.Meter.HUNGER):
		return
	if _care(agent):
		return
	# la-pesca-del-bot: nothing to eat in reach: a fish from the water, with what is carried.
	if meters.hunger < eat_at and _fish(agent, false):
		return
	if _heal_with_food(agent):
		return
	# Energy comes back only with a meal (10 each); with none a body crawls and cannot swim.
	# A meal that is also the island's water (a coconut) is not spent on energy alone while neither
	# meter wants it: the breather is free.
	if meters.energy < energy_at and (meters.hunger < spare_food_above or meters.thirst < spare_food_above or meters.tuning.breather_energy_per_s <= 0.0) and _feed(agent, DataEnums.Meter.HUNGER):
		return
	if policy != Policy.IDLE and meters.energy <= 0.5 and meters.tuning.breather_delay_s > 0.0 and meters.tuning.breather_energy_per_s > 0.0 and not body.left_island:
		_note("peer %d: breather, food kept (thirst %.0f)" % [agent.peer, meters.thirst])
		_begin_wait(agent, body.global_position, meters.tuning.breather_delay_s + breathe_to / meters.tuning.breather_energy_per_s)
		return
	if policy == Policy.ATTENTIVE and meters.heat >= 80.0 and sky.clock.is_midday():
		var shade: Vector2 = _nearest_cell(body, func(cell: Vector2i) -> bool: return session.terrain.is_shaded(cell))
		if shade != Vector2.INF:
			_begin_wait(agent, shade, 20.0)
			return
	# el-ciclon: while the hurricane is warned the careful bot ties the raft down.
	if _storm_errands(agent):
		return
	# la-cama: after it, a worn careful bot sleeps a day in the family's bed before the raft leaves.
	if _bed_errand(agent):
		return
	# cada-oficio-cumple: a Músico with a song that speeds the work plays it before he goes on building.
	if _play_song(agent):
		return
	var raft := _raft()
	# agua-dulce: with a nailon and a jug, every island starts with a still in the sun: nobody knows
	# how long the stay will be, and the jug comes back before the launch.
	if knows_water and _set_still(agent):
		return
	if raft == null:
		if _build(agent):
			return
	elif _mend(agent, raft):
		return
	# la-que-no-salio: the raft mended, the careful player goes for what somebody left inland.
	if _inland_errand(agent):
		return
	if policy == Policy.ATTENTIVE and _stock(agent):
		return
	if _rest_errand(agent):
		return
	if raft != null:
		if knows_water and _still_down(agent):
			return
		# el-faro: at a fork, the post is turned before the crossing leaves.
		if _turn_heading(agent):
			return
		_begin(agent, &"launch", raft, raft.global_position)
		return
	# Nothing known to build with: the novice goes to look.
	if _explore(agent):
		return
	_begin_wait(agent, body.global_position, 5.0)


# cada-oficio-cumple: a Músico whose Sabor opens a song that makes work faster plays it on his
# instrument, with no patrol boat in earshot. Without it the table would measure a Músico who never
# plays. True when it gave the agent the task.
func _play_song(agent: Agent) -> bool:
	var body := agent.body
	var sabor := Sabor.of(body)
	if policy == Policy.IDLE or sabor == null or sabor.tuning == null or not sabor.is_musician() or sabor.song() != null:
		return false
	var next: SaborSong = sabor.tuning.song_for(sabor.value)
	if next == null or next.work_factor <= 1.0:
		return false
	for slot: int in body.inventory.slots.size():
		var item := ItemUser.item_at(body, slot)
		if item == null:
			continue
		for use: int in item.uses.size():
			for effect: EffectData in item.uses[use].effects:
				if effect.kind != EffectData.Kind.NOISE or not sabor.tuning.instrument_sources.has(effect.ref_id):
					continue
				for boat: Creature in LaunchSight.boats_of(session):
					if boat.global_position.distance_to(body.global_position) <= (effect.radius_tiles + 2.0) * TILE:
						return false
				_note("peer %d: plays %s (sabor %.0f, energy %.0f)" % [agent.peer, next.id, sabor.value, body.meters.energy])
				_begin_use(agent, slot, use)
				return true
	return false


# el-respiro: no strength left and no food in hand: the bot stands still for the breather before
# anything else, because every errand at a crawl takes longer than the wait.
func _winded(agent: Agent) -> bool:
	var meters := agent.body.meters
	return policy != Policy.IDLE and meters.energy <= 0.5 and meters.tuning.breather_delay_s > 0.0 and meters.tuning.breather_energy_per_s > 0.0 and not agent.body.left_island and _carried_source(agent.body, DataEnums.Meter.HUNGER) < 0


func _knife_wanted(agent: Agent) -> bool:
	for other: Agent in agents:
		if other.body.inventory.count_id(KNIFE) > 0:
			return false
	var knife := _nearest_pickup(agent, func(item: WorldItem) -> bool: return item.item_id == KNIFE)
	if knife == null:
		return false
	_begin_pickup(agent, knife)
	return true


# A need: use what is carried (fetching the blade from a teammate when that is what it lacks), or
# fetch the nearest source. False when there is none, or when a needier teammate goes first.
func _feed(agent: Agent, meter: DataEnums.Meter) -> bool:
	var slot: int = _carried_source(agent.body, meter)
	var use: int = _source_use
	# la-pesca-del-bot: raw fish or crab goes on a burning fire first; the careful player lights one
	# for it (with wood to spare) only when hungry or spent, not to top up. A top-up never eats raw
	# what a fire could roast later; a need eats it raw when there is no fire to roast it on.
	if slot >= 0 and meter == DataEnums.Meter.HUNGER and _roasts(ItemUser.item_at(agent.body, slot)):
		var need: bool = agent.body.meters.hunger < eat_at or agent.body.meters.energy < energy_at
		if _roast(agent, policy == Policy.ATTENTIVE and need):
			return true
		if knows_fish and not need:
			return false
	if slot >= 0 and use == _use_index(ItemUser.item_at(agent.body, slot), meter):
		_begin_use(agent, slot, use)
		return true
	# el-hotel: only raw water in the bags (pool water): it is boiled first, on a burning fire's sticks
	# or a fogatica lit for it, while thirsty or with wood to spare.
	if slot < 0 and meter == DataEnums.Meter.THIRST and _boil(agent, agent.body.meters.thirst < drink_at or _wood_to_spare(agent)):
		return true
	# The item's first use lacks a tool a teammate holds (the knife for a coconut): fetch it when
	# they are near, else take the slow way that needs none (cracked on a rock) when there is one.
	var holder: Agent = _blade_holder(agent, meter)
	if holder != null and slot >= 0 and agent.body.global_position.distance_to(holder.body.global_position) > BLADE_FETCH_TILES * TILE:
		holder = null
	if holder == null and slot >= 0:
		_begin_use(agent, slot, use)
		return true
	if holder != null:
		var tool: int = agent.use_index
		_begin(agent, &"blade", holder.body, holder.body.global_position)
		agent.other = holder.peer
		agent.use_index = tool
		agent.count_before = int(meter)
		return true
	# With company the neediest goes first: this one waits while a teammate at least 10 lower has
	# nothing in hand and is not already on its way to something.
	var mine: float = agent.body.meters.value(meter)
	for other: Agent in agents:
		if other == agent or not _acting(other) or other.body.meters.value(meter) >= mine - 10.0:
			continue
		if not [&"pickup", &"palm", &"spot", &"use", &"blade"].has(other.task) and _carried_units(other.body, meter) == 0:
			return false
	return _fetch(agent, meter)


# The teammate who holds the tool a carried source of `meter` needs (a blade for a coconut), or null.
func _blade_holder(agent: Agent, meter: DataEnums.Meter) -> Agent:
	var body := agent.body
	for index: int in body.inventory.slots.size():
		var item := ItemUser.item_at(body, index)
		if item == null or _shunned(item) or _spoil_state(body, index) == Spoilage.State.PODRIDO:
			continue
		var use: int = _use_index(item, meter)
		if use < 0 or ItemUser.check(body, index, use) != ItemUser.Reason.CONDITION:
			continue
		var failed: ConditionData = ItemUser.failed_condition(body, index, use)
		if failed == null or failed.kind != ConditionData.Kind.HAS_CAPABILITY:
			continue
		for other: Agent in agents:
			if other != agent and _acting(other) and other.body.inventory.capability_slot(failed.capability) >= 0:
				agent.use_index = int(failed.capability)
				return other
	return null


# Whether someone in the party can open what `item` needs for its use on `meter` (so it is worth
# picking up): every HAS_CAPABILITY condition of that use is held by a living player.
# Whether the bot leaves `item` alone: a kind it found useless, or (fruta-roja) a plant its party has
# not named, which only the novice eats.
func _shunned(item: ItemData) -> bool:
	return _useless.has(item.id) or (policy != Policy.NOVICE and PlantLooks.hides(item, session))


func _party_can_use(item: ItemData, meter: DataEnums.Meter) -> bool:
	if item == null or _shunned(item):
		return false
	for use: int in item.uses.size():
		if _use_gain(item.uses[use], meter) <= 0.0:
			continue
		var open: bool = true
		for condition: ConditionData in item.uses[use].conditions:
			if condition.kind != ConditionData.Kind.HAS_CAPABILITY or condition.negate:
				continue
			var held: bool = false
			for other: Agent in agents:
				if is_instance_valid(other.body) and not other.body.meters.dead and other.body.inventory.capability_slot(condition.capability) >= 0:
					held = true
			open = open and held
		if open:
			return true
	return false


func _fetch(agent: Agent, meter: DataEnums.Meter) -> bool:
	var body := agent.body
	var best: Node2D = null
	var best_d: float = INF
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item == null or not _free_for(agent, item) or not _party_can_use(body.inventory.item_for(item.item_id), meter):
			continue
		var d: float = body.global_position.distance_to(item.global_position)
		if d < best_d:
			best = item
			best_d = d
	if _party_can_use(body.inventory.item_for(COCO), meter):
		for palm: Palm in shell.island.palms:
			if palm.coconuts <= 0 or not _free_for(agent, palm):
				continue
			var d: float = _palm_distance(body, palm)
			if d < best_d:
				best = palm
				best_d = d
	if meter == DataEnums.Meter.THIRST:
		for node: Node in session.get_children():
			var spot := node as DrinkSpot
			if spot == null or not spot.enabled or _bad.has(spot.get_instance_id()) or not _knows(spot):
				continue
			# A drink that costs more walking than a pick-up twice as far is not worth it.
			var d: float = body.global_position.distance_to(spot.global_position) * 2.0
			if d < best_d:
				best = spot
				best_d = d
		# agua-dulce: a still with cups in it.
		var still: SolarStill = _still_with_cups(agent)
		if still != null and body.global_position.distance_to(still.global_position) < best_d:
			best = still
			best_d = body.global_position.distance_to(still.global_position)
		# el-faro: a well with its bucket up (a cup to carry, like a pick-up).
		var well: Well = _well_up(agent)
		if well != null and body.global_position.distance_to(well.global_position) < best_d:
			best = well
			best_d = body.global_position.distance_to(well.global_position)
		# el-faro-apagado: a broken well, fixed with the rope this agent carries, then drawn.
		var broken: Well = _well_to_fix(agent)
		if broken != null and body.global_position.distance_to(broken.global_position) < best_d:
			best = broken
	if best == null:
		return false
	if best is SolarStill:
		_begin_take(agent, best as SolarStill)
	elif best is Well and (best as Well).broken:
		_begin_fix(agent, best as Well)
	elif best is Well:
		_begin_draw(agent, best as Well)
	elif best is WorldItem:
		_begin_pickup(agent, best as WorldItem)
	elif best is Palm:
		_begin(agent, &"palm", best, best.global_position)
		agent.count_before = body.inventory.count_id(COCO)
		_claims[best.get_instance_id()] = agent.peer
	else:
		_begin(agent, &"spot", best, best.global_position)
	return true


func _build(agent: Agent) -> bool:
	var site := _site()
	if site == null:
		return false
	var body := agent.body
	var missing: Dictionary[StringName, int] = site.stage_missing_items()
	var carried_here: bool = false
	var short: Array[StringName] = []
	for id: StringName in missing:
		var party: int = 0
		for other: Agent in agents:
			if _acting(other):
				party += other.body.inventory.count_id(id)
		if body.inventory.count_id(id) > 0:
			carried_here = true
		if party + _claimed_units(id) < int(missing[id]):
			short.append(id)
	if not short.is_empty():
		var item := _nearest_pickup(agent, func(found: WorldItem) -> bool: return short.has(found.item_id))
		if item != null:
			_begin_pickup(agent, item)
			return true
	# It lets go ROOM_EPSILON short of a stage's end: what is left then is still work, or the raft is never built.
	if carried_here or site.work_room() > BuildSite.STAGE_EPSILON:
		# Out of energy with work to do: a meal first (the island-pressure bot's rule), unless idle.
		if policy != Policy.IDLE and body.meters.energy <= 0.5 and site.recipe.work_energy_per_s > 0.0 and _feed(agent, DataEnums.Meter.HUNGER):
			return true
		_begin(agent, &"work", site, site.global_position)
		return true
	if missing.is_empty():
		return false
	if _back_with_room(agent, short):
		return true
	# Something is missing and nothing known lies about: the novice goes to look; the others wait
	# (a teammate may be carrying it here).
	if _explore(agent):
		return true
	_begin_wait(agent, body.global_position, 3.0)
	return true


func _mend(agent: Agent, raft: Raft) -> bool:
	var refused: bool = IslandRoutes.too_loose(raft.integrity)
	# amarras-que-aguantan: the careful player mends until the raft counts as whole, because a raft
	# that sets out whole is never lost to the landing wear.
	var goal: float = mend_to
	if policy == Policy.ATTENTIVE:
		goal = maxf(goal, raft.max_integrity * CrossingTuning.standard().lashing_hold_fraction)
	var wanted: bool = refused or raft.integrity < minf(goal, raft.max_integrity)
	if not wanted or raft.integrity >= raft.max_integrity:
		return false
	# One agent mends at a time.
	for other: Agent in agents:
		if other != agent and other.task == &"mend":
			return false
	var body := agent.body
	var have_wood: bool = body.inventory.count_id(DRIFTWOOD) > 0
	var have_rope: bool = body.inventory.count_id(ROPE) > 0
	if have_wood and have_rope:
		agent.job_recipe = MEND
		_begin(agent, &"mend", raft, raft.work_point.global_position)
		return true
	var need: StringName = DRIFTWOOD if not have_wood else ROPE
	var item := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == need)
	if item != null:
		_begin_pickup(agent, item)
		return true
	# bot-con-la-jaba-llena: the game refuses this raft, so what a full bag left behind is needed now.
	if refused and _back_with_room(agent, [need] as Array[StringName]):
		return true
	# The novice knows of none: it looks for some while the raft is under its mark.
	if _explore(agent):
		return true
	# A teammate holds the other half: they mend.
	return false


# The attentive player's stop: top up, then carry spares and a mend kit.
func _stock(agent: Agent) -> bool:
	var body := agent.body
	if body.meters.thirst < top_thirst and _feed(agent, DataEnums.Meter.THIRST):
		return true
	if (body.meters.hunger < top_hunger or body.meters.energy < top_energy) and _feed(agent, DataEnums.Meter.HUNGER):
		return true
	if _carried_units(body, DataEnums.Meter.THIRST) < spare_drinks + _mates().size() and _gather_source(agent, DataEnums.Meter.THIRST):
		return true
	if _carried_units(body, DataEnums.Meter.HUNGER) < spare_food + _carried_units(body, DataEnums.Meter.THIRST) and _gather_source(agent, DataEnums.Meter.HUNGER):
		return true
	# agua-dulce: spares from a fire already burning, and the still's parts carried to the next island.
	if knows_water and _carried_units(body, DataEnums.Meter.THIRST) < spare_drinks + _mates().size() and _distil(agent, true):
		return true
	if knows_water and _carry_still_parts(agent):
		return true
	for id: StringName in [DRIFTWOOD, ROPE]:
		var party: int = 0
		for other: Agent in agents:
			party += other.body.inventory.count_id(id)
		if party + _claimed_units(id) < 2:
			var item := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == id)
			if item != null:
				_begin_pickup(agent, item)
				return true
	# la-pesca-del-bot: raw food carried goes on a fire already burning (roasted, it keeps twice as
	# long); a line or a spear comes along; spare food from the water beside the raft while a squall holds the launch.
	if knows_fish and _roast(agent, false):
		return true
	if knows_fish and _fishing_tool(agent):
		return true
	if _spares_short(agent) and _squall_wait() and _by_raft(agent) and _fish(agent, true):
		return true
	return false


# Picks up (or climbs for) one more unit that restores `meter`, to carry. No drinking spots.
func _gather_source(agent: Agent, meter: DataEnums.Meter) -> bool:
	var body := agent.body
	if meter == DataEnums.Meter.THIRST and knows_water:
		var still: SolarStill = _still_with_cups(agent)
		if still != null:
			_begin_take(agent, still)
			return true
	# el-faro: a well's cups are carried like any other.
	if meter == DataEnums.Meter.THIRST:
		var well: Well = _well_up(agent)
		if well != null:
			_begin_draw(agent, well)
			return true
		# el-faro-apagado: a broken well is fixed first, with the rope this agent carries.
		var broken: Well = _well_to_fix(agent)
		if broken != null:
			_begin_fix(agent, broken)
			return true
	var item := _nearest_pickup(agent, func(found: WorldItem) -> bool:
		return _party_can_use(body.inventory.item_for(found.item_id), meter))
	var palm: Palm = null
	# A climb costs energy: spares come off a palm only with energy to spare.
	if body.meters.energy >= top_energy and _party_can_use(body.inventory.item_for(COCO), meter):
		for found: Palm in shell.island.palms:
			if found.coconuts > 0 and _free_for(agent, found) and (palm == null or _palm_distance(body, found) < _palm_distance(body, palm)):
				palm = found
	if item != null and (palm == null or body.global_position.distance_to(item.global_position) <= _palm_distance(body, palm)):
		_begin_pickup(agent, item)
		return true
	if palm != null:
		_begin(agent, &"palm", palm, palm.global_position)
		agent.count_before = body.inventory.count_id(COCO)
		_claims[palm.get_instance_id()] = agent.peer
		return true
	return false


# How far a palm is for choosing one; a gulls' nest palm counts as very far (the island-pressure
# bot's rule: the other palms first). The idle player does not know.
func _palm_distance(body: PlayerBody, palm: Palm) -> float:
	var d: float = body.global_position.distance_to(palm.global_position)
	if policy != Policy.IDLE and _nest_palms().has(palm):
		d += 100000.0
	return d


func _nest_palms() -> Array[Palm]:
	var nests: Array[Palm] = []
	for index: int in shell.island.layout.nest_palms:
		if index >= 0 and index < shell.island.palms.size():
			nests.append(shell.island.palms[index])
	return nests


func _gull_safe(at: Vector2) -> bool:
	for palm: Palm in _nest_palms():
		if at.distance_to(palm.global_position) <= GULL_SAFE_TILES * TILE:
			return false
	for nest: Vector2 in _posted_gull_nests():
		if at.distance_to(nest) <= GULL_SAFE_TILES * TILE:
			return false
	return true


# las-gaviotas: the nests of the island's gulls that stand at posts rather than at a nest palm (the
# lighthouse garden's pair), looked up again every 10 steps as the pinchers are. A gull nesting at a
# nest palm is left to the palm's own rule above, so a sandbar's gulls count as before.
func _posted_gull_nests() -> Array[Vector2]:
	if _steps - _gull_nests_at < 10 and _gull_nests_island == _entered_id:
		return _gull_nests
	_gull_nests_at = _steps
	_gull_nests_island = _entered_id
	_gull_nests.clear()
	var palm_centers: Array[Vector2] = []
	for index: int in shell.island.layout.nest_palms:
		if index >= 0 and index < _built.palms.size():
			palm_centers.append(IslandLayout.cell_center(_built.palms[index]))
	for node: Node in session.entities.get_children():
		var gull := node as Creature
		if gull == null or gull.slain or gull.is_queued_for_deletion() or not gull.brain is SwoopSteal:
			continue
		if not palm_centers.has(gull.nest):
			_gull_nests.append(gull.nest)
	return _gull_nests


func _self_revive(agent: Agent) -> void:
	for index: int in agent.body.inventory.slots.size():
		var item := ItemUser.item_at(agent.body, index)
		if item == null:
			continue
		var use: int = UsePlan.first_reviving_use(item, false)
		if use >= 0 and _use(agent, index, use, 0):
			_note("peer %d: stands up from a last stand" % agent.peer)
			return


func _try_revive(agent: Agent) -> bool:
	for other: Agent in agents:
		if other == agent or not other.body.meters.downed or other.body.meters.dead or other.body.left_island:
			continue
		for helper: Agent in agents:
			if helper != agent and helper.task == &"revive" and helper.other == other.peer:
				return false
		var holder: Agent = null
		for index: int in agent.body.inventory.slots.size():
			var item := ItemUser.item_at(agent.body, index)
			if item == null:
				continue
			var use: int = UsePlan.first_reviving_use(item, true)
			if use < 0:
				continue
			# bot-abre-el-coco: a closed coconut stands nobody up without a blade.
			if not ConditionCheck.all_hold(item.uses[use].conditions, agent.body):
				if holder == null:
					holder = _lender(agent, index, use)
				continue
			_begin(agent, &"revive", other.body, other.body.global_position)
			agent.slot_id = item.id
			agent.use_index = use
			agent.other = other.peer
			return true
		if holder != null:
			var tool: int = agent.use_index
			_begin(agent, &"blade", holder.body, holder.body.global_position)
			agent.other = holder.peer
			agent.use_index = tool
			agent.count_before = int(DataEnums.Meter.THIRST)
			_note("peer %d: goes for %d's blade, to stand %d up" % [agent.peer, holder.peer, other.peer])
			return true
	return false


# Who can lend the tool the use at `index`/`use` lacks (its kind goes to the agent's use_index), or null.
func _lender(agent: Agent, index: int, use: int) -> Agent:
	var failed: ConditionData = ItemUser.failed_condition(agent.body, index, use)
	if failed == null or failed.kind != ConditionData.Kind.HAS_CAPABILITY:
		return null
	for other: Agent in agents:
		if other != agent and _acting(other) and not _bad.has(other.body.get_instance_id()) and other.body.inventory.capability_slot(failed.capability) >= 0:
			agent.use_index = int(failed.capability)
			return other
	return null


# --- tasks --------------------------------------------------------------------------------------

func _begin(agent: Agent, task: StringName, target: Node2D, goal: Vector2) -> void:
	agent.task = task
	agent.target = target
	agent.goal = goal
	agent.task_s = 0.0
	agent.hold_s = 0.0
	agent.dodge_s = 0.0
	agent.arrived = false
	agent.path = _path(agent.body.global_position, goal, agent.body.meters.energy)
	if trace:
		_note("peer %d: %s %s (thirst %.0f hunger %.0f energy %.0f)" % [agent.peer, task, target.name if target != null else &"", agent.body.meters.thirst, agent.body.meters.hunger, agent.body.meters.energy])
	# A swim costs a stroke's energy per tile: a way with more water than the body has strength for
	# is not started (it would end as a float on the current). Within a breather's reach it waits
	# for the breath; past it the target is left for one that can be reached.
	var need: float = _swim_need(agent.path)
	if need > agent.body.meters.energy:
		var tuning := agent.body.meters.tuning
		if tuning.breather_energy_per_s > 0.0 and need <= tuning.breather_energy_cap:
			var wait_s: float = tuning.breather_delay_s + (need - agent.body.meters.energy) / tuning.breather_energy_per_s
			_clear(agent)
			_begin_wait(agent, agent.body.global_position, wait_s)
			return
		# Past a breather's reach: a thing to fetch is left for another; a site or the raft has no
		# other, so the bot sets out as it always did.
		if target != null and [&"pickup", &"palm", &"spot"].has(task):
			_bad[target.get_instance_id()] = true
			_clear(agent)
			_begin_wait(agent, agent.body.global_position, 1.0)
			return
	if agent.path.is_empty() and agent.body.global_position.distance_to(goal) > PlayerBody.HOLD_REACH_PX:
		# No way there. When it is only a matter of strength (a wade needs WADE_ENERGY), the target
		# is not a bad one: stand still for the breather (el-respiro) and try again.
		var meters := agent.body.meters
		var winded: bool = meters.energy < WADE_ENERGY and meters.tuning.breather_energy_per_s > 0.0 and meters.tuning.breather_energy_cap >= WADE_ENERGY and not _path(agent.body.global_position, goal).is_empty()
		if target != null and not winded:
			_bad[target.get_instance_id()] = true
		_clear(agent)
		_begin_wait(agent, agent.body.global_position, meters.tuning.breather_delay_s + (WADE_ENERGY + 2.0 - meters.energy) / meters.tuning.breather_energy_per_s if winded else 1.0)


func _begin_pickup(agent: Agent, item: WorldItem) -> void:
	_begin(agent, &"pickup", item, item.global_position)
	if agent.task == &"pickup":
		agent.slot_id = item.item_id
		agent.count_before = agent.body.inventory.count_id(item.item_id)
		_claims[item.get_instance_id()] = agent.peer


func _begin_wait(agent: Agent, at: Vector2, seconds: float) -> void:
	agent.task = &"wait"
	agent.explore_limit_s = 0.0
	agent.target = null
	agent.goal = at
	agent.task_s = 0.0
	agent.wait_s = seconds
	agent.arrived = false
	agent.path = _path(agent.body.global_position, at)


func _begin_use(agent: Agent, slot: int, use: int) -> void:
	var item := ItemUser.item_at(agent.body, slot)
	agent.task = &"use"
	agent.target = null
	agent.slot_id = item.id
	agent.use_index = use
	agent.task_s = 0.0
	agent.path.clear()
	agent.arrived = true
	agent.wait_s = item.uses[agent.use_index].time_s
	agent.goal = agent.body.global_position
	# Food is eaten out of the gulls' sight.
	if policy != Policy.IDLE and item.tags.has(DataEnums.ItemTag.FOOD) and not _gull_safe(agent.body.global_position):
		var safe: Vector2 = _nearest_cell(agent.body, func(cell: Vector2i) -> bool:
			return _gull_safe(_center(cell)) and not TerrainQuery.is_water(_built.terrain.terrain_at(cell)))
		# Out of strength, the way there is a crawl: a breather first (el-respiro), then the walk.
		var meters := agent.body.meters
		if safe != Vector2.INF and meters.energy <= 0.5 and meters.tuning.breather_delay_s > 0.0 and meters.tuning.breather_energy_per_s > 0.0 and safe.distance_to(agent.body.global_position) > 3.0 * TILE:
			_clear(agent)
			_note("peer %d: breather before eating" % agent.peer)
			_begin_wait(agent, agent.body.global_position, meters.tuning.breather_delay_s + breathe_to / meters.tuning.breather_energy_per_s)
			return
		if safe != Vector2.INF:
			agent.goal = safe
			agent.arrived = false
			agent.path = _path(agent.body.global_position, safe)
			_note("peer %d: %s eaten out of the gulls' sight, %.1f tiles off" % [agent.peer, item.id, safe.distance_to(agent.body.global_position) / TILE])


# donde-no-hay-monte: where a body goes on an island with neither scrub nor mangrove (the rocky key): the
# nearest cell by walking in the shade, which hides a body (a roof, a pit), or far enough for `far` (out of the light's reach, away from the
# soldiers), as the patrol's own hints say. Where it stands when there is none.
func _open_refuge(body: PlayerBody, far: Callable) -> Vector2:
	var at: Vector2 = _nearest_cell(body, func(cell: Vector2i) -> bool:
		if TerrainQuery.is_water(_built.terrain.terrain_at(cell)):
			return false
		return _built.terrain.is_shaded(cell) or far.call(cell))
	return at if at != Vector2.INF else body.global_position


# donde-no-hay-monte: whether a crouched body on `cell` is hidden: cover or shade.
func _hidden_at(cell: Vector2i) -> bool:
	return _covers(cell) or _built.terrain.is_shaded(cell)


# A patrol boat with its light on within the light's reach plus a margin.
func _boat_near(body: PlayerBody) -> bool:
	return _boat_reaches(body.global_position)


func _boat_reaches(at: Vector2) -> bool:
	for boat: Creature in LaunchSight.boats_of(session):
		if not boat.light_on or boat.data.patrol == null:
			continue
		# la-vigilancia: the reach the player sees drawn, at the boat's vigilance level.
		var reach: float = (boat.data.patrol.vigil_range_tiles(boat.vigilance) + COVER_MARGIN_TILES) * TILE
		if boat.position.distance_to(at) <= reach:
			return true
	return false


# Cover from the light: the nearest scrub (crouched) or mangrove; with neither, shade or out of its reach.
func _start_cover(agent: Agent) -> void:
	var at: Vector2 = _nearest_cell(agent.body, func(cell: Vector2i) -> bool:
		var terrain: DataEnums.Terrain = _built.terrain.terrain_at(cell)
		return terrain == DataEnums.Terrain.SCRUB or terrain == DataEnums.Terrain.MANGROVE)
	if at == Vector2.INF:
		at = _open_refuge(agent.body, func(cell: Vector2i) -> bool: return not _boat_reaches(_center(cell)))
	agent.task = &"cover"
	agent.target = null
	agent.goal = at
	agent.task_s = 0.0
	agent.arrived = false
	agent.path = _path(agent.body.global_position, at)
	if trace:
		_note("peer %d: cover" % agent.peer)


func _start_shallows(agent: Agent) -> void:
	# mareas (2026-12-10): the low tide uncovers the shallows beside the beach and the crabs follow
	# the dry sand, so a raid is waited out in water no tide uncovers (past the tide band).
	var tide := TideKeeper.of(session)
	var at: Vector2 = _nearest_cell(agent.body, func(cell: Vector2i) -> bool:
		return _built.terrain.terrain_at(cell) == DataEnums.Terrain.SHALLOWS and (tide == null or not tide.band.has(cell)))
	if at == Vector2.INF:
		at = agent.body.global_position
	agent.task = &"shallows"
	agent.target = null
	agent.goal = at
	agent.task_s = 0.0
	agent.arrived = false
	agent.path = _path(agent.body.global_position, at)


func _run_task(agent: Agent) -> void:
	var body := agent.body
	agent.task_s += dt
	# A target the game freed (a raft that fell apart, an item taken) ends the task.
	if TARGET_TASKS.has(agent.task) and not is_instance_valid(agent.target):
		_clear(agent)
		return
	if agent.task == &"shallows" and not _raid_on() and not _hunted(body):
		_clear(agent)
		return
	# vale-la-pena: the raft can go now: what was being looked for a companion waits for the next island.
	if not agent.mate_task.is_empty() and agent.task == agent.mate_task and int(agent.task_s) != int(agent.task_s - dt) and not _mates_low(MATE_DIRE_AT) and _way_clear():
		_clear(agent)
		return
	# el-novato: something it steps away from can stand by the very cell it walks to. A novice stepped up
	# and back there for five minutes, until it died of thirst; now it leaves that corner unwalked.
	if agent.task == &"wait" and agent.explore_limit_s > 0.0 and not agent.arrived and agent.task_s > agent.explore_limit_s:
		_walked[_block(_cell(agent.goal))] = true
		_sighted[_patch(_cell(agent.goal))] = true
		_note("peer %d: leaves %s unexplored" % [agent.peer, _cell(agent.goal)])
		_clear(agent)
		return
	if agent.task_s > TASK_LIMIT_S and agent.task != &"shallows" and agent.task != &"launch" and agent.task != &"cover" and agent.task != &"lie_low" and agent.task != &"shelter":
		if agent.target != null and is_instance_valid(agent.target):
			_bad[agent.target.get_instance_id()] = true
		_note("peer %d gave up %s" % [agent.peer, agent.task])
		_clear(agent)
		return
	if not agent.arrived:
		if (agent.task == &"blade" or agent.task == &"revive") and is_instance_valid(agent.target) and agent.target.global_position.distance_to(agent.goal) > TILE:
			agent.goal = agent.target.global_position
			agent.path = _path(body.global_position, agent.goal, body.meters.energy)
		if _walk(agent):
			agent.arrived = true
			agent.hold_s = 0.0
		# Also on arrival: one step with interact up, so the press that follows is a fresh one.
		return
	match agent.task:
		&"pickup":
			var item := agent.target as WorldItem
			var gone: bool = not is_instance_valid(item) or item.is_queued_for_deletion()
			var limit_s: float = 1.0 + (item.interactable.hold_time_s if not gone else 0.0)
			if gone or body.inventory.count_id(agent.slot_id) > agent.count_before or agent.hold_s > limit_s:
				if not gone and body.inventory.count_id(agent.slot_id) <= agent.count_before:
					_bad[item.get_instance_id()] = true
					if body.inventory.room_for(agent.slot_id) != Inventory.Room.ROOM_OK:
						_no_room[item.get_instance_id()] = true
				_clear(agent)
				return
			if agent.hold_s <= 0.0 and _party_can_use(body.inventory.item_for(agent.slot_id), DataEnums.Meter.THIRST):
				_make_room(agent, agent.slot_id)
			# A press, or the pick-up's hold (a hidden one, a lobster out of its trap).
			body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
			agent.hold_s += dt
		&"palm":
			var palm := agent.target as Palm
			if not is_instance_valid(palm) or palm.coconuts <= 0 or body.inventory.count_id(COCO) > agent.count_before or agent.hold_s > palm.hold_s + 1.0:
				_clear(agent)
				return
			if agent.hold_s <= 0.0:
				_make_room(agent, COCO)
			body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
			agent.hold_s += dt
		&"spot":
			var spot := agent.target as DrinkSpot
			if not is_instance_valid(spot) or body.meters.thirst >= 95.0:
				_clear(agent)
				return
			# One drink per press: let go when the hold completes, press again.
			if body.interaction_hold.completed:
				body.intent = MoveIntent.new()
				if policy != Policy.ATTENTIVE and body.meters.thirst >= drink_at + 20.0:
					_clear(agent)
			else:
				body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		&"use":
			agent.wait_s -= dt
			if agent.wait_s > 0.0:
				return
			var slot: int = _slot_of(body, agent.slot_id)
			if slot >= 0:
				_use(agent, slot, agent.use_index, 0)
			_clear(agent)
		&"blade":
			# Beside the holder: they hand the tool over (the game's hand-over, 1 tile, its hold).
			var holder := agent.target as PlayerBody
			var slot: int = holder.inventory.capability_slot(agent.use_index as DataEnums.Capability) if is_instance_valid(holder) else -1
			if slot < 0 or holder.meters.dead or holder.downed or holder.captive or holder.left_island:
				_clear(agent)
				return
			if body.global_position.distance_to(holder.global_position) > PlayerBody.HOLD_REACH_PX - 2.0:
				agent.arrived = false
				agent.path = _path(body.global_position, holder.global_position, body.meters.energy)
				if agent.path.is_empty():
					_clear(agent)
				return
			agent.hold_s += dt
			# The holder finishes what it is opening first, unless this one is clearly needier.
			var theirs: Agent = _agent_of(agent.other)
			var meter: DataEnums.Meter = agent.count_before as DataEnums.Meter
			if theirs != null and theirs.task == &"use" and body.meters.value(meter) >= holder.meters.value(meter) - 10.0:
				agent.hold_s = 0.0
				return
			if agent.hold_s >= PartyTuning.standard().handover_hold_s:
				var reason: HandOver.Reason = session.give_for(agent.other, slot, agent.peer)
				if reason != HandOver.Reason.OK:
					_note("peer %d: no blade from %d (%d)" % [agent.peer, agent.other, reason])
					_bad[holder.get_instance_id()] = true
				_clear(agent)
		&"revive":
			var hurt := agent.target as PlayerBody
			if not is_instance_valid(hurt) or not hurt.meters.downed or hurt.meters.dead:
				_clear(agent)
				return
			if body.global_position.distance_to(hurt.global_position) > PlayerBody.HOLD_REACH_PX:
				agent.arrived = false
				agent.path = _path(body.global_position, hurt.global_position)
				return
			agent.hold_s += dt
			if agent.hold_s >= 2.0:
				var slot: int = _slot_of(body, agent.slot_id)
				if slot >= 0:
					_use(agent, slot, agent.use_index, agent.other)
				_clear(agent)
		&"work":
			var site := agent.target as BuildSite
			if not is_instance_valid(site) or site.built or site.is_queued_for_deletion():
				_clear(agent)
				return
			var meters := body.meters
			var hungry_work: bool = policy != Policy.IDLE and meters.energy <= 0.000001 and site.recipe.work_energy_per_s > 0.0 and _has_source(agent, DataEnums.Meter.HUNGER)
			var thirsty: bool = meters.thirst < drink_at and game_s >= agent.dry_until_s and _has_source(agent, DataEnums.Meter.THIRST)
			# No strength for the work and nothing to eat for it: off the site, for the breather.
			var spent: bool = policy != Policy.IDLE and meters.energy <= 0.000001 and site.recipe.work_energy_per_s > 0.0 and meters.tuning.breather_energy_per_s > 0.0
			if hungry_work or spent or thirsty or (agent.hold_s > 0.5 and site.work_room() <= ROOM_EPSILON):
				_clear(agent)
				return
			body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
			agent.hold_s += dt
		&"mend":
			var raft := agent.target as Raft
			if not is_instance_valid(raft):
				_clear(agent)
				return
			if agent.hold_s <= 0.0:
				agent.count_before = roundi(raft.integrity)
				if raft.job == null and not _craft(agent, raft):
					_clear(agent)
					_begin_wait(agent, body.global_position, 2.0)
					return
			if raft.job == null:
				if agent.job_recipe != MEND:
					_inland_counts[&"fitted"] += 1 if raft.fittings.has(agent.job_recipe) else 0
					_note("fitted %s, raft %.0f of %.0f" % [agent.job_recipe, raft.integrity, raft.max_integrity])
				elif raft.integrity > float(agent.count_before):
					_stop["mends"] += 1
					_note("mend to %.0f" % raft.integrity)
				_clear(agent)
				return
			# Press on the job (deposit and start), keep holding while it is worked.
			body.intent = MoveIntent.new() if agent.hold_s <= 0.0 else MoveIntent.create(Vector2.ZERO, false, false, true)
			agent.hold_s += dt
			if agent.hold_s > 40.0:
				_clear(agent)
		&"still":
			_set_still_here(agent)
		&"well":
			var well := agent.target as Well
			if not is_instance_valid(well) or not well.bucket_up:
				_clear(agent)
				return
			# The draw is a hold at the well; then the bucket comes up full.
			body.intent = MoveIntent.new()
			agent.hold_s += dt
			if agent.hold_s >= well.hold_time_s:
				var before: int = body.inventory.count_id(well.item_id)
				well.use(body)
				_water_counts["well_cups"] += body.inventory.count_id(well.item_id) - before
				_clear(agent)
		&"well_fix":
			# el-faro-apagado: the fix is a hold at the broken well (halved with Papo beside it); the
			# rope goes in and the bucket comes up full.
			var well := agent.target as Well
			if not is_instance_valid(well) or not well.broken or not well.carries_fix(body):
				_clear(agent)
				return
			body.intent = MoveIntent.new()
			agent.hold_s += dt
			if agent.hold_s >= well.hold_time_for(body):
				well.use(body)
				if not well.broken:
					_water_counts["wells_fixed"] += 1
					_note("peer %d: fixed the well at %s" % [agent.peer, _cell(well.global_position)])
				_clear(agent)
		&"heading":
			var post := agent.target as RumboPost
			if not is_instance_valid(post) or not post.enabled:
				_clear(agent)
				return
			body.intent = MoveIntent.new()
			agent.hold_s += dt
			if agent.hold_s >= post.hold_time_s:
				post.use(body)
				_note("peer %d: turned the heading to %s" % [agent.peer, shell.travel.next_heading()])
				_clear(agent)
		&"still_take":
			var still := agent.target as SolarStill
			if is_instance_valid(still) and not still.is_queued_for_deletion() and still.cups > 0:
				var before: int = still.cups
				still.interactable.use(body)
				_water_counts["still_cups"] += before - still.cups
			_clear(agent)
		&"still_down":
			_take_still_down_here(agent)
		&"fire":
			_light_here(agent)
		&"fish":
			_fish_here(agent)
		&"roast":
			_roast_here(agent)
		&"craft":
			_craft_here(agent)
		&"distil":
			_distil_here(agent)
		&"boil":
			_boil_here(agent)
		&"bed":
			_bed_here(agent)
		&"inland":
			_inland_here(agent)
		&"wait":
			agent.wait_s -= dt
			if agent.wait_s <= 0.0:
				_clear(agent)
		&"shallows":
			pass
		&"cover", &"slip":
			body.intent = MoveIntent.create(Vector2.ZERO, false, true, false)
		&"bank":
			_clear(agent)
		&"hide":
			body.intent = MoveIntent.create(Vector2.ZERO, false, true, false)
			agent.wait_s -= dt
			if agent.wait_s <= 0.0:
				_clear(agent)
		&"lie_low":
			body.intent = MoveIntent.create(Vector2.ZERO, false, true, false)
		&"hand":
			_hand_here(agent)
		&"launch":
			_launch(agent)
		&"rest":
			_rest_here(agent)
		&"tie":
			_tie_here(agent)
		&"shelter":
			_shelter_here(agent)
		&"dig":
			_dig_here(agent)


func _launch(agent: Agent) -> void:
	var raft := agent.target as Raft
	if not is_instance_valid(raft) or raft.is_queued_for_deletion():
		_clear(agent)
		return
	var body := agent.body
	# Needs come first, also while waiting for the night.
	agent.wait_s += dt
	if agent.wait_s >= 3.0:
		agent.wait_s = 0.0
		var needy: bool = (body.meters.thirst < drink_at and _has_source(agent, DataEnums.Meter.THIRST)) or ((body.meters.hunger < eat_at or body.meters.energy < energy_at) and _has_source(agent, DataEnums.Meter.HUNGER))
		# la-pesca-del-bot: hungry with a line or a spear, or (careful) short of spare food beside the
		# raft while a squall holds the launch: off to the water.
		needy = needy or (body.meters.hunger < eat_at and _can_fish(agent)) or (policy == Policy.ATTENTIVE and _spares_short(agent) and _squall_wait() and _by_raft(agent) and not _fish_target(agent, true).is_empty())
		if needy or (policy == Policy.ATTENTIVE and body.meters.thirst < top_thirst - 15.0 and _has_source(agent, DataEnums.Meter.THIRST)) or IslandRoutes.too_loose(raft.integrity):
			_clear(agent)
			return
		# vale-la-pena: the wait for the dark is the time to see to a companion who asks.
		if not _way_clear() and _mate_errands < MATE_ERRANDS and _mates_low(MATE_ASKS_AT):
			_clear(agent)
			return
		# bien-comio-y-dormio: the wait for the dark is a good time to lie down.
		if _rest_wanted(agent) and not _rest_goal(agent).is_empty():
			_clear(agent)
			return
		# agua-dulce: the still's cup is fetched while the party waits.
		var still := _own_still(agent) if knows_water else null
		if still != null and still.cups > 0 and _cup_room(agent, still):
			_clear(agent)
			return
	var leader: Agent = null
	for other: Agent in agents:
		if _acting(other):
			leader = other
			break
	if leader != agent:
		return
	# squall-pressure (2026-12-10): an attentive player heeds the forecast and never puts to sea with a
	# squall felt coming, warned or falling; a rusher goes anyway.
	if policy == Policy.ATTENTIVE and _squall_about():
		return
	for other: Agent in agents:
		if _acting(other) and (other.task != &"launch" or not other.arrived):
			return
		# A teammate who is down is not left behind while they can still be stood up.
		if other.body.meters.downed and not other.body.meters.dead:
			return
	var seen: bool = LaunchSight.seen_in(session, body.global_position) != null
	if seen and policy != Policy.IDLE:
		agent.hold_s = 0.0
		body.intent = MoveIntent.new()
		return
	# agua-dulce: everything is ready but a still stands: its owner takes it down first (the jug
	# comes back), and the launch waits for them. la-sequia: an owner short of water whose still
	# will give its next cup in the sun soon keeps it up, and the party waits for that cup.
	if knows_water:
		var standing: bool = false
		var cup_coming: bool = false
		for other: Agent in agents:
			if _acting(other) and _own_still(other) != null:
				standing = true
				if _cup_worth_waiting(other):
					cup_coming = true
				elif other.task == &"launch":
					_clear(other)
		if standing:
			if not cup_coming:
				_launch_wanted_s = game_s
			agent.hold_s = 0.0
			body.intent = MoveIntent.new()
			return
	# vale-la-pena: nobody is left on the sand for walking slower: a minute an island, no more.
	if policy != Policy.IDLE and _mate_wait_s < MATE_WAIT_S and _mate_behind(raft):
		_mate_wait_s += dt
		agent.hold_s = 0.0
		body.intent = MoveIntent.new()
		return
	_launch_tries_s -= dt
	if _launch_tries_s > 0.0:
		body.intent = MoveIntent.new()
		return
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	agent.hold_s += dt
	if agent.hold_s > Raft.LAUNCH_HOLD_S + 0.3:
		# Refused (seen, or too loose): let go and try again in a while.
		if seen:
			_stop["seen"] += 1
		agent.hold_s = 0.0
		_launch_tries_s = 10.0
		body.intent = MoveIntent.new()
		if IslandRoutes.too_loose(raft.integrity):
			_clear(agent)


# Walks one step along the path; true once at the goal.
func _walk(agent: Agent) -> bool:
	var body := agent.body
	while not agent.path.is_empty() and body.global_position.distance_to(agent.path[0]) <= AT_PX:
		agent.path.pop_front()
	if agent.path.is_empty():
		body.intent = MoveIntent.new()
		return true
	# A full stride, or the part of one that lands on the waypoint. el-ciclon: the storm's wind adds its
	# push to the step, so the stride aims for the waypoint less what the wind carries the body.
	var push_px: Vector2 = StormExposure.push(body.climate, session.terrain, _cell(body.global_position), body.storm_out_in_it()) * dt * TILE
	var to: Vector2 = agent.path[0] - body.global_position - push_px
	var exhausted: bool = body.meters.energy <= MovementModel.EXHAUSTED_EPSILON
	var crouch: bool = (agent.sneaking or _on_rotten_deck(agent)) and not exhausted
	var run: bool = agent.running and not exhausted and not crouch
	var speed: float = (MovementModel.CRAWL_SPEED if exhausted else (MovementModel.CROUCH_SPEED if crouch else (MovementModel.RUN_SPEED if run else MovementModel.WALK_SPEED))) * body.meters.speed_factor()
	var stride_px: float = maxf(speed * dt * TILE, 0.001)
	body.intent = MoveIntent.create(to / stride_px if to.length() < stride_px else to.normalized(), run, crouch, false)
	return false


# el-casco-por-dentro: whether the next step is on the wreck's rotten plates, which every policy but the
# novice (and the idle bot) crosses crouched, as the warning by them says.
func _on_rotten_deck(agent: Agent) -> bool:
	if policy == Policy.NOVICE or policy == Policy.IDLE:
		return false
	const ROTTEN: DataEnums.Terrain = DataEnums.Terrain.ROTTEN_DECK
	return session.terrain.terrain_at(_cell(agent.body.global_position)) == ROTTEN or session.terrain.terrain_at(_cell(agent.path[0])) == ROTTEN


func _path(from: Vector2, to: Vector2, energy: float = 100.0) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var a: Vector2i = _cell(from)
	var b: Vector2i = _cell(to)
	# A float can carry a body past the map's edge: the way back starts at the nearest cell on it.
	if not _land.is_in_boundsv(a):
		var region: Rect2i = _land.region
		a = Vector2i(clampi(a.x, region.position.x, region.end.x - 1), clampi(a.y, region.position.y, region.end.y - 1))
	if not _land.is_in_boundsv(b):
		return points
	if _land.is_point_solid(b):
		b = _walkable_near(b)
	if _land.is_point_solid(a):
		a = _walkable_near(a)
	if b.x < 0 or a.x < 0:
		return points
	var cells: Array[Vector2i] = []
	if not _dry.is_point_solid(a) and not _dry.is_point_solid(b):
		cells = _dry.get_id_path(a, b)
	if cells.is_empty() and a != b:
		# Standing in water already (the shallows a raid drove it to), the only way is out through it.
		if energy < WADE_ENERGY and not _dry.is_point_solid(a) and not TerrainQuery.is_water(session.terrain.terrain_at(a)):
			return points
		cells = _land.get_id_path(a, b)
	for i: int in range(1, cells.size() - 1):
		points.append(_center(cells[i]))
	if cells.is_empty() and a != b:
		return points
	points.append(to if _cell(to) == b else _center(b))
	return points


# Energy the water on `points` costs to swim (a stroke's drain at swim speed per tile), with a
# margin for the current; 0 for a dry way.
func _swim_need(points: Array[Vector2]) -> float:
	var wet: int = 0
	for point: Vector2 in points:
		if TerrainQuery.is_water(session.terrain.terrain_at(_cell(point))):
			wet += 1
	if wet == 0:
		return 0.0
	return float(wet) * MovementModel.SWIM_ENERGY_PER_S / MovementModel.SWIM_SPEED * SWIM_MARGIN + 2.0


func _walkable_near(cell: Vector2i) -> Vector2i:
	for radius: int in range(1, 3):
		for dy: int in range(-radius, radius + 1):
			for dx: int in range(-radius, radius + 1):
				var next := cell + Vector2i(dx, dy)
				if _land.is_in_boundsv(next) and not _land.is_point_solid(next):
					return next
	return Vector2i(-1, -1)


# The centre of the walkable cell nearest `body` by walking for which `fits` holds, or Vector2.INF.
func _nearest_cell(body: PlayerBody, fits: Callable) -> Vector2:
	var start: Vector2i = _cell(body.global_position)
	if not _land.is_in_boundsv(start):
		return Vector2.INF
	var seen: Dictionary[Vector2i, bool] = {start: true}
	var queue: Array[Vector2i] = [start]
	var at: int = 0
	while at < queue.size():
		var cell: Vector2i = queue[at]
		at += 1
		if fits.call(cell):
			return _center(cell)
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next: Vector2i = cell + step
			if seen.has(next) or not _land.is_in_boundsv(next) or _land.is_point_solid(next):
				continue
			seen[next] = true
			queue.append(next)
	return Vector2.INF


# --- vale-la-pena: who travels along --------------------------------------------------------------

# The living companions on this island, in the order they joined.
func _mates() -> Array[CompanionBody]:
	var found: Array[CompanionBody] = []
	var keeper := NpcKeeper.of(session) if is_instance_valid(session) and not companions.is_empty() else null
	if keeper == null or keeper.is_queued_for_deletion() or keeper.companions == null:
		return found
	for id: StringName in keeper.companions.members:
		var body: CompanionBody = keeper.companions.members[id].body
		if is_instance_valid(body) and not body.is_queued_for_deletion() and body.alive:
			found.append(body)
	return found


# Steps every role of the keeper that no rule of the bot steps already.
func _step_everybody(keeper: NpcKeeper, delta: float) -> void:
	if keeper == null or keeper.is_queued_for_deletion():
		return
	for role: NpcRole in keeper.roles:
		if role == keeper.balseros or (role == keeper.companions and not companions.is_empty()):
			continue
		if role.has_method(&"_physics_process"):
			role.call(&"_physics_process", delta)
	keeper.sign_talk.step(delta)


# Joins the ones due on this island and steps the companions' keeper (the tree is paused), noting what
# becomes of each.
func _step_mates(keeper: NpcKeeper, delta: float) -> void:
	if companions.is_empty() or keeper == null or keeper.is_queued_for_deletion() or keeper.companions == null:
		return
	var party := keeper.companions
	var index: int = int(_stop.get("index", 0))
	if shell.crossings.is_empty() and _acting(agents[0]):
		for id: StringName in _mates_due.keys():
			if index >= _mates_due[id]:
				_mates_due.erase(id)
				# Yunior joins on a meal; the others eat nothing as they join.
				var block: CompanionData = (GameState.content.get_entry(NpcKeeper.CONTENT_TYPE, id) as NpcData).companion
				party.call(&"_join", id, agents[0].body.global_position, 30.0 if block.start_hunger < 30.0 else 0.0, agents[0].body)
				_mate_counts[id] = {"joined": index, "drinks": 0, "meals": 0, "cures": 0, "gifts": 0, "end": "along"}
				_note("%s joins" % id)
	party.call(&"_physics_process", delta)
	for id: StringName in party.members:
		var member: CompanionKeeper.Member = party.members[id]
		var end: String = "along" if member.fate == EndingRoleData.NpcEndState.ANY else ("dead" if member.fate == EndingRoleData.NpcEndState.DIED else ("stayed" if member.fate == EndingRoleData.NpcEndState.STAYED else "left"))
		var gifts: int = 0
		for key: String in session.run_record.claims:
			gifts += int(key.begins_with("trae_%s@" % id))
		if _mate_counts.has(id) and _mate_counts[id]["gifts"] != gifts:
			_mate_counts[id]["gifts"] = gifts
			_note("%s brings something" % id)
		if _mate_counts.has(id) and _mate_counts[id]["end"] != end:
			_mate_counts[id]["end"] = end
			_note("%s is %s (thirst %.0f hunger %.0f)" % [id, end, member.state.thirst, member.state.hunger])


# A companion who asks and is worse off than the bot (by as much as makes a teammate go first) gets what
# is in the bag.
func _share(agent: Agent) -> bool:
	if policy == Policy.IDLE or companions.is_empty():
		return false
	for mate: CompanionBody in _mates():
		var block: CompanionData = mate.data.companion
		var state: CompanionState = CompanionState.of_node(mate)
		if not block.has_meters:
			continue
		for drink: bool in [true, false]:
			var level: float = state.thirst if drink else state.hunger
			var mine: float = agent.body.meters.thirst if drink else agent.body.meters.hunger
			if level > MATE_ASKS_AT or level > mine - 10.0:
				continue
			var slot: int = _mate_slot(agent.body, block, drink)
			if slot >= 0:
				_begin_hand(agent, mate, agent.body.inventory.slots[slot].item_id)
				return true
	return false


# What a player who reads the badges does for a companion: the cure it asks for, a drink into a dry
# flask (one that is not the last while nobody is parched), a meal when it says it is hungry. The
# player's own thirst and hunger come first (`_choose`).
func _care(agent: Agent) -> bool:
	if policy == Policy.IDLE or companions.is_empty():
		return false
	for mate: CompanionBody in _mates():
		var block: CompanionData = mate.data.companion
		var state: CompanionState = CompanionState.of_node(mate)
		var cure: Array[StringName] = CompanionNeed.cure_items(state, block)
		if not cure.is_empty():
			var missing: StringName = &""
			for id: StringName in cure:
				if missing.is_empty() and agent.body.inventory.count_id(id) < 1:
					missing = id
			if missing.is_empty():
				_begin_hand(agent, mate, cure[0])
				return true
			if _fetch_for_mate(agent, func(item: WorldItem) -> bool: return item.item_id == missing):
				return true
		if not block.has_meters:
			continue
		var parched: bool = state.thirst <= MATE_ASKS_AT
		if parched or state.flask_empty():
			var drink: int = _mate_slot(agent.body, block, true)
			if drink >= 0 and (parched or _carried_units(agent.body, DataEnums.Meter.THIRST) > 1):
				_begin_hand(agent, mate, agent.body.inventory.slots[drink].item_id)
				return true
			if parched and drink < 0 and (state.thirst <= MATE_DIRE_AT or not _way_clear()):
				if _fetch_for_mate(agent, func(item: WorldItem) -> bool: return CompanionVitals.fill_of(block, item.item_id) > 0.0):
					return true
				if _mate_errands < MATE_ERRANDS and _gather_source(agent, DataEnums.Meter.THIRST):
					return _errand(agent)
				# Nothing lies about: a cup off the still's fire, as for its own thirst.
				if knows_water and _mate_errands < MATE_ERRANDS and _distil(agent):
					return _errand(agent)
		if state.hunger <= MATE_ASKS_AT:
			var food: int = _mate_slot(agent.body, block, false)
			if food >= 0:
				_begin_hand(agent, mate, agent.body.inventory.slots[food].item_id)
				return true
			if state.hunger > MATE_DIRE_AT and _way_clear():
				continue
			if _fetch_for_mate(agent, func(item: WorldItem) -> bool: return _mate_eats(block, agent.body.inventory.item_for(item.item_id))):
				return true
			# Nobody eats it raw: what is carried goes on a fire, or a fish is caught for it first.
			if _raw_slot(agent.body) >= 0:
				if _roast(agent, true):
					return true
			elif _mate_errands < MATE_ERRANDS and _fish(agent, false):
				return _errand(agent)
	return false


# Whether it is an hour to leave in: a raft (a loose one is mended first), no squall about and no boat
# that sees it go; or dusk, when a careful player is already on the way back to it.
func _way_clear() -> bool:
	var raft := _raft()
	return raft != null and not _squall_about() and (session.climate.phase == DataEnums.DayPhase.DUSK or LaunchSight.seen_in(session, raft.global_position) == null)


func _fetch_for_mate(agent: Agent, fits: Callable) -> bool:
	if _mate_errands >= MATE_ERRANDS:
		return false
	var item := _nearest_pickup(agent, fits)
	if item == null:
		return false
	_begin_pickup(agent, item)
	return _errand(agent)


# What it has just begun is for a companion: counted, and dropped if the raft can leave before it is done.
func _errand(agent: Agent) -> bool:
	_mate_errands += 1
	agent.mate_task = agent.task
	return true


# Whether a companion's thirst or hunger is down to `level`.
func _mates_low(level: float) -> bool:
	for mate: CompanionBody in _mates():
		var state: CompanionState = CompanionState.of_node(mate)
		if mate.data.companion.has_meters and (state.thirst <= level or state.hunger <= level):
			return true
	return false


# The slot of a carried drink its flask takes (`drink`), or of food it eats, or -1.
func _mate_slot(body: PlayerBody, block: CompanionData, drink: bool) -> int:
	for index: int in body.inventory.slots.size():
		var item := ItemUser.item_at(body, index)
		if item == null or _spoil_state(body, index) == Spoilage.State.PODRIDO:
			continue
		if CompanionVitals.fill_of(block, item.id) > 0.0 if drink else _mate_eats(block, item):
			return index
	return -1


func _mate_eats(block: CompanionData, item: ItemData) -> bool:
	return item != null and CompanionVitals.fill_of(block, item.id) <= 0.0 and CompanionVitals.food_gain(item) > 0.0 \
			and not CompanionVitals.harmful_food(item, session.run_record) and not PlantLooks.hides(item, session)


func _begin_hand(agent: Agent, mate: CompanionBody, item_id: StringName) -> void:
	_begin(agent, &"hand", mate, mate.global_position)
	agent.slot_id = item_id


# Beside the companion: the item in hand and the talk point's hold, the same path a player's takes.
func _hand_here(agent: Agent) -> void:
	var mate := agent.target as CompanionBody
	var slot: int = _slot_of(agent.body, agent.slot_id)
	if not is_instance_valid(mate) or mate.is_queued_for_deletion() or not mate.alive or slot < 0:
		_clear(agent)
		return
	if agent.body.global_position.distance_to(mate.global_position) > MATE_REACH_TILES * TILE:
		agent.arrived = false
		agent.path = _path(agent.body.global_position, mate.global_position, agent.body.meters.energy)
		if agent.path.is_empty():
			_clear(agent)
		return
	agent.hold_s += dt
	if agent.hold_s < mate.interactable.hold_time_s:
		return
	var drink: bool = CompanionVitals.fill_of(mate.data.companion, agent.slot_id) > 0.0
	var before: int = agent.body.inventory.count_id(agent.slot_id)
	agent.body.held_slot = slot
	NpcKeeper.of(session).companions.used(mate, agent.body)
	if agent.body.inventory.count_id(agent.slot_id) < before and _mate_counts.has(mate.npc_id):
		_mate_counts[mate.npc_id]["drinks" if drink else ("meals" if _mate_eats(mate.data.companion, agent.body.inventory.item_for(agent.slot_id)) else "cures")] += 1
		_note("%s takes a %s" % [mate.npc_id, agent.slot_id])
	_clear(agent)


# Whether a companion who may cross on the raft is still walking to it.
func _mate_behind(raft: Raft) -> bool:
	for mate: CompanionBody in _mates():
		if not mate.data.companion.allowed_vessels.is_empty() and not mate.data.companion.allowed_vessels.has(DataEnums.Vessel.RAFT):
			continue
		if mate.global_position.distance_to(raft.global_position) > MATE_BOARD_TILES * TILE:
			return true
	return false


# --- agua-dulce: making water -------------------------------------------------------------------

# The stills standing on the island.
func _stills() -> Array[SolarStill]:
	var found: Array[SolarStill] = []
	for node: Node in session.entities.get_children():
		var still := node as SolarStill
		if still != null and not still.is_queued_for_deletion():
			found.append(still)
	return found


# The nearest still with a cup in it that this agent may go to, or null.
func _still_with_cups(agent: Agent) -> SolarStill:
	var best: SolarStill = null
	for still: SolarStill in _stills():
		if still.cups <= 0 or not _free_for(agent, still):
			continue
		if best == null or agent.body.global_position.distance_to(still.global_position) < agent.body.global_position.distance_to(best.global_position):
			best = still
	return best


func _begin_take(agent: Agent, still: SolarStill) -> void:
	_begin(agent, &"still_take", still, still.global_position)
	if agent.task == &"still_take":
		_claims[still.get_instance_id()] = agent.peer


# el-faro: the nearest well this agent knows with its bucket up and nobody else going to it, or null.
func _well_up(agent: Agent) -> Well:
	var best: Well = null
	for node: Node in session.get_children():
		var well := node as Well
		if well == null or not well.bucket_up or _bad.has(well.get_instance_id()) or not _knows(well) or not _free_for(agent, well):
			continue
		# el-hotel: raw water (the pool) is drawn no faster than the sticks can boil it.
		if _boils(agent.body.inventory.item_for(well.item_id)) and _raw_water_count(agent.body) >= maxi(STILL_TUNING.roast_slots, 1):
			continue
		if best == null or agent.body.global_position.distance_to(well.global_position) < agent.body.global_position.distance_to(best.global_position):
			best = well
	return best


func _begin_draw(agent: Agent, well: Well) -> void:
	_begin(agent, &"well", well, well.global_position)
	if agent.task == &"well":
		_claims[well.get_instance_id()] = agent.peer


# el-faro-apagado: the nearest broken well this agent knows, while it carries the fix (a rope) and
# nobody else is going to it, or null. The novice never fixes one.
func _well_to_fix(agent: Agent) -> Well:
	if policy == Policy.NOVICE:
		return null
	var best: Well = null
	for node: Node in session.get_children():
		var well := node as Well
		if well == null or not well.broken or not well.carries_fix(agent.body) or _bad.has(well.get_instance_id()) or not _knows(well) or not _free_for(agent, well):
			continue
		if best == null or agent.body.global_position.distance_to(well.global_position) < agent.body.global_position.distance_to(best.global_position):
			best = well
	return best


func _begin_fix(agent: Agent, well: Well) -> void:
	_begin(agent, &"well_fix", well, well.global_position)
	if agent.task == &"well_fix":
		_claims[well.get_instance_id()] = agent.peer


# el-faro: at a fork, walks to the arrow post and turns it, one turn a visit, until the party heads
# where the heading policy wants. False with no fork ahead, once the heading holds, or when it already
# points there.
func _turn_heading(agent: Agent) -> bool:
	var travel: IslandTravel = shell.travel
	if travel == null or travel.heading_locked():
		return false
	var goal: StringName = _heading_goal(travel)
	if goal.is_empty() or travel.next_heading() == goal:
		return false
	var post := session.get_node_or_null(NodePath(String(RumboPost.NODE_NAME))) as RumboPost
	if post == null or not post.enabled or _bad.has(post.get_instance_id()):
		return false
	_begin(agent, &"heading", post, post.global_position)
	return agent.task == &"heading"


# The island the heading policy wants at the fork ahead, or empty with no fork there.
func _heading_goal(travel: IslandTravel) -> StringName:
	var index: int = travel.history.current_index() + 1
	var offered: Array[StringName] = Journey.offers(index, travel.run_seed())
	if offered.size() < 2:
		return &""
	for choice: String in heading.split("+", false):
		match choice:
			"first":
				return offered[0]
			"main":
				if offered.has(Journey.island_id(index)):
					return Journey.island_id(index)
			"random":
				if not _random_heading.has(index):
					_random_heading[index] = offered[_dice.randi_range(0, offered.size() - 1)]
				return _random_heading[index]
			_:
				if offered.has(StringName(choice)):
					return StringName(choice)
	return offered[0]


# The agent's own still on this island, or null once it is gone.
func _own_still(agent: Agent) -> SolarStill:
	if not _still_of.has(agent.peer):
		return null
	# Read untyped: a still someone else took down is a freed instance, and assigning one to a
	# typed variable is a script error that would abort the caller every frame (the launch with it).
	var held: Variant = _still_of.get(agent.peer)
	var still: SolarStill = held as SolarStill if is_instance_valid(held) else null
	if still == null or still.is_queued_for_deletion():
		_still_of.erase(agent.peer)
		var near: PackedStringArray = []
		var at: Vector2 = _still_at.get(agent.peer, Vector2.INF)
		for other: Agent in agents:
			if is_instance_valid(other.body) and at != Vector2.INF and other.body.global_position.distance_to(at) <= 2.0 * TILE:
				near.append("peer %d %s" % [other.peer, other.task])
		_note("peer %d: its still is gone (not taken down by them; near it: %s)" % [agent.peer, ", ".join(near)])
		return null
	return still


# Each island, with a nailon and a jug in the bag, a still on the sunny ground nearest the raft's
# site (one per agent); with one of them, fetch the other. False when there is nothing to do for a
# still.
func _set_still(agent: Agent) -> bool:
	# el-ciclon: no still while the hurricane is warned or blowing: it takes whatever stands.
	if game_s < _still_after_s or _own_still(agent) != null or _hurricane() != null:
		return false
	var body := agent.body
	var has_nailon: bool = body.inventory.count_id(NAILON) > 0
	var has_jug: bool = body.inventory.count_id(JUG) > 0
	if has_nailon and has_jug:
		# A still only counts daylight, and the launch comes in the dark: one set at night would come
		# down again before its first cup, the nailon torn for nothing. It goes up at dawn instead.
		if sky.clock.time_of_day_s >= DayClock.NIGHT_START_S:
			return false
		# el-recado (on unless `--norte-read=0`): once the norte's first line has come, a still whose first cup
		# would come after the grey sky is not set at all: the nailon and the hold for nothing.
		if _clouds_left_s() <= STILL_TUNING.still_sun_s:
			_still_after_s = INF
			_note("peer %d: no still, the grey sky comes first" % agent.peer)
			return false
		var recipe := GameState.content.get_entry(&"recipes", STILL_RECIPE) as RecipeData
		var site := _site()
		var from: Vector2 = site.global_position if site != null else body.global_position
		var at: Vector2 = _ground_spot(from, recipe, true)
		if at == Vector2.INF:
			_still_after_s = game_s + 60.0
			return false
		_begin(agent, &"still", null, at)
		return agent.task == &"still"
	var wanted: StringName = JUG if has_nailon else NAILON
	var item := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == wanted)
	if item == null:
		return false
	_begin_pickup(agent, item)
	return true


# The careful stop before a launch: a nailon (and a jug for it) carried on, for the next long stay.
func _carry_still_parts(agent: Agent) -> bool:
	var body := agent.body
	var wanted: StringName = &""
	if body.inventory.count_id(NAILON) <= 0:
		wanted = NAILON
	elif body.inventory.count_id(JUG) <= 0:
		wanted = JUG
	if wanted.is_empty():
		return false
	var item := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == wanted)
	if item == null:
		return false
	_begin_pickup(agent, item)
	return true


# At the still's cell: the jug in hand, the recipe's hold, then the still.
func _set_still_here(agent: Agent) -> void:
	var body := agent.body
	var jug: int = _slot_of(body, JUG)
	if jug < 0 or body.inventory.count_id(NAILON) <= 0:
		_clear(agent)
		return
	body.held_slot = jug
	var recipe := GameState.content.get_entry(&"recipes", STILL_RECIPE) as RecipeData
	agent.hold_s += dt
	if agent.hold_s < body.crafter.recipe_time(recipe):
		return
	var made := body.crafter.make_on_ground(body.position) as SolarStill
	if made == null:
		_still_after_s = game_s + 60.0
		_note("peer %d: no still at %s" % [agent.peer, _cell(body.global_position)])
	else:
		_known[made.get_instance_id()] = true
		_still_of[agent.peer] = made
		_still_at[agent.peer] = made.global_position
		_water_counts["stills"] += 1
		_note("peer %d: still up at %s (%.0f s into the day, island %ds in)" % [agent.peer, _cell(body.global_position), sky.clock.time_of_day_s, int(_stop.get("ashore_s", 0.0))])
	_clear(agent)


# Before the launch: the cups out of the agent's still (while there is room for them), and once the
# launch's leader has found everything else ready (the party at the raft, no lookout, no squall), the
# still taken down for its jug. While the party waits for the dark the still keeps working.
func _still_down(agent: Agent) -> bool:
	var still := _own_still(agent)
	if still == null:
		return false
	if still.cups > 0 and _cup_room(agent, still):
		_begin_take(agent, still)
		return agent.task == &"still_take"
	if game_s - _launch_wanted_s > LAUNCH_WANTED_S or not _launch_ready():
		return false
	# la-sequia: a still holding cups the bag has no room for cannot be taken down: it is left
	# standing, jug and all, rather than holding the launch.
	if still.cups > 0:
		_still_of.erase(agent.peer)
		_still_after_s = INF
		_note("peer %d: still left standing with %d cups (bag full)" % [agent.peer, still.cups])
		return false
	_begin(agent, &"still_down", still, still.global_position)
	return agent.task == &"still_down"


# la-sequia: whether `agent`'s still is worth one more wait before the launch: the agent carries
# fewer drinks than it likes to and has room for a cup, the still has room and the sun on it now,
# its next cup comes before the daylight ends, no raid is on and the agent is not hungry.
# el-norte: never under the norte's grey sky (the still counts no sun), nor once the norte has come
# when the bot hurries (`--norte-hurry=1`).
func _cup_worth_waiting(agent: Agent) -> bool:
	var still: SolarStill = _own_still(agent)
	var body := agent.body
	if still == null or still.cups >= still.tuning.still_max_cups or not still.sunny() or _raid_on() or _hurried():
		return false
	if not _cup_room(agent, still):
		return false
	if _carried_units(body, DataEnums.Meter.THIRST) >= spare_drinks or body.meters.hunger < eat_at:
		return false
	var wait_s: float = maxf(still.tuning.still_sun_s - still.sun_s, 0.0)
	var daylight_left_s: float = DayClock.NIGHT_START_S - sky.clock.time_of_day_s
	return wait_s < daylight_left_s and wait_s < _clouds_left_s()


# el-recado (on unless `--norte-read=0`): seconds of stay before the norte's grey sky stops the still, for
# a careful player that has heard the norte's first line (level 1 or more); INF otherwise.
func _clouds_left_s() -> float:
	if not norte_read or policy != Policy.ATTENTIVE or sky == null or sky.norte < 1:
		return INF
	var spawner := session.get_node_or_null(^"Creatures") as CreatureSpawner
	if spawner == null:
		return INF
	return spawner.norte_tuning.seconds_to_clouds(spawner.world.stay_s, spawner.stage, spawner.norte_party)


# Whether the bag takes one more of the still's cups.
func _cup_room(agent: Agent, still: SolarStill) -> bool:
	var cup: StringName = still.recipe.produces_item_id if still.recipe != null else &"still_cup"
	return agent.body.inventory.room_for(cup) == Inventory.Room.ROOM_OK


# el-norte (`--norte-hurry=1` only): whether a careful player hurries off this island: its sea has
# started building. A hurried player still drinks, eats and picks up what is at hand, as before; it
# only stops waiting for its still's next cup.
func _hurried() -> bool:
	return norte_hurry and policy == Policy.ATTENTIVE and sky != null and sky.norte >= 1


# Whether the raft could put to sea now: no lookout sees it and (for the careful) no squall about.
func _launch_ready() -> bool:
	var raft := _raft()
	if raft == null:
		return false
	if policy == Policy.ATTENTIVE and _squall_about():
		return false
	return LaunchSight.seen_in(session, raft.global_position) == null


# At the still, nothing in hand: the take-down hold, then the jug back in the bag.
func _take_still_down_here(agent: Agent) -> void:
	var body := agent.body
	var still := agent.target as SolarStill
	if still == null or not is_instance_valid(still) or still.is_queued_for_deletion():
		_clear(agent)
		return
	var point := still.get_node_or_null(NodePath(Dismantle.NODE_NAME)) as Dismantle
	body.held_slot = -1
	if point == null or not point.usable_by(body):
		_still_of.erase(agent.peer)
		_clear(agent)
		return
	agent.hold_s += dt
	if agent.hold_s < point.hold_time_for(body):
		return
	if point.take_down(body):
		_note("peer %d: still down (%.0f s into the day, %.0f s of sun toward the next cup)" % [agent.peer, sky.clock.time_of_day_s, still.sun_s])
		# Taken down for the launch: no other goes up on this island (a spare nailon would otherwise
		# go straight into a still that comes down again, torn each time).
		_still_after_s = INF
	_still_of.erase(agent.peer)
	_clear(agent)


# The lit fires whose pot can distil now: hot, with the pot standing empty on it or room for one.
func _hot_fires(carries_pot: bool) -> Array[Fire]:
	var found: Array[Fire] = []
	for node: Node in session.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Fire
		if fire == null or fire.is_queued_for_deletion() or fire.pot == null or _bad.has(fire.get_instance_id()):
			continue
		if not fire.pot.is_hot():
			continue
		if (fire.pot.mounted and fire.pot.ids().is_empty()) or (not fire.pot.mounted and carries_pot):
			found.append(fire)
	return found


# Whether this agent could distil a drink now: a jug, and a hot fire it can use or a pot and what a
# fogatica takes.
func _can_distil(agent: Agent) -> bool:
	var body := agent.body
	if body.inventory.count_id(JUG) <= 0:
		return false
	var carries_pot: bool = body.inventory.count_id(POT) > 0
	if not _hot_fires(carries_pot).is_empty():
		return true
	if not carries_pot or game_s < agent.dry_until_s:
		return false
	var recipe := GameState.content.get_entry(&"recipes", FIRE_RECIPE) as RecipeData
	return body.inventory.count_id(DRIFTWOOD) >= int(recipe.inputs.get(DRIFTWOOD, 2)) and body.inventory.count_tag(DataEnums.ItemTag.TINDER) > 0


# Seawater through the pot: go to a hot fire the pot can stand on; with `lit_only`, nothing else.
# Otherwise fetch what is missing (a jug, the pot, two sticks, tinder) and light a fogatica for it.
func _distil(agent: Agent, lit_only: bool = false) -> bool:
	var body := agent.body
	if body.inventory.count_id(JUG) <= 0:
		if lit_only:
			return false
		var jug := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == JUG)
		if jug == null or (body.inventory.count_id(POT) <= 0 and _hot_fires(false).is_empty()):
			return false
		_begin_pickup(agent, jug)
		return true
	var carries_pot: bool = body.inventory.count_id(POT) > 0
	var best: Fire = null
	for fire: Fire in _hot_fires(carries_pot):
		if best == null or body.global_position.distance_to(fire.global_position) < body.global_position.distance_to(best.global_position):
			best = fire
	if best != null:
		_begin(agent, &"distil", best, best.global_position)
		return agent.task == &"distil"
	if lit_only or game_s < agent.dry_until_s:
		return false
	if not carries_pot:
		var pot := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == POT)
		if pot == null:
			return false
		_begin_pickup(agent, pot)
		return true
	var recipe := GameState.content.get_entry(&"recipes", FIRE_RECIPE) as RecipeData
	if body.inventory.count_id(DRIFTWOOD) < int(recipe.inputs.get(DRIFTWOOD, 2)):
		var wood := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == DRIFTWOOD)
		if wood == null:
			return false
		_begin_pickup(agent, wood)
		return true
	if body.inventory.count_tag(DataEnums.ItemTag.TINDER) <= 0:
		var tinder := _nearest_pickup(agent, func(found: WorldItem) -> bool:
			var item: ItemData = body.inventory.item_for(found.item_id)
			return item != null and item.tags.has(DataEnums.ItemTag.TINDER))
		if tinder == null:
			return false
		_begin_pickup(agent, tinder)
		return true
	# Friction costs energy; with none to spare the fire waits for a breather.
	if body.inventory.capability_slot(recipe.fast_tool) < 0 and body.meters.energy < recipe.ground_energy + 1.0:
		return false
	var at: Vector2 = _ground_spot(body.global_position, recipe, false)
	if at == Vector2.INF:
		agent.dry_until_s = game_s + 30.0
		return false
	_begin(agent, &"fire", null, at)
	return agent.task == &"fire"


# At the fire's cell: nothing in hand, the recipe's hold (the lighter's, or friction's), the fire.
func _light_here(agent: Agent) -> void:
	var body := agent.body
	var recipe := GameState.content.get_entry(&"recipes", FIRE_RECIPE) as RecipeData
	body.held_slot = -1
	agent.hold_s += dt
	if agent.hold_s < body.crafter.recipe_time(recipe):
		return
	var made := body.crafter.make_on_ground(body.position) as Fire
	if made == null:
		agent.dry_until_s = game_s + 30.0
		_note("peer %d: no fire at %s" % [agent.peer, _cell(body.global_position)])
	else:
		_bot_fires.append(made)
		if agent.purpose == &"roast":
			_food_counts["roast_fires"] += 1
			_note("peer %d: fogatica lit to roast at %s" % [agent.peer, _cell(body.global_position)])
		elif agent.purpose == &"boil":
			_water_counts["boil_fires"] += 1
			_note("peer %d: fogatica lit to boil water at %s" % [agent.peer, _cell(body.global_position)])
		elif agent.purpose == &"sleep":
			_rest_counts["fires"] += 1
			_note("peer %d: fogatica lit to sleep by at %s" % [agent.peer, _cell(body.global_position)])
		else:
			_water_counts["fires"] += 1
			_note("peer %d: fogatica lit to distil at %s" % [agent.peer, _cell(body.global_position)])
	_clear(agent)


# Beside a hot fire: the pot on it, the jug in hand, a hold for each cup; a stick on it when it burns
# low and there is wood to spare; the pot back before the fire dies. Done once thirsty enough to drink
# or carrying enough.
func _distil_here(agent: Agent) -> void:
	var body := agent.body
	var fire := agent.target as Fire
	if not is_instance_valid(fire) or fire.is_queued_for_deletion() or not fire.lit or fire.pot == null:
		_clear(agent)
		return
	var pot: Caldero = fire.pot
	if not pot.mounted:
		var pot_slot: int = _slot_of(body, POT)
		body.held_slot = pot_slot
		if pot_slot < 0 or not pot.mount(body):
			_bad[fire.get_instance_id()] = true
			_clear(agent)
			return
	if not pot.ids().is_empty():
		_bad[fire.get_instance_id()] = true
		_clear(agent)
		return
	pot.hot = pot.is_hot()
	if not pot.hot and fire.low and body.inventory.count_id(DRIFTWOOD) > 0 and _wood_to_spare(agent):
		fire.feed(body)
		pot.hot = pot.is_hot()
	if not pot.hot:
		body.held_slot = -1
		pot.take_back(body)
		_clear(agent)
		return
	var jug: int = _slot_of(body, JUG)
	if jug < 0:
		_clear(agent)
		return
	body.held_slot = jug
	agent.hold_s += dt
	if agent.hold_s < pot.table.distil_hold_s:
		return
	agent.hold_s = 0.0
	if pot.distil(body):
		_water_counts["distilled"] += 1
	if body.meters.thirst < drink_at or _carried_units(body, DataEnums.Meter.THIRST) >= maxi(spare_drinks, 1):
		pot.hot = pot.is_hot()
		if not pot.hot:
			body.held_slot = -1
			pot.take_back(body)
		_clear(agent)


# Whether the party carries more driftwood than the raft still wants (or this body is near dry).
func _wood_to_spare(agent: Agent) -> bool:
	if agent.body.meters.thirst < 20.0:
		return true
	var party: int = 0
	for other: Agent in agents:
		if _acting(other):
			party += other.body.inventory.count_id(DRIFTWOOD)
	var wanted: int = 0
	var site := _site()
	if site != null:
		wanted += int(site.stage_missing_items().get(DRIFTWOOD, 0))
	elif _raft() != null:
		wanted += 2
	return party > wanted


# --- el-hotel: boiling pool water ----------------------------------------------------------------

# Whether `item` is raw water: a drink (WATER) that names a boiled form (the pool's).
func _raw_water(item: ItemData) -> bool:
	return item != null and not item.cooks_into.is_empty() and item.tags.has(DataEnums.ItemTag.WATER)


# Whether this run boils `item` before drinking it: raw water, to every player but the novice.
func _boils(item: ItemData) -> bool:
	return policy != Policy.NOVICE and _raw_water(item)


# The slot of the raw water `body` carries (with `id`, only that kind), or -1.
func _raw_water_slot(body: PlayerBody, id: StringName = &"") -> int:
	for index: int in body.inventory.slots.size():
		var item := ItemUser.item_at(body, index)
		if _boils(item) and (id.is_empty() or item.id == id):
			return index
	return -1


func _raw_water_count(body: PlayerBody) -> int:
	var cups: int = 0
	for index: int in body.inventory.slots.size():
		if _boils(ItemUser.item_at(body, index)):
			cups += body.inventory.slots[index].count
	return cups


# The burning fire nearest `agent`, within BOIL_FIRE_TILES, whose sticks it can use now: water on them
# (to wait out and take off) or bare sticks for the raw water it carries, nobody else at them and no
# pot with something in it on the fire. Null for none.
func _boil_fire(agent: Agent) -> Fire:
	var body := agent.body
	var best: Fire = null
	var best_d: float = BOIL_FIRE_TILES * TILE
	for node: Node in session.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Fire
		# A burning fire is seen from afar: no sight check, only a fire that failed and another's claim.
		if fire == null or fire.is_queued_for_deletion() or not fire.lit or fire.roast == null or _bad.has(fire.get_instance_id()):
			continue
		if int(_claims.get(fire.get_instance_id(), agent.peer)) != agent.peer:
			continue
		if fire.pot != null and fire.pot.mounted and not fire.pot.ids().is_empty():
			continue
		var sticks: Asador = fire.roast
		var usable: bool = (sticks.count > 0 and _raw_water(body.inventory.item_for(sticks.item_id))) or (sticks.count == 0 and _raw_water_slot(body) >= 0)
		var d: float = body.global_position.distance_to(fire.global_position)
		if usable and d < best_d:
			best = fire
			best_d = d
	return best


# Boil the raw water carried: walk to a burning fire's sticks; with `light` and none near, light a
# fogatica for it (two sticks and tinder fetched first, energy for friction), unless a patrol's light
# is near (the smoke draws the boats). False when nothing is carried to boil or nothing can be done.
func _boil(agent: Agent, light: bool) -> bool:
	var body := agent.body
	if _raw_water_slot(body) < 0:
		return false
	var fire: Fire = _boil_fire(agent)
	# The sticks hold three cups: with room left and the well's raw water up, more is drawn first
	# (water already on a fire is seen to before that).
	if (fire == null or fire.roast.count == 0) and _raw_water_count(body) < maxi(STILL_TUNING.roast_slots, 1):
		var well: Well = _well_up(agent)
		if well != null and _boils(body.inventory.item_for(well.item_id)):
			_begin_draw(agent, well)
			if agent.task == &"well":
				return true
	if fire != null:
		_begin(agent, &"boil", fire, fire.global_position)
		if agent.task == &"boil":
			_claims[fire.get_instance_id()] = agent.peer
		return agent.task == &"boil"
	if not light or game_s < agent.dry_until_s or _boat_near(body):
		return false
	var recipe := GameState.content.get_entry(&"recipes", FIRE_RECIPE) as RecipeData
	if body.inventory.count_id(DRIFTWOOD) < int(recipe.inputs.get(DRIFTWOOD, 2)):
		var wood := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == DRIFTWOOD)
		if wood == null:
			return false
		_begin_pickup(agent, wood)
		return agent.task == &"pickup"
	if body.inventory.count_tag(DataEnums.ItemTag.TINDER) <= 0:
		var tinder := _nearest_pickup(agent, func(found: WorldItem) -> bool:
			var item: ItemData = body.inventory.item_for(found.item_id)
			return item != null and item.tags.has(DataEnums.ItemTag.TINDER))
		if tinder == null:
			return false
		_begin_pickup(agent, tinder)
		return agent.task == &"pickup"
	# Friction costs energy; with none to spare the fire waits for a breather.
	if body.inventory.capability_slot(recipe.fast_tool) < 0 and body.meters.energy < recipe.ground_energy + 1.0:
		return false
	var at: Vector2 = _ground_spot(body.global_position, recipe, false)
	if at == Vector2.INF:
		agent.dry_until_s = game_s + 30.0
		return false
	_begin(agent, &"fire", null, at)
	if agent.task == &"fire":
		agent.purpose = &"boil"
		return true
	return false


# At the sticks: boiled water (or raw water left on a dead fire) comes off; the raw water in hand goes
# on, as many cups as fit; the boil is waited out beside the fire, a stick on it when it burns low and
# there is wood to spare. An empty pot on the fire comes back to the bag first.
func _boil_here(agent: Agent) -> void:
	var body := agent.body
	var fire := agent.target as Fire
	if not is_instance_valid(fire) or fire.is_queued_for_deletion() or fire.roast == null:
		_clear(agent)
		return
	var sticks: Asador = fire.roast
	body.intent = MoveIntent.new()
	if sticks.count > 0 and (sticks.cooked or not fire.lit):
		body.held_slot = -1
		var id: StringName = sticks.yield_id()
		var before: int = body.inventory.count_id(id)
		var done: bool = sticks.cooked
		sticks.take(body)
		var took: int = body.inventory.count_id(id) - before
		if done and took > 0:
			_water_counts["boiled"] += took
			_note("peer %d: %d %s off the fire" % [agent.peer, took, id])
		if not fire.lit or took <= 0:
			_bad[fire.get_instance_id()] = true
		_clear(agent)
		return
	if not fire.lit:
		_bad[fire.get_instance_id()] = true
		_clear(agent)
		return
	# The pot and the sticks never share a fire: an empty pot comes back to the bag.
	if fire.pot != null and fire.pot.mounted:
		if not fire.pot.ids().is_empty() or not fire.pot.take_back(body):
			_bad[fire.get_instance_id()] = true
			_clear(agent)
			return
	var raw: int = _raw_water_slot(body, sticks.item_id if sticks.count > 0 else &"")
	if raw >= 0 and not sticks.cooked and sticks.count < sticks.slots():
		body.held_slot = raw
		var held: ItemData = ItemUser.item_at(body, raw)
		if sticks.point_prompt(body) == Asador.put_prompt_of(held) and sticks.put_from(body):
			_note("peer %d: %d %s on the sticks" % [agent.peer, sticks.count, held.id])
		body.held_slot = -1
	if sticks.count <= 0 or not _raw_water(body.inventory.item_for(sticks.item_id)):
		_bad[fire.get_instance_id()] = true
		_clear(agent)
		return
	if fire.low and body.inventory.count_id(DRIFTWOOD) > 0 and _wood_to_spare(agent):
		fire.feed(body)


# The centre of the walkable cell nearest `from` (by steps) where `recipe` may be made on the ground:
# its ground, no water, nothing built within the clearance, and with `sunny` no shade. INF for none.
func _ground_spot(from: Vector2, recipe: RecipeData, sunny: bool) -> Vector2:
	var taken: Array[Vector2] = []
	var far: Array[Vector2] = []
	var a_still: bool = recipe.id == STILL_RECIPE
	for group: StringName in [BuildSite.GROUP, PlayerBody.STRUCTURE_GROUP]:
		for node: Node in session.get_tree().get_nodes_in_group(group):
			var thing := node as Node2D
			if thing != null and not thing.is_queued_for_deletion():
				taken.append(thing.global_position)
				# la-sequia: a still keeps out of reach of what players hold interact at.
				if a_still and not thing is SolarStill:
					far.append(thing.global_position)
	var pressed: Array[Vector2] = []
	if a_still:
		for node: Node in session.get_tree().get_nodes_in_group(Interactable.GROUP):
			var point := node as Interactable
			if point != null and point.enabled and not point.get_parent() is SolarStill and not point.get_parent() is PlayerBody:
				pressed.append(point.global_position)
	for agent: Agent in agents:
		if GROUND_TASKS.has(agent.task):
			taken.append(agent.goal)
	var start: Vector2i = _cell(from)
	if not _land.is_in_boundsv(start):
		return Vector2.INF
	var seen: Dictionary[Vector2i, bool] = {start: true}
	var queue: Array[Vector2i] = [start]
	var at: int = 0
	while at < queue.size():
		var cell: Vector2i = queue[at]
		at += 1
		var ground: DataEnums.Terrain = session.terrain.terrain_at(cell)
		var fits: bool = not TerrainQuery.is_water(ground) and (recipe.placement_terrain.is_empty() or recipe.placement_terrain.has(ground))
		if fits and sunny:
			fits = not session.terrain.is_shaded(cell)
		if fits:
			for spot: Vector2 in taken:
				if spot.distance_to(_center(cell)) < SitePlacer.GROUND_CLEAR_PX:
					fits = false
					break
		if fits:
			for spot: Vector2 in far:
				if spot.distance_to(_center(cell)) < STILL_CLEAR_PX:
					fits = false
					break
		if fits:
			for spot: Vector2 in pressed:
				if spot.distance_to(_center(cell)) < STILL_PRESS_CLEAR_PX:
					fits = false
					break
		if fits:
			return _center(cell)
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next: Vector2i = cell + step
			if seen.has(next) or not _land.is_in_boundsv(next) or _land.is_point_solid(next):
				continue
			seen[next] = true
			queue.append(next)
	return Vector2.INF


# --- la-pesca-del-bot: fishing and roasting -----------------------------------------------------

# Whether `item` is raw food that roasts on a fire's sticks (a-la-brasa: it names a cooked form).
func _roasts(item: ItemData) -> bool:
	return item != null and not item.cooks_into.is_empty() and item.tags.has(DataEnums.ItemTag.FOOD)


# The slot of a raw piece `body` carries that roasts (not rotten, not a kind it leaves alone), or -1;
# with `id`, only that kind.
func _raw_slot(body: PlayerBody, id: StringName = &"") -> int:
	for index: int in body.inventory.slots.size():
		var item := ItemUser.item_at(body, index)
		if item == null or not _roasts(item) or _shunned(item) or _spoil_state(body, index) == Spoilage.State.PODRIDO:
			continue
		if id.is_empty() or item.id == id:
			return index
	return -1


# The burning fire nearest `agent` whose sticks it can use now: pieces on them (to wait out and take
# off), or bare sticks for the raw food it carries. A pot standing empty on it comes
# off first. Null for none within ROAST_FIRE_TILES.
func _roast_fire(agent: Agent) -> Fire:
	var body := agent.body
	var best: Fire = null
	var best_d: float = ROAST_FIRE_TILES * TILE
	for node: Node in session.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Fire
		# A burning fire is seen from afar: no sight check, only a fire that failed and another's claim.
		if fire == null or fire.is_queued_for_deletion() or not fire.lit or fire.roast == null or _bad.has(fire.get_instance_id()):
			continue
		if int(_claims.get(fire.get_instance_id(), agent.peer)) != agent.peer:
			continue
		if fire.pot != null and fire.pot.mounted and not fire.pot.ids().is_empty():
			continue
		# Pieces on the sticks are seen to (waited out, taken off); bare sticks take what is carried.
		var sticks: Asador = fire.roast
		# el-hotel: water boiling on the sticks is the boiler's to see to, not the roaster's.
		var usable: bool = (sticks.count > 0 and _roasts(body.inventory.item_for(sticks.item_id))) or (sticks.count == 0 and _raw_slot(body) >= 0)
		var d: float = body.global_position.distance_to(fire.global_position)
		if usable and d < best_d:
			best = fire
			best_d = d
	return best


# Roast what is carried: walk to a burning fire's sticks; with `light` (the careful player, hungry)
# and none near, light a fogatica for it when the island has fuel to spare (driftwood beyond what the
# raft wants, carried or lying where it knows), gathering two sticks and tinder first, and no patrol's
# light is near (the smoke draws the boats).
func _roast(agent: Agent, light: bool) -> bool:
	if not knows_fish:
		return false
	var body := agent.body
	var fire: Fire = _roast_fire(agent)
	if fire != null:
		_begin(agent, &"roast", fire, fire.global_position)
		if agent.task == &"roast":
			_claims[fire.get_instance_id()] = agent.peer
		return agent.task == &"roast"
	if not light or _raw_slot(body) < 0:
		return false
	return _light_for(agent, &"roast")


# A fogatica for `purpose` (to roast, to sleep by) when the island has fuel to spare and no patrol's
# light is near: two sticks and tinder first, then the ground to light it on. True when it set out.
func _light_for(agent: Agent, purpose: StringName) -> bool:
	var body := agent.body
	if game_s < _roast_after_s or _boat_near(body):
		return false
	var recipe := GameState.content.get_entry(&"recipes", FIRE_RECIPE) as RecipeData
	var sticks: int = int(recipe.inputs.get(DRIFTWOOD, 2))
	if not _fuel_to_spare(agent, sticks):
		return false
	if body.inventory.count_id(DRIFTWOOD) < sticks:
		var wood := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == DRIFTWOOD)
		if wood == null:
			return false
		_begin_pickup(agent, wood)
		return agent.task == &"pickup"
	if body.inventory.count_tag(DataEnums.ItemTag.TINDER) <= 0:
		var tinder := _nearest_pickup(agent, func(found: WorldItem) -> bool:
			var item: ItemData = body.inventory.item_for(found.item_id)
			return item != null and item.tags.has(DataEnums.ItemTag.TINDER))
		if tinder == null:
			return false
		_begin_pickup(agent, tinder)
		return agent.task == &"pickup"
	# Friction costs energy; with none to spare the raw piece is eaten raw.
	if body.inventory.capability_slot(recipe.fast_tool) < 0 and body.meters.energy < recipe.ground_energy + 1.0:
		return false
	var at: Vector2 = _ground_spot(body.global_position, recipe, false)
	if at == Vector2.INF:
		_roast_after_s = game_s + 30.0
		return false
	_begin(agent, &"fire", null, at)
	if agent.task == &"fire":
		agent.purpose = purpose
		return true
	_roast_after_s = game_s + 30.0
	return false


# Whether the island has `sticks` driftwood beyond what the raft wants (a mend kit's two, or what its
# site still needs): carried by the party or lying where `agent` knows and nobody else is going.
func _fuel_to_spare(agent: Agent, sticks: int) -> bool:
	var wood: int = 0
	for other: Agent in agents:
		if _acting(other):
			wood += other.body.inventory.count_id(DRIFTWOOD)
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == DRIFTWOOD and _free_for(agent, item):
			wood += item.count
	var wanted: int = 2
	var site := _site()
	if site != null:
		wanted = int(site.stage_missing_items().get(DRIFTWOOD, 0))
	return wood - wanted >= sticks


# At the sticks: what is done (or left on a dead fire) comes off; the raw piece in hand goes on; the
# roast is waited out, a stick on the fire when it burns low and there is wood to spare. A thirst that
# has a drink in reach ends the wait (the pieces stay on the sticks for later).
func _roast_here(agent: Agent) -> void:
	var body := agent.body
	var fire := agent.target as Fire
	if not is_instance_valid(fire) or fire.is_queued_for_deletion() or fire.roast == null:
		_clear(agent)
		return
	var sticks: Asador = fire.roast
	body.intent = MoveIntent.new()
	if sticks.count > 0 and not _roasts(body.inventory.item_for(sticks.item_id)):
		_bad[fire.get_instance_id()] = true
		_clear(agent)
		return
	if sticks.count > 0 and (sticks.cooked or not fire.lit):
		body.held_slot = -1
		var id: StringName = sticks.yield_id()
		var before: int = body.inventory.count_id(id)
		var done: bool = sticks.cooked
		sticks.take(body)
		var took: int = body.inventory.count_id(id) - before
		if done and took > 0:
			_food_counts["roasted"] += took
			_roasted_ids[id] = true
			_note("peer %d: %d %s off the fire" % [agent.peer, took, id])
		if not fire.lit or took <= 0:
			_bad[fire.get_instance_id()] = true
		_clear(agent)
		return
	if not fire.lit:
		_bad[fire.get_instance_id()] = true
		_clear(agent)
		return
	# The pot and the sticks never share a fire: an empty pot comes back to the bag.
	if fire.pot != null and fire.pot.mounted:
		if not fire.pot.ids().is_empty() or not fire.pot.take_back(body):
			_bad[fire.get_instance_id()] = true
			_clear(agent)
			return
	var raw: int = _raw_slot(body, sticks.item_id if sticks.count > 0 else &"")
	if raw >= 0 and not sticks.cooked and sticks.count < sticks.slots():
		body.held_slot = raw
		var id: StringName = body.inventory.slots[raw].item_id
		if sticks.point_prompt(body) == Asador.put_prompt_of(body.inventory.item_for(id)) and sticks.put_from(body):
			_note("peer %d: %s %s on the sticks" % [agent.peer, sticks.count, id])
		body.held_slot = -1
	if sticks.count <= 0:
		_bad[fire.get_instance_id()] = true
		_clear(agent)
		return
	if body.meters.thirst < drink_at and game_s >= agent.dry_until_s and _has_source(agent, DataEnums.Meter.THIRST):
		_clear(agent)
		return
	if fire.low and body.inventory.count_id(DRIFTWOOD) > 0 and _wood_to_spare(agent):
		fire.feed(body)


# Whether `agent` could fish now: a run that fishes, this island's fishing not spent, a line or a
# spear in the bags, and room in them for a fish (one that does not fit is lost, the use with it).
func _can_fish(agent: Agent) -> bool:
	if not knows_fish or game_s < _fish_after_s:
		return false
	var body := agent.body
	if body.inventory.room_for(Spoilage.tuning().cast_item_id) != Inventory.Room.ROOM_OK:
		return false
	return body.inventory.capability_slot(DataEnums.Capability.LINE_FISH) >= 0 or body.inventory.capability_slot(DataEnums.Capability.SPEAR_FISH) >= 0


# Whether the careful launch waits for a squall felt coming, warned or falling, the one wait long
# enough to fish through. A lookout's wait is not: it ends in seconds and the launch must go at once
# (measured, a fishing bot that waited on a lookout put to sea seconds late and was seen).
func _squall_wait() -> bool:
	return policy == Policy.ATTENTIVE and _raft() != null and _squall_about()


# Whether `agent` stands by the raft (SPARES_NEAR_RAFT_TILES), where fishing for spares may happen.
func _by_raft(agent: Agent) -> bool:
	var raft := _raft()
	return raft != null and agent.body.global_position.distance_to(raft.global_position) <= SPARES_NEAR_RAFT_TILES * TILE


# The careful player's spares: a ready raft, no norte heard, and less spare food than it likes (a
# coconut counts once, as in `_stock`).
func _spares_short(agent: Agent) -> bool:
	if not knows_fish or policy != Policy.ATTENTIVE or _raft() == null or sky.norte >= 1:
		return false
	var body := agent.body
	return _carried_units(body, DataEnums.Meter.HUNGER) < spare_food + _carried_units(body, DataEnums.Meter.THIRST)


# Goes fishing with what is carried: the line where deep water is in its reach, else the spear in the
# wading water. `for_spares` fishing goes on until the spares are in the bag or the squall's wait ends; a
# need ends at the first fish. False with no tool, no spot, or this island's fishing spent.
func _fish(agent: Agent, for_spares: bool) -> bool:
	var spot: Dictionary = _fish_target(agent, for_spares)
	if spot.is_empty():
		return false
	var body := agent.body
	_begin(agent, &"fish", null, spot["at"])
	if agent.task != &"fish":
		# No way there after all: that cell is not tried again on this island.
		_bad_cells[_cell(spot["at"])] = true
		return false
	agent.slot_id = body.inventory.slots[int(spot["slot"])].item_id
	agent.purpose = &"spares" if for_spares else &"need"
	if trace:
		_note("peer %d: fish (%s) with %s at %s" % [agent.peer, agent.purpose, agent.slot_id, _cell(spot["at"])])
	return true


# Where `agent` would fish now and with which slot ({"at", "slot"}), or empty: a spot with a way there
# that the body has the strength for, so a launch the squall holds is never given up for a spot it
# cannot reach. With none, fishing is not tried again for a while.
func _fish_target(agent: Agent, for_spares: bool) -> Dictionary:
	if not _can_fish(agent):
		return {}
	var body := agent.body
	for capability: DataEnums.Capability in [DataEnums.Capability.LINE_FISH, DataEnums.Capability.SPEAR_FISH]:
		var slot: int = body.inventory.capability_slot(capability)
		if slot < 0:
			continue
		if capability == DataEnums.Capability.SPEAR_FISH and body.meters.energy < SPEAR_ENERGY_AT:
			continue
		var raft := _raft() if for_spares else null
		if raft != null and body.global_position.distance_to(raft.global_position) > SPARES_NEAR_RAFT_TILES * TILE:
			return {}
		var at: Vector2 = _fish_spot(agent, capability, raft.global_position if raft != null else Vector2.INF)
		if at == Vector2.INF:
			continue
		var way: Array[Vector2] = _path(body.global_position, at, body.meters.energy)
		if (way.is_empty() and body.global_position.distance_to(at) > PlayerBody.HOLD_REACH_PX) or _swim_need(way) > body.meters.energy:
			_bad_cells[_cell(at)] = true
			continue
		return {"at": at, "slot": slot}
	# Nowhere to fish with what is carried (or no strength for the spear): not tried again for a while.
	_fish_after_s = game_s + 30.0
	return {}


# The nearest cell `agent` can fish from with `capability`: for the line, dry ground with deep water
# within the line's reach; for the spear, the spear's wading water (for spares, within
# SPARES_NEAR_RAFT_TILES of the raft at `near_raft`). Never a cell the hand did nothing
# on, one another agent is headed for, or one near a creature that stings or pinches. INF for none.
func _fish_spot(agent: Agent, capability: DataEnums.Capability, near_raft: Vector2 = Vector2.INF) -> Vector2:
	var tuning: FoodTuning = Spoilage.tuning()
	var hazards: Array[Vector2] = []
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature != null and not creature.is_queued_for_deletion() and creature.data.damage > 0.0 and (creature.brain is StaticHazard or creature.brain is DriftTrap or creature.brain is NightThief):
			hazards.append(creature.position)
	for other: Agent in agents:
		if other != agent and other.task == &"fish":
			hazards.append(other.goal)
	var reach: int = maxi(tuning.line_reach_tiles, 0)
	return _nearest_cell(agent.body, func(cell: Vector2i) -> bool:
		if _bad_cells.has(cell):
			return false
		if near_raft != Vector2.INF and _center(cell).distance_to(near_raft) > SPARES_NEAR_RAFT_TILES * TILE:
			return false
		var ground: DataEnums.Terrain = session.terrain.terrain_at(cell)
		if capability == DataEnums.Capability.SPEAR_FISH:
			if not tuning.spear_terrain.has(ground):
				return false
		else:
			if TerrainQuery.is_water(ground):
				return false
			var deep: bool = false
			for dy: int in range(-reach, reach + 1):
				for dx: int in range(-reach, reach + 1):
					if session.terrain.terrain_at(cell + Vector2i(dx, dy)) == DataEnums.Terrain.DEEP:
						deep = true
			if not deep:
				return false
		for spot: Vector2 in hazards:
			if spot.distance_to(_center(cell)) <= FISH_HAZARD_TILES * TILE:
				return false
		return true)


# At the fishing spot: the tool in hand, the hand's hold (HandWork.hold_time_for), then its work.
# A need ends at the first fish; spares end once in the bag, once the squall's wait ends or the norte
# speaks. A thirst with a drink in reach ends it too, and the island's budget ends it for good.
func _fish_here(agent: Agent) -> void:
	var body := agent.body
	var hand: HandWork = body.crafter.hand_work if body.crafter != null else null
	var slot: int = _slot_of(body, agent.slot_id)
	if hand == null or slot < 0 or body.inventory.room_for(hand.tuning.cast_item_id) != Inventory.Room.ROOM_OK:
		_clear(agent)
		return
	if body.meters.thirst < drink_at and game_s >= agent.dry_until_s and _has_source(agent, DataEnums.Meter.THIRST):
		_clear(agent)
		return
	if agent.purpose == &"spares" and (not _spares_short(agent) or not _squall_wait()):
		_clear(agent)
		return
	body.intent = MoveIntent.new()
	body.held_slot = slot
	var verb: HandWork.Verb = hand.verb_for(body)
	if verb != HandWork.Verb.LINE and verb != HandWork.Verb.SPEAR:
		# The tide moved the water, or the hand reaches nothing here: another cell.
		_bad_cells[body.cell()] = true
		_clear(agent)
		return
	if verb == HandWork.Verb.SPEAR and body.meters.energy < hand.tuning.spear_energy + 1.0:
		_clear(agent)
		return
	agent.hold_s += dt
	_fish_s += dt
	_fish_dry_s += dt
	_fished_s += dt
	if agent.hold_s + 0.000001 >= hand.hold_time_for(body):
		agent.hold_s = 0.0
		var fish_id: StringName = hand.tuning.cast_item_id
		var before: int = body.inventory.count_id(fish_id)
		hand.work(body)
		var caught: int = body.inventory.count_id(fish_id) - before
		if trace:
			_note("peer %d: %s hold at %s, %d caught, %d uses left" % [agent.peer, "line" if verb == HandWork.Verb.LINE else "spear", body.cell(), caught, body.inventory.slots[slot].uses_left])
		if caught > 0:
			_food_counts["fish_line" if verb == HandWork.Verb.LINE else "fish_spear"] += caught
			_fish_dry_s = 0.0
			_note("peer %d: a fish on the %s (%s, hunger %.0f)" % [agent.peer, "line" if verb == HandWork.Verb.LINE else "spear", agent.purpose, body.meters.hunger])
			if agent.purpose != &"spares":
				_clear(agent)
				return
	if _fish_s >= FISH_BUDGET_S or _fish_dry_s >= FISH_DRY_S:
		_fish_after_s = INF
		_note("peer %d: done fishing this island (%.0f s fished, %.0f s since a fish)" % [agent.peer, _fish_s, _fish_dry_s])
		_clear(agent)


# The careful player's fishing tool: a line or a spear lying where it knows, else a spear made at the
# island's bench with the knife and a driftwood beyond what the raft wants (a mend kit's two, or what
# the site still needs). Not once the norte has spoken. False when it carries one or none can be had.
func _fishing_tool(agent: Agent) -> bool:
	var body := agent.body
	if policy != Policy.ATTENTIVE or sky.norte >= 1:
		return false
	if body.inventory.capability_slot(DataEnums.Capability.LINE_FISH) >= 0 or body.inventory.capability_slot(DataEnums.Capability.SPEAR_FISH) >= 0:
		return false
	var lying := _nearest_pickup(agent, func(found: WorldItem) -> bool:
		var item: ItemData = body.inventory.item_for(found.item_id)
		return item != null and (item.capabilities.has(DataEnums.Capability.LINE_FISH) or item.capabilities.has(DataEnums.Capability.SPEAR_FISH)))
	if lying != null:
		_begin_pickup(agent, lying)
		return agent.task == &"pickup"
	var bench := session.get_node_or_null(NodePath(String(SandbarIsland.BENCH_NAME))) as Workbench
	var recipe: RecipeData = body.crafter.recipe_for(SPEAR_RECIPE) if body.crafter != null else null
	if bench == null or recipe == null or not _free_for(agent, bench):
		return false
	for capability: DataEnums.Capability in recipe.tools:
		if body.inventory.capability_slot(capability) < 0:
			return false
	var wood: int = int(recipe.inputs.get(DRIFTWOOD, 1))
	var keep: int = 2
	var site := _site()
	if site != null:
		keep = int(site.stage_missing_items().get(DRIFTWOOD, 0))
	var party: int = 0
	for other: Agent in agents:
		if _acting(other):
			party += other.body.inventory.count_id(DRIFTWOOD)
	if party + _claimed_units(DRIFTWOOD) < keep + wood or body.inventory.count_id(DRIFTWOOD) < wood:
		var stick := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == DRIFTWOOD)
		if stick == null:
			return false
		_begin_pickup(agent, stick)
		return agent.task == &"pickup"
	_begin(agent, &"craft", bench, bench.global_position)
	if agent.task == &"craft":
		agent.slot_id = recipe.output_item_id
	return agent.task == &"craft"


# At the bench: the craft started once, then waited out (the crafter works it while the body stays in
# reach); the bench is not tried again on this island when it gives nothing.
func _craft_here(agent: Agent) -> void:
	var body := agent.body
	var bench := agent.target as Workbench
	body.intent = MoveIntent.new()
	body.held_slot = -1
	if agent.hold_s <= 0.0:
		agent.count_before = body.inventory.count_id(agent.slot_id)
		if not session.craft_for(agent.peer, SPEAR_RECIPE, session.get_path_to(bench)):
			_bad[bench.get_instance_id()] = true
			_note("peer %d: no spear at the bench" % agent.peer)
			_clear(agent)
			return
	agent.hold_s += dt
	if body.crafter.is_crafting():
		return
	if body.inventory.count_id(agent.slot_id) > agent.count_before:
		_food_counts["spears"] += 1
		_note("peer %d: made a %s at the bench" % [agent.peer, agent.slot_id])
	else:
		_bad[bench.get_instance_id()] = true
	_clear(agent)
# --- los-rayos: the storm key's lightning --------------------------------------------------------

# A strike marked within STRIKE_DUCK_TILES of the agent's body sends every policy but the novice (and
# the idle bot) down in place until it falls: crouched and still, whatever it was doing, then back to
# it. True while this drives the body.
func _duck(agent: Agent) -> bool:
	if policy == Policy.IDLE or policy == Policy.NOVICE or not _strike_near(agent.body):
		agent.ducking = false
		return false
	if not agent.ducking:
		agent.ducking = true
		_ducks += 1
		_note("peer %d: down for a strike marked near" % agent.peer)
	agent.body.intent = MoveIntent.create(Vector2.ZERO, false, true, false)
	return true


# Whether a strike still to fall is marked within STRIKE_DUCK_TILES of `body` (session space, as the
# keeper reads bodies).
func _strike_near(body: PlayerBody) -> bool:
	var keeper := LightningKeeper.of(session)
	if keeper == null:
		return false
	for strike: Dictionary in keeper.falling:
		if body.position.distance_to(strike["point"]) <= STRIKE_DUCK_TILES * TILE:
			return true
	return false


# The run's lightning: strikes marked and bodies struck on every island, and the bots' drops.
func _lightning_counts() -> Dictionary:
	var strikes: int = 0
	var hits: int = 0
	for counts: Vector2i in _lightning.values():
		strikes += counts.x
		hits += counts.y
	return {"strikes": strikes, "hits": hits, "ducks": _ducks}


# el-dron: the run's drones: how many far stays had one, its passes and the waves it saw.
func _drone_report() -> Dictionary:
	var out: Dictionary = {"stood": _drones.size(), "passes": 0, "seen": 0}
	for counts: Vector2i in _drones.values():
		out["passes"] += counts.x
		out["seen"] += counts.y
	return out


# la-avioneta: the run's patrol planes: how many stays had one, its passes and the parties it saw.
func _plane_report() -> Dictionary:
	var out: Dictionary = {"stood": _planes.size(), "passes": 0, "seen": 0}
	for counts: Vector2i in _planes.values():
		out["passes"] += counts.x
		out["seen"] += counts.y
	return out


# el-concurso: the run's radio contests: how many rocky key stays stood one, the shows that aired and
# the calls that won.
func _contest_report() -> Dictionary:
	var out: Dictionary = {"stood": _contests.size(), "aired": 0, "won": 0}
	for counts: Vector2i in _contests.values():
		out["aired"] += counts.x
		out["won"] += counts.y
	return out


# la-lancha-de-las-seis: the run's passing launches: how many lighthouse stays had one, the laps they
# came into sight for, their reports, the crossings radioed and those that ended caught.
func _lancha_report() -> Dictionary:
	var out: Dictionary = {"stood": _lanchas.size(), "passes": 0, "reports": 0, "radioed": _lancha_counts[&"radioed"], "caught": _lancha_counts[&"caught"]}
	for counts: Vector2i in _lanchas.values():
		out["passes"] += counts.x
		out["reports"] += counts.y
	return out


# la-lancha-de-las-seis: reads each passing launch on the island after a step (its laps by the state it
# entered, its reports by its alert serial, which only a report moves) and whether its report stands.
func _read_lanchas() -> void:
	for node: Node in session.entities.get_children():
		var boat := node as Creature
		if boat == null or boat.is_queued_for_deletion() or not boat.is_patrol() or not boat.data.patrol.passes_by:
			continue
		var id: int = boat.get_instance_id()
		var counts: Vector2i = _lanchas.get(id, Vector2i.ZERO)
		var lapping: bool = boat.state_id == PatrolRoute.State.LAP
		if lapping and not _lancha_lapping.get(id, false):
			counts.x += 1
			_note("launch passes (%d)" % counts.x)
		_lancha_lapping[id] = lapping
		if boat.alert_serial != counts.y:
			_note("launch reports (%d)" % boat.alert_serial)
			counts.y = boat.alert_serial
		_lanchas[id] = counts
	if shell.crossings.is_empty():
		_aviso_stood = session.run_record.has_flag(LANCHA_FLAG)


# --- la-cama: the family's bed ------------------------------------------------------------------

# la-cama D9: the family's bed on this island, or null (the storm key with the family has one).
func _family_bed() -> Bed:
	for node: Node in session.get_children():
		var bed := node as Bed
		if bed != null and not bed.is_queued_for_deletion():
			return bed
	return null


# la-cama D9: after the storm key's hurricane has passed and before the raft puts to sea, a careful (or
# veteran) bot lies in the family's bed when its health is under 60% of its maximum or its thirst,
# hunger or energy is under 50, and sleeps until the keeper gets it up. The novice and the rusher never
# do: they do not know the family's offer. todos-a-la-cama: with friends, only when nobody would stand
# waiting for it (`_nobody_waits`). True when it set out.
func _bed_errand(agent: Agent) -> bool:
	if policy != Policy.ATTENTIVE or game_s < agent.bed_again_s:
		return false
	var hurricane := HurricaneKeeper.of(session)
	if hurricane == null or not hurricane.gone:
		return false
	var bed := _family_bed()
	if bed == null or not bed.usable_by(agent.body):
		return false
	_beds[bed.get_instance_id()] = true
	if not _worn_for_bed(agent.body.meters) or not _nobody_waits(agent):
		return false
	_begin(agent, &"bed", bed, bed.global_position)
	return true


# la-cama D9: whether a body is worn enough for a day in the family's bed.
static func _worn_for_bed(meters: SurvivalMeters) -> bool:
	return meters.health < BED_HEALTH_SHARE * meters.health_max or meters.thirst < BED_METER_BELOW or meters.hunger < BED_METER_BELOW or meters.energy < BED_METER_BELOW


# todos-a-la-cama: the raft takes everybody or nobody, and a day in the bed costs whoever waits for it a
# day of thirst and hunger; then it is their turn, and the raft never leaves. So `agent` may lie down
# only when every friend on their feet lies in the bed already or is worn too. True for a lone player.
func _nobody_waits(agent: Agent) -> bool:
	for other: Agent in agents:
		if other == agent or not _acting(other) or other.body.rest_state == PlayerBody.REST_BED:
			continue
		if not _worn_for_bed(other.body.meters):
			return false
	return true


# la-cama: at the bed, the hold, then the keeper lies the bot down or says why not (a raid on: tried
# again later).
func _bed_here(agent: Agent) -> void:
	var bed := agent.target as Bed
	var body := agent.body
	if not is_instance_valid(bed) or not bed.usable_by(body):
		_clear(agent)
		return
	body.intent = MoveIntent.new()
	agent.hold_s += dt
	if agent.hold_s < bed.hold_time_s:
		return
	bed.use(body)
	if body.rest_state == PlayerBody.REST_BED:
		_cama_counts[&"slept"] += 1
		_note("peer %d: lies in the family's bed (health %.0f thirst %.0f hunger %.0f energy %.0f)" % [agent.peer, body.meters.health, body.meters.thirst, body.meters.hunger, body.meters.energy])
	else:
		agent.bed_again_s = game_s + BED_AGAIN_S
		_note("peer %d: the family's bed says no (%s), again in %.0f s" % [agent.peer, _bed_refusal(body), BED_AGAIN_S])
	_clear(agent)


# la-cama: why the keeper said no, for the event log (the errand starts only once the hurricane is gone,
# so the storm is never the reason here).
func _bed_refusal(body: PlayerBody) -> String:
	if RestKeeper.island_threat(session):
		return "a threat"
	if body.meters.thirst <= 0.0:
		return "thirst empty"
	return "cannot act"


# la-cama: the island's rest keeper, stepped while a bot lies in a bed (what gets the bot up is the
# keeper's to say: a whole day, a hit or a raid). Its pace goes to nothing: the bot's clock runs by its
# own steps.
func _step_bed_rest(delta: float) -> void:
	var resting: bool = false
	for agent: Agent in agents:
		if is_instance_valid(agent.body) and agent.body.rest_state != 0:
			resting = true
	if not resting and not knows_rest:
		return
	var keeper := session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	if keeper == null or keeper.is_queued_for_deletion():
		return
	if not keeper.woke.is_connected(_on_rest_woke):
		keeper.rate_sink = func(_rate: float) -> void: pass
		keeper.woke.connect(_on_rest_woke)
	var before: Dictionary[int, float] = {}
	for agent: Agent in agents:
		if is_instance_valid(agent.body) and (agent.body.rest_state == PlayerBody.REST_SIESTA or agent.body.rest_state == PlayerBody.REST_SLEEP):
			before[agent.peer] = agent.body.meters.health
	keeper.step(delta)
	for agent: Agent in agents:
		if before.has(agent.peer):
			_rest_counts["rest_s"] += delta
			_rest_counts["healed"] += maxf(agent.body.meters.health - before[agent.peer], 0.0)


# --- bien-comio-y-dormio: a hurt rested off ---------------------------------------------------------

func _rest_keeper() -> RestKeeper:
	var keeper := session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	return keeper if keeper != null and not keeper.is_queued_for_deletion() else null


func _health_share(agent: Agent) -> float:
	return agent.body.meters.health / maxf(agent.body.meters.health_max, 1.0)


# Hurt, with hot food in the bag: it eats it for the health in it (fruit and raw food give none).
func _heal_with_food(agent: Agent) -> bool:
	if not knows_rest or _health_share(agent) >= HURT_SHARE:
		return false
	var slot: int = _carried_source(agent.body, DataEnums.Meter.HEALTH)
	if slot < 0 or not ItemUser.item_at(agent.body, slot).tags.has(DataEnums.ItemTag.FOOD):
		return false
	var use: int = _source_use
	_rest_counts["meals"] += 1.0
	_note("peer %d: eats for a hurt (health %.0f)" % [agent.peer, agent.body.meters.health])
	_begin_use(agent, slot, use)
	return true


# Whether a rest is worth it now: hurt, or scratched with the launch shut anyway; fed and watered; no
# raid, no hurricane, no patrol's light near, the norte still far.
func _rest_wanted(agent: Agent) -> bool:
	if not knows_rest or game_s < agent.rest_again_s or sky.norte >= 2:
		return false
	var share: float = _health_share(agent)
	if share >= (HURT_SHARE if _launch_ready() else SCRATCHED_SHARE):
		return false
	var body := agent.body
	var keeper := _rest_keeper()
	if keeper == null or body.meters.hunger <= keeper.tuning.heal_hunger_min or body.meters.thirst < drink_at:
		return false
	return not _raid_on() and _hurricane() == null and not _boat_near(body) and not RestKeeper.island_threat(session)


# Where to lie down now: [the point] in shade at siesta time or within reach of a lit fire at night;
# empty when neither is the hour or there is no such place.
func _rest_goal(agent: Agent) -> Array[Vector2]:
	var body := agent.body
	var at: Vector2 = Vector2.INF
	if _rest_keeper().tuning.is_siesta_time(sky.clock.time_of_day_s):
		at = _nearest_cell(body, func(cell: Vector2i) -> bool:
			return session.terrain.is_shaded(cell) and not TerrainQuery.is_water(session.terrain.terrain_at(cell)))
	elif sky.clock.phase() == DataEnums.DayPhase.NIGHT and DayClock.DAY_S - sky.clock.time_of_day_s > REST_NIGHT_LEFT_S:
		var fires: Array[Vector2] = []
		for node: Node in session.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
			var fire := node as Fire
			if fire != null and fire.lit and not fire.is_queued_for_deletion() and body.global_position.distance_to(fire.global_position) <= ROAST_FIRE_TILES * TILE:
				fires.append(fire.global_position)
		if not fires.is_empty():
			at = _nearest_cell(body, func(cell: Vector2i) -> bool:
				if TerrainQuery.is_water(session.terrain.terrain_at(cell)):
					return false
				for fire_px: Vector2 in fires:
					if _center(cell).distance_to(fire_px) <= BED_FIRE_TILES * TILE:
						return true
				return false)
	var found: Array[Vector2] = []
	if at != Vector2.INF:
		found.append(at)
	return found


# Off to lie down, or to light the fire to sleep by. True when it set out.
func _rest_errand(agent: Agent) -> bool:
	if not _rest_wanted(agent):
		return false
	var goal: Array[Vector2] = _rest_goal(agent)
	if goal.is_empty():
		# Only a real hurt is worth a fire, and only with night enough left to sleep by it.
		var night_left_s: float = DayClock.DAY_S - sky.clock.time_of_day_s
		if sky.clock.phase() != DataEnums.DayPhase.NIGHT or night_left_s < 2.0 * REST_NIGHT_LEFT_S or _health_share(agent) >= HURT_SHARE:
			return false
		return _light_for(agent, &"sleep")
	_begin(agent, &"rest", null, goal[0])
	return agent.task == &"rest"


# At the spot: wood on a fire that burns low, then down, or a no and another try later.
func _rest_here(agent: Agent) -> void:
	var body := agent.body
	var keeper := _rest_keeper()
	body.intent = MoveIntent.new()
	if keeper == null:
		_clear(agent)
		return
	if sky.clock.phase() == DataEnums.DayPhase.NIGHT and _wood_to_spare(agent):
		for node: Node in session.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
			var fire := node as Fire
			if fire != null and fire.lit and fire.low and body.global_position.distance_to(fire.global_position) <= keeper.tuning.sleep_fire_radius_tiles * TILE and fire.can_feed(body):
				fire.feed(body)
				break
	var why: RestKeeper.Note = keeper.rest_for(agent.peer)
	if why == RestKeeper.Note.NONE:
		var night: bool = body.rest_state == PlayerBody.REST_SLEEP
		_rest_counts["nights" if night else "siestas"] += 1.0
		_note("peer %d: lies down %s (health %.0f hunger %.0f thirst %.0f)" % [agent.peer, "for the night" if night else "for a siesta", body.meters.health, body.meters.hunger, body.meters.thirst])
	agent.rest_again_s = game_s + REST_AGAIN_S
	_clear(agent)


# Whether a resting bot gets up by itself: mended, hungry or thirsty, the night nearly over with a
# raft to launch, a patrol's light coming.
func _rested(agent: Agent) -> bool:
	var body := agent.body
	var keeper := _rest_keeper()
	if keeper == null:
		return false
	var meters := body.meters
	var up: bool = _boat_near(body) or meters.hunger <= keeper.tuning.heal_hunger_min or (meters.thirst < drink_at and _has_source(agent, DataEnums.Meter.THIRST)) or meters.thirst < RED_THIRST
	if body.rest_state == PlayerBody.REST_SLEEP:
		up = up or _health_share(agent) >= MENDED_SHARE or DayClock.DAY_S - sky.clock.time_of_day_s < REST_NIGHT_LEFT_S
	else:
		up = up or meters.health >= meters.health_max or (_launch_ready() and _health_share(agent) >= MENDED_SHARE)
	if up:
		_note("peer %d: gets up (health %.0f hunger %.0f thirst %.0f)" % [agent.peer, meters.health, meters.hunger, meters.thirst])
	return up


# la-cama: a bot got up from the bed; a whole day slept is a restore. todos-a-la-cama: after a hit it
# leaves the bed alone for a while: what hurt it goes on. (A sting's slow loss reads as a hit at the bot's
# steps of 0.2 s; at the game's own, 0.1 s at most, a sleeper sleeps through it.)
func _on_rest_woke(peer: int, why: int) -> void:
	if why == RestKeeper.Note.WOKE_HIT:
		_agent_of(peer).bed_again_s = game_s + BED_AGAIN_S
	if why == RestKeeper.Note.WOKE_BED:
		_cama_counts[&"restored"] += 1
	if why == RestKeeper.Note.WOKE_LOW:
		# bien-comio-y-dormio: woken to feed the fire: straight back to it.
		_agent_of(peer).rest_again_s = game_s
	_note("peer %d: gets up from the bed or the fire (%s)" % [peer, RestKeeper.NOTE_KEYS.get(why, &"own move")])


# la-cama: the run's days in the family's bed: the stays whose bed a careful bot looked at, the times
# a bot lay down and the whole days slept.
func _cama_report() -> Dictionary:
	return {"stood": _beds.size(), "slept": _cama_counts[&"slept"], "restored": _cama_counts[&"restored"]}


# --- la-jauria: the resort's feral dogs -----------------------------------------------------------

# Every bot but the novice (and the idle bot) keeps clear of each pack's dens: the cells within
# `den_guard_tiles` + 1 of each den go off the walking grids once its dog is seen, until the pack is
# broken (a cowed dog), and every agent finds a new way. Every bot keeps the run's dog counts.
func _watch_dogs() -> void:
	var broken: bool = false
	var ringed: bool = false
	for node: Node in session.entities.get_children():
		var dog := node as Creature
		if dog == null or dog.is_queued_for_deletion() or not dog.brain is PackHunt:
			continue
		var brain := dog.brain as PackHunt
		var id: int = dog.get_instance_id()
		var read: int = _dog_bites_read.get(id, 0)
		var bitten: int = _dog_counts.get(id, Vector3i.ZERO).y + (brain.bites - read if brain.bites >= read else brain.bites)
		_dog_bites_read[id] = brain.bites
		_dog_counts[id] = Vector3i(brain.darts, bitten, brain.meals)
		broken = broken or brain.cowed
		if policy == Policy.IDLE or policy == Policy.NOVICE or brain.cowed or _dens_ringed.has(id):
			continue
		_dens_ringed[id] = true
		ringed = true
		var den: Vector2i = _cell(dog.nest)
		var reach: float = dog.data.den_guard_tiles + 1.0
		var span: int = ceili(reach)
		for dy: int in range(-span, span + 1):
			for dx: int in range(-span, span + 1):
				var cell: Vector2i = den + Vector2i(dx, dy)
				if Vector2(dx, dy).length() > reach or not _land.is_in_boundsv(cell) or _land.is_point_solid(cell):
					continue
				_land.set_point_solid(cell, true)
				_dry.set_point_solid(cell, true)
				_den_cells[cell] = true
	if ringed:
		for agent: Agent in agents:
			agent.repath = true
	if broken and not _den_cells.is_empty():
		for cell: Vector2i in _den_cells:
			_land.set_point_solid(cell, false)
			_dry.set_point_solid(cell, TerrainQuery.is_water(_built.terrain.terrain_at(cell)))
		_den_cells.clear()
		for agent: Agent in agents:
			agent.repath = true
		_note("the pack is broken: its dens are open again")
	for agent: Agent in agents:
		var hunted: bool = not agent.body.meters.dead and not session.has_left(agent.peer) and _hunted(agent.body)
		if hunted and not _was_hunted.get(agent.peer, false):
			_dog_hunts += 1
			_note("peer %d: hunted by the dogs" % agent.peer)
		_was_hunted[agent.peer] = hunted


# Whether a feral dog hunts `body` now (it is the dog's quarry, circling, crouching, darting or backing
# off).
func _hunted(body: PlayerBody) -> bool:
	for node: Node in session.entities.get_children():
		var dog := node as Creature
		if dog != null and not dog.slain and dog.brain is PackHunt and (dog.brain as PackHunt).hunts(body):
			return true
	return false


# The run's feral dogs: how many stood, their darts, bites and meals, the hunts on a bot and the bots'
# waits in the shallows.
func _dog_report() -> Dictionary:
	var darts: int = 0
	var bites: int = 0
	var meals: int = 0
	for counts: Vector3i in _dog_counts.values():
		darts += counts.x
		bites += counts.y
		meals += counts.z
	return {"dogs": _dog_counts.size(), "hunts": _dog_hunts, "darts": darts, "bites": bites, "meals": meals, "waits": _dog_waits}


# --- la-desembocadura: the river mouth's bull sharks ----------------------------------------------

# Every bot keeps the run's bull shark counts: how many stood, their strikes and the circles they
# began on a bot.
func _watch_bulls() -> void:
	for node: Node in session.entities.get_children():
		var shark := node as Creature
		if shark != null and not shark.is_queued_for_deletion() and _is_bull(shark):
			_bull_strikes[shark.get_instance_id()] = (shark.brain as PatrolCircleStrike).strikes
	for agent: Agent in agents:
		var circled: bool = not agent.body.meters.dead and not session.has_left(agent.peer) and _bull_circling(agent.body) != null
		if circled and not _bull_circled.get(agent.peer, false):
			_bull_circles += 1
			_note("peer %d: circled by a bull shark" % agent.peer)
		_bull_circled[agent.peer] = circled


# A bull shark (a shark whose data strikes a lone swimmer) circling `body` now, or null.
func _bull_circling(body: PlayerBody) -> Creature:
	for node: Node in session.entities.get_children():
		var shark := node as Creature
		if shark != null and not shark.slain and _is_bull(shark) and (shark.brain as PatrolCircleStrike).circles(body):
			return shark
	return null


static func _is_bull(creature: Creature) -> bool:
	return creature.brain is PatrolCircleStrike and creature.data != null and creature.data.strike_conditions.has(CreatureData.TargetCondition.ALONE)


# Circled by a bull shark in the water, the agent runs for the nearest dry cell, as an attentive
# player gets out before the circle ends (D12); on the sand the errand is dropped and chosen anew.
func _bank(agent: Agent) -> bool:
	var body := agent.body
	var wet: bool = TerrainQuery.is_water(_built.terrain.terrain_at(_cell(body.global_position)))
	if wet and agent.task != &"bank" and _bull_circling(body) != null:
		_clear(agent)
		var at: Vector2 = _nearest_cell(body, func(cell: Vector2i) -> bool: return not _dry.is_point_solid(cell))
		_begin_run_to(agent, &"bank", at if at != Vector2.INF else body.global_position)
		_bull_escapes += 1
		_note("peer %d: out of the water from a bull shark" % agent.peer)
	if agent.task != &"bank":
		return false
	if not wet:
		_clear(agent)
		return false
	_run_task(agent)
	return true


# The run's bull sharks: how many stood, their strikes, the circles on a bot and the bots' runs for
# land.
func _bull_report() -> Dictionary:
	var strikes: int = 0
	for count: int in _bull_strikes.values():
		strikes += count
	return {"sharks": _bull_strikes.size(), "circles": _bull_circles, "strikes": strikes, "escapes": _bull_escapes}


# --- la-balsa-en-la-sala: the village's living-room raft ------------------------------------------

# Every bot keeps the run's set-piece sites: which stood, and whether any closed (no bot rule picks a
# choice, so one closed is news).
func _watch_set_pieces() -> void:
	for node: Node in session.get_children():
		var site := node as SetPieceSite
		if site != null and not site.is_queued_for_deletion():
			var was: bool = _set_pieces.get(site.get_instance_id(), false)
			_set_pieces[site.get_instance_id()] = not site.is_open()
			if not was and not site.is_open():
				_note("set piece %s closed by %s" % [site.piece.id if site.piece != null else &"", site.choice_id])


# The run's set pieces: how many stood, how many closed, and the panels the host's HUD opened.
func _set_piece_report() -> Dictionary:
	var closed: int = 0
	for shut: bool in _set_pieces.values():
		closed += 1 if shut else 0
	return {"stood": _set_pieces.size(), "closed": closed, "panels": _set_piece_panels}


# --- el-apagon: the resort's generator -----------------------------------------------------------

# --- la-que-no-salio: what somebody left far inland ----------------------------------------------

# With the raft whole and the sky clear, the walk to it and one thing taken; then what was taken picked up
# and made into the raft's fittings. The novice walks by it: the rag is there for whoever looks up.
func _inland_errand(agent: Agent) -> bool:
	if inland == 0 or inland < 0 and policy != Policy.ATTENTIVE or _raft() == null or _raid_on():
		return false
	var body := agent.body
	for id: StringName in INLAND_PICKS:
		var site := session.get_node_or_null(NodePath(SetPieceSite.NAME_FORMAT % id)) as SetPieceSite
		if site == null or _bad.has(site.get_instance_id()):
			continue
		if site.is_open():
			if sky.norte >= 1 or body.meters.thirst < INLAND_THIRST or body.meters.energy < INLAND_ENERGY:
				return false
			for other: Agent in agents:
				if other != agent and other.task == &"inland":
					return false
			_begin(agent, &"inland", site, site.global_position)
			return agent.task == &"inland"
		var left: WorldItem = _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.global_position.distance_to(site.global_position) <= INLAND_LAY_TILES * TILE)
		if left != null and agent.inland_picks < 6:
			agent.inland_picks += 1
			_begin_pickup(agent, left)
			return true
	return _fit_inland(agent)


func _inland_here(agent: Agent) -> void:
	var site := agent.target as SetPieceSite
	agent.body.intent = MoveIntent.new()
	if site.is_open() and site.decide(agent.peer, INLAND_PICKS[site.piece.id]):
		_inland_counts[&"taken"] += 1
	else:
		_bad[site.get_instance_id()] = true
	_clear(agent)


# A tube and a rope to spare go on the raft; the rope of a mend kit stays in the bag.
func _fit_inland(agent: Agent) -> bool:
	var raft := _raft()
	if _inland_counts[&"taken"] == 0:
		return false
	for id: StringName in INLAND_FITTINGS:
		if raft.fittings.has(id) or agent.body.inventory.count_id(INLAND_FITTINGS[id]) == 0 or agent.body.inventory.count_id(ROPE) == 0:
			continue
		agent.job_recipe = id
		_begin(agent, &"mend", raft, raft.work_point.global_position)
		return agent.task == &"mend"
	return false


# Every bot keeps the run's generators' counters (no bot rule starts one, so a start is news).
func _watch_generators() -> void:
	for node: Node in session.get_children():
		var generator := node as Generator
		if generator == null or generator.is_queued_for_deletion():
			continue
		var was: Array = _generators.get(generator.get_instance_id(), [0, 0, 0])
		var now: Array = [generator.starts, generator.cuts, generator.fixes]
		if now != was:
			_note("generator %s starts %d cuts %d fixes %d" % [generator.name, now[0], now[1], now[2]])
		_generators[generator.get_instance_id()] = now


# The run's generators: how many stood, and their starts, cuts and fixes.
func _generator_report() -> Dictionary:
	var out: Dictionary = {"stood": _generators.size(), "starts": 0, "cuts": 0, "fixes": 0}
	for counts: Array in _generators.values():
		out["starts"] += int(counts[0])
		out["cuts"] += int(counts[1])
		out["fixes"] += int(counts[2])
	return out


# --- el-ciclon: the storm key's hurricane --------------------------------------------------------

# The island's hurricane while it is warned or blowing, else null.
func _hurricane() -> HurricaneKeeper:
	var keeper := HurricaneKeeper.of(session)
	return keeper if keeper != null and keeper.sea_closed() else null


# el-ciclon: the hurricane drives the bot. While it blows, a bot out in it makes for the nearest roof
# at a run (the novice and the rusher go only then, when they see it come) and stays in shelter. While
# it is warned, the careful bot sets out in time: the walk to the nearest roof and SHELTER_MARGIN_S
# before the storm, and SHELTER_LEAD_S at the latest. A use under way is finished first. True while
# this drives the body.
func _weather_storm(agent: Agent) -> bool:
	var keeper := _hurricane()
	if keeper == null:
		if agent.task == &"shelter" or agent.task == &"dig" or agent.task == &"tie":
			_clear(agent)
		return false
	if agent.task == &"shelter" or agent.task == &"dig":
		_run_task(agent)
		return true
	if agent.task == &"use":
		return false
	if not keeper.is_blowing() and (policy != Policy.ATTENTIVE or not _shelter_due(agent, keeper)):
		return false
	_clear(agent)
	_take_shelter(agent, keeper)
	_run_task(agent)
	return true


# el-ciclon: whether the careful bot must set out for shelter now (the walk is looked at once a
# second).
func _shelter_due(agent: Agent, keeper: HurricaneKeeper) -> bool:
	var left_s: float = keeper.warned_left_s()
	if left_s <= SHELTER_LEAD_S:
		return true
	if game_s >= agent.storm_check_s:
		agent.storm_check_s = game_s + 1.0
		agent.storm_walk_s = _walk_s(agent.body, _roof_near(agent.body))
	return left_s <= agent.storm_walk_s + SHELTER_MARGIN_S


# el-ciclon: the way into shelter: the nearest roof (or a pit dug already); for the careful bot while
# the storm is still warned and the roof is farther than the time left, a pit by hand on the nearest
# dune clear of the surge that it can walk to and dig in time. In shelter already, it stays where it
# stands.
func _take_shelter(agent: Agent, keeper: HurricaneKeeper) -> void:
	var body := agent.body
	var roof: Vector2 = _roof_near(body)
	if policy == Policy.ATTENTIVE and keeper.is_warned():
		var left_s: float = keeper.warned_left_s()
		var pit := GameState.content.get_entry(&"recipes", PIT_RECIPE) as RecipeData
		if roof == Vector2.INF or _walk_s(body, roof) > left_s:
			var dune: Vector2 = _pit_spot(body)
			if dune != Vector2.INF and body.meters.energy >= pit.ground_energy and _walk_s(body, dune) + body.crafter.recipe_time(pit) < left_s:
				_begin(agent, &"dig", null, dune)
				if agent.task == &"dig":
					_note("peer %d: digs a pit by hand, %.0f s before the storm" % [agent.peer, left_s])
					return
				_clear(agent)
	_begin_shelter(agent, roof if roof != Vector2.INF else body.global_position)
	agent.running = keeper.is_blowing() and body.meters.energy > WADE_ENERGY
	if trace:
		_note("peer %d: shelter at %s" % [agent.peer, _cell(agent.goal)])


func _begin_shelter(agent: Agent, at: Vector2) -> void:
	agent.task = &"shelter"
	agent.target = null
	agent.goal = at
	agent.task_s = 0.0
	agent.hold_s = 0.0
	agent.arrived = false
	agent.path = _path(agent.body.global_position, at, agent.body.meters.energy)


# el-ciclon: in shelter: still under the roof or down in the pit, eating and drinking only what it
# carries, where it stands. Not sheltered where it arrived (a pit the surge filled): it looks again.
func _shelter_here(agent: Agent) -> void:
	var body := agent.body
	body.intent = MoveIntent.new()
	if not session.terrain.is_sheltered(_cell(body.global_position)):
		agent.hold_s += dt
		if agent.hold_s > 1.0:
			_clear(agent)
		return
	agent.hold_s = 0.0
	var meters := body.meters
	if meters.thirst < drink_at and _use_carried(agent, DataEnums.Meter.THIRST):
		return
	if (meters.hunger < eat_at or meters.energy < energy_at) and _use_carried(agent, DataEnums.Meter.HUNGER):
		return


# el-ciclon: eats or drinks what the bot carries for `meter`, where it stands (no walk out of the
# gulls' sight, which would take it out of shelter). False with nothing carried that goes through now.
func _use_carried(agent: Agent, meter: DataEnums.Meter) -> bool:
	var slot: int = _carried_source(agent.body, meter)
	if slot < 0:
		return false
	_begin_use(agent, slot, _source_use)
	if agent.task == &"use":
		agent.goal = agent.body.global_position
		agent.arrived = true
		agent.path.clear()
	return true


# el-ciclon: at the dune: nothing in hand, the pit's hold, the pit; then down into it. A pit that does
# not go (a cell taken since) sends the bot for the roof.
func _dig_here(agent: Agent) -> void:
	var body := agent.body
	var recipe := GameState.content.get_entry(&"recipes", PIT_RECIPE) as RecipeData
	body.held_slot = -1
	body.intent = MoveIntent.new()
	agent.hold_s += dt
	if agent.hold_s < body.crafter.recipe_time(recipe):
		return
	var made: Node2D = body.crafter.make_on_ground(body.position)
	_note("peer %d: %s pit by hand at %s" % [agent.peer, "a" if made != null else "no", _cell(body.global_position)])
	var at: Vector2 = body.global_position if made != null else _roof_near(body)
	_clear(agent)
	_begin_shelter(agent, at if at != Vector2.INF else body.global_position)


# el-ciclon: the careful bot's errand while the hurricane is warned: the raft tied down while the ties
# are open (its 2 rope carried or fetched; one bot at it). True when it gave the agent a task.
func _storm_errands(agent: Agent) -> bool:
	if policy != Policy.ATTENTIVE:
		return false
	var keeper := _hurricane()
	var raft := _raft()
	if keeper == null or not keeper.is_warned() or raft == null:
		return false
	var recipe := GameState.content.get_entry(&"recipes", TIE_RECIPE) as RecipeData
	if not raft.refusal(recipe).is_empty():
		return false
	for other: Agent in agents:
		if other != agent and other.task == &"tie":
			return false
	if agent.body.inventory.count_id(ROPE) >= int(recipe.inputs.get(ROPE, 2)):
		_begin(agent, &"tie", raft, raft.work_point.global_position)
		return agent.task == &"tie"
	var rope := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == ROPE)
	if rope == null:
		return false
	_begin_pickup(agent, rope)
	return true


# el-ciclon: at the raft's work point: the tie's job opened (its rope go in) and held until it is done.
# Refused (the ties closed, another job open) or done: the task ends.
func _tie_here(agent: Agent) -> void:
	var raft := agent.target as Raft
	var body := agent.body
	if raft.tied:
		_note("peer %d: raft tied down" % agent.peer)
		_clear(agent)
		return
	if agent.hold_s <= 0.0 and raft.job == null and not session.craft_for(agent.peer, TIE_RECIPE, session.get_path_to(raft)):
		_clear(agent)
		_begin_wait(agent, body.global_position, 2.0)
		return
	if raft.job == null or String(raft.job.recipe.id) != String(TIE_RECIPE) or agent.hold_s > 20.0:
		_clear(agent)
		return
	# Press on the job (deposit and start), keep holding while it is worked.
	body.intent = MoveIntent.new() if agent.hold_s <= 0.0 else MoveIntent.create(Vector2.ZERO, false, false, true)
	agent.hold_s += dt


# el-ciclon: the centre of the nearest cell by walking that shelters from the storm (a roof, or a pit
# dug already), never a landmark's own cell; Vector2.INF when none can be walked to.
func _roof_near(body: PlayerBody) -> Vector2:
	var anchors: Dictionary[Vector2i, bool] = {}
	for id: StringName in _built.poi_cells:
		anchors[_built.poi_cells[id]] = true
	return _nearest_cell(body, func(cell: Vector2i) -> bool:
		return session.terrain.is_sheltered(cell) and not anchors.has(cell))


# el-ciclon: the nearest dune cell by walking with no water within PIT_DRY_TILES (the surge's reach),
# or Vector2.INF.
func _pit_spot(body: PlayerBody) -> Vector2:
	return _nearest_cell(body, func(cell: Vector2i) -> bool:
		if session.terrain.terrain_at(cell) != DataEnums.Terrain.DUNE:
			return false
		for dy: int in range(-PIT_DRY_TILES, PIT_DRY_TILES + 1):
			for dx: int in range(-PIT_DRY_TILES, PIT_DRY_TILES + 1):
				if TerrainQuery.is_water(session.terrain.terrain_at(cell + Vector2i(dx, dy))):
					return false
		return true)


# el-ciclon: seconds to walk from `body` to `at` along the bot's way there (INF with none).
func _walk_s(body: PlayerBody, at: Vector2) -> float:
	if at == Vector2.INF:
		return INF
	var points: Array[Vector2] = _path(body.global_position, at, body.meters.energy)
	if points.is_empty() and body.global_position.distance_to(at) > PlayerBody.HOLD_REACH_PX:
		return INF
	var length: float = 0.0
	var from: Vector2 = body.global_position
	for point: Vector2 in points:
		length += from.distance_to(point)
		from = point
	var speed: float = MovementModel.WALK_SPEED * maxf(body.meters.speed_factor(), 0.25)
	return length / TILE / speed


# --- reading the game ---------------------------------------------------------------------------

func _acting(agent: Agent) -> bool:
	var body := agent.body
	return is_instance_valid(body) and not body.meters.dead and not body.downed and not body.captive and not body.taken and not body.left_island and not session.has_left(agent.peer)


func _agent_of(peer: int) -> Agent:
	for agent: Agent in agents:
		if agent.peer == peer:
			return agent
	return null


func _agent_of_body(body: PlayerBody) -> Agent:
	for agent: Agent in agents:
		if agent.body == body:
			return agent
	return null


func _raft() -> Raft:
	var raft := session.get_node_or_null(^"Raft") as Raft
	return raft if raft != null and not raft.is_queued_for_deletion() else null


func _site() -> BuildSite:
	var site := session.get_node_or_null(^"RaftSite") as BuildSite
	return site if site != null and not site.is_queued_for_deletion() and not site.built else null


# The warning, and the raid until the wave is called home (raid_length_s, or the night's end).
func _raid_on() -> bool:
	var spawner := session.get_node_or_null(^"Creatures") as CreatureSpawner
	if spawner == null:
		return false
	return spawner.raid.state == RaidDirector.Stage.WARNING or (spawner.raid.state == RaidDirector.Stage.RAID and not spawner.raid.get(&"_called_home"))


# --- what a novice knows ------------------------------------------------------------------------

func _knows(node: Node2D) -> bool:
	return sight_tiles <= 0.0 or _known.has(node.get_instance_id())


# Twice a second: everything within sight of a living player is known from now on, and the block
# they stand in is walked.
func _look() -> void:
	if sight_tiles <= 0.0 or game_s - _looked_at_s < 0.5 or session == null or not is_instance_valid(shell.island):
		return
	_looked_at_s = game_s
	var reach: float = sight_tiles * TILE
	for agent: Agent in agents:
		var body := agent.body
		if not is_instance_valid(body) or body.meters.dead or body.left_island:
			continue
		var cell: Vector2i = _cell(body.global_position)
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				_walked[_block(cell + Vector2i(dx, dy) * (BLOCK_TILES / 2))] = true
		var patches: int = floori(sight_tiles / PATCH_TILES)
		for dy: int in range(-patches, patches + 1):
			for dx: int in range(-patches, patches + 1):
				if Vector2(dx, dy).length() * PATCH_TILES <= sight_tiles:
					_sighted[_patch(cell) + Vector2i(dx, dy)] = true
		for node: Node in session.pickups.get_children():
			var item := node as Node2D
			if item != null and not _known.has(item.get_instance_id()) and item.global_position.distance_to(body.global_position) <= reach:
				_known[item.get_instance_id()] = true
		for palm: Palm in shell.island.palms:
			if is_instance_valid(palm) and not _known.has(palm.get_instance_id()) and palm.global_position.distance_to(body.global_position) <= reach:
				_known[palm.get_instance_id()] = true
		for node: Node in session.get_children():
			# el-faro: a well is seen like a drinking spot.
			var spot := node as Node2D
			if (node is DrinkSpot or node is Well) and not _known.has(spot.get_instance_id()) and spot.global_position.distance_to(body.global_position) <= reach:
				_known[spot.get_instance_id()] = true


func _block(cell: Vector2i) -> Vector2i:
	return Vector2i(floori(float(cell.x) / BLOCK_TILES), floori(float(cell.y) / BLOCK_TILES))


func _patch(cell: Vector2i) -> Vector2i:
	return Vector2i(floori(float(cell.x) / PATCH_TILES), floori(float(cell.y) / PATCH_TILES))


# The novice walks to the nearest dry ground in a block nobody has walked. False when the bot knows
# the island already or every block it can reach has been walked.
func _explore(agent: Agent) -> bool:
	if sight_tiles <= 0.0:
		return false
	var at: Vector2 = _nearest_cell(agent.body, func(cell: Vector2i) -> bool:
		return not _walked.has(_block(cell)) and not TerrainQuery.is_water(_built.terrain.terrain_at(cell)))
	# el-novato: every block walked, and still something to look for: the ground between them that
	# never came into sight. A novice stood half an hour a few steps from the tube it lacked.
	if at == Vector2.INF:
		at = _nearest_cell(agent.body, func(cell: Vector2i) -> bool:
			return not _sighted.has(_patch(cell)) and not TerrainQuery.is_water(_built.terrain.terrain_at(cell)))
	if at == Vector2.INF:
		return false
	if trace:
		_note("peer %d: explore %s" % [agent.peer, _cell(at)])
	_begin_wait(agent, at, 0.5)
	agent.explore_limit_s = EXPLORE_SPARE_S + 2.0 * _walk_s(agent.body, at)
	return true


func _free_for(agent: Agent, node: Node2D) -> bool:
	if not is_instance_valid(node) or node.is_queued_for_deletion() or _bad.has(node.get_instance_id()):
		return false
	# la-jauria: nothing is fetched from within a ringed den.
	if _den_cells.has(_cell(node.global_position)):
		return false
	# el-hoyo-azul: nor from beside a seen hazard the agent steps away from (a palm on the shore with
	# an urchin field in the shallows a tile off): it stepped away and back until the task gave up.
	if _by_a_hazard(agent.body, node.global_position):
		return false
	if not _knows(node):
		return false
	return int(_claims.get(node.get_instance_id(), agent.peer)) == agent.peer


# el-hoyo-azul: whether `at` lies within the step-away distance of a static hazard `body` has seen
# and does not wear the counter to (as `_evade` reads them).
func _by_a_hazard(body: PlayerBody, at: Vector2) -> bool:
	for creature: Creature in _pinchers:
		if not is_instance_valid(creature) or creature.is_queued_for_deletion() or not (creature.brain is StaticHazard):
			continue
		if CreatureWorld.wears_negator(creature.data, body) or not _seen_hazard(creature):
			continue
		if creature.position.distance_to(at) <= URCHIN_EVADE_TILES * TILE:
			return true
	return false


func _nearest_pickup(agent: Agent, fits: Callable) -> WorldItem:
	var best: WorldItem = null
	var best_d: float = INF
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.count <= 0 or not _free_for(agent, item) or not fits.call(item):
			continue
		var d: float = agent.body.global_position.distance_to(item.global_position)
		if d < best_d:
			best = item
			best_d = d
	return best


# la-jaba-llena: the raft lacks one of `ids` and all that lies about was left with a full bag: something is put
# down and the nearest is fetched. It used to stand beside the raft until its time ran out, with rope in four places.
func _back_with_room(agent: Agent, ids: Array[StringName]) -> bool:
	for id: StringName in ids:
		var left: Array[int] = []
		for key: int in _no_room:
			var item := instance_from_id(key) as WorldItem
			if item != null and item.item_id == id:
				left.append(key)
		if left.is_empty():
			continue
		_make_room(agent, id)
		if agent.body.inventory.room_for(id) != Inventory.Room.ROOM_OK:
			continue
		for key: int in left:
			_bad.erase(key)
			_no_room.erase(key)
		var nearest := _nearest_pickup(agent, func(found: WorldItem) -> bool: return found.item_id == id)
		if nearest != null:
			_note("peer %d: goes back for a %s with room for it" % [agent.peer, id])
			_begin_pickup(agent, nearest)
			return true
	return false


# vale-la-pena: with no room in the bag for water, whoever can read puts something down for it (the
# game's set-down) and leaves it there: what no errand of the bot asks for first, then what one does. It
# used to stand at a palm with a full bag until it died of thirst.
func _make_room(agent: Agent, id: StringName) -> void:
	var inventory := agent.body.inventory
	if policy == Policy.IDLE:
		return
	for spare: bool in [true, false]:
		for index: int in inventory.slots.size():
			if inventory.room_for(id) == Inventory.Room.ROOM_OK:
				return
			var item := ItemUser.item_at(agent.body, index)
			if item == null or KEEPS.has(item.id) or (spare and WORKS_WITH.has(item.id)) or _use_index(item, DataEnums.Meter.THIRST) >= 0 or (spare and _use_index(item, DataEnums.Meter.HUNGER) >= 0):
				continue
			var laid := session.set_down_for(agent.peer, index)
			if laid != null:
				_bad[laid.get_instance_id()] = true
				_note("peer %d: puts a %s down to make room for a %s" % [agent.peer, item.id, id])


# Units of `id` in pick-ups an agent is on its way to.
func _claimed_units(id: StringName) -> int:
	var units: int = 0
	for key: int in _claims:
		var item := instance_from_id(key) as WorldItem
		if item != null and is_instance_valid(item) and item.item_id == id:
			units += item.count
	return units


func _has_source(agent: Agent, meter: DataEnums.Meter) -> bool:
	if _carried_source(agent.body, meter) >= 0 or _blade_holder(agent, meter) != null:
		return true
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and _free_for(agent, item) and _party_can_use(agent.body.inventory.item_for(item.item_id), meter):
			return true
	if _party_can_use(agent.body.inventory.item_for(COCO), meter):
		for palm: Palm in shell.island.palms:
			if palm.coconuts > 0:
				return true
	if meter == DataEnums.Meter.THIRST:
		for node: Node in session.get_children():
			if node is DrinkSpot and (node as DrinkSpot).enabled and not _bad.has(node.get_instance_id()) and _knows(node as Node2D):
				return true
		if knows_water and (_still_with_cups(agent) != null or _can_distil(agent)):
			return true
	return false


# What one use of `item` gives `meter` to whoever uses it on themself (0 when none does).
func _gain(item: ItemData, meter: DataEnums.Meter) -> float:
	if item == null:
		return 0.0
	var index: int = _use_index(item, meter)
	return _use_gain(item.uses[index], meter) if index >= 0 else 0.0


func _use_index(item: ItemData, meter: DataEnums.Meter) -> int:
	for index: int in item.uses.size():
		if _use_gain(item.uses[index], meter) > 0.0:
			return index
	return -1


func _use_gain(use: ItemUseData, meter: DataEnums.Meter) -> float:
	var total: float = 0.0
	var harm: bool = false
	for effect: EffectData in use.effects:
		if effect.kind != EffectData.Kind.METER_ADD or effect.target != EffectData.Target.ACTOR:
			if effect.target != EffectData.Target.ACTOR:
				return 0.0
			continue
		if effect.meter == meter:
			total += effect.amount
		elif effect.meter == DataEnums.Meter.HEALTH and effect.amount < 0.0:
			harm = true
	return 0.0 if harm else total


# The slot of a carried item that restores `meter` and can be used now, or -1. la-sequia: every
# player reads the state in the item's name and never uses a podrido stack (its gain comes with
# harm); the careful player uses a pasado stack before a fresh one, since it only gets worse.
func _carried_source(body: PlayerBody, meter: DataEnums.Meter) -> int:
	var best: int = -1
	var best_rank: float = 0.0
	_source_use = -1
	for index: int in body.inventory.slots.size():
		var item := ItemUser.item_at(body, index)
		if item == null or _shunned(item):
			continue
		# el-hotel: raw water is boiled before it is drunk, unless the thirst is in the red.
		if _boils(item) and body.meters.thirst >= RED_THIRST:
			continue
		var state: Spoilage.State = _spoil_state(body, index)
		if state == Spoilage.State.PODRIDO:
			continue
		# The item's first use that gives `meter` and goes through now (a coconut: with the blade,
		# else cracked without one).
		for use: int in item.uses.size():
			var gain: float = _use_gain(Spoilage.action_for(item.uses[use], state), meter)
			if gain <= 0.0 or ItemUser.check(body, index, use) != ItemUser.Reason.OK:
				continue
			# la-pesca-del-bot: a player who roasts eats its raw fish and crab after any other food.
			if knows_fish and meter == DataEnums.Meter.HUNGER and _roasts(item):
				gain *= 0.5
			var rank: float = gain + (PASADO_FIRST if state == Spoilage.State.PASADO and policy == Policy.ATTENTIVE else 0.0)
			if rank > best_rank:
				best = index
				best_rank = rank
				_source_use = use
			break
	return best


# salpreso: the state of the stack in `body`'s slot `index` (fresh for an item that never spoils).
func _spoil_state(body: PlayerBody, index: int) -> Spoilage.State:
	var slot: InventorySlot = body.inventory.slots[index]
	return Spoilage.state(body.inventory.item_for(slot.item_id), slot) if not slot.is_empty() else Spoilage.State.FRESH


func _carried_units(body: PlayerBody, meter: DataEnums.Meter) -> int:
	var units: int = 0
	for index: int in body.inventory.slots.size():
		var item := ItemUser.item_at(body, index)
		if item != null and not _shunned(item) and _gain(item, meter) > 0.0 and _spoil_state(body, index) != Spoilage.State.PODRIDO:
			units += body.inventory.slots[index].count
	return units


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# The host's own checks, for any body (a body the bot added has no client to rate-limit).
func _use(agent: Agent, slot: int, use_index: int, target_peer: int) -> bool:
	var item_id: StringName = agent.body.inventory.slots[slot].item_id if slot < agent.body.inventory.slots.size() else &""
	var before: float = agent.body.meters.thirst
	var sick_before: bool = agent.body.meters.has_status(DataEnums.Status.POISON)
	var used: bool = session.use_for(agent.peer, slot, use_index, target_peer)
	# agua-dulce: the thirst each kind of item gave this run (the water budget).
	var gained: float = agent.body.meters.thirst - before
	if used and gained > 0.0 and not item_id.is_empty():
		_drank[item_id] = _drank.get(item_id, 0.0) + gained
	# la-pesca-del-bot: raw food eaten raw, and food that came off the sticks.
	var item: ItemData = agent.body.inventory.item_for(item_id) if used and not item_id.is_empty() else null
	if item != null and _roasts(item):
		_food_counts["ate_raw"] += 1
	elif item != null and _roasted_ids.has(item_id):
		_food_counts["ate_roasted"] += 1
	# el-hotel: raw water drunk, and the times it made the drinker sick.
	if used and _raw_water(agent.body.inventory.item_for(item_id)):
		_water_counts["raw_cups"] += 1
		if not sick_before and agent.body.meters.has_status(DataEnums.Status.POISON):
			_water_counts["sick"] += 1
	return used


func _craft(agent: Agent, raft: Raft) -> bool:
	return session.craft_for(agent.peer, agent.job_recipe, session.get_path_to(raft))


func _cell(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / TILE), floori(at.y / TILE))


func _center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


# --- at sea -------------------------------------------------------------------------------------

func _at_sea() -> void:
	if shell.crossings.is_empty():
		return
	var crossing := shell.crossings[0] as Crossing
	_leak_seen.clear()
	_rolled.clear()
	for agent: Agent in agents:
		agent.busy_until_s = 0.0
		agent.tied_for = -1.0
		agent.swim_since_s = -1.0
		agent.body.intent = MoveIntent.new()
	_note("crossing %.0f s, %d beats" % [crossing.plan.length_s, crossing.plan.events.size()])
	if EstrechoPass.fisherman_of(crossing.plan) != null:
		_fisherman_crossings += 1
	# la-lancha-de-las-seis: the launch spent a report that stood on the island: this crossing is radioed.
	_radioed_at_sea = _aviso_stood and not session.run_record.has_flag(LANCHA_FLAG)
	_aviso_stood = false
	if _radioed_at_sea:
		_lancha_counts[&"radioed"] += 1
		_note("crossing radioed: the cutter %s" % ("waits" if CutterPass.beat_of(crossing.plan) != null else "has no window"))
	_stop["raft_out"] = crossing.integrity.value
	dt = SEA_STEP_S
	var was: float = crossing.integrity.value
	var sea_s: float = 0.0
	var leaking_s: float = 0.0
	while not _over and is_instance_valid(crossing) and not crossing.finished:
		if skill > 0.0:
			_ride(crossing)
		_step()
		if live:
			await _let_it_run()
		# Never once the crossing is over: its frame would run the island travel before `_settle`.
		if not _over and is_instance_valid(crossing) and not crossing.finished:
			await _watch()
		sea_s += dt
		if quit_crossing > 0 and _stops.size() >= quit_crossing and is_instance_valid(crossing) and sea_s > crossing.plan.length_s * 0.5:
			_stopped = true
			_over = true
		if log_events and is_instance_valid(crossing):
			# What the sea took, and when: a hit is noted at once, a leak's slow drain as a total.
			var now: float = crossing.integrity.value
			if was - now >= 2.0:
				_note("sea %.0f s: raft -%.0f (to %.0f)" % [sea_s, was - now, now])
			elif was - now > 0.0:
				leaking_s += was - now
			was = now
	if log_events and leaking_s > 0.0:
		_note("sea: leaks took %.0f in all" % leaking_s)
	dt = LAND_STEP_S
	if is_instance_valid(crossing):
		# la-corriente: the drift it ended with, and whether the Stream or a current carried it past.
		var drifted: String = ""
		if CrossingDrift.cap_of(crossing.route) > 0.0:
			drifted = ", drift %.1f%s%s" % [crossing.drift.offset_tiles, " in the Stream" if crossing.in_stream else "", ", carried past" if crossing.drift.overshot(crossing.route) else ""]
		# el-fardo: a bale drifted past (the bot leaves it).
		var bale_piece: int = CrossingFardo.piece(crossing.tuning)
		var bale: String = ", bale adrift" if bale_piece >= 0 and crossing.plan != null and crossing.plan.find_piece(bale_piece) >= 0 else ""
		_note("crossing ended at %.0f%s%s%s" % [crossing.integrity.value, " broken" if crossing.integrity.broken else "", drifted, bale])


# After a crossing: the island keeper travels on a deferred call.
func _settle() -> void:
	var index_before: int = shell.travel.history.current_index() if is_instance_valid(shell) and shell.travel != null else 0
	# el-guardacostas (2026-12-12): a crossing the cutter ended caught plays La captura before any
	# travel. Its lines hold on the game's clock, which only `_step` runs here, so the bot presses
	# through them as a player does, a line every 2 s of game time, until the scene is over.
	var caught: bool = is_instance_valid(shell) and not shell.crossing_results.is_empty() and (shell.crossing_results.back() as CrossingResult).caught
	if live:
		await _settle_live(index_before)
		return
	if caught and _radioed_at_sea:
		_lancha_counts[&"caught"] += 1
	_radioed_at_sea = false
	if caught:
		await _pump(2)
	var guard: int = 0
	while caught and not _over and is_instance_valid(session) and session.capture != null and guard < 6000 \
			and (session.capture.playing or session.capture.holds_travel()):
		guard += 1
		if session.capture.playing and game_s - _skipped_at_s >= 2.0:
			_skipped_at_s = game_s
			session.capture.skip()
		_step()
		await _pump(1)
	for i: int in 12:
		await _pump(1)
		if _over:
			return
		if shell.travel.history.current_index() != index_before and shell.crossings.is_empty():
			break
	if shell.travel.history.current_index() != index_before or (is_instance_valid(shell.island) and shell.island.get_instance_id() != _entered_id and shell.crossings.is_empty()):
		if islands_limit > 0 and shell.travel.history.current_index() > islands_limit:
			_stopped = true
			_over = true
			return
		_enter_island()


# a-dos-pantallas: the crossing's end, whatever it plays, and the next island take the time they take.
func _settle_live(index_before: int) -> void:
	var until_s: float = game_s + 180.0
	while not _over and game_s < until_s:
		var there: bool = shell.crossings.is_empty() and is_instance_valid(shell.island) and shell.island.get_instance_id() != _entered_id
		if there and (shell.travel.history.current_index() != index_before or _agents_ashore()):
			break
		if shell.crossings.is_empty() and is_instance_valid(shell.island) and shell.island.get_instance_id() == _entered_id:
			# Nobody went anywhere: the bot only stopped to look.
			return
		await _one_of_its_steps()
	if _over:
		return
	if islands_limit > 0 and shell.travel.history.current_index() > islands_limit:
		_stopped = true
		_over = true
		return
	_call_the_roll()
	_enter_island()


func _agents_ashore() -> bool:
	for agent: Agent in agents:
		if is_instance_valid(agent.body) and not agent.body.meters.dead and agent.body.left_island:
			return false
	return true


# Whether the rider answers event `key` (rolled once).
func _answers(key: String) -> bool:
	if not _rolled.has(key):
		_rolled[key] = _dice.randf() < skill
	return _rolled[key]


func _ride(crossing: Crossing) -> void:
	var now: float = crossing.elapsed_s
	var tuning: CrossingTuning = crossing.tuning
	var hit: float = crossing.plan.squall_hit_s()
	var aboard: Array[Agent] = []
	for agent: Agent in agents:
		if not crossing.peers().has(agent.peer) or agent.body.meters.dead:
			continue
		var state: Crossing.Rider = crossing.rider_state(agent.peer)
		if state == Crossing.Rider.IN_WATER:
			crossing.stop_paddling(agent.peer)
			agent.body.intent = MoveIntent.new()
			# Climb back: the climb hold, after a moment to reach the edge.
			if agent.swim_since_s < 0.0:
				agent.swim_since_s = now
			elif now - agent.swim_since_s >= tuning.climb_hold_s + 1.0 and crossing.integrity.intact():
				crossing.bring_aboard(agent.peer)
				agent.swim_since_s = -1.0
				agent.busy_until_s = now + 1.0
			continue
		agent.swim_since_s = -1.0
		if state == Crossing.Rider.DEAD:
			continue
		# el-guardacostas (2026-12-12): the cutter is answered as a careful player would: tied down
		# (lying flat) from just before its sweep to its end. One who does not answer stands in the beam.
		var cutter_beat: CrossingBeat = CutterPass.beat_of(crossing.plan)
		var cutter_phase: CrossingCutter.Phase = crossing.cutter.phase(crossing)
		if cutter_beat != null and (cutter_phase == CrossingCutter.Phase.CALLED or cutter_phase == CrossingCutter.Phase.SWEEP) \
				and agent.tied_for < 0.0 and now >= cutter_beat.time_s - TIE_BEFORE_S and crossing.integrity.intact() \
				and _answers("cutter%d" % agent.peer):
			crossing.stop_paddling(agent.peer)
			agent.body.intent = MoveIntent.new()
			crossing.tie(agent.peer)
			agent.tied_for = cutter_beat.time_s + crossing.cutter.tuning.sweep_s
			continue
		# The squall: tie down just before the hit, untie once it has passed.
		if hit >= 0.0 and agent.tied_for < 0.0 and now >= hit - TIE_BEFORE_S and now < hit and _answers("tie%d" % agent.peer):
			crossing.stop_paddling(agent.peer)
			agent.body.intent = MoveIntent.new()
			crossing.tie(agent.peer)
			agent.tied_for = hit
			continue
		# Seen all the same (a teammate stood): lying flat no longer helps, so untie and paddle.
		if cutter_phase == CrossingCutter.Phase.CHASE and cutter_beat != null and is_equal_approx(agent.tied_for, cutter_beat.time_s + crossing.cutter.tuning.sweep_s):
			crossing.untie(agent.peer)
			agent.tied_for = -1.0
		if agent.tied_for >= 0.0:
			if now >= agent.tied_for + UNTIE_AFTER_S:
				crossing.untie(agent.peer)
				agent.tied_for = -1.0
			continue
		# golpe-de-mar (2026-12-10): a called swell is answered like the squall: the rider walks to
		# the lashings and holds on until it has landed. One who does not answer is swept off and
		# climbs back like any swimmer.
		var swell_beat: CrossingBeat = crossing.swell.coming(crossing)
		if swell_beat != null and now >= swell_beat.time_s - BRACE_BEFORE_S and _answers("swell%d_%d" % [crossing.plan.index_of(swell_beat), agent.peer]):
			crossing.stop_paddling(agent.peer)
			agent.body.global_position = crossing.swell.spot_of(crossing, agent.peer)
			agent.body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
			crossing.swell.hold(crossing, agent.peer)
			agent.busy_until_s = maxf(agent.busy_until_s, swell_beat.time_s + 0.2)
			continue
		aboard.append(agent)
	if aboard.is_empty():
		return
	# Jobs go to whoever is free, the last rider first, so the first keeps the paddle.
	var free: Array[Agent] = []
	for agent: Agent in aboard:
		if now >= agent.busy_until_s:
			free.append(agent)
	for leak: Dictionary in crossing.leaks.list.duplicate():
		var id: int = leak["id"]
		if not _leak_seen.has(id):
			_leak_seen[id] = now
		elif now - _leak_seen[id] >= ANSWER_S and not free.is_empty() and _answers("leak%d" % id):
			var hand: Agent = free.pop_back()
			crossing.stop_paddling(hand.peer)
			hand.body.intent = MoveIntent.new()
			hand.busy_until_s = now + crossing.plug_hold_s_for(hand.peer)
			crossing.leaks.plug(id)
			crossing.bailers[hand.peer] = now + tuning.achique_window_s
	for index: int in crossing.fins:
		var beat := crossing.plan.beat_at(index)
		if not crossing.shooed.has(index) and now >= beat.time_s - tuning.shark_lead_s + ANSWER_S and now < beat.time_s and not free.is_empty() and _answers("fin%d" % index):
			var hand: Agent = free.pop_back()
			crossing.stop_paddling(hand.peer)
			hand.body.intent = MoveIntent.new()
			hand.busy_until_s = now + tuning.shoo_hold_s
			crossing.shoo_shark(index)
	# Flotsam that passes within a rider's reach of the deck is taken (the attentive only: it is
	# a stop's worth of materials).
	if policy == Policy.ATTENTIVE:
		for index: int in crossing.plan.events.size():
			var beat := crossing.plan.events[index] as CrossingBeat
			if beat.kind != CrossingBeat.Kind.FLOTSAM or crossing.taken.has(index) or not crossing.beat_on_sea(beat) or free.is_empty():
				continue
			# el-fardo: the bale is a choice the bot leaves; it is not taught the smugglers who come for it.
			if crossing.tuning.flotsam_piece(beat.extra) == crossing.fardo.tuning.item_id:
				continue
			var at: Vector2 = crossing.beat_center(beat)
			var deck: Rect2 = crossing.deck_rect()
			var nearest := Vector2(clampf(at.x, deck.position.x, deck.end.x), clampf(at.y, deck.position.y, deck.end.y))
			if nearest.distance_to(at) <= PlayerBody.HOLD_REACH_PX and _answers("float%d" % index):
				var hand: Agent = free.pop_back()
				crossing.stop_paddling(hand.peer)
				hand.body.intent = MoveIntent.new()
				hand.busy_until_s = now + tuning.grab_hold_s + 0.5
				crossing.take_flotsam(index, hand.peer)
	# jalen-parejo: with two or more hands free, all but the one who paddles pull the ropes, in pairs; a
	# lone rider pulls with the raft where they want it.
	var steering: bool = absf(_clear_position(crossing, now) - crossing.steer.position) >= 0.2
	while pull_ropes and not free.is_empty() and (free.size() > 1 or not steering):
		var rope: int = _rope_to_pull(crossing)
		if rope < 0:
			break
		var hand: Agent = free.pop_back()
		crossing.stop_paddling(hand.peer)
		hand.body.global_position = crossing.ropes.spot_of(crossing, rope)
		hand.body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		if crossing.ropes.hands.get(hand.peer, -1) != rope:
			crossing.ropes.pull(crossing, hand.peer, rope)
		aboard.erase(hand)
	# Whoever is free paddles toward the nearest clear position; once the cutter has spotted the raft,
	# to the dark side, a tile past where its beam reaches (el-guardacostas).
	var target: float = _clear_position(crossing, now)
	if crossing.cutter.phase(crossing) == CrossingCutter.Phase.CHASE and _answers("cutter_chase"):
		var past: float = crossing.cutter.dark_lane(crossing) - crossing.cutter.side_sign(crossing) - crossing.vessel_span_tiles().y
		target = clampf(past, -tuning.max_offset_tiles, tuning.max_offset_tiles)
	var position: float = crossing.steer.position
	var paddlers: int = 0
	for agent: Agent in aboard:
		if now < agent.busy_until_s or paddlers >= 2 or absf(target - position) < 0.2:
			if now >= agent.busy_until_s:
				crossing.stop_paddling(agent.peer)
				agent.body.intent = MoveIntent.new()
			continue
		var side: int = CrossingSteer.EAST if target > position else CrossingSteer.WEST
		var deck: Rect2 = crossing.deck_rect()
		agent.body.global_position = Vector2(deck.end.x - 4.0 if side == CrossingSteer.EAST else deck.position.x + 4.0, deck.get_center().y)
		agent.body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		crossing.steer.start(agent.peer, side)
		paddlers += 1


# The slack rope one more pair of hands goes to: one pulled by a single rider first, else the one that is
# tightest; -1 when all are tight or have two on them.
func _rope_to_pull(crossing: Crossing) -> int:
	var best: int = -1
	var best_worth: float = -1.0
	if not crossing.ropes.any_slack(crossing):
		return best
	for index: int in crossing.ropes.pulled.size():
		var on: int = crossing.ropes.hands_on(index)
		if crossing.ropes.is_tight(index) or on >= 2:
			continue
		var worth: float = on * 2.0 + crossing.ropes.pulled[index]
		if worth > best_worth:
			best_worth = worth
			best = index
	return best


# test_crossing_balance.gd's rule: the position nearest the raft's that every rock and debris due
# within the look-ahead misses (only those the rider noticed), the line when nothing is coming.
func _clear_position(crossing: Crossing, now: float) -> float:
	var tuning: CrossingTuning = crossing.tuning
	var coming: Array[CrossingBeat] = []
	for index: int in crossing.plan.events.size():
		var beat := crossing.plan.events[index] as CrossingBeat
		if (beat.kind == CrossingBeat.Kind.ROCK or beat.kind == CrossingBeat.Kind.DEBRIS) and beat.time_s > now and beat.time_s - now <= LOOK_AHEAD_S and _answers("lane%d" % index):
			coming.append(beat)
	var position: float = crossing.steer.position
	if coming.is_empty():
		return 0.0
	var best: float = position
	var best_gap: float = INF
	var candidate: float = -tuning.max_offset_tiles
	while candidate <= tuning.max_offset_tiles + 0.001:
		var clear: bool = true
		for beat: CrossingBeat in coming:
			var reach: float = tuning.vessel_width_tiles * 0.5 + crossing.beat_width_tiles(beat) * 0.5 + SAFE_TILES
			if absf(beat.lane - candidate) < reach:
				clear = false
				break
		if clear and absf(candidate - position) < best_gap:
			best = candidate
			best_gap = absf(candidate - position)
		candidate += 0.25
	return best


# Whether a squall is felt coming, warned or falling right now.
func _squall_about() -> bool:
	var weather: WeatherCycle = sky.weather
	if weather.forecast or (weather.pending != null and weather.pending.is_storm):
		return true
	return weather.current != null and weather.current.is_storm and weather.current_left_s > 0.0
