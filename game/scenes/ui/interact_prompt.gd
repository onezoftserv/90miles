class_name InteractPrompt
extends Control
## The interact prompt (inventory-hud "Interact prompt", "Prompt placement", "Prompt verbs and
## targets"; design D1, D3, D4): one line on a HUD panel over the interactable InteractionPicker
## would pick for the local body now, "[E] Recoger Coco". This peer computes it with the same pure
## picker the host runs, so a client shows it without waiting; the host still decides. The verb,
## and the label where no content name applies, come from hud_text.tres under the interactable's
## prompt id; the content name comes from its owner (`Interactable.prompt_target`), and a thing
## that hides what it holds names only itself. Each frame it is placed from its target's canvas
## position mapped into the HUD: centred over it at whole pixels, its bottom edge 12 px above (or,
## over a player: 3 px above its name tag's label as placed on its head anchor, and above its hidden
## mark; art-pass "Head anchor", design.md P5, P11), at most 240 px wide (and what a long hold's seconds
## take, la-primera-pagina), inside x 4-636, y 22-302 and off every HUD panel; a first line too wide
## puts its target on a second line, and a line still too wide ends in "…". Drawn in the HUD layer, the
## night tint and the Suave filter leave it alone. It hides while the player is down or gone, the crafting list or a sign note is open, the run is paused
## or a screen is shown.
## A fresh interact press (the local body's intent, which is what the host's hold sees) locks the
## target as InteractionHold does (`PressTimer`): until release the prompt stays on it even when
## another comes nearer, and a 10 px ring left of the key fills over its hold time; the lock goes
## when the target is freed or disabled or, before the hold is done, out of reach and the slack,
## and nothing is shown again until release. Instant interactions show no ring. Ticked on physics
## frames, so in solo and on the host it runs on the same frames as the host's hold.
## A build site's prompt adds its state as this peer has it (inventory-hud "Build site prompt"):
## a line per missing input or tag, "Falta: Madera de la costa x4" first, or, once every input is
## in, the shared progress as a bar with its percentage. A staged site (island-pressure) adds its stage
## line first, names what that stage needs and bars that stage's own progress, and a build that costs
## energy says "Sin fuerzas: come o descansa." while the local player has none. A raft's launch prompt adds
## the launch warning while a patrol would see the launch, and (a-bordo) a raft's or a ready
## carrier's launch prompt names the companions it would leave ("Papo se queda"). A raft's launch prompt adds its state
## (inventory-hud "The raft's prompt shows its state", island-stop): "Balsa 48/100", its fittings,
## and a warning line below half its maximum; a raft job's prompt is a build site's.
## The verb is the one the tool in the local player's hand gives on that target (tool-verbs,
## inventory-hud "The prompt names the tool's verb"): "[E] Cavar la arena removida" with the
## shovel-oar selected, "[E] Escarbar la arena removida" with nothing that digs; the ring fills over
## the hold that tool leaves. `Interactable.prompt_id_for` and `hold_time_for` answer both.

## The local player's press landed on a workbench: the HUD opens the crafting list there.
signal bench_pressed(bench: Workbench)
## The local player's press landed on a raft's work point: the HUD opens the raft's list there.
signal raft_pressed(raft: Raft)
## el-cajon: the local player's press landed on a raft's locker: the HUD opens the cajón panel there.
signal cajon_pressed(locker: RaftLocker)
## The local player's press landed on a flavour sign: the HUD opens the sign note on this peer only.
signal sign_pressed(sign_node: IslandSign)
## la-balsa-en-la-sala: the local player's press landed on a set piece's site: the HUD opens the
## set-piece panel there, on this peer only.
signal set_piece_pressed(site: SetPieceSite)
## dicho-a-tiempo: the local player tapped a thing whose work asks for the button held: the HUD says so.
signal tapped_a_hold
## la-pantalla-responde: a timed hold was seen through on this screen. For a sound.
signal hold_finished
## aqui-no: a press with nothing in reach to take it: the HUD says why the thing in hand is not set up here.
signal pressed_on_nothing

## la-otra-salida: the raft's sail, the crossing it is for and the weather that one needs.
const SAIL_FITTING: StringName = &"raft_vela"
const SAIL_ROUTE: StringName = &"tarp_sail"
const STREAM_ROUTE: StringName = &"gulf_stream"
const BREEZE: StringName = &"brisa"
## aqui-no: seconds a prompt has to be gone for a press to be about nothing it offered.
const OFFER_GONE_S: float = 1.0
const INTERACT_ACTION: StringName = &"interact"
## a-la-primera: the words of the raft's work point while the raft is whole.
const RAFT_WHOLE_WORK: StringName = Raft.WHOLE_WORK
const KEY_FORMAT: String = "[%s]"
## dicho-a-tiempo: a press on held work let go before this is a tap; a longer one knew what it did.
const TAP_S: float = 0.5
## aguanta-abajo: two taps on the same thing within this many seconds ask why nothing happens.
const AGAIN_S: float = 4.0
## la-primera-pagina: a hold this long says its seconds before it begins ("Armar Fogatica (12 s)").
const SAYS_TIME_S: float = 4.0
## lo-que-cuesta: a press that takes this much energy or more says so; a cast's 4 floats up when it is paid.
const SAYS_ENERGY: float = 5.0
## bota-algo: the words of a thing the press passes over for want of room, by what the bag says of it.
const PASSED_KEYS: Dictionary[StringName, StringName] = {BagRoom.NO_SLOT_KEY: &"passed_no_slot", BagRoom.TOO_HEAVY_KEY: &"passed_too_heavy"}
## el-cocodrilo: the prompt verb of getting loose from a creature's hold.
const GRIP_VERB: StringName = &"break_free"
## comodidad: the same, for a player who holds the key instead.
const HOLD_FREE_VERB: StringName = &"break_free_held"
## sin-apretar: the same, for a player whose one press does it; and the verb of the press that lets go of
## what one press holds.
const PRESS_FREE_VERB: StringName = &"break_free_once"
const LET_GO_VERB: StringName = &"let_go"
const LINE_HEIGHT: float = 10.0
## Each line's text starts 1 px down its 10 px row, inside the thin window's 1 px frame (hud-window-kit
## design D8).
const TEXT_TOP: float = 1.0
const MAX_WIDTH: float = 240.0
## lo-justo: the room at each end of its rows, and what a row then has.
const PAD_PX: float = 3.0
const TEXT_PX: float = MAX_WIDTH - 2.0 * PAD_PX
const RISE_PX: float = 12.0
## como-lo-traes: over a raft or its site, the prompt's bottom lies this far into the first rows of its picture,
## which are empty: clear of the stakes and of what has been put in.
const RAFT_TOP_PX: float = 4.0
## While the local player works on the target, the prompt's top edge sits this far under it.
const WORK_DROP_PX: float = 14.0
## Over a player the prompt's bottom sits this far above the top of the player's name tag label
## (shown or not) and of its hidden mark.
const PLAYER_GAP_PX: float = 3.0
## letra-clara: a player's drawn body, for the prompt to keep clear of: this far either side of its
## position (the figure is about 14 px wide), and down to this far below it (the feet line).
const BODY_HALF_WIDTH_PX: float = 7.0
const FEET_BELOW_PX: float = 4.0
## The target mark's tip sits this far over the target (over a 16 px item's top), and bobs 1 px every MARK_BOB_S.
const MARK_RISE_PX: float = 10.0
const MARK_BOB_S: float = 0.4
const NO_MARK: Vector2 = Vector2(-1.0, -1.0)
## Every prompt, so a speech bubble over a player can sit above it (design.md P11).
const GROUP: StringName = &"interact_prompts"
## Where the prompt may sit: off the screen edges, below the top band's panels' row and above the
## inventory band.
const BOUNDS: Rect2 = Rect2(4.0, 22.0, 632.0, 280.0)
## Space left between the prompt and a HUD panel it is moved off.
const PANEL_GAP: float = 2.0
## The ring sits left of the first line with a 2 px gap.
const RING_SPACE: float = HudRing.SIZE.x + 2.0
## How far a locked press may stray before it is dropped, as the host's hold.
const LOCK_REACH_PX: float = PlayerBody.HOLD_REACH_PX
## The progress bar sits left of its percentage: 48 px, then a 4 px gap.
const BAR_SPACE: float = 52.0
const BAR_GAP: float = 4.0
const NO_BAR: float = -1.0
const NO_BLOCKER: int = -1
## primero-el-remiendo: a space a line is never broken at (U+00A0); it is drawn as any other.
const KEPT_SPACE: String = "\u00a0"
## a-bordo: the pixels a launch prompt's stay line may take.
const STAY_LINE_PX: float = TEXT_PX - 2.0
## cabos-sueltos: a raft's fittings take at most this many lines of a prompt or the raft's list.
const FITTING_LINES: int = 2
## la-jaba-dice-que-no: the rows a launch's prompt has room for over a player's hat with a phone's large letters.
const PHONE_ROWS: int = 7
## las-letras-en-su-sitio: while the player walks, another thing must have been the picker's choice this long before
## the prompt goes to it, or walking between two things it went back and forth. Six pictures of a film, twelve steps.
const STEADY_S: float = 0.2
## las-letras-en-su-sitio: how far under the drawn hull the prompt of every job aboard stands.
const DECK_GAP_PX: float = 4.0
## las-letras-en-su-sitio: how far west of the stern line it ends while that one is out: the float darts to both sides
## of it, and the rings of a fish that leaves the water there are 30 px wide.
const LINE_ROOM_PX: float = 16.0
## las-letras-en-su-sitio: how far under the feet of whoever works a prompt goes that would lie on them.
const FEET_GAP_PX: float = 2.0
## que-se-vea-el-pescao: how much of the picture of a fire's sticks or pot, from its top, is what cooks: an icon hung on the
## bar, the whole pot. Under it are the legs of the sticks, where the mark of what lies there hides nothing.
const COOKS_PX: float = 16.0

## The local player, or null.
var body: PlayerBody = null
## The run's session (the language), or null.
var session: CoopSession = null
var text: HudText = HudText.load_default()
var device: InputLabels.Device = InputLabels.Device.KEYBOARD
## Hidden while a screen is shown over the run.
var screen_shown: bool = false
## Whether the HUD takes input now (no pause menu, summary or host-lost screen); RunHud answers.
var input_open: Callable = func() -> bool: return true
## Whether the crafting list or a sign note holds the input; RunHud answers.
var list_open: Callable = func() -> bool: return false
## con-algo-en-la-mano: the island the goal row reads its goal with, so the raft's work says where she sails from
## exactly while the row says to set off; RunHud answers.
var layout: Callable = func() -> IslandLayoutData: return null
## Maps a point of the world's canvas (the world view's own pixels, camera applied) into the HUD.
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## The HUD rects the prompt keeps clear of; RunHud answers.
var avoid: Callable = func() -> Array[Rect2]: return []
## ultima-vuelta: what a line said over somebody's head keeps clear of: those rects, and what is open over the
## run (RunHud.words_avoid_rects). Without a HUD, the same rects.
var words_avoid: Callable = func() -> Array[Rect2]: return avoid.call()
## con-ojos-frescos: the other signs of this HUD over the world (PartyMarks' plates, and the calls' windows), which a
## name under them gives way to, like to this prompt; RunHud sets it.
var plates: Callable = func() -> Array[Rect2]: return []
## The hidden marks, which a prompt over a player sits above; RunHud sets it.
var marks: BodyMarks = null
## The interactable the prompt is over, or null.
var target: Interactable = null
var _labels: Array[Label] = []
var _press: PressTimer = PressTimer.new()
var _was_held: bool = false
# dicho-a-tiempo: how long the press on `target` has lasted.
var _held_s: float = 0.0
# They have held a press on something already: a tap of theirs (laying wood down) is no question.
var _knows_hold: bool = false
# a-la-primera: and one on work that shows no ring (a paddle, a rope): having filled rings says nothing of it.
var _knows_ringless: bool = false
# aguanta-abajo: what was tapped last and the seconds since: the same tapped again is a question after all, however
# many rings they have filled (a person to talk to looks like one press).
var _tapped: Interactable = null
var _tapped_ago_s: float = 0.0
# aqui-no: the seconds since the prompt last offered something.
var _offered_ago_s: float = 0.0
# sin-apretar: seconds since the press locked its target, and whether the player has stood still since.
var _pressed_s: float = 0.0
var _stood: bool = false
var _bar_value: float = NO_BAR
var _working: bool = false
# con-su-dibujo: the lines that say how things are, in the quiet gray, so what to do and to mind stand out.
var _facts: PackedStringArray = []
# la-primera-pagina: what the seconds of a long hold add to every row's room.
var _seconds_px: float = 0.0
var _mark_at: Vector2 = NO_MARK
var _mark_s: float = 0.0
# la-pantalla-responde: what the prompt is shown over, and how its drawing follows its place.
var _shown_on: Node2D = null
var _motion: PromptMotion = PromptMotion.new()
# las-letras-en-su-sitio: whether the prompt aboard has made way for whoever swims astern.
var _off_a_swimmer: bool = false
# nada-te-tapa: the player whose prompt stands under them now, for over them it would lie on somebody.
var _under_player: PlayerBody = null
# las-letras-en-su-sitio: what the picker chose on the last step with the button up, which a walker's prompt may not
# name yet, and for how long that same thing has been its choice.
var _nearest: Interactable = null
var _nearest_s: float = 0.0

@onready var panel: PanelContainer = $Panel
@onready var ring: HudRing = $Ring
## The build progress bar; its fill is a child sized to the progress.
@onready var bar: ColorRect = $Bar
@onready var _bar_fill: ColorRect = $Bar/Fill


## "[E] Recoger Coco": the key, then the verb and the target `by` sees for `on`'s prompt id (the
## owner's content name, else the id's label), each left out when empty; the key alone without
## a prompt id.
static func head_text(on: Interactable, by: Node, key: String, words: HudText, locale: String) -> String:
	var parts := head_parts(on, by, key, words, locale)
	return parts[0] if parts[1].is_empty() else "%s %s" % [parts[0], parts[1]]


## The two halves of `head_text`: the key with the verb ("[E] Recoger"), and the target ("Coco",
## or "" for none).
static func head_parts(on: Interactable, by: Node, key: String, words: HudText, locale: String) -> PackedStringArray:
	var lead: String = KEY_FORMAT % key
	var id: StringName = on.prompt_id_for(by)
	if id.is_empty():
		return PackedStringArray([lead, ""])
	# a-la-primera: with nothing to mend, work at the raft is putting something on it.
	var raft := on.get_parent() as Raft
	if raft != null and on == raft.work_point and raft.integrity >= raft.max_integrity:
		id = RAFT_WHOLE_WORK
	var verb: String = words.prompt_verb(id, locale)
	if not verb.is_empty():
		lead = "%s %s" % [lead, verb]
	var named: String = "" if on.hides_contents else on.prompt_target(by, locale)
	# pa-remendar: "[E] Recoger el cancionero". A person's or an animal's name keeps its capital.
	if on.get_parent() is WorldItem:
		named = Habla.inside(named)
	if named.is_empty():
		# inventory-hud "Vessel words in crossing prompts" (menu-clarity design D8): the route's
		# own vessel first ("tie_down.car"), else the plain words (the raft's).
		var vessel: String = vessel_key(on)
		if not vessel.is_empty():
			named = words.prompt_label(StringName("%s.%s" % [id, vessel]), locale)
	if named.is_empty():
		named = words.prompt_label(id, locale)
	return PackedStringArray([lead, named])


## The vessel of the crossing `on` belongs to, as a lowercase key ("raft", "car", "board"), or ""
## for anything that is not a crossing's rescue point.
static func vessel_key(on: Interactable) -> String:
	var point := on as RescuePoint
	if point == null or not is_instance_valid(point.crossing) or point.crossing.route == null:
		return ""
	return String(DataEnums.Vessel.keys()[point.crossing.route.vessel]).to_lower()


## Where a prompt of `box` size goes for a target at `anchor` (HUD pixels): centred over it with its
## bottom edge `rise` above, clamped into BOUNDS, then moved below (or, with no room below, above)
## each of `blockers` it would cover.
static func place(anchor: Vector2, box: Vector2, rise: float, blockers: Array[Rect2]) -> Rect2:
	var rect := _clamped(Rect2(Vector2(roundf(anchor.x - box.x / 2.0), roundf(anchor.y - rise - box.y)), box))
	for i: int in blockers.size():
		var hit: int = _first_overlap(rect, blockers)
		if hit == NO_BLOCKER:
			break
		rect = _clamped(_off(rect, blockers[hit]))
	return rect


## What `site` still needs as this peer has it, one line per missing input or tag in the recipe's
## order ("Madera de la costa x4", "Yesca x1"), the first headed "Falta:"; none once all is in. A
## staged site names what the stage being worked still needs (island-pressure). primero-el-remiendo: a line
## `player` already has some of says how many ("Cámara x2 (traes 1)"): a press puts them in.
static func site_lines(site: BuildSite, words: HudText, locale: String, player: PlayerBody = null) -> PackedStringArray:
	var shown: PackedStringArray = []
	var count_format: String = words.line(&"count", locale)
	var items := site.stage_missing_items()
	for id: StringName in items:
		shown.append(_with_carried(count_format % [HudText.item_name(id, locale), items[id]], player.inventory.count_id(id) if player != null else 0, words, locale))
	var tags := site.missing_tags()
	for tag: int in tags:
		shown.append(_with_carried(count_format % [words.tag_name(tag as DataEnums.ItemTag, locale), tags[tag]], player.inventory.count_tag(tag as DataEnums.ItemTag) if player != null else 0, words, locale))
	if not shown.is_empty():
		shown[0] = "%s %s" % [words.line(&"missing", locale), shown[0]]
	return shown


# "(traes 12)" stays in one piece: a line too wide for the prompt breaks before it (`rows_of`).
static func _with_carried(line: String, have: int, words: HudText, locale: String) -> String:
	if have <= 0:
		return line
	var said: String = words.line(&"missing_have", locale) % [line, have]
	var at: int = said.rfind("(")
	return said.left(at) + said.substr(at).replace(" ", KEPT_SPACE)


## A staged site's stage line as this peer has it: "Etapa 2/4: Armar el piso"; "" without stages.
static func stage_line(site: BuildSite, words: HudText, locale: String) -> String:
	if site.stage_count() == 0:
		return ""
	var index: int = site.stage_index()
	return words.line(&"stage", locale) % [index + 1, site.stage_count(), site.recipe.stages[index].get_display_name(locale)]


## The lines a build site's prompt adds for `player` (the local one), top first: the stage line of a
## staged site, "Sin fuerzas: come o descansa." while the build costs energy the player has none of, then
## what is missing or, once all of it is in, what the rest of the stage takes from them ("Esta etapa: Energía
## -30, Sed -8", lo-que-cuesta) and the progress line (the stage's own on a staged site).
## `bar` gets the progress the bar shows, or stays below 0 with no bar.
static func build_lines(site: BuildSite, player: PlayerBody, words: HudText, locale: String, bar: Array[float]) -> PackedStringArray:
	var shown: PackedStringArray = []
	var stage: String = stage_line(site, words, locale)
	if not stage.is_empty():
		shown.append(stage)
	if site.needs_strength(player):
		shown.append(words.line(&"no_strength", locale))
	var needs := site_lines(site, words, locale, player)
	if needs.is_empty():
		var value: float = site.stage_progress()
		bar[0] = value
		var price: String = stage_price(site, player, words, locale)
		if not price.is_empty():
			needs.append(price)
		needs.append(words.line(&"percent", locale) % roundi(value * 100.0))
	shown.append_array(needs)
	return shown


## lo-que-cuesta: what the work left in the stage of `site` takes from `player` at their own pace: "Esta etapa:
## Energía -30, Sed -8"; "" for work with no cost.
static func stage_price(site: BuildSite, player: PlayerBody, words: HudText, locale: String) -> String:
	if player == null or player.crafter == null or site.stage_count() == 0:
		return ""
	var takes: Vector2 = player.crafter.price_of(site.recipe, site.stage_end(site.stage_index()) - site.progress())
	var said := PackedStringArray()
	if takes.x >= 1.0:
		said.append(EffectLine.change(DataEnums.Meter.ENERGY, -takes.x, words, locale))
	if takes.y >= 1.0:
		said.append(EffectLine.change(DataEnums.Meter.THIRST, -takes.y, words, locale))
	return words.line(&"stage_price", locale) % ", ".join(said) if not said.is_empty() else ""


## The launch warning (inventory-hud "Launch warning") while a launch of `raft`'s route from where
## `player` stands would be seen: by day the two day lines, in a searchlight phase the night line;
## none when no boat would see it or the route is not seen at launch. It never refuses the launch.
static func launch_lines(raft: Raft, player: PlayerBody, run_session: CoopSession, words: HudText, locale: String) -> PackedStringArray:
	return route_launch_lines(GameState.content.get_entry(&"routes", raft.recipe_id) as RouteData, player, run_session, words, locale)


## la-otra-salida (ui-shell "The sail and the breeze"): with the sail fitted, on an island that has the crossing
## under sail, whether the breeze that makes it shorter still is blowing. The sail pulls without it too. Not a word
## where `player` could ride the Gulf Stream: that crossing is the shorter one, and a breeze takes its place.
static func sail_lines(raft: Raft, run_session: CoopSession, words: HudText, locale: String, player: PlayerBody = null) -> PackedStringArray:
	var shown: PackedStringArray = []
	if raft == null or run_session == null or run_session.climate == null or not raft.fittings.has(SAIL_FITTING):
		return shown
	var routes := run_session.get_node_or_null(^"Routes") as IslandRoutes
	if routes != null and routes.offers(SAIL_ROUTE) and not routes.variant_holds(STREAM_ROUTE, player):
		shown.append(words.line(&"sail_breeze" if run_session.climate.weather_id == BREEZE else &"sail_calm", locale))
	return shown


## la-caleta: the same warning for any `route` seen at launch, boarded where `player` stands: a carrier
## ready to ride (Ramón's boat in the cove, the fishing boat, the wreck's launch) as well as the raft.
static func route_launch_lines(route: RouteData, player: PlayerBody, run_session: CoopSession, words: HudText, locale: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	if route == null or not route.seen_at_launch or player == null or run_session == null:
		return shown
	var boat: Creature = LaunchSight.seen_in(run_session, player.global_position)
	if boat == null:
		return shown
	if boat.data.patrol.searchlight_phases.has(run_session.climate.phase):
		shown.append(words.line(&"launch_night", locale))
	else:
		shown.append(words.line(&"launch_day", locale))
		shown.append(words.line(&"launch_day_hint", locale))
	return shown


## el-bote-amarrado (escape-routes "The family's boat's crossing"): the refusal line that nothing
## leaves until the hurricane passes, which a carrier's launch prompt adds while the session's hurricane is
## warned or blowing (the launch is refused then, as the raft's is); none on any other island or once it has passed.
static func sea_closed_lines(run_session: CoopSession, words: HudText, locale: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	var hurricane := HurricaneKeeper.of(run_session)
	if hurricane != null and hurricane.sea_closed():
		shown.append(words.refusal(RouteRefusal.SEA_CLOSED, locale))
	return shown


## aviso-a-tiempo (inventory-hud "The launch's strength warning"): the line any launch prompt adds while
## `player` has less energy than the crossing tuning's `launch_tired_below`: at sea a fall costs energy and
## a swimmer with none is lost. It never refuses the launch.
static func tired_lines(player: PlayerBody, words: HudText, locale: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	if player != null and player.meters != null and player.meters.energy < CrossingTuning.standard().launch_tired_below:
		shown.append(words.line(&"launch_tired", locale))
	shown.append_array(hungry_lines(player, words, locale))
	return shown


## a-bordo-no (inventory-hud "The launch's strength warning"): the line a launch prompt adds while `player` has
## Sed or Hambre under what a body needs to mend and carries something good for it: nothing is eaten or drunk
## aboard. Rotten food is no such thing, and a plant nobody has named yet is not told apart by it.
static func hungry_lines(player: PlayerBody, words: HudText, locale: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	if player == null or player.meters == null or player.inventory == null:
		return shown
	var meters: SurvivalMeters = player.meters
	var dry: bool = meters.thirst < meters.tuning.mend_thirst_at
	var empty: bool = meters.hunger < meters.tuning.mend_hunger_at
	for slot: InventorySlot in player.inventory.slots:
		if slot.is_empty():
			continue
		var item: ItemData = player.inventory.item_for(slot.item_id)
		if Spoilage.state(item, slot) == Spoilage.State.PODRIDO or PlantLooks.hides(item, player):
			continue
		if (dry and _feeds(item, DataEnums.Meter.THIRST, player)) or (empty and _feeds(item, DataEnums.Meter.HUNGER, player)):
			shown.append(words.line(&"launch_eat", locale))
			break
	return shown


# Whether `player` can use `item` on themself now and ends with more of `meter` for it, all that it takes back
# later counted (seawater, the rum).
static func _feeds(item: ItemData, meter: DataEnums.Meter, player: PlayerBody) -> bool:
	if item == null:
		return false
	for use: ItemUseData in item.uses:
		if use.can_target_others or not ConditionCheck.all_hold(use.conditions, player):
			continue
		var gives: float = 0.0
		for effect: EffectData in use.effects:
			if effect != null and effect.kind == EffectData.Kind.METER_ADD and effect.meter == meter:
				gives += effect.amount
		if gives > 0.0:
			return true
	return false


## no-te-cabe (crafting-inventory "A full bag says so"): the row over a thing that would go in `player`'s
## bag when it has no room for it, before they press; none for a thing the prompt does not name.
static func bag_lines(on: Interactable, player: PlayerBody, words: HudText, locale: String, set_down_key: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	if on == null or on.hides_contents:
		return shown
	var key: StringName = BagRoom.row_key(on, player)
	if not key.is_empty():
		# suelta-algo: the row names the key that makes room.
		var line: String = words.line(key, locale)
		shown.append(line % set_down_key if line.contains("%s") else line)
	return shown


## bota-algo (crafting-inventory "A full bag says so"): at sea, the row under another job's prompt for `on`, which
## goes by and would have had the press with room in the bag: "Coco: no te cabe. Suelta algo con [G]."
static func passed_lines(on: Interactable, player: PlayerBody, words: HudText, locale: String, set_down_key: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	if on == null:
		return shown
	var key: StringName = PASSED_KEYS.get(BagRoom.row_key(on, player), &"")
	if not key.is_empty():
		shown.append(words.line(key, locale) % [on.prompt_target(player, locale), set_down_key])
	return shown


## lo-que-espera (crafting-inventory "What a food or water structure waits for"): the row of a trap, a
## drying line, a rain catcher or a still that has nothing to give yet: what it waits for.
static func waiting_lines(on: Interactable, player: PlayerBody, words: HudText, locale: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	var owner_node: Node = on.get_parent() if on != null else null
	if owner_node == null or not owner_node.has_method(&"wait_key"):
		return shown
	var key: StringName = owner_node.call(&"wait_key", player)
	if not key.is_empty():
		shown.append(words.line(key, locale))
	return shown


## lo-que-dice-la-tarjeta (crafting-inventory "What opens a can"): the row over the pot or a companion for
## food in `player`'s hand that they carry nothing to open: "Te falta con qué abrir la lata."
static func tool_lines(on: Interactable, player: PlayerBody, words: HudText, locale: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	var owner_node: Node = on.get_parent() if on != null else null
	if owner_node == null or not owner_node.has_method(&"missing_tool"):
		return shown
	var tool: DataEnums.Capability = owner_node.call(&"missing_tool", player)
	if tool != DataEnums.Capability.NONE:
		shown.append(words.refusal(InventoryStrip.CONDITION_KEY, locale) % words.tool_phrase(tool, locale))
	return shown


## la-jefa-avisa: the line a raft's launch prompt adds while el tigre hunts within earshot of the
## raft, so a launch now would carry her pass at sea (TigerHunt.rammer). It never refuses the launch.
static func tiger_lines(raft: Raft, run_session: CoopSession, words: HudText, locale: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	if raft == null or run_session == null or raft.max_integrity <= 0.0:
		return shown
	if TigerHunt.rammer(run_session, raft.global_position) != null:
		shown.append(words.line(&"tiger_near", locale))
	return shown


## con-algo-en-la-mano (inventory-hud "The raft's work says where she sails from"): the line the prompt of `raft`'s
## work, or of a job laid there, adds while the goal on the island `island` is to set off and her launch waits for
## nothing of `player`'s.
## The launch answers only round her own cell, one end of a raft six tiles long, so the line says which way that is.
static func board_lines(raft: Raft, player: PlayerBody, run_session: CoopSession, island: IslandLayoutData, words: HudText, locale: String) -> PackedStringArray:
	if player == null or run_session == null or raft.launch_waits(player):
		return PackedStringArray()
	var goal := Objective.from(run_session, run_session.peer_of(player), island, words, locale)
	if goal.step != Objective.Step.LAUNCH:
		return PackedStringArray()
	var way: Vector2i = CreatureNav.cell_of(raft.global_position) - CreatureNav.cell_of(player.global_position)
	# Already there, with the button still down on a job begun a step back: it is the launch's once let go.
	if way == Vector2i.ZERO:
		return PackedStringArray()
	return PackedStringArray([words.line(&"raft_board", locale) % words.line(VariantWatch.heading_key(way), locale)])


## pa-remendar (inventory-hud "The launch says where the mending is"): the line the launch prompt of `raft` adds while
## the goal on the island `island` is to mend her. The launch answers round her own cell and the mending all over the
## rest of her, so whoever came to mend and stopped there set off on a raft that falls apart. While another job
## (a fitting begun: primero-lo-empezado) lies on her, her work asks for that one's things: the line names it.
static func mend_lines(raft: Raft, player: PlayerBody, run_session: CoopSession, island: IslandLayoutData, words: HudText, locale: String) -> PackedStringArray:
	if player == null or run_session == null or raft.work_point == null:
		return PackedStringArray()
	if Objective.from(run_session, run_session.peer_of(player), island, words, locale).step != Objective.Step.MEND:
		return PackedStringArray()
	if raft.job != null and raft.job.recipe != null and raft.job.recipe.output_kind != RecipeData.OutputKind.VESSEL_REPAIR:
		return PackedStringArray([words.line(&"raft_mend_after", locale) % raft.job.recipe.get_display_name(locale)])
	var way: Vector2i = CreatureNav.cell_of(raft.work_point.global_position) - CreatureNav.cell_of(player.global_position)
	if way == Vector2i.ZERO:
		return PackedStringArray()
	return PackedStringArray([words.line(&"raft_mend", locale) % words.line(VariantWatch.heading_key(way), locale)])


## a-bordo: the line a launch prompt adds while a launch of `route` from `anchor` by `player` would
## leave a companion who joined the party on the island ("Papo se queda"): the ones standing beyond
## the boarding radius or with no room after the players who would ride (RouteLauncher.riders). Two
## are named ("Papo y Dayana se quedan"); more, or two whose line would not fit STAY_LINE_PX, are
## counted ("Se quedan 3 en tierra"). uno-se-apura: the friends who play and would stay are named before
## them, wherever they are on the island. None when everyone boards. The keeper is found by its group.
## It never refuses the launch.
static func companion_lines(route: RouteData, anchor: Vector2, player: PlayerBody, run_session: CoopSession, words: HudText, locale: String) -> PackedStringArray:
	var shown: PackedStringArray = []
	if route == null or player == null or run_session == null or not player.is_inside_tree():
		return shown
	var candidates: Array[PlayerBody] = []
	for peer: int in run_session.peer_ids():
		var other := run_session.body(peer)
		if other != null and not other.left_island:
			candidates.append(other)
	var riders: Array[PlayerBody] = RouteLauncher.riders(route, player, candidates, anchor)
	var names := PackedStringArray()
	# uno-se-apura: the friends who would stay come first.
	if not riders.is_empty():
		for friend: PlayerBody in RouteStay.friends(run_session, candidates, riders):
			names.append(run_session.player_name(run_session.peer_of(friend)))
	var keeper: Node = null
	for node: Node in player.get_tree().get_nodes_in_group(&"companion_keepers"):
		if node.multiplayer == run_session.multiplayer and not node.is_queued_for_deletion() and node.has_method(&"staying_names"):
			keeper = node
			break
	if keeper != null:
		names.append_array(keeper.call(&"staying_names", route, anchor, maxi(riders.size(), 1), locale))
	var stays: String = stay_line(names, words, locale)
	if not stays.is_empty():
		shown.append(stays)
	return shown


## a-bordo: "Papo se queda", "Papo y Dayana se quedan" or, for more or a line too long, "Se quedan 3
## en tierra"; "" for nobody.
static func stay_line(names: PackedStringArray, words: HudText, locale: String) -> String:
	if names.is_empty():
		return ""
	if names.size() == 1:
		var one: String = words.line(&"companion_stays", locale) % names[0]
		if Letra.width_px(one) <= STAY_LINE_PX:
			return one
	elif names.size() == 2:
		var two: String = words.line(&"companions_stay", locale) % [names[0], names[1]]
		if Letra.width_px(two) <= STAY_LINE_PX:
			return two
	return words.line(&"companions_stay_count", locale) % names.size()


## rutas-claras (escape-routes "A tended carrier says what it lacks"): the line a tended carrier's
## prompt adds while she is being fed or mended: what the step under way takes and how far it is in,
## "Pescado crudo: 1/3" for a player carrying some, "Te falta pescado crudo: 1/3" for one carrying
## none (two rows when one is too wide). None at any other stage, or once she is spurned.
static func care_lines(sighting: RouteSighting, player: PlayerBody, words: HudText, locale: String) -> PackedStringArray:
	var none := PackedStringArray()
	if sighting == null or sighting.route == null or sighting.spurned or sighting.stage() != RouteSighting.Stage.FEED:
		return none
	var progress: Vector2i = sighting.route.care_step_progress(sighting.fed)
	var names := PackedStringArray()
	for id: StringName in sighting.route.care_items_at(sighting.fed):
		var item_name: String = HudText.item_name(id, locale)
		if not item_name.is_empty():
			names.append(item_name.to_lower())
	if names.is_empty() or progress.y <= 0:
		return none
	var carries: bool = player != null and sighting.can_care(player)
	var form: String = words.line(&"care_need" if carries else &"care_need_none", locale)
	if form.is_empty():
		return none
	var wanted: String = words.line(&"care_or", locale).join(names)
	var shown: String = form % [wanted, progress.x, progress.y]
	return Letra.wrap(shown.substr(0, 1).to_upper() + shown.substr(1), STAY_LINE_PX).slice(0, 2)


## The raft's state as this peer has it: "Balsa 90/120" (its integrity and its maximum).
static func raft_state_line(raft: Raft, words: HudText, locale: String) -> String:
	return words.line(&"raft_state", locale) % [ceili(raft.integrity), roundi(raft.max_integrity)]


## The raft's fittings' Spanish names on a line of their own, "Clavazón · Toldo" (all three fit the
## line), or "" with none.
static func raft_fittings_line(raft: Raft, words: HudText, locale: String) -> String:
	return words.line(&"raft_fitting_sep", locale).join(_fitting_names(raft, locale))


## cabos-sueltos "A long fittings line wraps": the raft's fittings as whole names on at most
## FITTING_LINES lines of `width` pixels, in the order they were fitted; the names that do not
## fit become a count at the end of the last line ("Farol · Fogón de lata · +4"). None: no line.
static func raft_fittings_lines(raft: Raft, words: HudText, locale: String, width: float = TEXT_PX) -> PackedStringArray:
	var names := _fitting_names(raft, locale)
	var sep: String = words.line(&"raft_fitting_sep", locale)
	var lines: Array[PackedStringArray] = []
	var at: int = 0
	while at < names.size() and lines.size() < FITTING_LINES:
		var line := PackedStringArray([names[at]])
		at += 1
		while at < names.size() and Letra.width_px(sep.join(line) + sep + names[at]) <= width:
			line.append(names[at])
			at += 1
		lines.append(line)
	var left: int = names.size() - at
	if left > 0:
		var last: PackedStringArray = lines[lines.size() - 1]
		var more: String = words.line(&"raft_fitting_more", locale)
		while last.size() > 1 and Letra.width_px(sep.join(last) + sep + more % left) > width:
			last.remove_at(last.size() - 1)
			left += 1
		last.append(more % left)
		lines[lines.size() - 1] = last
	var shown := PackedStringArray()
	for line: PackedStringArray in lines:
		shown.append(sep.join(line))
	return shown


static func _fitting_names(raft: Raft, locale: String) -> PackedStringArray:
	var names: PackedStringArray = []
	for id: StringName in raft.fittings:
		var fitting := GameState.content.get_entry(&"recipes", id) as RecipeData
		if fitting != null:
			names.append(fitting.get_display_name(locale))
	return names


## con-su-dibujo: what the raft is, before anything that is to be minded: its state, then its fittings.
static func raft_facts(raft: Raft, words: HudText, locale: String) -> PackedStringArray:
	var facts := PackedStringArray([raft_state_line(raft, words, locale)])
	facts.append_array(raft_fittings_lines(raft, words, locale))
	return facts


## la-jaba-dice-que-no: `shown` with no more than `most` rows, as far as leaving out some of `spare`, the first ones
## first, can do it: what is no warning, or is read elsewhere too.
static func without_spare(shown: PackedStringArray, spare: PackedStringArray, most: int) -> PackedStringArray:
	var kept := shown.duplicate()
	for line: String in spare:
		var at: int = kept.rfind(line)
		if kept.size() > most and at > 0:
			kept.remove_at(at)
	return kept


## The lines a raft's launch prompt adds: its state, its fittings when it has any, then (la-travesia
## "Las amarras") the refusal line while it stands under the refusal line (the launch is refused), or
## the warning while it stands under the warning line (the launch still goes), or (tuning-pass-2) the
## whole-raft line while it would set out whole; last, the heavy find that goes with her. A raft with no
## recipe yet adds none.
static func raft_lines(raft: Raft, words: HudText, locale: String) -> PackedStringArray:
	if raft.max_integrity <= 0.0:
		return PackedStringArray()
	var shown := raft_facts(raft, words, locale)
	# el-ciclon: while the storm key's hurricane is warned or blowing the launch is refused.
	var hurricane := HurricaneKeeper.of(CoopSession.of(raft))
	if hurricane != null and hurricane.sea_closed():
		shown.append(words.refusal(RouteRefusal.SEA_CLOSED, locale))
	if IslandRoutes.too_loose(raft.integrity):
		shown.append(CrossingText.pick(CrossingText.standard().raft_refused, locale))
	elif IslandRoutes.loose(raft.integrity):
		shown.append(words.line(&"raft_warning", locale))
	elif CrossingTuning.standard().held_whole(raft.integrity, raft.max_integrity):
		# tuning-pass-2 "Las amarras aguantan": a raft that sets out whole is not lost to the wear.
		shown.append(words.line(&"raft_whole", locale))
	# pa-que-sirve: a launch ends the raft's unfinished job; its materials come back, its work does not.
	if raft.job != null and raft.job.progress() > 0.0 and not IslandRoutes.too_loose(raft.integrity):
		shown.append(words.line(&"raft_job_lost", locale))
	# lo-pesao-no-estorba: the heavy find that sails with her: one lies near enough, and only one goes.
	var heavy := HeavyLoads.of(CoopSession.of(raft))
	if heavy != null and not IslandRoutes.too_loose(raft.integrity):
		for find: HeavyLoad in heavy.cargo_for(raft):
			shown.append(words.line(&"raft_takes", locale) % find.display_name(locale))
	return shown


static func _clamped(rect: Rect2) -> Rect2:
	var x: float = clampf(rect.position.x, BOUNDS.position.x, BOUNDS.end.x - rect.size.x)
	var y: float = clampf(rect.position.y, BOUNDS.position.y, BOUNDS.end.y - rect.size.y)
	return Rect2(Vector2(x, y).round(), rect.size)


static func _first_overlap(rect: Rect2, blockers: Array[Rect2]) -> int:
	for i: int in blockers.size():
		if rect.intersects(blockers[i]):
			return i
	return NO_BLOCKER


static func _off(rect: Rect2, blocker: Rect2) -> Rect2:
	var below := Rect2(Vector2(rect.position.x, blocker.end.y + PANEL_GAP), rect.size)
	if below.end.y <= BOUNDS.end.y:
		return below
	return Rect2(Vector2(rect.position.x, blocker.position.y - PANEL_GAP - rect.size.y), rect.size)


func _ready() -> void:
	add_to_group(GROUP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Runs while the solo pause freezes the run, so the prompt hides under the pause menu.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	bar.color = HudStyle.TRACK
	_bar_fill.color = HudStyle.SUN


func _physics_process(delta: float) -> void:
	tick(delta)
	_motion.follow(self, _shown_on, _hud_place(_shown_on), func(rect: Rect2) -> bool: return _covered_body(rect) != null)


# Where `on` stands in the HUD now.
func _hud_place(on: Node2D) -> Vector2:
	return (to_hud.call(on.get_global_transform_with_canvas().origin) as Vector2).round() if is_instance_valid(on) else Vector2.ZERO


## Follows `player` from now on.
func bind(player: PlayerBody, run_session: CoopSession = null) -> void:
	body = player
	session = run_session
	target = null
	_press.reset()


func set_device(value: InputLabels.Device) -> void:
	device = value


## One frame: follows the interact press, picks or keeps the target and draws the prompt over
## it, or hides.
func tick(delta: float) -> void:
	var held: bool = is_instance_valid(body) and body.intent.interact_held
	var fresh: bool = held and not _was_held
	var let_go: bool = _was_held and not held
	# primero-lo-que-pasa: as on the host, a press that is down as they get up is spent: it opens no bench and reads no sign.
	_was_held = held or (is_instance_valid(body) and body.rest_state != 0)
	_tapped_ago_s += delta
	_offered_ago_s = 0.0 if visible else _offered_ago_s + delta
	if fresh:
		_held_s = 0.0
	elif held:
		_held_s += delta
	if is_instance_valid(body):
		body.hud_keeps_press = false
		body.hud_press_lasts = false
	if not _can_show():
		_hide()
		return
	# el-cocodrilo: held by a creature, the one thing the button does is get loose.
	if body.gripped:
		_show_grip()
		return
	if not held:
		if let_go and is_instance_valid(target):
			var ringless: bool = _ringless_work(target)
			if _held_s >= TAP_S:
				_knows_hold = true
				_tapped = null
				_knows_ringless = _knows_ringless or ringless
			elif not PlayerInput.one_press and (ringless or _wanted_holding(target)):
				var again: bool = is_instance_valid(_tapped) and _tapped == target and _tapped_ago_s <= AGAIN_S
				if again or not (_knows_ringless if ringless else _knows_hold):
					tapped_a_hold.emit()
				_tapped = target
				_tapped_ago_s = 0.0
		_press.reset()
		target = _steady(_pick(), delta)
	elif fresh:
		_lock_pressed()
		# What showed a moment ago is what the press was for: picked up by it, or a hutía that ran.
		if target == null and _offered_ago_s >= OFFER_GONE_S:
			pressed_on_nothing.emit()
	elif not _press.keeps(body, LOCK_REACH_PX, delta):
		target = null
	if target == null:
		# lo-que-espera: nothing to do here, but the thing beside them may say what it waits for.
		var mute: Interactable = _pick_mute() if not held else null
		if mute != null:
			_show_waiting(mute)
		else:
			_hide()
		return
	if held:
		if _press.advance(delta) and _press.duration_s > 0.0:
			RingFinish.leave(ring)
			hold_finished.emit()
			_knows_hold = true
		_pressed_s += delta
		if _is_used_up():
			_hide()
			return
		body.hud_keeps_press = _goes_on()
		body.hud_press_lasts = body.hud_keeps_press and not _press.running
	var shown := _lines_for(target)
	var set_down_key: String = InputLabels.label_for(InventoryStrip.GIVE_ACTION, device, text, _locale())
	shown.append_array(bag_lines(target, body, text, _locale(), set_down_key))
	shown.append_array(passed_lines(_passed_over(), body, text, _locale(), set_down_key))
	# la-candela-dice: a lit fire says what has to be in hand, and what is not done yet.
	shown.append_array(Candela.lines(target, body, text, _locale()))
	shown.append_array(waiting_lines(target, body, text, _locale()))
	shown.append_array(tool_lines(target, body, text, _locale()))
	var water := target as DrinkSpot
	if water != null and not water.effects.is_empty():
		shown.append(water.effect_text(body, text, _locale()))
	_bar_value = NO_BAR
	_facts = PackedStringArray()
	var site := target.get_parent() as BuildSite
	if site != null and site.recipe != null:
		var bar: Array[float] = [NO_BAR]
		# primero-el-remiendo: a job laid on a raft that will not take another trip does not hide that it will not.
		var laid := site as RaftJob
		if laid != null and is_instance_valid(laid.raft) and laid.raft.wont_sail():
			shown.append(CrossingText.pick(CrossingText.standard().raft_refused, _locale()))
		elif laid != null and is_instance_valid(laid.raft):
			shown.append_array(board_lines(laid.raft, body, session, layout.call(), text, _locale()))
		shown.append_array(build_lines(site, body, text, _locale(), bar))
		_bar_value = bar[0]
	# dicho-a-tiempo: a palm that has given its last coconut says so before anybody climbs it.
	var palm := target.get_parent() as Palm
	if palm != null and palm.coconuts <= 0:
		shown.append(text.line(&"palm_bare", _locale()))
	var raft := target.get_parent() as Raft
	if raft != null and target == raft.interactable:
		_facts = raft_facts(raft, text, _locale())
		shown.append_array(mend_lines(raft, body, session, layout.call(), text, _locale()))
		shown.append_array(raft_lines(raft, text, _locale()))
		shown.append_array(sail_lines(raft, session, text, _locale(), body))
		shown.append_array(launch_lines(raft, body, session, text, _locale()))
		shown.append_array(tired_lines(body, text, _locale()))
		shown.append_array(tiger_lines(raft, session, text, _locale()))
		shown.append_array(companion_lines(GameState.content.get_entry(&"routes", raft.recipe_id) as RouteData, raft.global_position, body, session, text, _locale()))
		if TouchNames.on and Letra.is_large():
			var spare: PackedStringArray = raft_fittings_lines(raft, text, _locale())
			spare.append(text.line(&"launch_day_hint", _locale()))
			spare.append_array(sail_lines(raft, session, text, _locale(), body))
			shown = without_spare(shown, spare, PHONE_ROWS)
	# primero-el-remiendo: a raft that will not take another trip offers its work wherever it is touched, and why.
	elif raft != null and target == raft.work_point and raft.wont_sail():
		_facts = raft_facts(raft, text, _locale())
		shown.append_array(raft_lines(raft, text, _locale()))
	elif raft != null and target == raft.work_point:
		shown.append_array(board_lines(raft, body, session, layout.call(), text, _locale()))
	# a-bordo: a carrier ready to ride (the wreck's launch, Vieja, the boat) warns of who stays too;
	# la-caleta: and, when the patrol would see its launch, of that, as the raft does.
	var sighting := target as RouteSighting
	if sighting != null and sighting.ready_to_ride() and sighting.route != null:
		# el-bote-amarrado: on the storm key a carrier waits out the hurricane as the raft does, and says so.
		shown.append_array(sea_closed_lines(session, text, _locale()))
		shown.append_array(route_launch_lines(sighting.route, body, session, text, _locale()))
		shown.append_array(tired_lines(body, text, _locale()))
		shown.append_array(companion_lines(sighting.route, sighting.global_position, body, session, text, _locale()))
		# a-remolque: whether the raft on the beach comes along.
		var tow_key: StringName = RaftTow.line_key(sighting.route, sighting.global_position, body, session)
		if not tow_key.is_empty():
			shown.append(text.line(tow_key, _locale()))
	# rutas-claras: a carrier being tended says what the step under way still takes.
	if sighting != null:
		shown.append_array(care_lines(sighting, body, text, _locale()))
	# While the local player's hands are on the work (a hold that fills, or a site being built) the
	# prompt steps out of the way: its first line, and the bar when there is one, under the target,
	# so the work and its animation are in plain sight (owner's playtest, 2026-12-11).
	# a-la-primera: what the hand does in the water in front of the player stays in sight over their head.
	# primero-lo-que-pasa: nor for a site that goes on by itself after a tap (a mend, a fire): it threw the prompt down and
	# back up around the player at one tap, and stands over them all the rest of the work.
	var held_work: bool = _has_ring(target) if site == null else _bar_value != NO_BAR and site.stage_count() > 0
	_working = held and target.prompt_player() == null and not target is HandWork and held_work
	if _working and shown.size() > 1:
		# a-la-primera: a staged build's bar is its stage's, not the whole build's, so its stage is named by it.
		var staged: bool = site != null and site.stage_count() > 0
		var kept := PackedStringArray([stage_line(site, text, _locale()) if staged and not _press_kept() else shown[0]])
		# lo-que-cuesta: work that goes slowly for want of strength says so all the while, in the name's place;
		# under the stage's, or under how to let go, where one press holds (sin-apretar).
		if site != null and site.needs_strength(body):
			if staged or _press_kept():
				kept.append(text.line(&"no_strength", _locale()))
			else:
				kept[0] = text.line(&"no_strength", _locale())
		if _bar_value != NO_BAR:
			kept.append(shown[shown.size() - 1])
		shown = kept
	_show(shown)


## The lines on show, top first; none while hidden.
func lines() -> PackedStringArray:
	var shown: PackedStringArray = []
	if not visible:
		return shown
	for label: Label in _labels:
		if label.visible:
			shown.append(label.text)
	return shown


## la-primera-pagina: whether a press now does something the prompt says: what it is over, or getting loose
## of a grip.
func offers_press() -> bool:
	return visible and (is_instance_valid(target) or (is_instance_valid(body) and body.gripped))


## The prompt's rect in HUD pixels.
func prompt_rect() -> Rect2:
	return get_global_rect()


## The player the prompt is shown over, or null.
func over_player() -> PlayerBody:
	if not visible or not is_instance_valid(target):
		return null
	return target.prompt_player()


## work-wobble: the interactable a timed hold of the local player runs on now, or null (no press, an
## instant press, a hold already done). Read by this peer's WorkFx; drawing only.
func held_target() -> Interactable:
	if not _was_held or not _press.running or _press.duration_s <= 0.0 or not is_instance_valid(_press.target):
		return null
	return _press.target


## The build progress the bar shows, 0 to 1, or below 0 with no bar on show.
func bar_progress() -> float:
	return _bar_value if visible and bar.visible else NO_BAR


# sin-apretar: whether what the press began goes on: a timed hold still filling, or work that lasts as long
# as the button is held. Walking off after standing at it ends it, but for a drag or a carry.
func _goes_on() -> bool:
	if body.intent.direction == Vector2.ZERO:
		_stood = true
	elif _stood and not target.walks_while_held():
		return false
	if _press.running:
		return _press.duration_s > 0.0
	return target.lasts_while_held(body, _pressed_s)


# las-letras-en-su-sitio: whether the hold that was seen through used its thing up (the trap is laid, the line is out):
# its words would name nothing. On a guest's screen it is so once the host has answered.
func _is_used_up() -> bool:
	if not _press.completed or _press.duration_s <= 0.0:
		return false
	return not target.enabled or (not target.usable_by(body) and not target.lasts_while_held(body, _pressed_s))


func _can_show() -> bool:
	if not is_instance_valid(body) or body.left_island or body.downed or body.captive or screen_shown:
		return false
	# la-ficha-en-alto: at the dominoes table any key gets the player up, so nothing else is offered on E.
	if body.rest_state != 0:
		return false
	return is_inside_tree() and input_open.call() and not list_open.call()


# A fresh press goes to what the prompt showed: the body moves before the HUD in a frame, so that is
# what the host's hold picked at the press. If the host already used it up (an instant pick-up),
# nothing is locked until release; with nothing shown, the press goes to the picker's choice now.
# las-letras-en-su-sitio: and where a walker's prompt still names the thing before, it names from now on the one the
# press goes to.
func _lock_pressed() -> void:
	target = _nearest
	var pressed_on: Interactable = null
	if is_instance_valid(target):
		pressed_on = target
	elif target == null:
		pressed_on = _pick()
	target = null
	if pressed_on != null and pressed_on.enabled:
		target = pressed_on
		_press.lock(target, body)
		_pressed_s = 0.0
		_stood = false
		var bench := target.get_parent() as Workbench
		if bench != null:
			bench_pressed.emit(bench)
		var raft := target.get_parent() as Raft
		if raft != null and target == raft.work_point:
			raft_pressed.emit(raft)
		var locker := target.get_parent() as RaftLocker
		if locker != null and target == locker.interactable:
			cajon_pressed.emit(locker)
		var sign_node := target as IslandSign
		if sign_node != null:
			sign_pressed.emit(sign_node)
		var set_piece := target.get_parent() as SetPieceSite
		if set_piece != null and target == set_piece.interactable:
			set_piece_pressed.emit(set_piece)


# dicho-a-tiempo: whether the press just let go was on work that goes on only while the button is held:
# a timed hold still running, or a staged build site with all its stage needs.
func _wanted_holding(on: Interactable) -> bool:
	if not is_instance_valid(on) or not on.enabled:
		return false
	if _press.target == on and _press.running and _press.duration_s > 0.0:
		return true
	var site := on.get_parent() as BuildSite
	# suelta-al-caer: only staged work waits for the button. A fire and the raft's jobs go on by themselves.
	return site != null and site.recipe != null and site.recipe.is_staged() and not site.built and site_lines(site, text, _locale()).is_empty()


# a-la-primera: whether the press just let go was on work that lasts as long as the button is held and fills
# no ring to say so. A build site is judged by `_wanted_holding`.
func _ringless_work(on: Interactable) -> bool:
	return on.enabled and not on.get_parent() is BuildSite and on.hold_time_for(body) <= 0.0 and on.lasts_while_held(body, _pressed_s)


# What the host's press would reach now: the picker's choice among this peer's interactables.
func _pick() -> Interactable:
	return InteractionPicker.pick(body.global_position, _nearby(), body)


# las-letras-en-su-sitio: what the prompt names, with `nearest` the picker's choice now. Who stands still, who has
# nothing named, and whose thing is out of reach or done with, reads the choice at once.
func _steady(nearest: Interactable, delta: float) -> Interactable:
	_nearest_s = _nearest_s + delta if nearest == _nearest else 0.0
	_nearest = nearest
	if nearest == null or not is_instance_valid(target) or nearest == target or body.intent.direction == Vector2.ZERO or _nearest_s >= STEADY_S:
		return nearest
	var named: Array[Interactable] = [target]
	return target if InteractionPicker.pick(body.global_position, named, body) == target else nearest


# bota-algo: aboard a deck, what would have had the press with room in the bag. Asked again on every frame, a
# paddle held for seconds included: the coconut goes by meanwhile, and once it has there is nothing to make room for.
func _passed_over() -> Interactable:
	return InteractionPicker.passed_over(body.global_position, _nearby(), body, target) if body.aboard_of() != null else null


# What is on and within reach.
func _nearby() -> Array[Interactable]:
	var nearby: Array[Interactable] = []
	var at: Vector2 = body.global_position
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var candidate := node as Interactable
		if candidate == null or not candidate.enabled or not candidate.reaches(at, InteractionPicker.REACH_PX):
			continue
		# Tests run a host and clients in one tree: only this peer's own world counts.
		if candidate.multiplayer == body.multiplayer:
			nearby.append(candidate)
	return nearby


# lo-que-espera: the nearest food point in reach that offers this player nothing but waits for something.
func _pick_mute() -> Interactable:
	var best: Interactable = null
	var best_px: float = InteractionPicker.REACH_PX
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var point := node as FoodPoint
		if point == null or not point.enabled:
			continue
		var distance: float = point.distance_from(body.global_position)
		if distance > best_px or point.multiplayer != body.multiplayer or point.usable_by(body):
			continue
		if not waiting_lines(point, body, text, _locale()).is_empty():
			best = point
			best_px = distance
	return best


# sin-apretar: whether one press is holding the job for the player now.
func _press_kept() -> bool:
	return body.hud_keeps_press and body.player_input != null and body.player_input.keeps_press()


# The head line, or the key with the verb and then the target when one line is too wide for both.
func _lines_for(on: Interactable) -> PackedStringArray:
	_seconds_px = 0.0
	var key: String = InputLabels.label_for(INTERACT_ACTION, device, text, _locale())
	if _press_kept():
		# sin-apretar: one press holds it, so what the button does now is let go.
		return PackedStringArray(["%s %s" % [KEY_FORMAT % key, text.prompt_verb(LET_GO_VERB, _locale())]])
	var bare := head_parts(on, body, key, text, _locale())
	# lo-que-cuesta: a body with no energy left pays none.
	var energy: float = on.energy_for(body) if body.meters.energy > SurvivalMeters.EMPTY_EPSILON else 0.0
	var parts := with_time(bare, on.hold_time_for(body), text, _locale(), energy, on.slowed_by_water(body))
	_seconds_px = Letra.width_px("".join(parts)) - Letra.width_px("".join(bare))
	if parts[1].is_empty():
		return PackedStringArray([parts[0]])
	var whole: String = "%s %s" % [parts[0], parts[1]]
	var room: float = _first_line_px(on)
	# el-precio-dicho: a half too wide for its own line, or a key left alone, runs on as one sentence
	# instead (rows_of).
	if Letra.width_px(whole) <= room or parts[0].ends_with("]") or Letra.width_px(parts[0]) > room or Letra.width_px(parts[1]) > _row_px():
		return PackedStringArray([whole])
	return parts


## la-primera-pagina: `parts` (`head_parts`) with the seconds of a hold of `SAYS_TIME_S` or more at the end
## of what it names, or of its verb with nothing named; a name that ends in brackets takes them into its own.
## lo-que-cuesta: with why it is that long for soaked hands (`wet`), and the `energy` it takes of
## `SAYS_ENERGY` or more, however short: "Fogatica (18 s, manos mojás, Energía -10)".
static func with_time(parts: PackedStringArray, hold_s: float, words: HudText, locale: String, energy: float = 0.0, wet: bool = false) -> PackedStringArray:
	var price := PackedStringArray()
	if hold_s >= SAYS_TIME_S:
		price.append(words.line(&"hold_seconds", locale) % ceili(hold_s - 0.01))
		if wet:
			price.append(words.line(&"hold_wet", locale))
	if energy >= SAYS_ENERGY:
		price.append(EffectLine.change(DataEnums.Meter.ENERGY, -energy, words, locale))
	if price.is_empty():
		return parts
	var said: PackedStringArray = parts.duplicate()
	var last: int = 0 if said[1].is_empty() else 1
	var takes: String = ", ".join(price)
	said[last] = "%s, %s)" % [said[last].trim_suffix(")"), takes] if said[last].ends_with(")") else "%s (%s)" % [said[last], takes]
	return said


# la-primera-pagina: a row's room: the window grows by a long hold's seconds, so they never break a row that
# was whole without them.
func _row_px() -> float:
	return TEXT_PX + _seconds_px


# The first line's room, beside the ring of a timed hold.
func _first_line_px(on: Interactable) -> float:
	return _row_px() - (RING_SPACE if _has_ring(on) else 0.0)


# A timed hold for the local player, whoever sets its time: the interactable, its owner (the pot), what is in
# the hand (the line, the net) or (tool-verbs) the tool there.
func _has_ring(on: Interactable) -> bool:
	return on.hold_time_for(body) > 0.0


## el-precio-dicho: `said` as the prompt draws it: a line wider than the prompt goes on under itself,
## broken at its words, so what a press costs is never the part cut off. The first line has room for
## `first_px` pixels (a hold's ring stands beside it) and the others for `row_px`; a last line with a bar is
## short and stays one.
## primero-el-remiendo: words joined by KEPT_SPACE go to the next row together.
static func rows_of(said: PackedStringArray, first_px: float, row_px: float = TEXT_PX) -> PackedStringArray:
	var rows := PackedStringArray()
	for i: int in said.size():
		for row: String in Letra.wrap(said[i], first_px if i == 0 else row_px):
			rows.append(row.replace(KEPT_SPACE, " "))
	return rows


# Lays out `said` over the target; with a bar, the last line is its percentage.
func _show(said: PackedStringArray) -> void:
	var shown := rows_of(said, _first_line_px(target), _row_px())
	var indents: Array[float] = []
	var width: float = 0.0
	for i: int in shown.size():
		var indent: float = 0.0
		if i == 0 and _has_ring(target):
			indent = RING_SPACE
		elif i == shown.size() - 1 and _bar_value != NO_BAR:
			indent = BAR_SPACE
		indents.append(indent)
		shown[i] = Letra.cut(shown[i], _row_px() - indent)
		width = maxf(width, Letra.width_px(shown[i]) + indent)
	var box := Vector2(width + 2.0 * PAD_PX, shown.size() * Letra.row_px())
	var player: PlayerBody = target.prompt_player()
	var rect: Rect2
	_mark_at = NO_MARK
	if player != null:
		rect = _by_the_player(player, box)
	else:
		_under_player = null
		var anchor: Vector2 = (to_hud.call(target.get_global_transform_with_canvas() * target.to_local(target.spot_for(body.global_position))) as Vector2).round()
		var hull: Rect2 = _hull_rect()
		var rises: Array[float] = [-(WORK_DROP_PX + box.y)]
		if not _working:
			rises = _rises_over(anchor)
		for rise: float in rises:
			rect = place(anchor, box, rise, avoid.call())
			# Else no room up there for all of it (the clock, a page of the libreta): lower, and at last where any
			# prompt goes.
			if rect.end.y <= anchor.y - rise:
				break
		if _working and not hull.has_area():
			rect = _under_feet(rect, box)
		# letra-clara: a prompt never covers a player's drawn body (the local one's hands on the work,
		# a rider on the raft it names). One that would goes over the head of the body it covers,
		# above its name tag, where a prompt over a player sits; a working prompt stays under its target.
		if hull.has_area():
			# las-letras-en-su-sitio: aboard the jobs lie a tile apart and the riders among them: every job's prompt
			# has one place, under the vessel, and the mark says which job it is.
			rect = _under_hull(hull, box)
			var over: Vector2 = anchor + Vector2(0.0, -MARK_RISE_PX)
			_mark_at = over if _covered_body(Rect2(over, Vector2.ONE)) == null else NO_MARK
		elif not _working:
			var covered: PlayerBody = _covered_body(rect)
			if covered != null and not vessel_key(target).is_empty():
				# At sea what comes comes from ahead, over the rider's head (TASKS.md "hides hazards in
				# the last tiles before the deck"): the prompt goes under the rider instead.
				var drawn: Rect2 = body_rect(covered)
				rect = place(Vector2(drawn.get_center().x, drawn.end.y + WORK_DROP_PX), box, -box.y, avoid.call())
			elif covered != null:
				rect = place(_over_head(covered), box, 0.0, avoid.call())
			# que-se-vea-el-pescao: nor what cooks: from below a fire, over the head is right over its spit.
			var gives_way: bool = _covered_cooking(rect, target.get_parent()).has_area()
			if gives_way:
				rect = _off_what_cooks(rect, box, target.get_parent())
			var over: Vector2 = anchor + Vector2(0.0, -MARK_RISE_PX)
			var under: PlayerBody = covered if covered != null else _covered_body(Rect2(over, Vector2.ONE))
			if (covered != null or gives_way) and (under == null or not body_rect(under).grow(-1.0).has_point(over)):
				# A small sun-yellow mark stays over the target, so it is plain what the prompt names;
				# none where it would land on the body itself (a craft at the player's own feet), nor on what cooks.
				var cooking: Rect2 = _covered_cooking(Rect2(over, Vector2.ONE))
				_mark_at = over if not cooking.has_area() or over.y >= cooking.position.y + COOKS_PX else NO_MARK
	if _mark_at != NO_MARK and _on_words(_mark_at):
		_mark_at = NO_MARK
	position = rect.position
	size = rect.size
	panel.position = Vector2.ZERO
	panel.size = rect.size
	ring.visible = _has_ring(target)
	ring.position = Vector2(PAD_PX, floorf((Letra.row_px() - HudRing.SIZE.y) / 2.0))
	ring.set_value(_press.progress() if _press.target == target else 0.0)
	_show_bar(shown.size() - 1)
	_set_lines(shown, indents)
	visible = true
	_shown_on = target
	_mark_s += get_physics_process_delta_time()
	queue_redraw()


# como-lo-traes: how far over `anchor` the prompt's bottom goes, the best first. A raft and its site are three tiles
# deep, and whoever walks up to one from the side saw the words where the raft was: there it goes over the picture,
# over an awning or a flag it carries, or else over its deck.
func _rises_over(anchor: Vector2) -> Array[float]:
	var rises: Array[float] = [RISE_PX]
	var on := target.get_parent() as Node2D
	var job := on as RaftJob
	if job != null:
		on = job.raft
	var site := on as BuildSite
	if not is_instance_valid(on) or not (on is Raft or (site != null and site.recipe != null and site.recipe.id == BuildSite.RAFT)):
		return rises
	var look := on.get_node_or_null(NodePath(StructureLook.NODE_NAME)) as StructureLook
	if look == null or look.frame_top() >= 0.0:
		return rises
	var tops: Array[float] = [look.frame_top() + RAFT_TOP_PX]
	var carried := on.get_node_or_null(NodePath(RaftFittingsLook.NODE_NAME)) as RaftFittingsLook
	if carried != null and carried.top() < tops[0]:
		tops.append(carried.top())
	for top: float in tops:
		var rise: float = anchor.y - roundf((to_hud.call(look.get_global_transform_with_canvas() * Vector2(0.0, top)) as Vector2).y)
		if rise > rises[0]:
			rises.push_front(rise)
	return rises


static func _free_verb() -> StringName:
	if PlayerInput.one_press:
		return PRESS_FREE_VERB
	return HOLD_FREE_VERB if PlayerInput.hold_to_break_free else GRIP_VERB


# el-cocodrilo: the mash, over the held player's own head.
func _show_grip() -> void:
	_hide()
	var key: String = InputLabels.label_for(INTERACT_ACTION, device, text, _locale())
	var shown := PackedStringArray(["%s %s" % [KEY_FORMAT % key, text.prompt_verb(_free_verb(), _locale())]])
	var rect: Rect2 = place(_over_player(body), Vector2(Letra.width_px(shown[0]) + 2.0 * PAD_PX, Letra.row_px()), 0.0, avoid.call())
	position = rect.position
	size = rect.size
	panel.position = Vector2.ZERO
	panel.size = rect.size
	ring.visible = false
	_show_bar(0)
	_set_lines(shown, [0.0] as Array[float])
	visible = true
	_shown_on = body
	queue_redraw()


# lo-que-espera: what `point` waits for, over it, with no key: a press here goes nowhere.
func _show_waiting(point: Interactable) -> void:
	_hide()
	var shown := PackedStringArray()
	for line: String in waiting_lines(point, body, text, _locale()):
		shown.append_array(Letra.balance(line, TEXT_PX))
	var width: float = 0.0
	var indents: Array[float] = []
	for row: String in shown:
		width = maxf(width, Letra.width_px(row))
		indents.append(0.0)
	var box := Vector2(width + 2.0 * PAD_PX, shown.size() * Letra.row_px())
	var anchor: Vector2 = (to_hud.call(point.get_global_transform_with_canvas().origin) as Vector2).round()
	var rect: Rect2 = place(anchor, box, RISE_PX, avoid.call())
	var covered: PlayerBody = _covered_body(rect)
	if covered != null:
		rect = place(_over_head(covered), box, 0.0, avoid.call())
	# nada-te-tapa: an empty rack beside a fire waits over its own sticks, not over the fish next to it.
	if _covered_cooking(rect).has_area():
		rect = _off_what_cooks(rect, box, null)
	position = rect.position
	size = rect.size
	panel.position = Vector2.ZERO
	panel.size = rect.size
	ring.visible = false
	bar.visible = false
	_set_lines(shown, indents)
	visible = true
	_shown_on = point
	queue_redraw()


## un-no-tambien-se-oye: whether all it shows is what the thing beside the player waits for, so that a press does nothing.
func only_waits() -> bool:
	return visible and not is_instance_valid(target) and is_instance_valid(_shown_on) and _shown_on is FoodPoint


# la-ultima-mirada: whether the mark with its tip at `tip` would be drawn on what somebody says.
func _on_words(tip: Vector2) -> bool:
	var drawn := Rect2(tip + Vector2(-3.0, -4.0), Vector2(7.0, 6.0))
	for node: Node in get_tree().get_nodes_in_group(SpeechBubble.GROUP):
		var bubble := node as SpeechBubble
		if bubble == null or bubble.label == null or bubble.is_queued_for_deletion() or not bubble.is_visible_in_tree() or bubble.multiplayer != body.multiplayer:
			continue
		var plate: Rect2 = bubble.plate_rect()
		var from: Vector2 = to_hud.call(plate.position)
		if Rect2(from, (to_hud.call(plate.end) as Vector2) - from).intersects(drawn):
			return true
	return false


## letra-clara: where the target mark is drawn (HUD pixels, its bottom tip), or NO_MARK when the prompt
## sits over its target and needs none.
func mark_position() -> Vector2:
	return _mark_at if visible else NO_MARK


func _draw() -> void:
	if _mark_at == NO_MARK:
		return
	# A down-pointing 5x3 chevron with a 1 px dark edge, its tip on the mark, bobbing 1 px. It stays on
	# its target while the prompt's drawing walks.
	var tip: Vector2 = _mark_at - position - HudPop.offset_of(self) + Vector2(0.0, -1.0 if fmod(_mark_s, MARK_BOB_S * 2.0) < MARK_BOB_S else 0.0)
	for row: int in 3:
		var half: float = 2.0 - row
		draw_rect(Rect2(tip + Vector2(-half - 1.0, row - 3.0), Vector2(half * 2.0 + 3.0, 2.0)), HudStyle.OUTLINE)
	for row: int in 3:
		var half: float = 2.0 - row
		draw_rect(Rect2(tip + Vector2(-half, row - 2.0), Vector2(half * 2.0 + 1.0, 1.0)), HudStyle.SUN)


# Where the prompt's bottom centre goes over `player` (HUD pixels): measured from that player's
# position, PLAYER_GAP_PX above its name tag's label on its current head anchor, whether the tag
# shows or not, and above its hidden mark.
func _over_player(player: PlayerBody) -> Vector2:
	var canvas: Transform2D = player.get_global_transform_with_canvas()
	# se-te-ve-en-el-cuerpo: over the figure, wherever it is drawn: one who is dragged lies off their place.
	var off: Vector2 = PlayerLook.off_of(player)
	var origin: Vector2 = (to_hud.call(canvas * off) as Vector2).round()
	var tag := player.get_node_or_null(^"NameTag") as NameTag
	var raised: float = tag.raised_px() if tag != null and tag.visible else 0.0
	var label_top: Vector2 = to_hud.call(canvas * Vector2(0.0, NameTag.label_top_over(player) - raised + off.y))
	var bottom: float = roundf(label_top.y) - PLAYER_GAP_PX
	if is_instance_valid(marks) and marks.has_marker(player):
		bottom = minf(bottom, marks.marker_rect(player).position.y - PLAYER_GAP_PX)
	return Vector2(origin.x, bottom)


# nada-te-tapa: the place of a prompt about `player`: over them, or, where somebody else or what cooks is drawn there
# (whoever pulls a friend up the beach stands right over that friend), under them. Once there it goes back up only with
# a little room over them, or it would hop at every step of the drag.
func _by_the_player(player: PlayerBody, box: Vector2) -> Rect2:
	var over: Rect2 = place(_over_player(player), box, 0.0, avoid.call())
	var needs: Rect2 = over.grow(PANEL_GAP) if _under_player == player else over
	if _covered_body(needs) == null and not _covered_cooking(needs).has_area():
		_under_player = null
		return over
	var drawn: Rect2 = body_rect(player)
	var under: Rect2 = _under_feet(place(Vector2(roundf(drawn.get_center().x), drawn.end.y + FEET_GAP_PX), box, -box.y, avoid.call()), box)
	# With no room down there either (the picture's edge, a window of the HUD) it stays over them.
	if _covered_body(under) != null or _covered_cooking(under).has_area():
		_under_player = null
		return over
	_under_player = player
	return under


# letra-clara: the first player of this peer's run whose drawn body `rect` covers (the local one
# first), or null. A body's rect runs from the top of its drawn head to its feet line, BODY_HALF_WIDTH_PX
# either side of its position.
func _covered_body(rect: Rect2) -> PlayerBody:
	var bodies: Array[PlayerBody] = [body]
	if is_instance_valid(session):
		for peer_id: int in session.peer_ids():
			var other: PlayerBody = session.body(peer_id)
			if other != null and other != body:
				bodies.append(other)
	for player: PlayerBody in bodies:
		if is_instance_valid(player) and player.is_inside_tree() and not player.left_island and rect.intersects(body_rect(player)):
			return player
	return null


# que-se-vea-el-pescao: where what cooks on a fire of this peer's world is drawn (HUD pixels), the first that `rect` covers,
# or an empty rect. The place of what the prompt offers to put on, `offered`, counts already, so the words do not jump as
# the thing leaves the hands.
func _covered_cooking(rect: Rect2, offered: Node = null) -> Rect2:
	for node: Node in get_tree().get_nodes_in_group(FoodPoint.COOKING_GROUP):
		var over := node as Node2D
		if over.multiplayer != body.multiplayer or not over.is_visible_in_tree() or not (over == offered or over.call(&"holds") == true):
			continue
		var picture: Rect2 = over.call(&"picture_rect")
		var canvas: Transform2D = over.get_global_transform_with_canvas()
		var from: Vector2 = to_hud.call(canvas * picture.position)
		var drawn := Rect2(from, (to_hud.call(canvas * picture.end) as Vector2) - from)
		if rect.intersects(drawn):
			return drawn
	return Rect2()


# que-se-vea-el-pescao: the prompt off what cooks: over it, and over each body and each other fire's that it would cover
# there, one after the other; or, where that leaves the screen or meets a window of the HUD (the clock, a page of the
# libreta), under what it gave way to and under the feet of the local player.
func _off_what_cooks(rect: Rect2, box: Vector2, offered: Node) -> Rect2:
	var free: Rect2 = rect
	var low: float = body_rect(body).end.y
	while true:
		var cooking: Rect2 = _covered_cooking(free, offered)
		var covered: PlayerBody = null if cooking.has_area() else _covered_body(free)
		if not cooking.has_area() and covered == null:
			return free
		low = maxf(low, cooking.end.y)
		var over: Vector2 = Vector2(roundf(free.get_center().x), cooking.position.y - PLAYER_GAP_PX) if covered == null else _over_head(covered)
		var next: Rect2 = place(over, box, 0.0, avoid.call())
		if not next.position.y < free.position.y:
			break
		free = next
	return _under_feet(place(Vector2(body_rect(body).get_center().x, low + FEET_GAP_PX), box, -box.y, avoid.call()), box)


# las-letras-en-su-sitio: the vessel the player rides, as it is drawn, in HUD pixels: its place in the water, not the
# waves it goes over, so what stands under it does not nod. Empty ashore and in the water.
func _hull_rect() -> Rect2:
	var crossing: Crossing = _ridden()
	if crossing == null or crossing.route == null:
		return Rect2()
	var hull: Rect2 = CrossingRide.drawn_rect(crossing, maxi(CrossingRide.hull_at(crossing, body.position), 0))
	var canvas: Transform2D = crossing.get_global_transform_with_canvas()
	var from: Vector2 = to_hud.call(canvas * hull.position)
	return Rect2(from, (to_hud.call(canvas * hull.end) as Vector2) - from)


# las-letras-en-su-sitio: the crossing whose vessel this player rides now, loose or tied down to it (PlayerBody.aboard_of
# is of the loose ones: it says who can throw a thing over the side), or null.
func _ridden() -> Crossing:
	var session := CoopSession.of(body)
	if session == null:
		return null
	var peer: int = session.peer_of(body)
	for child: Node in session.get_children():
		var crossing := child as Crossing
		if crossing != null and not crossing.finished and crossing.peers().has(peer) and crossing.rider_state(peer) in [Crossing.Rider.ABOARD, Crossing.Rider.TIED] and crossing.vessel_of(peer).intact():
			return crossing
	return null


# las-letras-en-su-sitio: the place of every prompt aboard: in the middle under the drawn `hull`, or, while the stern
# line is out, beside it, for the fight and the fish are seen there by everybody.
func _under_hull(hull: Rect2, box: Vector2) -> Rect2:
	var at := Vector2(hull.get_center().x, hull.end.y + DECK_GAP_PX)
	var crossing: Crossing = _ridden()
	var troll: CrossingTroll = crossing.troll
	if troll.is_out():
		var line: Vector2 = to_hud.call(troll.point.get_global_transform_with_canvas().origin)
		at.x = minf(at.x, roundf(line.x) - LINE_ROOM_PX - box.x / 2.0)
	var kept_clear: Array[Rect2] = avoid.call()
	var usual: Rect2 = place(at, box, -box.y, kept_clear)
	# Who swims astern is whoever they look for: it goes under them, and back once there is a little room, or it would
	# hop at every stroke.
	var swimmers: Array[Rect2] = []
	for peer: int in crossing.peers():
		var swimmer: PlayerBody = crossing.body_of(peer) if crossing.rider_state(peer) == Crossing.Rider.IN_WATER else null
		if swimmer != null and swimmer.is_inside_tree():
			swimmers.append(_drawn_rect(swimmer).grow(PANEL_GAP if _off_a_swimmer else 0.0))
	var rect: Rect2 = place(at, box, -box.y, kept_clear + swimmers)
	# With no room down there for all of its rows it stays, for over them is the deck and everybody on it.
	if rect.position.y < usual.position.y:
		rect = usual
	_off_a_swimmer = rect != usual
	return rect


# las-letras-en-su-sitio: `body_rect` where the figure is drawn on the sea, rocking with it. la-ultima-mirada: only by
# what `body_rect` has not counted yet, or a swimmer beside a hull is looked for twice as far off.
func _drawn_rect(player: PlayerBody) -> Rect2:
	var rect: Rect2 = body_rect(player)
	var look := player.get_node_or_null(^"Look") as PlayerLook
	if look != null:
		var canvas: Transform2D = player.get_global_transform_with_canvas()
		rect.position += (to_hud.call(canvas * (look.position - PlayerLook.off_of(player))) as Vector2) - (to_hud.call(canvas.origin) as Vector2)
	return rect


# las-letras-en-su-sitio: a working prompt off whoever it would lie on: under their feet, or over the head of the
# local player with no room there.
func _under_feet(rect: Rect2, box: Vector2) -> Rect2:
	var free: Rect2 = rect
	for _body: int in CoopSession.MAX_PLAYERS:
		var covered: PlayerBody = _covered_body(free)
		if covered == null:
			return free
		var drawn: Rect2 = body_rect(covered)
		free = place(Vector2(drawn.get_center().x, drawn.end.y + FEET_GAP_PX), box, -box.y, avoid.call())
	return free if _covered_body(free) == null else place(_over_head(body), box, 0.0, avoid.call())


## letra-clara: where `player`'s drawn body lies in HUD pixels: from the top of its drawn head in the
## current pose to its feet line, BODY_HALF_WIDTH_PX either side of where it is drawn.
func body_rect(player: PlayerBody) -> Rect2:
	var canvas: Transform2D = player.get_global_transform_with_canvas()
	var look := player.get_node_or_null(NodePath(NameTag.LOOK_NAME)) as BodyLook
	var head: float = look.head_y() if look != null else PlayerPose.OFFSET.y
	var off: Vector2 = PlayerLook.off_of(player)
	var top: Vector2 = to_hud.call(canvas * (Vector2(-BODY_HALF_WIDTH_PX, head) + off))
	var feet: Vector2 = to_hud.call(canvas * (Vector2(BODY_HALF_WIDTH_PX, FEET_BELOW_PX) + off))
	return Rect2(top, feet - top)


# letra-clara: where a prompt moved off a covered body goes (HUD pixels, its bottom centre): over the
# name tag while the tag shows (as over any player), else PLAYER_GAP_PX over the drawn head and the
# hidden mark, so it does not float a whole tag's height over a body whose tag is hidden (the local
# player's own).
func _over_head(player: PlayerBody) -> Vector2:
	var tag := player.get_node_or_null(^"NameTag") as NameTag
	if tag != null and tag.visible:
		return _over_player(player)
	var drawn: Rect2 = body_rect(player)
	var bottom: float = drawn.position.y - PLAYER_GAP_PX
	if is_instance_valid(marks) and marks.has_marker(player):
		bottom = minf(bottom, marks.marker_rect(player).position.y - PLAYER_GAP_PX)
	return Vector2(roundf(drawn.get_center().x), roundf(bottom))


# The bar on line `line`, filled to the progress, or hidden with no bar.
func _show_bar(line: int) -> void:
	bar.visible = _bar_value != NO_BAR
	if not bar.visible:
		return
	var width: float = BAR_SPACE - BAR_GAP
	bar.position = Vector2(PAD_PX, line * Letra.row_px() + floorf((Letra.row_px() - bar.size.y) / 2.0))
	bar.size = Vector2(width, bar.size.y)
	_bar_fill.size = Vector2(roundf(width * clampf(_bar_value, 0.0, 1.0)), bar.size.y)


func _set_lines(shown: PackedStringArray, indents: Array[float]) -> void:
	while _labels.size() < shown.size():
		var label := Label.new()
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
		add_child(label)
		_labels.append(label)
	for i: int in _labels.size():
		var label := _labels[i]
		label.visible = i < shown.size()
		if not label.visible:
			continue
		var left: float = PAD_PX + indents[i]
		Letra.dress(label)
		label.text = shown[i]
		label.modulate = HudStyle.QUIET if i > 0 and _facts.has(shown[i]) else Color.WHITE
		label.position = Vector2(left, i * Letra.row_px() + TEXT_TOP)
		label.size = Vector2(size.x - left - PAD_PX, Letra.row_px() - TEXT_TOP)


func _hide() -> void:
	_mark_at = NO_MARK
	_under_player = null
	_press.reset()
	target = null
	_facts = PackedStringArray()
	_bar_value = NO_BAR
	ring.set_value(0.0)
	visible = false
	_shown_on = null


func _locale() -> String:
	return CoopSession.locale_of(session)
