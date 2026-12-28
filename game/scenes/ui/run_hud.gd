class_name RunHud
extends CanvasLayer
## ui-shell "HUD layout": the run's HUD inside a 640×360 budget. Meters top-left (labels inside
## the bars, Brogue), the clock row top-centre (`clock`, hud-clarity: the day count, the day strip, the
## time left before dark and the phase word) with the objective row under it (`objective_row`: the
## local player's goal from Objective), teammates top-right in co-op only (Brogue's
## sidebar, teammates first), a name tag over each teammate, the pause menu (solo only, it
## refuses in co-op) and, in co-op only, the quick-chat wheel. The bottom band holds the local
## player's inventory strip with its lines (inventory-hud), bound to the local body in one place,
## `_bind_local`, so a rejoined client's reclaimed body gets it too, as does the interact prompt
## over what the local player can reach, mapped from the world view into the HUD (`world_to_hud`)
## and kept off every HUD panel (`panel_rects`). Key labels follow the last device the player used
## (`device`). While the pause menu, the run summary or the host-lost screen is up, the HUD takes
## no input (`input_open`); the shell says when a screen shows. The local player's press on a
## workbench opens the crafting list (`craft_list`), and on a flavour sign the sign note (`sign_note`);
## each holds the input while open. A closed-eye
## mark shows over every hidden player (`marks`), placed like the prompt, and an open one over every lit
## player whose spot meter is above 0. While a patrol boat is on the horizon, a light or hull shows on
## the horizon band (`patrol_horizon`). While the raft site is off screen, an arrow on the frame of the
## view points at it (`site_arrow`). Right of the day phase, a weather that is not clear names itself
## in its own window (`weather_panel`, art-mood-pass D5). Under the day phase, the
## broken compass's needle (`needle`, secret-cay) shows while the local player carries it, and
## under it the note label (`note_label`) shows the chest's note and the map's text for a while.
## In co-op, a local player who is dead or waits on the shore watches a living teammate
## (`spectate`, ui-shell "Spectating a teammate"): the bottom band's `watching_panel` names them
## with the switch keys, the meters panel shows their meters and the strip hides; the step keys
## (`SPECTATE_PREV`, `SPECTATE_NEXT`) move between teammates. Solo never watches.
## la-travesia: under the clock row the journey row (`journey_row`: the miles, a pip per stop, an
## act's name on arrival) and under it the objective row; under the meters window the raft chip
## (`raft_chip`: the built raft ashore, the viewer's vessel at sea). Each teammate block also shows
## thirst. All of it reads what this peer already holds.

## un-no-tambien-se-oye: the notice row has just answered a press of the local player's with a no. For a sound.
signal said_no

const WHEEL_SCENE: PackedScene = preload("res://scenes/ui/quick_chat_wheel.tscn")
const PAUSE_SCENE: PackedScene = preload("res://scenes/ui/pause_menu.tscn")
const NAME_TAG_SCENE: PackedScene = preload("res://scenes/ui/name_tag.tscn")
const TEAMMATE_SCENE: PackedScene = preload("res://scenes/ui/teammate_block.tscn")
const TAG_NAME: StringName = &"NameTag"
const HUD_PANEL: StringName = &"HudPanel"
## Every HUD window variation the prompt keeps clear of: the dark window, its thin rows and the
## strip's backdrop (hud-window-kit design D8).
const HUD_PANELS: Array[StringName] = [&"HudPanel", &"HudPanelThin", &"HudPanelTight", &"HudStripBack"]
## HUD pieces that are not HUD panels but that the interact prompt keeps clear of too (secret-cay's
## needle and note join it).
const AVOID_GROUP: StringName = &"hud_avoid"
## con-ojos-frescos: the clear pixels under a box that is drawn past its own rect.
const CLEAR_PX: float = 1.0
## A HUD panel whose top is above this is one of the top windows (art-guardacostas D8).
const TOP_WINDOW_Y: float = 20.0

## Half the width of a player's drawn figure, which a call window keeps clear of (art-guardacostas D6).
const FIGURE_HALF_PX: float = 8.0
## HUD windows another layer draws for this run (the crossing's strip and line, crossing-gameplay;
## hud-window-kit D14), counted like this HUD's own while they show, for this session only.
const OUTSIDE_PANEL_GROUP: StringName = &"hud_panel_outside"
## Every run HUD (letra-clara: a window drawn on another layer finds the HUD of its session by it).
const GROUP: StringName = &"run_huds"
## The session's island keeper (GameShell names its IslandTravel so); the objective row's launch line.
const TRAVEL_NAME: NodePath = ^"Travel"
## The crossing HUDs (CrossingHud joins it), which the journey row and the raft chip ask, by name,
## for the viewer's crossing: its progress and its vessel. Asked by name so this HUD never loads the
## crossing's scripts (the same cycle `objective_layout` keeps clear of).
const CROSSING_HUD_GROUP: StringName = &"crossing_hud"
## The journey row and the objective row under the clock, together: (206,17) to (434,42).
const ROWS_BAND: Rect2 = Rect2(206.0, 17.0, 228.0, 25.0)
## que-se-vea-de-lejos: the same with large letters: the goal's row alone, which may be wider than the window over it.
const LARGE_ROWS_BAND: Rect2 = Rect2(206.0, 30.0, 228.0, 14.0)
## Where the pieces of the top stand, by the size of the letters: the clock's window (left end and width), the weather's
## and the compass's, which gives the weather its room.
const CLOCK_SPAN: Array[Vector2] = [Vector2(206.0, 228.0), Vector2(232.0, 176.0)]
const WEATHER_AT: Array[Vector2] = [Vector2(438.0, 6.0), Vector2(436.0, 4.0)]
const NEEDLE_AT: Array[Vector2] = [Vector2(438.0, 20.0), Vector2(410.0, 4.0)]
## A weather's name in large letters breaks in two rows for its window, edges and all, to end before the crew's list.
## segunda-lectura: with nobody in that list it has more room, or a tide's longest name took three rows and a sign's card
## covered its count.
const LARGE_WEATHER_PX: float = 77.0
const LARGE_WEATHER_ALONE_PX: float = 90.0
## el-tablero: the top window's height with the journey row in it, and with the clock row alone.
const TOP_WINDOW_PX: float = 26.0
const CLOCK_WINDOW_PX: float = 16.0
## The gap between the meters window and the raft chip under it.
const RAFT_CHIP_GAP_PX: float = 2.0
## los-restos: how long the notice row says the landing took the raft apart (it outlasts the
## travel fade it starts under).
const SALVAGE_NOTICE_S: float = 6.0
## el-que-vuelve: how long after a teammate's death the living read that they can come back (the death
## itself has no words), and how long the lines about coming back stay.
const RETURN_WORD_AFTER_S: float = 5.0
const RETURN_NOTICE_S: float = 6.0
## What it takes to read one: an alert that covers it sooner has it said again.
const RETURN_READ_S: float = 4.0
## en-la-mala: how long the notice row says Ánimo's new mark ("Ánimo: Bajón").
const ANIMO_NOTICE_S: float = 5.0
## la-caridad-te-levanto: seconds the medal's line stays up.
const MEDAL_LINE_S: float = 5.0
## The keys that step a spectator's view (ui-shell "Switching the watched teammate"): the walk keys
## A and D, the arrows (the engine's ui_left and ui_right), the D-pad and the mouse wheel. Each is
## an action that does nothing else for a dead or waiting player, so no input is bound twice
## (inventory-hud "Inputs do not collide"). A stick is not a step: it repeats while held.
const SPECTATE_PREV: Array[StringName] = [&"move_left", &"ui_left", &"slot_prev"]
const SPECTATE_NEXT: Array[StringName] = [&"move_right", &"ui_right", &"slot_next"]

var session: CoopSession
var local_peer: int = CoopSession.HOST_ID
var solo: bool = true
## The quick-chat wheel, or null in solo.
var wheel: QuickChatWheel
var pause_menu: PauseMenu
## seguir-sin: the window that calls back whoever left the keyboard; null in solo.
var luna: LunaCall = null
# la-practica: the local player's Practica, whose level gains the notice row tells.
var _practica: Practica = null
# la-ultima-lectura: the levels gained that nobody has had time to read, with how long each has been on the row.
var _levels_due: Dictionary[String, float] = {}
## The last device the local player used; the HUD's key labels follow it.
var device: InputLabels.Device = InputLabels.current
## The refusal line above the strip.
var notice: HudNotice
var raid_warning: RaidWarning
var squall_forecast: SquallForecast
## el-norte: the local player tells the reef's sea building; the weather window reads its level.
var norte_watch: NorteWatch
## vuelve-a-entrar: a client's word that the host has gone silent, on the notice row.
var host_watch: HostWatch
## amigo-sin-senal: the word that a teammate's signal went or came back, on the notice row.
var friend_watch: FriendWatch
## las-noventa-millas: the local player tells the final bar going under; the weather window reads it.
var flood_watch: FloodWatch
## el-hoyo-azul: the party's dives into a hole and the prize they raise, on the notice row.
var dive_watch: DiveWatch
## el-ciclon: the local player tells the storm key's hurricane; the weather window counts it down,
## and its bar stands under the top rows while it blows.
var hurricane_watch: HurricaneWatch
var storm_bar: StormBar
## el-faro-apagado: the local player tells a chain variant's island on landing (the dark lighthouse).
var variant_watch: VariantWatch
## los-rayos: the local player tells the first lightning bolt that falls close, once an island.
var lightning_watch: LightningWatch
## el-galleguito: what the players say about the gull that rides the last crossing, over their heads.
var perch_watch: PerchWatch
## rutas-claras: why a route was refused, and a found route's hint, on the notice row.
var route_words: RouteWords = null
## los-rumbos: the forks of the journey on the notice row.
var rumbo_words: RumboWords = null
## equipment: the local player warns before a squall takes the hat they wear, and says when it does.
var worn_watch: WornWatch
## en-la-cosa: the word that a companion of the party died, on the notice row.
var mate_watch: MateWatch
## la-marea-roja: the line said when the red tide is on.
var marea_watch: MareaWatch
## el-caloron: the weather's start line, once.
var weather_watch: WeatherWatch
## candela-lejos: the guard drawn by the players' own smoke or noise, on the notice row.
var lure_watch: LureWatch
## manos-en-la-orilla: a job for the local player's free hands ashore.
var shore_jobs: ShoreJobs
## fruta-roja: each plant the party names, on the notice row.
var identify_watch: IdentifyWatch
## The run summary or the host-lost screen is over the run (GameShell sets it).
var screen_shown: bool = false
## The crafting list or the sign note is open and holds the input: the use button does nothing
## meanwhile.
var list_open: bool = false
## la-mano-ocupada: the windows open now (`follow_list`), by instance id.
var _open_lists: Dictionary[int, bool] = {}
## The world's view (GameShell's WorldView), which world-anchored marks are mapped through; null
## draws them at the world canvas's own pixels.
var world_view: Control = null
## Whom the local player watches while dead or waiting (ui-shell "Spectating a teammate").
var spectate: SpectateView = SpectateView.new()
# el-que-vuelve: the lines about coming back still to be said.
var _return_lines: Array[String] = []
# de-cangrejo: whose crab was already told of, since they last died.
var _crabs_said: Array[int] = []
var _return_said: String = ""
# The seconds `_return_said` still needs on the row, and whether another alert already took the row from it once.
var _return_left_s: float = 0.0
var _return_again: bool = false
# quien-fue: the line of who left without this player, which waits for an alert said once and does not cover it.
var _left_said: String = ""
# la-tropa-entera: who came back, by the line of `_return_lines` that says so.
var _back_of: Dictionary[String, String] = {}
## la-ultima-lectura: this peer started seeing things and the notice has not said it yet.
var _visions_untold: bool = false
# cabos-de-los-textos: looks to let go by first: the body tells of its stroke in its own turn.
var _visions_wait: int = 0
# lo-que-cuesta: this peer's player was crouching at the last look.
var _crouched: bool = false
## The local player's body, or null before it spawns.
# la-gaviota-de-verdad: the kinds of thief whose tip this HUD has shown this run.
var _thieves_told: Dictionary[StringName, String] = {}
# primero-el-remiendo: the line that said what the last press put in a build.
var _put_in_said: String = ""
var _local_body: PlayerBody = null
var _screen_fade: ScreenFade = null
var _text: HudText = HudText.load_default()

@onready var meters: MetersHud = %Meters
@onready var strip: InventoryStrip = %Strip
@onready var prompt: InteractPrompt = %Prompt
@onready var craft_list: CraftList = %CraftList
@onready var sign_note: SignNote = %SignNote
## el-cajon: the raft locker's panel, opened by a press on a locker.
var cajon_panel: CajonPanel = CajonPanel.new()
## la-balsa-en-la-sala: the set-piece panel, opened by a press on a set piece's site.
var set_piece_panel: SetPiecePanel = SetPiecePanel.new()
@onready var needle: CompassNeedle = %Needle
@onready var note_label: NoteLabel = %NoteLabel
@onready var marks: BodyMarks = %Marks
@onready var patrol_horizon: PatrolHorizon = %PatrolHorizon
## damage-feedback: the change floats over every player (survival-meters "Change floats over the
## body"), made here beside the marks.
var floats: ChangeFloats = ChangeFloats.new()
## guardacostas-capture: the scene panel (la_captura's speaker and line), made here and bound to the
## session's capture scene.
var scene_panel: ScenePanel = null
## art-guardacostas D6: the coast guard's calls, each in a small window over its speaker, made here and
## fed by the session's `call_shown`.
var call_windows: CallWindows = null
## art-guardacostas D9: La captura's staging (the bars, the framing and the closing notice), made here.
var capture_stage: CaptureStage = null
## animo-tiers: los aparecidos the local player sees and the mark over a teammate who is seeing things.
var aparecidos: AparecidosView = null
## True while La captura is staged: every piece of this HUD but the ones `staged_kept` names is hidden.
var staged: bool = false
# el-paso-parejo: every window box of this HUD's tree (`panel_boxes`), walked again only after one came
# or went: the walk is the dearest thing the HUD does and several pieces ask for the windows each frame.
var _boxes: Array[PanelContainer] = []
var _boxes_stale: bool = true
# Each piece the staging hid, with the alpha it had, to give back at the end.
var _staged_alpha: Dictionary[CanvasItem, float] = {}
var _curtain: HudCurtain = null
@onready var phase_label: Label = %Phase
## el-tablero: the framed window at the top centre: the clock row, and the journey row under it.
@onready var top_window: PanelContainer = $PhasePanel
@onready var clock: ClockStrip = $PhasePanel/Clock
@onready var objective_row: ObjectiveRow = $ObjectiveRow
@onready var journey_row: JourneyRow = $JourneyRow
@onready var raft_chip: RaftChip = $RaftChip
@onready var site_arrow: SiteArrow = $SiteArrow
## teammate-pointers: the arrows at the frame for teammates out of view.
@onready var teammate_pointers: TeammatePointers = $TeammatePointers
## meter-voices: the lines players say when a meter of theirs runs low.
var meter_voices: MeterVoices = null
## sonidos-por-escrito: what is heard, in writing, for a player who asked for it.
var written_sounds: WrittenSounds = null
## el-humito: the smoke of the people inland this peer's player has not met.
var smoke: SmokeSigns = null
## la-que-no-salio: the red rag of what somebody left far inland.
var rag: InlandSign = null
## a-la-primera: what this peer's player is making at a bench, at their feet.
var craft_work: CraftWork = null
## a-la-primera: what the last landing cost the raft, for the notice row.
var landing_wear: LandingWear = LandingWear.new()
var storm_toll: StormToll = StormToll.new()
## mira-pa-lla: what teammates point at, and the words of those out of view; null in solo.
var party_marks: PartyMarks = null
## companion-badge: a badge per NPC travelling with the party, under the raft chip.
var companion_badges: CompanionBadges = null
## body-tells: the death moment (mix duck, "go get them" cue, the view's hold), the heat haze and
## the leak drops by the raft chip, one layer under the windows.
var body_tells: BodyTells = null
# cada-cual-lo-suyo: what each teammate is sent for, by peer id, and when it was last read.
const ERRANDS_EVERY_MS: int = 400
var _errands: Dictionary[int, String] = {}
var _errands_at_ms: int = -1
# que-se-vea-de-lejos: the size of letters the windows are laid out for.
var _letters: Letra.Size = Letra.Size.NORMAL
var _weather_for: Array = []
# la-piedra: the local body's falls already told.
var _falls_seen: int = 0
# el-casco-por-dentro: the deck keeper read last (its instance id, 0 for none) and the local player's
# falls through its plates.
var _deck_id: int = 0
var _deck_falls_seen: int = 0
## The island the objective row's launch line comes from; null reads the session's IslandTravel.
var island_layout: IslandLayoutData = null
@onready var weather_panel: PanelContainer = $WeatherPanel
@onready var weather_label: Label = %Weather
@onready var teammates_panel: Control = %TeammatesPanel
@onready var watching_panel: PanelContainer = %WatchingPanel
@onready var watching_label: Label = %Watching
@onready var _teammates: VBoxContainer = %Teammates


## The clock row's phase word for `climate` in `locale` (ui-shell "Phase words"): "Amanecer", then
## by day "Mañana" (08-10), "Mediodía" (10-16) or "Tarde" (16-18), then "Atardecer" and "Noche".
static func phase_name(climate: ClimateState, locale: String = Habla.locale) -> String:
	var key: StringName = DayStrip.WORD_KEYS[0]
	match climate.phase:
		DataEnums.DayPhase.DAY:
			if climate.midday:
				key = &"midday"
			elif climate.time_of_day_s >= DayClock.MIDDAY_END_S:
				key = &"afternoon"
			else:
				key = &"morning"
		DataEnums.DayPhase.DUSK:
			key = &"dusk"
		DataEnums.DayPhase.NIGHT:
			key = &"night"
	return HudText.load_default().clock_word(key, locale)


## "Murió", "Sin conexión" ("Al teléfono" when their phone said so), "Cayó", "Preso", "Sin señal", "Descansa", "En la luna" or "" for a
## teammate, the first that applies.
static func state_word(player: PlayerBody, dropped: bool, silent: bool = false) -> String:
	if player.meters.dead:
		return "Murió"
	if dropped:
		return TeammateBlock.AWAY_WORD if player.net != null and player.net.net_away else TeammateBlock.DROPPED_WORD
	if player.downed:
		return "Cayó"
	if player.taken or player.captive:
		return TeammateBlock.TAKEN_WORD
	if silent:
		return TeammateBlock.SILENT_WORD
	# te-esperan: lying down, asleep or waiting for the dark (a player at the dominoes table is up).
	if player.rest_state != RestKeeper.State.AWAKE and player.rest_state != RestKeeper.State.DOMINO:
		return TeammateBlock.RESTING_WORD
	if player.net != null and player.net.net_idle:
		return TeammateBlock.IDLE_WORD
	return ""


## quien-fue: where teammate `peer_id` is when the party has parted, as `viewer`'s player sees it: "En la mar" on a
## crossing `viewer` is not on, "Ya cruzó" once across while `viewer` is still on the island, else "".
static func away_word(run_session: CoopSession, peer_id: int, viewer: int) -> String:
	if not run_session.has_left(peer_id):
		return ""
	var ride := Crossing.ridden_by(run_session, peer_id)
	if ride != null:
		return "" if ride.peers().has(viewer) else TeammateBlock.AT_SEA_WORD
	if run_session.has_left(viewer):
		return ""
	# A client hears that they left before it hears of their crossing: across is only who is held on the next shore.
	return TeammateBlock.ACROSS_WORD if run_session.body(peer_id).left_island else TeammateBlock.AT_SEA_WORD


func bind(run_session: CoopSession, local_peer_id: int, is_solo: bool) -> void:
	session = run_session
	local_peer = local_peer_id
	cajon_panel.bind(session, self)
	set_piece_panel.bind(session, self)
	solo = is_solo
	spectate.bind(session, local_peer, solo)
	teammates_panel.visible = not solo
	# anima: a dead co-op player's three keys, their hint and the marks; solo has none.
	if not solo and get_node_or_null(NodePath(AnimaControl.NODE_NAME)) == null:
		var anima_keys := AnimaControl.new()
		anima_keys.hud = self
		add_child(anima_keys)
		var hands := SuertesRow.new()
		hands.hud = self
		add_child(hands)
		var held := TakenWait.new()
		held.hud = self
		add_child(held)
		luna = LunaCall.new()
		luna.hud = self
		add_child(luna)
	if not solo:
		wheel = WHEEL_SCENE.instantiate() as QuickChatWheel
		wheel.phrases = session.phrases
		add_child(wheel)
		wheel.rebuild()
		wheel.phrase_picked.connect(session.say)
		party_marks = PartyMarks.new()
		add_child(party_marks)
		move_child(party_marks, teammate_pointers.get_index() + 1)
		party_marks.arrows = teammate_pointers
		party_marks.to_hud = world_to_hud
		party_marks.avoid = shout_avoid_rects
		party_marks.spare = shout_spare_rects
		prompt.plates = called_rects
		party_marks.bind(session, local_peer_id)
		party_marks.said_elsewhere.connect(func(line: String) -> void: notice.show_line(line, PartyMarks.SHOUT_S, HudNotice.Priority.ALERT))
		wheel.can_point = party_marks.can_point
		wheel.pointed.connect(func() -> void: party_marks.point(device))
	pause_menu = PAUSE_SCENE.instantiate() as PauseMenu
	pause_menu.session = session
	add_child(pause_menu)
	# el-mapa: this peer's map of the island fills in from the landing (the run menu's "Mapa").
	MapKeeper.of(session)
	session.player_spawned.connect(func(peer_id: int, _body: PlayerBody) -> void: _follow(peer_id))
	session.roster_updated.connect(_rename_tags)
	session.player_rebound.connect(_on_player_rebound)
	marks.bind(session, local_peer)
	patrol_horizon.avoid = top_window_rects
	patrol_horizon.bind(session, local_peer_id)
	site_arrow.session = session
	site_arrow.local_peer = local_peer_id
	teammate_pointers.session = session
	teammate_pointers.local_peer = local_peer_id
	meter_voices = MeterVoices.new()
	meter_voices.name = &"MeterVoices"
	add_child(meter_voices)
	meter_voices.local_peer = local_peer_id
	meter_voices.bind(session)
	written_sounds = WrittenSounds.new()
	add_child(written_sounds)
	move_child(written_sounds, strip.get_index())
	floats.bind(session)
	# el-humito: the smoke of the people inland, at the view's edge.
	smoke = SmokeSigns.new()
	add_child(smoke)
	move_child(smoke, teammate_pointers.get_index())
	smoke.session = session
	smoke.local_peer = local_peer_id
	smoke.to_hud = world_to_hud
	smoke.avoid = pointer_avoid_rects
	smoke.over_heads = over_head_rects
	# la-que-no-salio: and the rag on its pole, clear of the smoke too.
	rag = InlandSign.new()
	add_child(rag)
	move_child(rag, teammate_pointers.get_index())
	rag.session = session
	rag.local_peer = local_peer_id
	rag.to_hud = world_to_hud
	rag.avoid = rag_avoid_rects
	rag.over_heads = over_head_rects
	craft_work = CraftWork.new()
	add_child(craft_work)
	move_child(craft_work, teammate_pointers.get_index())
	craft_work.session = session
	craft_work.local_peer = local_peer_id
	craft_work.to_hud = world_to_hud
	craft_work.notice = notice
	scene_panel = ScenePanel.new()
	add_child(scene_panel)
	scene_panel.bind(session)
	call_windows = CallWindows.new()
	call_windows.name = &"CallWindows"
	add_child(call_windows)
	move_child(call_windows, floats.get_index() + 1)
	call_windows.to_hud = world_to_hud
	call_windows.avoid = call_avoid_rects
	call_windows.bodies = call_body_rects
	call_windows.covered = screen_covered
	call_windows.screen_shown = screen_shown
	call_windows.bind(session, local_peer_id)
	set_device(device)
	capture_stage = CaptureStage.new()
	capture_stage.name = &"CaptureStage"
	add_child(capture_stage)
	move_child(capture_stage, scene_panel.get_index())
	capture_stage.bind(self, session)
	aparecidos = AparecidosView.new()
	add_child(aparecidos)
	move_child(aparecidos, marks.get_index())
	aparecidos.to_hud = world_to_hud
	aparecidos.arrow_source = site_arrow
	aparecidos.marks = edge_mark_rects
	aparecidos.avoid = top_window_rects
	aparecidos.said = bubble_rects
	aparecidos.screen_shown = screen_shown
	aparecidos.bind(session, local_peer_id)
	# island-threats: the night raid's warning on the notice row.
	raid_warning = RaidWarning.new()
	add_child(raid_warning)
	raid_warning.bind(session, notice, local_peer_id)
	# squall-pressure: the local player feels a squall coming before the horizon line.
	squall_forecast = SquallForecast.new()
	squall_forecast.covered = screen_covered
	add_child(squall_forecast)
	squall_forecast.bind(session, local_peer_id, notice)
	# el-norte: the local player tells the island's sea building.
	norte_watch = NorteWatch.new()
	norte_watch.covered = screen_covered
	add_child(norte_watch)
	norte_watch.bind(session, local_peer_id, notice)
	# vuelve-a-entrar: a client is told when the host goes silent.
	host_watch = HostWatch.new()
	add_child(host_watch)
	host_watch.bind(session, local_peer_id, notice)
	# amigo-sin-senal: and everyone when a teammate does.
	friend_watch = FriendWatch.new()
	add_child(friend_watch)
	friend_watch.bind(session, local_peer_id, notice)
	# las-noventa-millas: the local player tells the last tide taking the final bar.
	flood_watch = FloodWatch.new()
	add_child(flood_watch)
	flood_watch.bind(session, local_peer_id, notice)
	flood_watch.covered = screen_covered
	# el-hoyo-azul: the party's dives into a hole and the prize they raise.
	dive_watch = DiveWatch.new()
	add_child(dive_watch)
	dive_watch.bind(session, notice, local_peer)
	# el-ciclon: the local player tells the hurricane; its bar while it blows.
	hurricane_watch = HurricaneWatch.new()
	hurricane_watch.covered = screen_covered
	add_child(hurricane_watch)
	hurricane_watch.bind(session, local_peer_id, notice)
	storm_bar = StormBar.new()
	add_child(storm_bar)
	storm_bar.bind(session)
	# el-faro-apagado: the local player tells a chain variant's island once it has landed.
	variant_watch = VariantWatch.new()
	variant_watch.covered = screen_covered
	add_child(variant_watch)
	variant_watch.bind(session, local_peer_id, notice)
	# los-rayos: the local player tells the first bolt that falls close on an island.
	lightning_watch = LightningWatch.new()
	add_child(lightning_watch)
	lightning_watch.bind(session, local_peer_id, notice)
	# el-galleguito: the players' lines about the last crossing's gull.
	perch_watch = PerchWatch.new()
	add_child(perch_watch)
	perch_watch.bind(session)
	# rutas-claras: why a route was refused, and a found route's hint, on the notice row.
	route_words = RouteWords.new()
	add_child(route_words)
	route_words.bind(session, notice, local_peer_id)
	# los-rumbos: a fork ahead, a turned heading and a held one, on the notice row.
	rumbo_words = RumboWords.new()
	add_child(rumbo_words)
	rumbo_words.bind(session, notice, local_peer_id)
	rumbo_words.route_words = route_words
	worn_watch = WornWatch.new()
	add_child(worn_watch)
	worn_watch.bind(session, local_peer_id, notice)
	mate_watch = MateWatch.new()
	mate_watch.covered = screen_covered
	add_child(mate_watch)
	mate_watch.bind(session, local_peer_id, notice)
	marea_watch = MareaWatch.new()
	add_child(marea_watch)
	marea_watch.bind(session, local_peer_id, notice)
	weather_watch = WeatherWatch.new()
	weather_watch.covered = screen_covered
	add_child(weather_watch)
	weather_watch.bind(session, local_peer_id, notice)
	lure_watch = LureWatch.new()
	add_child(lure_watch)
	lure_watch.bind(session, local_peer_id, notice)
	shore_jobs = ShoreJobs.new()
	shore_jobs.layout = objective_layout
	shore_jobs.busy = func() -> bool: return paper_over_rows() or list_open or not input_open()
	add_child(shore_jobs)
	shore_jobs.bind(session, local_peer_id, notice)
	shore_jobs.device = device
	identify_watch = IdentifyWatch.new()
	add_child(identify_watch)
	identify_watch.bind(session, notice)
	# los-restos: the raft the landing took apart, on the notice row.
	session.raft_salvaged.connect(_on_raft_salvaged)
	session.friends_back.connect(_on_friends_back)
	Cangrejos.of(session).came.connect(_on_crab_came)
	Llegadas.of(session).arrived.connect(_on_arrived)
	SinGasolina.of(session).rowed_away.connect(_on_rowed_away)
	SinGasolina.of(session).set_ashore.connect(_on_set_ashore)
	SinGasolina.of(session).back_from_the_station.connect(_on_back_from_the_station)
	# companion-badge: the companions' state, in the left column under the raft chip.
	companion_badges = CompanionBadges.new()
	add_child(companion_badges)
	move_child(companion_badges, raft_chip.get_index() + 1)
	companion_badges.screen_shown = screen_shown
	companion_badges.bind(session)
	body_tells = BodyTells.new()
	add_child(body_tells)
	move_child(body_tells, 0)
	body_tells.bind(self, session, local_peer_id, is_solo)
	body_tells.moment_started.connect(_on_moment)
	for peer_id: int in session.peer_ids():
		_follow(peer_id)
	refresh()


func _ready() -> void:
	add_to_group(GROUP)
	notice = strip.notice
	# quien-mira-se-entera: whoever watches a teammate has no strip, and reads the notices all the same.
	notice.reparent(self, false)
	move_child(notice, strip.get_index() + 1)
	notice.covered = screen_covered
	# la-ultima-lectura: what the row says in pages is no danger: it waits for a talk and for the player's own bubble.
	notice.pages.in_talk = func() -> bool: return is_instance_valid(session) and OwnVoice.in_talk(session)
	notice.pages.busy = func() -> bool: return is_instance_valid(session) and (OwnVoice.busy(session, local_peer) or viewer_in_trouble())
	# en-la-mala: the Ánimo row keeps its name; its new mark is said once on the notice row.
	meters.animo_veil().mark_changed.connect(_on_animo_mark)
	meters.window_resized.connect(_stack_under_meters)
	# que-se-vea-de-lejos: a window the player opened stands over the rows that large letters push down.
	meters.foot_covered = func(y: float) -> bool: return _is_cut(meters.window_down_to(y), _opened_windows())
	# por-que-se-mueve: the words beside the meters are part of their window for whatever is drawn near it.
	meters.why_tags().add_to_group(AVOID_GROUP)
	meters.why_tags().under = func(rect: Rect2) -> bool: return _under_the_top(meters.get_global_transform() * rect)
	strip.input_open = input_open
	strip.list_open = func() -> bool: return list_open
	strip.danger_called = danger_called
	# a-quien-le-toca: while the key chooses a hand it is on nothing else.
	prompt.input_open = func() -> bool: return input_open() and not strip.hands_taken
	prompt.list_open = func() -> bool: return list_open
	prompt.layout = objective_layout
	prompt.to_hud = world_to_hud
	prompt.avoid = prompt_avoid_rects
	prompt.words_avoid = words_avoid_rects
	prompt.marks = marks
	craft_list.notice = notice
	craft_list.input_open = input_open
	follow_list(craft_list)
	prompt.bench_pressed.connect(craft_list.open)
	prompt.tapped_a_hold.connect(_say_hold)
	prompt.pressed_on_nothing.connect(_say_ground)
	prompt.raft_pressed.connect(craft_list.open_raft)
	sign_note.input_open = input_open
	follow_list(sign_note)
	prompt.sign_pressed.connect(sign_note.open)
	add_child(cajon_panel)
	follow_list(cajon_panel)
	prompt.cajon_pressed.connect(cajon_panel.show_for)
	add_child(set_piece_panel)
	follow_list(set_piece_panel)
	prompt.set_piece_pressed.connect(set_piece_panel.show_for)
	marks.to_hud = world_to_hud
	site_arrow.to_hud = world_to_hud
	site_arrow.avoid = arrow_avoid_rects
	site_arrow.over_heads = name_rects.bind(true)
	site_arrow.strips = strip_rects
	site_arrow.covered = screen_covered
	teammate_pointers.to_hud = world_to_hud
	teammate_pointers.avoid = mate_avoid_rects
	teammate_pointers.over_heads = mate_read_rects
	teammate_pointers.strips = strip_rects
	teammate_pointers.unsaid = func() -> bool: return site_arrow.shown() and not site_arrow.picture_rect().has_area()
	floats.name = &"Floats"
	add_child(floats)
	move_child(floats, marks.get_index() + 1)
	floats.to_hud = world_to_hud
	floats.avoid = prompt_avoid_rects
	floats.pointing = edge_rects
	floats.called = called_rects
	floats.whose = metered_body
	floats.marked = marks.marker_rects
	_dress()


# que-se-vea-de-lejos: the top of the view laid out for the letters asked for now. With large ones the clock's window
# holds its words and under them the day's strip, and the miles stay in the libreta.
func _dress() -> void:
	_letters = Letra.size
	clock.dress()
	journey_row.dress()
	objective_row.dress()
	weather_panel.position = WEATHER_AT[_letters]
	needle.position = NEEDLE_AT[_letters]
	# After what it holds, which is as narrow as it lets it be.
	top_window.position.x = CLOCK_SPAN[_letters].x
	top_window.size = Vector2(CLOCK_SPAN[_letters].y, TOP_WINDOW_PX)
	Letra.dress(weather_label, true)
	Letra.dress(watching_label)
	notice.dress()
	note_label.dress()
	# Large rows hang under their own line, so the friends stand as close and end over a phone's buttons.
	_teammates.add_theme_constant_override(&"separation", -2 if Letra.is_large() else 2)
	_dress_weather()


# As wide as its words, from its left edge; large ones break in two rows before the crew's list. segunda-lectura: beside
# a goal too long to end before two rows, small letters too, it is read in one row of small ones.
func _dress_weather() -> void:
	_weather_for = _weather_fits_in()
	var room: float = LARGE_WEATHER_PX if teammates_panel.visible else LARGE_WEATHER_ALONE_PX
	var breaks: bool = Letra.is_large() and Letra.width_px(weather_label.text) > room
	var gives_way: bool = breaks and not objective_row.fits_before(weather_panel.position.x - CLEAR_PX)
	Letra.dress(weather_label, true, Letra.Size.NORMAL if gives_way else Letra.size)
	breaks = breaks and not gives_way
	weather_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if breaks else TextServer.AUTOWRAP_OFF
	weather_label.custom_minimum_size.x = room if breaks else 0.0
	# A label that breaks its rows is as tall as they are at the width it has: the last words' width made a row too many.
	if breaks:
		weather_label.size.x = room
	weather_label.update_minimum_size()
	weather_panel.update_minimum_size()
	weather_panel.reset_size()
	_clear_the_weather()


# What the weather's window is laid out for: its words, whether the friends' window is there, and the goal under it.
func _weather_fits_in() -> Array:
	return [weather_label.text, teammates_panel.visible, objective_row.label.text]


# Two rows of weather reach down beside the goal's row, which ends short of them.
func _clear_the_weather() -> void:
	var in_two_rows: bool = weather_label.autowrap_mode != TextServer.AUTOWRAP_OFF and not weather_label.text.is_empty()
	objective_row.stop_at(weather_panel.position.x - CLEAR_PX if in_two_rows else INF)


## la-mano-ocupada: `list_open` is true while `window` (it has `opened` and `closed`) is open, and
## stays so while any other window followed here still is.
func follow_list(window: Node) -> void:
	var id: int = window.get_instance_id()
	var gone: Callable = func() -> void:
		_open_lists.erase(id)
		list_open = not _open_lists.is_empty()
	window.connect(&"opened", func() -> void:
		_open_lists[id] = true
		list_open = true)
	window.connect(&"closed", gone)


func _process(delta: float) -> void:
	if session != null:
		_follow_raft()
		_say_returns(delta)
		_say_visions()
		_say_levels(delta)
		_say_no_dive()
		refresh()


# pa-que-sirve: the raft ashore, whichever it is now, tells every peer's HUD of the work done on it.
func _follow_raft() -> void:
	var raft: Raft = session.get_node_or_null(RaftChip.RAFT_NAME) as Raft if is_instance_valid(session) else null
	if raft != null and not raft.job_done.is_connected(_on_raft_job_done):
		raft.job_done.connect(_on_raft_job_done)


func _on_raft_job_done(recipe: RecipeData, gained: float) -> void:
	if is_instance_valid(session):
		notice.show_line(RaftWork.done_line(recipe, gained, _text, CoopSession.locale_of(session)))


## el-parte-del-ciclon: whether the shell's fade is over this peer's picture (the crossing's black, the
## closed eyes of a sleeper): a line said now would be gone before they see it.
func screen_covered() -> bool:
	if not is_instance_valid(_screen_fade):
		_screen_fade = ScreenFade.over(self)
	return _screen_fade != null and _screen_fade.is_busy()


## Every key this HUD names is `value`'s from now on.
func set_device(value: InputLabels.Device) -> void:
	device = value
	strip.set_device(device)
	craft_list.device = device
	prompt.set_device(device)
	sign_note.set_device(device)
	if scene_panel != null:
		scene_panel.device = device
	if shore_jobs != null:
		shore_jobs.device = device


# Before the GUI: the last device, and the wheel, which a slot under the pointer would swallow.
func _input(event: InputEvent) -> void:
	var next: InputLabels.Device = InputLabels.device_after(event, device)
	if next != device:
		set_device(next)
	if _step_spectate(event):
		get_viewport().set_input_as_handled()
		return
	if not event is InputEventMouseButton:
		return
	var direction: int = 0
	if event.is_action_pressed(InventoryStrip.NEXT_ACTION):
		direction = 1
	elif event.is_action_pressed(InventoryStrip.PREV_ACTION):
		direction = -1
	if direction == 0:
		return
	# The wheel moves the crafting list while it is open, the strip's selection otherwise.
	if craft_list.is_open():
		if craft_list.accepts_input():
			craft_list.step(direction)
			get_viewport().set_input_as_handled()
	elif strip.accepts_input():
		strip.step(direction)
		get_viewport().set_input_as_handled()


## Whether the HUD takes input now: no screen over the run and no pause.
func input_open() -> bool:
	if screen_shown or not is_inside_tree() or get_tree().paused:
		return false
	# seguir-sin: the key that answers a call does nothing else.
	if luna != null and luna.holds():
		return false
	return pause_menu == null or not pause_menu.visible


## The run summary or the host-lost screen shows (true) or went away: the HUD hides its strip and
## takes no input meanwhile.
func set_screen_shown(value: bool) -> void:
	screen_shown = value
	strip.set_screen_shown(value)
	prompt.screen_shown = value
	craft_list.set_screen_shown(value)
	sign_note.set_screen_shown(value)
	marks.screen_shown = value
	patrol_horizon.screen_shown = value
	if aparecidos != null:
		aparecidos.screen_shown = value
	if raid_warning != null:
		raid_warning.screen_shown = value
	if squall_forecast != null:
		squall_forecast.screen_shown = value
	if norte_watch != null:
		norte_watch.screen_shown = value
	if flood_watch != null:
		flood_watch.screen_shown = value
	if hurricane_watch != null:
		hurricane_watch.screen_shown = value
	if variant_watch != null:
		variant_watch.screen_shown = value
	if worn_watch != null:
		worn_watch.screen_shown = value
	if mate_watch != null:
		mate_watch.screen_shown = value
	if marea_watch != null:
		marea_watch.screen_shown = value
	if perch_watch != null:
		perch_watch.screen_shown = value
	if weather_watch != null:
		weather_watch.screen_shown = value
	if lure_watch != null:
		lure_watch.screen_shown = value
	if shore_jobs != null:
		shore_jobs.screen_shown = value
	if identify_watch != null:
		identify_watch.screen_shown = value
	if companion_badges != null:
		companion_badges.set_screen_shown(value)
	floats.screen_shown = value
	if scene_panel != null:
		scene_panel.screen_shown = value
	if call_windows != null:
		call_windows.screen_shown = value
	refresh_watching()


## art-guardacostas D9: La captura starts (true) or ends. Every piece of this HUD but the scene panel,
## the stage, the run menu and the quick-chat wheel (`staged_kept`) is hidden by transparency, so a piece
## a later change adds hides too, and each piece's own refresh and input stay as they are; at the end
## each gets back the alpha it had.
func set_staged(value: bool) -> void:
	staged = value
	# de-una-pantalla-a-otra: they leave and come back in steps (HudCurtain), hidden and back at once to
	# everything that asks.
	if _curtain == null:
		_curtain = HudCurtain.new()
		add_child(_curtain, false, Node.INTERNAL_MODE_BACK)
	if not value:
		_curtain.open(_staged_alpha)
		return
	for piece: CanvasItem in staged_pieces():
		if not _staged_alpha.has(piece):
			_staged_alpha[piece] = piece.modulate.a
	_curtain.close(_staged_alpha)


## The pieces La captura's staging keeps on show: the scene panel, the stage itself, the run menu, the
## quick-chat wheel and (lo-que-no-cupo) what the friends say with it.
func staged_kept(piece: Node) -> bool:
	return piece == scene_panel or piece == capture_stage or piece == pause_menu or piece == wheel or piece == party_marks


## True while `node` is hidden by the staging: it or a piece of this HUD it lies under is transparent.
func is_staged_hidden(node: CanvasItem) -> bool:
	var at: Node = node
	while at != null and at != self:
		var item := at as CanvasItem
		if item != null and (item.modulate.a <= 0.0 or (staged and _staged_alpha.has(item))):
			return true
		at = at.get_parent()
	return false


## Every piece La captura's staging hides: each direct piece of this HUD that `staged_kept` does not
## name (the rows nested in them, such as the clock and the Calor and Sangrando rows, hide with them).
func staged_pieces() -> Array[CanvasItem]:
	var pieces: Array[CanvasItem] = []
	for child: Node in get_children():
		var piece := child as CanvasItem
		if piece != null and not staged_kept(piece):
			pieces.append(piece)
	return pieces


## A point of the world's canvas (the world view's pixels, camera applied) in HUD pixels.
func world_to_hud(point: Vector2) -> Vector2:
	if is_instance_valid(world_view):
		return world_view.get_global_transform() * point
	return point


## The rects of every HUD panel on show (this HUD's own, and the windows other layers draw for
## this session in OUTSIDE_PANEL_GROUP) and every piece of AVOID_GROUP, which world-anchored marks
## keep clear of; the prompt's own panel is not one.
func panel_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for box: PanelContainer in panel_boxes():
		# lo-que-no-cupo: a window that La captura has put away is in nobody's way.
		if HUD_PANELS.has(box.theme_type_variation) and box.is_visible_in_tree() and not (staged and is_staged_hidden(box)):
			# con-ojos-frescos: what is drawn of a box under its own rect, and a clear pixel, or the border of a
			# bubble that stands right under it is hidden.
			var under: float = box.get_theme_stylebox(&"panel").get_expand_margin(SIDE_BOTTOM)
			rects.append(box.get_global_rect().grow_side(SIDE_BOTTOM, under + CLEAR_PX if under > 0.0 else 0.0))
	for node: Node in get_tree().get_nodes_in_group(AVOID_GROUP):
		var piece := node as Control
		if piece != null and is_ancestor_of(piece) and piece.is_visible_in_tree() and not (staged and is_staged_hidden(piece)):
			rects.append(piece.get_global_rect())
	rects.append_array(_outside_rects())
	# lo-que-hace-el-jefe: and a boss's bar, or the hurricane's, whose words a bubble used to cover.
	rects.append_array(_boss_rects())
	# con-ojos-frescos: and the window of the dominoes table, whose overlay stands outside the session.
	for node: Node in get_tree().get_nodes_in_group(RestOverlay.GROUP):
		var rest := node as RestOverlay
		if rest != null and session != null and rest.session == session and rest.table_shown():
			rects.append(rest.table_rect())
	# lo-que-no-cupo: and what La captura puts on the picture: its black bars and the window of who speaks.
	if capture_stage != null:
		rects.append_array(capture_stage.bar_rects().filter(func(bar: Rect2) -> bool: return bar.has_area()))
	if scene_panel != null and scene_panel.is_visible_in_tree():
		rects.append(scene_panel.card_rect().merge(scene_panel.frame_rect()))
	return rects


# The windows of this session's crossing that are on show.
func _outside_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for node: Node in get_tree().get_nodes_in_group(OUTSIDE_PANEL_GROUP):
		var box := node as Control
		if box != null and session != null and box.is_visible_in_tree() and CoopSession.of(box) == session:
			rects.append(box.get_global_rect())
	return rects


# The windows of this session's bosses, and the hurricane's.
func _boss_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for bar: Node in get_tree().get_nodes_in_group(BossBar.GROUP):
		if session == null or (CoopSession.of(bar) != session and not is_ancestor_of(bar)):
			continue
		if staged and is_ancestor_of(bar) and is_staged_hidden(bar as CanvasItem):
			continue
		var drawn: Rect2 = bar.call(&"drawn_rect")
		if drawn.has_area():
			rects.append(drawn)
	return rects


## What the prompt keeps clear of: every HUD panel on show and, dos-lineas, the line
## under the objective about resting, which with large letters covered what the button does. lo-que-dice-el-sueno: and
## so does all that is drawn over the world: the changes that float, the calls from far, the arrows at the edge.
func prompt_avoid_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = panel_rects()
	var keeper := session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper if is_instance_valid(session) else null
	if keeper != null and is_instance_valid(keeper.overlay) and not keeper.overlay.line_shown().is_empty():
		rects.append(keeper.overlay.line_rect())
	return rects


## ultima-vuelta: what a line said in the world keeps clear of: what the prompt does, and what is open over the run (a
## list with its note, a trade, a sign's paper), which used to cut it in the middle of its words.
func words_avoid_rects() -> Array[Rect2]:
	return prompt_avoid_rects() + read_windows()


## The windows open over the run, the crafting list's note and the sign being read.
func read_windows() -> Array[Rect2]:
	var rects: Array[Rect2] = _opened_windows()
	if craft_list.is_open() and craft_list.note.is_visible_in_tree():
		rects.append(craft_list.note.get_global_rect())
	if sign_note.is_open():
		rects.append(sign_note.card_rect())
	return rects


## The HUD panels on show along the top of the view (the meters, phase, weather and teammates windows),
## which the patrol warning chip slides clear of (art-guardacostas D8).
func top_window_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for rect: Rect2 in panel_rects():
		if rect.position.y < TOP_WINDOW_Y:
			rects.append(rect)
	return rects


## What the raft-site arrow keeps clear of: every HUD panel on show, the line about resting and
## (cada-letrero-en-su-sitio) what is being said, whose first row it was drawn over, by the player or (no-ha-pasado)
## by anybody else.
func arrow_avoid_rects() -> Array[Rect2]:
	return prompt_avoid_rects() + said_rects()


## What a teammate pointer keeps clear of: every HUD panel on show, the line about resting and the raft-site arrow.
func pointer_avoid_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = prompt_avoid_rects()
	if site_arrow.shown():
		rects.append(site_arrow.arrow_rect())
	# dicho-a-tiempo: nor over what the player is saying, nor anybody else.
	rects.append_array(said_rects())
	# como-lo-traes: nor under the prompt, which over a raft stands as high as the signs along the top.
	if prompt.is_visible_in_tree() and not staged:
		rects.append(prompt.prompt_rect())
	return rects


## la-que-no-salio: and the rag inland keeps clear of the smoke.
func rag_avoid_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = pointer_avoid_rects()
	if smoke != null and smoke.shown():
		rects.append(smoke.smoke_rect())
	return rects


## el-humito: and a teammate pointer keeps clear of the smoke too, and of the rag.
func mate_avoid_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = rag_avoid_rects()
	if rag != null and rag.shown():
		rects.append(rag.rag_rect())
	return rects


## mira-pa-lla: and a shout at the edge keeps clear of the teammates' arrows. con-ojos-frescos: and of the prompt.
func shout_avoid_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = mate_avoid_rects() + read_windows()
	return rects if staged else rects + pointer_rects()


## The arrows to the friends on show and what they say, in HUD pixels.
func pointer_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for mark: TeammatePointers.Mark in teammate_pointers.pointers():
		rects.append(mark.rect)
		if mark.name_rect.has_area():
			rects.append(mark.name_rect)
	return rects


## con-ojos-frescos: and of the names over the friends' heads and this player's own figure (lo-que-no-cupo: and the
## friends'), while there is a side without them.
func shout_spare_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for peer: int in session.peer_ids():
		var figure: Node2D = Cangrejos.figure_of(session, peer)
		if figure == null or not figure.is_visible_in_tree():
			continue
		if figure is CangrejoLook:
			var drawn: Rect2 = figure.get_global_transform_with_canvas() * (figure as CangrejoLook).drawn_rect()
			var corner: Vector2 = world_to_hud(drawn.position)
			rects.append(Rect2(corner, world_to_hud(drawn.end) - corner))
		else:
			rects.append(prompt.body_rect(figure as PlayerBody))
	rects.append_array(name_rects())
	return rects


## Where the names over the friends' heads, and over their crabs, are read now, in HUD pixels. A name that gave way to
## a sign keeps its place in the list, or the sign would come back over it; `drawn_only` leaves it out.
func name_rects(drawn_only: bool = false) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for node: Node in get_tree().get_nodes_in_group(NameTag.GROUP):
		var tag := node as NameTag
		if tag == null or not tag.is_visible_in_tree() or CoopSession.of(tag) != session or (drawn_only and not tag.label.visible):
			continue
		var words: Rect2 = tag.name_rect(tag.raised_px())
		var on_screen: Rect2 = tag.get_global_transform_with_canvas() * Rect2(words.position - tag.global_position, words.size)
		var from: Vector2 = world_to_hud(on_screen.position)
		rects.append(Rect2(from, world_to_hud(on_screen.end) - from))
	for node: Node in get_tree().get_nodes_in_group(CangrejoLook.GROUP):
		var crab := node as CangrejoLook
		if crab != null and crab.is_named() and CoopSession.of(crab) == session:
			var on_screen: Rect2 = crab.name_on_screen()
			var from: Vector2 = world_to_hud(on_screen.position)
			rects.append(Rect2(from, world_to_hud(on_screen.end) - from))
	return rects


## cada-flecha-su-nombre: the strips of health under the friends' names that are drawn, in HUD pixels.
func strip_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for node: Node in get_tree().get_nodes_in_group(NameTag.GROUP):
		var tag := node as NameTag
		if tag == null or not tag.is_visible_in_tree() or CoopSession.of(tag) != session or not tag.strip.visible:
			continue
		var bar: Rect2 = tag.strip_rect()
		var on_screen: Rect2 = tag.get_global_transform_with_canvas() * Rect2(bar.position - tag.global_position, bar.size)
		var from: Vector2 = world_to_hud(on_screen.position)
		rects.append(Rect2(from, world_to_hud(on_screen.end) - from))
	return rects


## The names over the friends' heads that are drawn, and their strips.
func over_head_rects() -> Array[Rect2]:
	return name_rects(true) + strip_rects()


## cada-flecha-su-nombre: what stands at the picture's edge that the false arrow steps off: the smoke, the rag, and the
## arrows to the friends with their names.
func edge_mark_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if smoke != null and smoke.shown():
		rects.append(smoke.smoke_rect())
	if rag != null and rag.shown():
		rects.append(rag.rag_rect())
	return rects + pointer_rects()


## lo-que-cambia-se-lee: and with the arrow to the raft and its picture.
func edge_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = edge_mark_rects()
	if site_arrow.shown():
		rects.append(site_arrow.arrow_rect())
	return rects


## What the arrow to a friend steps off for its own name too: the names over the heads, and the raft's arrow.
func mate_read_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = name_rects(true)
	if site_arrow.shown():
		rects.append(site_arrow.arrow_rect())
	return rects


# lo-que-cuesta: crouching in the water with too little energy to go under did nothing and said nothing. Whoever
# ran dry has to float until they get their breath, however much is back by now.
func _say_no_dive() -> void:
	var body: PlayerBody = session.body(local_peer) if is_instance_valid(session) else null
	var crouches: bool = body != null and body.intent != null and body.intent.crouch
	if crouches and not _crouched and not screen_shown and body.dive_refused():
		notice.show_line(_text.line(&"dive_tired" if body.winded else &"no_dive", CoopSession.locale_of(session)))
		said_no.emit()
	_crouched = crouches


# dicho-a-tiempo: the notice row says that this work wants the button held. primero-el-remiendo: after what the
# same tap put in, when it did.
func _say_hold() -> void:
	var after: bool = not _put_in_said.is_empty() and notice.shown_text() == _put_in_said
	notice.show_line(_hold_line(), HudNotice.AUTO_S, HudNotice.Priority.NEWS if after else HudNotice.Priority.REFUSAL)


# aqui-no: a press with nothing in reach says where what is in hand does its work, or why the ground will not have
# what the player could set up. With neither, nothing is said.
func _say_ground() -> void:
	var body: PlayerBody = prompt.body
	# At sea there is no ground to look for.
	if body == null or body.crafter == null or (session != null and session.has_left(session.peer_of(body))):
		return
	var locale: String = CoopSession.locale_of(session)
	var named: String = ""
	var why: StringName = body.crafter.hand_work.place_refusal(body) if body.crafter.hand_work != null else &""
	if not why.is_empty():
		named = ToolVerbs.held_item(body).get_display_name(locale)
	else:
		why = body.crafter.ground_refusal(body.position)
		if why.is_empty():
			return
		named = body.crafter.ground_wish().get_display_name(locale)
	var line: String = prompt.text.refusal(why, locale)
	notice.show_line(line % named if line.contains("%s") else line, HudNotice.AUTO_S, HudNotice.Priority.REFUSAL)
	said_no.emit()


# sin-soga-pero-zarpa: with a fish on the stern line it says when to let go too, or the line parts.
func _hold_line() -> String:
	var troll := prompt.target as TrollPoint
	var fish_on: bool = troll != null and troll.prompt_id_for(null) == TrollPoint.REEL_ID
	return prompt.text.line(&"hold_it_fish" if fish_on else &"hold_it", CoopSession.locale_of(session)) % InputLabels.label_for(InteractPrompt.INTERACT_ACTION, prompt.device, prompt.text, CoopSession.locale_of(session))


## What a call window keeps clear of: every HUD panel on show, the line about resting, the interact prompt while it
## shows, and the local player's figure with its mark.
func call_avoid_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = prompt_avoid_rects()
	if prompt.panel.is_visible_in_tree():
		rects.append(prompt.panel.get_global_rect())
	var figure: Rect2 = local_figure_rect()
	# dicho-a-tiempo: what the player is saying is kept clear with them, as one piece (their first
	# sight of the patrol boat and its loudhailer come at the same moment).
	var bubble: Rect2 = local_bubble_rect()
	if bubble.has_area():
		figure = figure.merge(bubble) if figure.has_area() else bubble
	if figure.has_area():
		rects.append(figure)
	# lo-que-manda-el-guardia: nor over what a friend beside the squad is saying.
	for said: Rect2 in bubble_rects():
		if said != bubble:
			rects.append(said)
	return rects


## las-letras-en-su-sitio (guardacostas-stealth "Call windows"): whom a call window keeps off while it has another
## place, in HUD pixels: the players on the island, the guards, their boat and its dinghy.
func call_body_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var player := node as PlayerBody
		if player != null and player.is_visible_in_tree() and not player.left_island and CoopSession.of(player) == session:
			rects.append(prompt.body_rect(player))
	for node: Node in get_tree().get_nodes_in_group(SquadLook.GROUP):
		var look := node as SquadLook
		var creature := look.get_parent() as Creature if look != null else null
		if creature == null or CoopSession.of(creature) != session:
			continue
		var drawn := Rect2()
		if creature.is_patrol():
			drawn = Hunt.drawn_rect(creature, true)
		elif creature.is_in_group(FreeHandle.SOLDIER_GROUP):
			drawn = Hunt.drawn_rect(creature)
		for part: Rect2 in [drawn, Hunt.drawn_rect(look.dinghy, true)] as Array[Rect2]:
			if part.has_area():
				var from: Vector2 = world_to_hud(part.position)
				rects.append(Rect2(from, world_to_hud(part.end) - from))
	return rects


## ni-lo-del-otro: everything being said, in HUD pixels, which the marks at the view's edge keep clear of:
## every speech bubble and (lo-que-manda-el-guardia) every call of the guard.
func said_rects() -> Array[Rect2]:
	return bubble_rects() + call_rects()


## ningun-nombre-tapao: the windows of what is being called out, in HUD pixels.
func call_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if call_windows != null and not call_windows.screen_shown:
		for index: int in call_windows.count():
			rects.append(call_windows.rect_of(index))
	return rects


## lo-que-cambia-se-lee: and what the friends point at and say with the wheel, on a plate.
func called_rects() -> Array[Rect2]:
	return call_rects() if party_marks == null else party_marks.plate_rects() + call_rects()


## no-ha-pasado: every speech bubble on show in this session, in HUD pixels: the player's own, a friend's and what somebody
## on the island says.
func bubble_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for node: Node in get_tree().get_nodes_in_group(SpeechBubble.GROUP):
		var bubble := node as SpeechBubble
		if bubble == null or bubble.label == null or bubble.is_queued_for_deletion() or not bubble.is_visible_in_tree() or CoopSession.of(bubble) != session:
			continue
		var speaker := bubble.get_parent() as PlayerBody
		if speaker == null or not speaker.left_island:
			rects.append(_bubble_on_hud(bubble))
	return rects


## The local player's speech bubble in HUD pixels, or an empty rect while they say nothing.
func local_bubble_rect() -> Rect2:
	if not is_instance_valid(_local_body) or not _local_body.is_inside_tree() or _local_body.left_island:
		return Rect2()
	var bubble := _local_body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return _bubble_on_hud(bubble) if bubble != null and bubble.label != null else Rect2()


func _bubble_on_hud(bubble: SpeechBubble) -> Rect2:
	var drawn: Rect2 = bubble.screen_rect()
	var from: Vector2 = world_to_hud(drawn.position)
	return Rect2(from, world_to_hud(drawn.end) - from)


## The local player's drawn figure in HUD pixels, from its feet to its head and the mark over it, or an
## empty rect without a player on the island.
func local_figure_rect() -> Rect2:
	if not is_instance_valid(_local_body) or not _local_body.is_inside_tree() or _local_body.left_island:
		return Rect2()
	var canvas: Transform2D = _local_body.get_global_transform_with_canvas()
	var feet: Vector2 = world_to_hud(canvas.origin)
	var head: Vector2 = world_to_hud(canvas * Vector2(0.0, PlayerPose.OFFSET.y))
	var rect := Rect2(Vector2(roundf(feet.x) - FIGURE_HALF_PX, roundf(head.y)), Vector2(FIGURE_HALF_PX * 2.0, roundf(feet.y) - roundf(head.y)))
	if marks.has_marker(_local_body):
		rect = rect.merge(marks.marker_rect(_local_body))
	return rect


## el-paso-parejo: every PanelContainer under this HUD in tree order, shown or not and of any look, but
## those of the prompt, the craft list and the sign note. The list is kept and walked again after a
## PanelContainer has entered or left the tree; while the HUD is out of the tree nobody tells it of
## changes, so it is walked each time.
func panel_boxes() -> Array[PanelContainer]:
	if _boxes_stale or not is_inside_tree():
		_boxes.clear()
		_collect_boxes(self)
		_boxes_stale = not is_inside_tree()
	return _boxes


func _collect_boxes(node: Node) -> void:
	for child: Node in node.get_children():
		if child == prompt or child == craft_list or child == sign_note:
			continue
		# A box half way out of the tree has already said it left, so it must not be kept.
		if child is PanelContainer and child.is_inside_tree() == is_inside_tree():
			_boxes.append(child as PanelContainer)
		_collect_boxes(child)


func _enter_tree() -> void:
	_boxes_stale = true
	get_tree().node_added.connect(_on_tree_changed)
	get_tree().node_removed.connect(_on_tree_changed)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_on_tree_changed)
	get_tree().node_removed.disconnect(_on_tree_changed)
	_boxes_stale = true


# A window box came or went somewhere in the tree. A box is always dropped before it can be freed:
# leaving the tree is told first.
func _on_tree_changed(node: Node) -> void:
	if node is PanelContainer:
		_boxes_stale = true


## ultima-vuelta: the language was changed in the middle of a run: what is written once, or only while the run goes
## on, is written again now. What was already said (a notice, a bubble, a note), or waits its turn on
## the notice row, keeps its words.
func say_again() -> void:
	if not is_instance_valid(session):
		return
	if strip != null:
		strip.refresh()
	refresh()
	if companion_badges != null:
		companion_badges.refresh()
	if storm_bar != null:
		storm_bar.step()
	for bar: Node in get_tree().get_nodes_in_group(BossBar.GROUP):
		bar.call(&"step")
	# The libreta's card and the quick-chat dial.
	for piece: Node in get_children():
		if piece.has_method(&"say_again"):
			piece.call(&"say_again")
	var at_sea: Node = viewer_crossing_hud()
	if at_sea != null:
		at_sea.call(&"say_again")


func refresh() -> void:
	if _letters != Letra.size:
		_dress()
	var locale: String = CoopSession.locale_of(session)
	clock.show_climate(session.climate, _text, locale, phase_label)
	# mareas (ui-shell "Tide mark"): the tide beside the clock, on an island.
	TideMark.refresh_on(self, session, clock.get_parent() as Control, session.view_off_island(local_peer))
	refresh_objective(locale)
	refresh_journey(locale)
	refresh_raft(locale)
	site_arrow.held = screen_shown or list_open
	site_arrow.tick()
	teammate_pointers.held = site_arrow.held
	if smoke != null:
		smoke.held = site_arrow.held
		smoke.tick(get_process_delta_time())
	if rag != null:
		rag.held = site_arrow.held
		rag.tick(get_process_delta_time())
	if craft_work != null:
		craft_work.held = screen_shown
		craft_work.tick()
	teammate_pointers.tick(get_process_delta_time())
	if party_marks != null:
		party_marks.held = site_arrow.held or staged
		party_marks.screen_shown = screen_shown
		party_marks.tick(get_process_delta_time())
	# lo-justo: the open quick-chat dial stands where the prompt is drawn. Hidden, not put away: a hold
	# under way goes on.
	if not staged:
		# con-un-ojo-abierto: nor over somebody lying down, whose every key gets them up. las-letras-en-su-sitio: alone
		# too, where there is no dial: it stood in the picture that darkens as they fall asleep. primero-lo-que-pasa: nor
		# while the light comes back, with the sleeper still drawn through its letters; its button works from the start.
		var dials: bool = wheel != null and wheel.visible
		var lies: bool = _local_body != null and (_local_body.rest_state != 0 or eyes_shut())
		prompt.modulate.a = 0.0 if dials or lies else 1.0
	# lo-prometido: a note waits under the libreta too (with friends the run goes on behind it).
	note_label.cover(sign_note.is_open() or (pause_menu != null and pause_menu.visible and pause_menu.view != null))
	# en-alta-mar, el-aviso-primero: while a danger is called at sea its warning is the one thing to read.
	if meter_voices != null:
		meter_voices.held = screen_shown or danger_called()
	if written_sounds != null:
		written_sounds.held = screen_shown
	refresh_weather()
	refresh_watching()
	_refresh_fall(locale)
	_refresh_deck_fall(locale)
	if solo:
		return
	var others: Array[int] = []
	for peer_id: int in session.peers_by_place():
		if peer_id != local_peer:
			others.append(peer_id)
	# A host playing alone has no teammate yet: no empty window in the corner.
	teammates_panel.visible = not others.is_empty()
	while _teammates.get_child_count() > others.size():
		var extra := _teammates.get_child(_teammates.get_child_count() - 1)
		_teammates.remove_child(extra)
		extra.queue_free()
	while _teammates.get_child_count() < others.size():
		_teammates.add_child(TEAMMATE_SCENE.instantiate())
	var errands: Dictionary[int, String] = _mates_errands(locale)
	var gasoline := session.get_node_or_null(NodePath(SinGasolina.NODE_NAME)) as SinGasolina
	for i: int in others.size():
		var player := session.body(others[i])
		var state := state_word(player, session.is_dropped(others[i]), session.is_silent(others[i]))
		if state == TeammateBlock.TAKEN_WORD:
			state = Habla.t(state, player.is_woman())
			if gasoline != null and gasoline.waits(player) and gasoline.left_s(player) > 0.0:
				state = "%s %d s" % [state, ceili(gasoline.left_s(player))]
		elif state.is_empty():
			state = away_word(session, others[i], local_peer)
		var block := _teammates.get_child(i) as TeammateBlock
		block.show_teammate(session.player_name(others[i]), player.meters.health, state, player.look_slot, errands.get(others[i], ""))
		# Thirst is already replicated to every peer (player.tscn's synchronizer): nothing new is sent.
		block.show_thirst(player.meters.thirst, not player.meters.dead)


# cada-cual-lo-suyo: what each teammate is sent for, read again every ERRANDS_EVERY_MS.
func _mates_errands(locale: String) -> Dictionary[int, String]:
	var now: int = Time.get_ticks_msec()
	if _errands_at_ms < 0 or now - _errands_at_ms >= ERRANDS_EVERY_MS:
		_errands_at_ms = now
		_errands = Objective.errands(session, local_peer, _text, locale)
	return _errands


# la-piedra (player-movement "Falling off a cliff"): the local player fell off a cliff since the last
# refresh: one line on the notice row and a splash (the hit sound comes with the health). The host
# counts every fall and tells the other peers, so a client hears of its own from the host.
func _refresh_fall(locale: String) -> void:
	var body := session.body(local_peer) if session != null else null
	if body == null:
		_falls_seen = 0
		return
	if body.falls > _falls_seen:
		_say_fall(&"cliff_fall", HudNotice.AUTO_S, locale)
		AudioManager.play_sfx(&"big_splash")
	_falls_seen = body.falls


# el-casco-por-dentro (player-movement "Rotten deck plates"): the wreck's deck gave under the local
# player since the last refresh: one line that says what the plate does and how to cross it (its
# sounds come from its cell, WorldSounds). An island whose keeper this HUD has not read starts over.
func _refresh_deck_fall(locale: String) -> void:
	var keeper := DeckKeeper.of(session)
	var id: int = keeper.get_instance_id() if keeper != null else 0
	var falls: int = keeper.falls_of(local_peer) if keeper != null else 0
	if falls > (_deck_falls_seen if id == _deck_id else 0):
		_say_fall(&"deck_fall", HudNotice.SHOW_S, locale)
	_deck_id = id
	_deck_falls_seen = falls


# A fall's line, which waits its turn when that fall is what the medal saved them from (la-medalla-avisa).
func _say_fall(key: StringName, seconds: float, locale: String) -> void:
	var saved: bool = notice.has_line(_text.line(&"medal_raised", locale))
	notice.show_line(_text.line(key, locale), seconds, HudNotice.Priority.NEWS if saved else HudNotice.Priority.ALERT)


## hud-clarity, ui-shell "Objective row": the local player's goal under the clock and the journey row,
## hidden while a sign note is open (or another paper card covers it, la-travesia) or a screen is
## over the run, and when no goal applies.
func refresh_objective(locale: String) -> void:
	var goal := Objective.Goal.new()
	if not screen_shown:
		goal = Objective.from(session, local_peer, objective_layout(), _text, locale)
	_guide_arrow(goal)
	if paper_over_rows():
		goal = Objective.Goal.new()
	objective_row.show_line(goal.line, goal.step in [Objective.Step.FALLEN, Objective.Step.RAISE, Objective.Step.CAPTIVE, Objective.Step.FREE, Objective.Step.WATCHED])


# no-ha-pasado: while the goal sends the player under a roof the arrow leads there, never away to the raft;
# la-otra-salida: nor away from the other way off the goal is about.
func _guide_arrow(goal: Objective.Goal) -> void:
	site_arrow.sheltering = Objective.SHELTER_STEPS.has(goal.step) or goal.cell != TerrainQuery.NO_CELL
	site_arrow.shelter = session.to_global(IslandLayout.cell_center(goal.cell)) if goal.cell != TerrainQuery.NO_CELL else Vector2.INF
	site_arrow.marks = goal.step == Objective.Step.STORM_ROOF


## la-libreta-contesta: the libreta page asks what still stands between the viewer and the sea.
func way_out_lines() -> PackedStringArray:
	return WayOut.lines(session, local_peer, objective_layout(), _text, CoopSession.locale_of(session))


## el-recetario: what the viewer's player can make on the ground, or `at_bench`, and what it asks for,
## for the libreta page.
func recipe_lines(at_bench: bool) -> PackedStringArray:
	var player: PlayerBody = session.body(local_peer) if session != null else null
	if player == null or session.off_island(local_peer):
		return PackedStringArray()
	return Recetario.lines(player, at_bench, _text, CoopSession.locale_of(session))


## lo-armado-cumple: what each of the ground's recipes of `recipe_lines` is for, in the same order.
func recipe_notes() -> PackedStringArray:
	var player: PlayerBody = session.body(local_peer) if session != null else null
	if player == null or session.off_island(local_peer):
		return PackedStringArray()
	return Recetario.about(player, false, CoopSession.locale_of(session))


## la-travesia, ui-shell "Journey row": the miles and the stops for the island the party is on, with
## the viewer's crossing's progress while one runs. Hidden, like the objective row, while a paper
## note covers it (`paper_over_rows`) or a screen is over the run.
func refresh_journey(locale: String) -> void:
	var uncovered: bool = not screen_shown and not paper_over_rows()
	journey_row.show_journey(journey_index(), journey_progress(), _text, locale)
	# que-se-vea-de-lejos: large letters leave no row for the miles; a new act's name takes the clock's while it is said.
	journey_row.visible = uncovered and (not Letra.is_large() or journey_row.announcing())
	clock.words_shown(not Letra.is_large() or not journey_row.visible)
	top_window.size.y = TOP_WINDOW_PX if uncovered or Letra.is_large() else CLOCK_WINDOW_PX


## The share (0 to 1) of the viewer's crossing gone by as the journey counts it, negative ashore.
## A crossing to or from an off-graph cay (the secret cay) is no leg of the journey: it reads 0
## from start to end, so the miles stay at the island left and the track's marker does not sail.
func journey_progress() -> float:
	var sea: Node = viewer_crossing_hud()
	if sea == null:
		return -1.0
	return 0.0 if crossing_off_journey() else float(sea.call(&"progress"))


## Whether a crossing that leaves now is off the journey: the party stands on an off-graph island
## (the history's current entry, the same on every peer), or the island this one leads to
## (the island keeper's `next_id`) is an off-graph layout. Read by name, as `objective_layout` is.
func crossing_off_journey() -> bool:
	var travel: Node = session.get_node_or_null(TRAVEL_NAME) if is_instance_valid(session) else null
	if travel == null:
		return false
	var history := travel.get(&"history") as IslandHistory
	if history != null and not history.entries.is_empty() and history.entries.back().off_graph:
		return true
	if not travel.has_method(&"next_id") or not is_instance_valid(travel.get(&"island")):
		return false
	var next: StringName = travel.call(&"next_id")
	var layout := GameState.content.get_entry(&"islands", next) as IslandLayoutData if not next.is_empty() else null
	return layout != null and layout.off_graph


## Whether a paper note covers the rows under the clock: the sign note, or any paper card another
## piece put on this HUD whose rect reaches into the rows' band (the libreta's card while it keeps
## the sign note's place; under the rows it covers nothing. Asked by name, `is_showing` and
## `card_rect`, so this HUD does not depend on it).
func paper_over_rows() -> bool:
	return sign_note.is_open() or under_paper(LARGE_ROWS_BAND if Letra.is_large() else ROWS_BAND)


## con-ojos-frescos: whether a paper open over the run (a sign's note, the libreta's card, the night sky) lies on
## `rect`, in HUD pixels. A small piece of the top gives way whole: half a dial at a paper's edge says nothing.
func under_paper(rect: Rect2) -> bool:
	if sign_note.is_open() and sign_note.card_rect().intersects(rect):
		return true
	for child: Node in get_children():
		if child == sign_note or not child.has_method(&"card_rect") or not child.has_method(&"is_showing") or not child.call(&"is_showing"):
			continue
		# como-lo-traes: a page of the libreta that waits for a list to close is not drawn, so it lies on nothing.
		if not (child as CanvasItem).visible:
			continue
		if (child.call(&"card_rect") as Rect2).intersects(rect):
			return true
	return false


# como-lo-traes: whether the note at the top, or a paper, lies on `rect`, in HUD pixels. que-se-vea-de-lejos: with large
# letters the rows of the meters reach down to a boss's window and to what is written at sea, and a goal may reach them.
func _under_the_top(rect: Rect2) -> bool:
	if (note_label.visible and not note_label.is_covered() and note_label.get_global_rect().intersects(rect)) or under_paper(rect):
		return true
	return Letra.is_large() and _written_over().any(func(box: Rect2) -> bool: return box.intersects(rect))


# The goal's row, the windows of the crossing, the flag that a danger hangs outside its own, and the bars of the bosses
# that are on show.
func _written_over() -> Array[Rect2]:
	var rects: Array[Rect2] = _outside_rects() + _boss_rects()
	var at_sea: Node = viewer_crossing_hud()
	var flag: Rect2 = at_sea.call(&"flag_rect") if at_sea != null and at_sea.has_method(&"flag_rect") else Rect2()
	if flag.has_area():
		rects.append(flag)
	if objective_row.is_visible_in_tree():
		rects.append(objective_row.get_global_rect())
	return rects


## The index (1-based) of the island the party is on: the island keeper's history, the same on every
## peer; 1 without a keeper (a bare session).
func journey_index() -> int:
	var travel: Node = session.get_node_or_null(TRAVEL_NAME) if is_instance_valid(session) else null
	var history := travel.get(&"history") as IslandHistory if travel != null else null
	return history.current_index() if history != null else 1


## en-alta-mar: whether a cutter bears down on the crossing the viewer rides (tests ask it).
func cutter_bears_down() -> bool:
	var at_sea: Node = viewer_crossing_hud()
	return at_sea != null and at_sea.has_method(&"cutter_bears_down") and at_sea.call(&"cutter_bears_down") == true


## el-aviso-primero: whether a danger is called on the crossing the viewer rides, a cutter's included
## (the libreta's card asks it by name).
func danger_called() -> bool:
	var at_sea: Node = viewer_crossing_hud()
	return at_sea != null and at_sea.has_method(&"danger_called") and at_sea.call(&"danger_called") == true


## lo-que-falta-por-decir: whether the viewer has other things to look at than a page: they lie on the ground
## with seconds left, or swim out on a crossing (the libreta's card asks it by name: its page waits).
func viewer_in_trouble() -> bool:
	var viewer: PlayerBody = session.body(local_peer) if is_instance_valid(session) else null
	if viewer != null and viewer.downed and not viewer.meters.dead:
		return true
	var at_sea: Node = viewer_crossing_hud()
	return at_sea != null and at_sea.has_method(&"viewer_swims") and at_sea.call(&"viewer_swims") == true


## primero-lo-que-pasa: whether the viewer's eyes are closed, closing or opening (the libreta's card asks it by name).
func eyes_shut() -> bool:
	return is_instance_valid(session) and RestKeeper.eyes_shut(session)


## lo-justo: the top of the notice row and what lies on it now, which a page at the foot of the view stands over
## (asked by name).
func foot_y() -> float:
	return notice.top_y()


## lo-justo: whether a window the player opened (the crafting list, the item's card, the quick-chat dial;
## la-primera-pagina: a talk, a trade, any window they choose in) lies over `place`, where a page of the
## libreta would be: the page waits for it, asked by name. A sign's note holds it wherever it lies, and so does
## the run menu with its map, which stops nothing in co-op.
func opened_over(place: Rect2) -> bool:
	if not input_open() or sign_note.is_open():
		return true
	var opened: Array[Rect2] = []
	for id: int in _open_lists:
		var window := instance_from_id(id) as Control
		if window != null and window.is_visible_in_tree() and window.has_method(&"panel_rect"):
			opened.append(window.call(&"panel_rect"))
	if craft_list.panel.is_visible_in_tree():
		opened.append(craft_list.panel.get_global_rect())
	if strip.card != null and strip.card.is_visible_in_tree():
		opened.append(strip.card.panel.get_global_rect())
	if wheel != null and wheel.visible:
		opened.append(wheel.area())
	return opened.any(func(window: Rect2) -> bool: return window.intersects(place))


## la-primera-pagina: whether an interact press now has something to do: what the prompt names, or a note
## or a window that takes it, the run menu too (asked by name: a page of the libreta is not put away by such a
## press). primero-lo-que-pasa: nor by the one that gets a sleeper up.
func press_is_taken() -> bool:
	return not input_open() or list_open or prompt.offers_press() or (is_instance_valid(_local_body) and (_local_body.hud_holds_interact or _local_body.rest_state != 0))


## The crossing HUD of the crossing the local player rides now, or null ashore.
func viewer_crossing_hud() -> Node:
	if not is_instance_valid(session) or not is_inside_tree():
		return null
	for node: Node in get_tree().get_nodes_in_group(CROSSING_HUD_GROUP):
		if CoopSession.of(node) == session and node.has_method(&"shown_to_viewer") and node.call(&"shown_to_viewer"):
			return node
	return null


## la-travesia, ui-shell "Raft chip": the raft's state under the meters window, following its
## bottom edge and its width; hidden with no raft and while a screen is over the run.
func refresh_raft(locale: String) -> void:
	var source: Array[Node] = []
	var readout: RaftReadout = null if screen_shown else RaftChip.find(session, _text, locale, CROSSING_HUD_GROUP, source)
	var window: Rect2 = meters.panel_rect()
	raft_chip.show_readout(readout, source[0] if not source.is_empty() else null, Vector2(window.position.x, window.end.y + RAFT_CHIP_GAP_PX), window.size.x)
	var no_raft: bool = readout == null and not screen_shown and not screen_covered() and not session.has_left(local_peer) and session.get_node_or_null(RaftChip.RAFT_NAME) == null
	landing_wear.step(get_process_delta_time(), readout, not source.is_empty(), no_raft)
	storm_toll.step(get_process_delta_time(), session, local_peer)
	if not screen_shown and not screen_covered():
		landing_wear.say(notice, _text, locale)
		storm_toll.say(notice, _text, locale)
	_stack_under_meters()
	# con-ojos-frescos: what a window opened over the left column would cut in two goes whole while it is open. Its
	# place stays, or the next one would move up into the cut.
	var windows: Array[Rect2] = _opened_windows()
	if not staged:
		raft_chip.modulate.a = 0.0 if _is_cut(raft_chip.get_rect(), windows) else 1.0
	if companion_badges != null:
		companion_badges.hide_under(windows)
	# ultima-vuelta: an open window's foot would cut the first row of a line of two.
	var cut: bool = windows.any(func(window: Rect2) -> bool: return window.end.y > HudNotice.two_rows_y())
	notice.low_foot_y = strip.item_line_foot() if cut and strip != null else 0.0
	if strip != null:
		strip.hide_item_line(notice.stands_low())


# The raft's window under the meters' one, and the companions' under both. una-vuelta-mas: again when the meters'
# window changes, which takes its rows after this HUD has looked: the raft's window covered a new row for a frame.
func _stack_under_meters() -> void:
	var window: Rect2 = meters.panel_rect()
	raft_chip.position = Vector2(window.position.x, window.end.y + RAFT_CHIP_GAP_PX)
	if companion_badges != null:
		var above: float = raft_chip.position.y + raft_chip.size.y if raft_chip.visible else window.end.y
		companion_badges.place(Vector2(window.position.x, above + RAFT_CHIP_GAP_PX), window.size.x)


# The windows open over the run: the crafting list, a trade, a set piece, a raft's locker, a choice.
func _opened_windows() -> Array[Rect2]:
	var opened: Array[Rect2] = []
	if craft_list.is_open():
		opened.append(CraftList.window())
	for id: int in _open_lists:
		var window := instance_from_id(id) as HudHoldPanel
		if window != null and window.is_visible_in_tree():
			opened.append(window.panel_rect())
	return opened


static func _is_cut(place: Rect2, windows: Array[Rect2]) -> bool:
	return windows.any(func(window: Rect2) -> bool: return window.intersects(place))


## The island whose launch line the objective row reads: `island_layout`, else the current island.
## Read by name, as StructureLook reads its island: IslandTravel's script names the island, which
## preloads the palm and raft scenes whose look names the session, so naming the class here would
## load them in a cycle.
func objective_layout() -> IslandLayoutData:
	if island_layout != null:
		return island_layout
	var travel: Node = session.get_node_or_null(TRAVEL_NAME)
	var island: Variant = travel.get(&"island") if travel != null else null
	if not is_instance_valid(island):
		return null
	return (island as Object).get(&"layout") as IslandLayoutData


## What the weather window holds, one thing at a time. la-cuenta-no-se-tapa: first what is running out, whatever
## the sky does meanwhile: (el-ciclon) the hurricane's countdown while it is warned ("Ciclón 2:00"), then
## (las-noventa-millas) the time the final bar's sand has left ("Sube la marea 3:00"). Then (art-mood-pass D5) the
## current weather's own name, in the session's language, while that weather is not clear (a squall: "Turbonada" or
## "Squall"), the squall forecast's hint, the last tide's last word once there is nothing left to count, (el-norte)
## the island's norte level ("Mar picado", "Norte nublado", "Norte duro"), and last (el-alisio) the name of a wind
## that fills a sail ("Brisa").
func refresh_weather() -> void:
	var locale: String = CoopSession.locale_of(session)
	# al-agua: the bar's tide is no news to a player who has left it.
	var tide: String = flood_watch.hint(locale) if flood_watch != null and not session.view_off_island(local_peer) else ""
	if not _fits_by_the_crew(tide):
		tide = flood_watch.hint(locale, true)
	var shown: String = hurricane_watch.hint(locale) if hurricane_watch != null else ""
	if shown.is_empty() and flood_watch != null and flood_watch.is_counting():
		shown = tide
	if shown.is_empty():
		shown = weather_name(session.climate.weather_id, locale)
	if shown.is_empty() and squall_forecast != null:
		shown = squall_forecast.hint(locale)
	if shown.is_empty():
		shown = tide
	if shown.is_empty() and norte_watch != null:
		shown = norte_watch.hint(locale)
	if shown.is_empty():
		shown = wind_name(session.climate.weather_id, locale)
	# la-pantalla-responde: the window drops in, pops at another name and thins out; a countdown runs still.
	if shown.is_empty():
		HudGhost.leave(weather_panel, Vector2.UP)
	elif not weather_panel.visible or not HudPop.only_digits_moved(weather_label.text, shown):
		HudPop.play(weather_panel, HudPop.POP, Vector2.UP)
	weather_label.text = shown
	if _weather_for != _weather_fits_in():
		_dress_weather()
	weather_panel.visible = not shown.is_empty()


# lo-que-no-cupo: whether the weather's window with `words` in it ends before the friends' window. "Sube la marea 2:30"
# did not, and the last of its numbers went under it.
func _fits_by_the_crew(words: String) -> bool:
	if not teammates_panel.visible:
		return true
	var font: Font = weather_label.get_theme_font(&"font")
	var wide: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, weather_label.get_theme_font_size(&"font_size")).x
	wide += weather_panel.get_theme_stylebox(&"panel").get_minimum_size().x
	return weather_panel.position.x + wide + CLEAR_PX <= teammates_panel.position.x


## The name of weather `weather_id` in `locale`, or "" when it is clear or unknown.
static func weather_name(weather_id: StringName, locale: String) -> String:
	var weather := GameState.content.get_entry(&"weather", weather_id) as WeatherData if not weather_id.is_empty() else null
	if weather == null or weather.is_clear:
		return ""
	return Habla.both(weather.name_es, weather.name_en, locale)


## el-alisio: the name of weather `weather_id` in `locale` when it is clear and sails work in it (the
## trade wind: "Brisa" or "Trade wind"), because it opens the sail's route; "" otherwise.
static func wind_name(weather_id: StringName, locale: String) -> String:
	var weather := GameState.content.get_entry(&"weather", weather_id) as WeatherData if not weather_id.is_empty() else null
	if weather == null or not weather.is_clear or not weather.sails_work:
		return ""
	return Habla.both(weather.name_es, weather.name_en, locale)


## The teammate rows, top to bottom ("Papo 0 Cayó"): each block's name, health and state word.
func teammate_rows() -> Array[String]:
	var texts: Array[String] = []
	for child: Node in _teammates.get_children():
		texts.append((child as TeammateBlock).summary())
	return texts


## The teammate blocks, top to bottom (hud-window-kit design D7).
func teammate_blocks() -> Array[TeammateBlock]:
	var blocks: Array[TeammateBlock] = []
	for child: Node in _teammates.get_children():
		blocks.append(child as TeammateBlock)
	return blocks


## Whom the local player watches, worked out again, and the HUD that goes with it: the line in the
## bottom band, the watched teammate's meters, the strip hidden. Back to the own meters and strip
## when watching ends.
func refresh_watching() -> void:
	if session == null:
		return
	# body-tells "Death moment": the view rests on the local player's own body for a beat first.
	if body_tells != null and body_tells.holds_view():
		return
	spectate.update()
	var target: PlayerBody = spectate.watched()
	var shown: SurvivalMeters = target.meters if target != null else (_local_body.meters if is_instance_valid(_local_body) else null)
	if shown != null and meters.shown() != shown:
		meters.bind(shown)
	strip.set_watching(target != null)
	watching_panel.visible = target != null and not screen_shown
	if target != null:
		var locale: String = CoopSession.locale_of(session)
		watching_label.text = _text.line(&"crab_near", locale) % session.player_name(session.peer_of(target)) if is_instance_valid(spectate.crab) else watching_text(_text, session.player_name(session.peer_of(target)), spectate.watched_dropped(), device, locale, spectate.has_choice())


## ni-la-flecha: whose meters are in the window: the teammate that a dead player watches, or else the local player.
func metered_body() -> PlayerBody:
	if spectate.active():
		return spectate.watched()
	return session.body(local_peer) if is_instance_valid(session) else null


## The spectator's line: "Mirando a: Papo  [A] [D] Cambiar", the keys for `input_device`, and
## "(desconectado)" after a disconnected teammate's name. de-a-dos: no keys without a `choice`: with one friend
## alive there is nobody else to watch.
static func watching_text(text: HudText, watched_name: String, dropped: bool, input_device: InputLabels.Device, locale: String = Habla.locale, choice: bool = true) -> String:
	var who: String = text.line(&"watching_dropped" if dropped else &"watching", locale) % watched_name
	if not choice:
		return who
	if TouchNames.glass():
		return "%s  %s" % [who, text.line(&"watch_keys", locale) % [TouchNames.letter(&"left"), TouchNames.letter(&"right")]]
	# The walk keys on a keyboard, the D-pad on a gamepad (the walk actions name the stick there).
	var keyboard: bool = input_device == InputLabels.Device.KEYBOARD
	var keys: String = text.line(&"watch_keys", locale) % [
		InputLabels.label_for(SPECTATE_PREV[0] if keyboard else SPECTATE_PREV[2], input_device, text, locale),
		InputLabels.label_for(SPECTATE_NEXT[0] if keyboard else SPECTATE_NEXT[2], input_device, text, locale),
	]
	return "%s  %s" % [who, keys]


## +1 when `event` presses a "step to the next teammate" key, -1 for "previous", else 0. Stick
## motion never counts.
static func spectate_step(event: InputEvent) -> int:
	if event is InputEventJoypadMotion:
		return 0
	for action: StringName in SPECTATE_NEXT:
		if event.is_action_pressed(action):
			return 1
	for action: StringName in SPECTATE_PREV:
		if event.is_action_pressed(action):
			return -1
	return 0


# A spectate key steps the view while the local player watches; true when it did.
func _step_spectate(event: InputEvent) -> bool:
	if not spectate.active() or not input_open() or is_instance_valid(spectate.crab):
		return false
	var direction: int = spectate_step(event)
	if direction == 0:
		return false
	spectate.cycle(direction)
	refresh_watching()
	return true


# A rejoined player took back its body (coop-reconnect): if that is this peer, it is now the
# local player, with no tag and its meters in the panel. A watched teammate's rebind turned its
# camera off: the view turns it on again at once.
# los-restos: the raft came ashore but the landing took it apart; what was left lies on the site.
func _on_raft_salvaged() -> void:
	if is_instance_valid(session):
		notice.show_line(_text.line(&"raft_salvaged", CoopSession.locale_of(session)), SALVAGE_NOTICE_S, HudNotice.Priority.ALERT)


# el-que-vuelve: a teammate died; the living read whether they may come back once the moment has passed
# (al-caido-lo-suyo: also when they may not).
func _on_moment(peer_id: int, dead: bool) -> void:
	if solo or not dead or peer_id == local_peer:
		return
	await get_tree().create_timer(RETURN_WORD_AFTER_S, false).timeout
	if not is_instance_valid(session) or not is_instance_valid(_local_body) or _local_body.meters.dead:
		return
	var friend := session.body(peer_id)
	if friend == null or not friend.meters.dead:
		return
	var may: bool = ComeBack.waits(friend)
	# From the last island a restart after a capture can still bring them back: nothing is said for sure. And nobody
	# watches from a game that is gone.
	if session.is_dropped(peer_id) or (may and not ComeBack.has_landing(session)):
		return
	_say_return(&"friend_returns_next" if may else &"friend_returns_no_more", session.player_name(peer_id))


# el-que-vuelve: who came back with this landing.
func _on_friends_back(peers: Array[int]) -> void:
	for peer_id: int in peers:
		_crabs_said.erase(peer_id)
		if peer_id == local_peer:
			_say_return(&"returned_self")
		else:
			_return_lines.append(_back_line(session.player_name(peer_id)))


# la-tropa-entera: that the friend `named` came back, in the words for how this player is now: they are chosen again as the
# line is said (`_say_returns`), and whoever fell or got up meanwhile reads what holds.
func _back_line(named: String) -> String:
	var key: StringName = &"returned_friend_down" if _is_down() else &"returned_friend"
	if is_instance_valid(_local_body) and _local_body.meters.dead:
		key = &"returned_friend_watched"
	elif _is_down() and Journey.is_last(ConditionCheck.journey_index_of(_local_body)):
		# There is no water to look for on the last cay.
		key = &"returned_friend_down_last"
	var line: String = _text.line(key, CoopSession.locale_of(session)) % named
	_back_of[line] = named
	return line


## al-caido-lo-suyo: `riders` reached the next island while this peer's player is still on this one, and those of them
## on the ground will need a drink from whoever lands after.
func friends_across(riders: Array[int]) -> void:
	if solo or not is_instance_valid(_local_body) or _local_body.meters.dead or session.off_island(local_peer) or ComeBack.ends_here(session):
		return
	for peer_id: int in riders:
		var friend := session.body(peer_id)
		if friend != null and not friend.captive and friend.meters.downed and not friend.meters.dead:
			_say_return(&"friend_across_down", session.player_name(peer_id))


func _is_down() -> bool:
	return is_instance_valid(_local_body) and (_local_body.meters.downed or _local_body.meters.last_stand) and not _local_body.meters.dead


# de-cangrejo: the others read it once for each death.
func _on_crab_came(peer_id: int) -> void:
	if peer_id == local_peer or _crabs_said.has(peer_id):
		return
	_crabs_said.append(peer_id)
	_say_return(&"crab_came", session.player_name(peer_id))


# el-polizon: somebody joined the run. They read where they are and what they bring; the others, who came.
func _on_arrived(peer_id: int, how: Llegadas.How, nth: int, brought: bool) -> void:
	var words: LlegadasTuning = LlegadasTuning.standard()
	var locale: String = CoopSession.locale_of(session)
	if peer_id != local_peer:
		_return_lines.append(words.of_them(how, nth, session.player_name(peer_id), locale))
		return
	_return_lines.append(words.of_self(how, locale, _only_friend()))
	if brought:
		_return_lines.append(LlegadasTuning.in_locale(words.gift_line, locale))


# quien-fue: the name of the one other living player of the run, "" with none or more.
func _only_friend() -> String:
	var others: Array[int] = session.peer_ids().filter(func(peer_id: int) -> bool: return peer_id != local_peer and not session.body(peer_id).meters.dead)
	return session.player_name(others[0]) if others.size() == 1 else ""


## quien-fue: `peer_ids` have just left the island by some route. Whoever is alive and still on it reads who, once: not
## when the raft's note (SandbarIsland) or the line of the heading that holds (RumboWords) has just named them.
func tell_who_left(peer_ids: Array[int]) -> void:
	if peer_ids.is_empty() or peer_ids.has(local_peer) or session.off_island(local_peer):
		return
	if not is_instance_valid(_local_body) or _local_body.meters.dead:
		return
	var locale: String = CoopSession.locale_of(session)
	var names := PackedStringArray()
	for peer_id: int in peer_ids:
		names.append(session.player_name(peer_id))
		# Too late to run for it.
		notice.drop_line(RouteRefusal.line(RouteRefusal.GOING, StringName(names[-1]), 0, _text, locale))
	var who: String = RouteStay.said(names, locale)
	var more: bool = names.size() > 1
	# The note's time runs out behind closed eyes; the row's does not.
	var resting := session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	if (resting == null or not resting.sleeps_on()) and NoteLabel.shows(session, _text.line(&"left_behind_more" if more else &"left_behind", locale) % who):
		return
	if more or rumbo_words.named_left != peer_ids[0]:
		_say_return(&"gone_without_you_more" if more else &"gone_without_you", who)
		_left_said = _return_lines[-1]


# sin-gasolina: the coast guard rowed a friend away; whoever it took reads the wait instead.
func _on_rowed_away(peer_id: int, nth: int) -> void:
	if peer_id != local_peer:
		_return_lines.append(SinGasolinaTuning.standard().of_gone(nth, session.player_name(peer_id), CoopSession.locale_of(session)))


# sin-gasolina: the coast guard set somebody ashore again.
func _on_set_ashore(peer_id: int, nth: int, jabita: bool) -> void:
	var words: SinGasolinaTuning = SinGasolinaTuning.standard()
	var locale: String = CoopSession.locale_of(session)
	_return_lines.append(words.of_self(nth, locale) if peer_id == local_peer else words.of_them(nth, session.player_name(peer_id), locale))
	if jabita and peer_id == local_peer:
		_return_lines.append(words.of_jabita(locale, session.way_of("unidad_jabita", LineWays.count(words.jabita_line))))


# agua-con-azucar: the whole party was sent back, and the station's cook sent nobody off empty-handed.
func _on_back_from_the_station() -> void:
	var words: SinGasolinaTuning = SinGasolinaTuning.standard()
	var locale: String = CoopSession.locale_of(session)
	if is_instance_valid(_local_body) and not _local_body.meters.dead:
		# What was taken from them is on the row already: it is read first.
		if _return_lines.is_empty() and notice.shown_priority() == HudNotice.Priority.ALERT:
			_return_said = notice.shown_text()
			_return_left_s = RETURN_READ_S
		_return_lines.append(words.of_party(locale, session.way_of("unidad_pan", LineWays.count(words.party_line))))
		_return_lines.append(words.of_jabita(locale, session.way_of("unidad_jabita", LineWays.count(words.jabita_line))))


func _say_return(key: StringName, named: String = "") -> void:
	var line: String = _text.line(key, CoopSession.locale_of(session))
	_return_lines.append(line if named.is_empty() else line % named)


# Said one at a time once the landing's black is gone. An alert on show (the fork ahead) is said after. One that
# comes on top of a line nobody has had time to read does not lose it: the line is said once more.
func _say_returns(delta: float = 0.0) -> void:
	if _return_left_s > 0.0:
		if notice.shown_text() == _return_said:
			_return_left_s -= delta
		else:
			if not _return_again and notice.shown_priority() == HudNotice.Priority.ALERT:
				_return_lines.push_front(_return_said)
				_return_again = true
			_return_left_s = 0.0
	# quien-fue: "left without you" is no news to whoever has left too, or died.
	if is_instance_valid(session) and (session.off_island(local_peer) or not is_instance_valid(_local_body) or _local_body.meters.dead):
		_return_lines.erase(_left_said)
	if _return_lines.is_empty() or screen_covered() or notice.shown_priority() > HudNotice.Priority.ALERT:
		return
	if notice.shown_priority() == HudNotice.Priority.ALERT:
		if notice.shown_text() == _return_said:
			return
		# una-pagina-tras-otra: a page nobody has read comes back by itself.
		if not notice.pages.will_repeat(notice.shown_text()):
			# quien-fue: what threatens now is read first: nothing can be done any more about who left.
			if _return_lines[0] == _left_said:
				return
			# la-tropa-entera: a companion's death comes back by itself (MateWatch).
			if mate_watch == null or notice.shown_text() != mate_watch.last_line:
				_return_lines.append(notice.shown_text())
	var line: String = _return_lines.pop_front()
	if _back_of.has(line):
		line = _back_line(_back_of[line])
	_return_again = _return_again and line == _return_said
	_return_said = line
	_return_left_s = RETURN_READ_S
	notice.show_line(_return_said, RETURN_NOTICE_S, HudNotice.Priority.ALERT)


# en-la-mala: the local player's own Ánimo mark, said as news when it comes or changes (a watched
# teammate's is theirs).
func _on_animo_mark(word: String) -> void:
	_visions_untold = false
	if word.is_empty() or notice == null or not is_instance_valid(session):
		return
	if not is_instance_valid(_local_body) or meters.shown() != _local_body.meters:
		return
	var locale: String = CoopSession.locale_of(session)
	# la-primera-pagina: visions come from the sun, a mushroom or the rum too, with Ánimo at 100: the notice
	# says what they do, not a state of the meter.
	if word != meters.shown().animo.vision_word(locale):
		var line: String = _text.line(&"animo_mark", locale) % word
		# al-despertar: a word alone is no news: what the state does, and what lifts it. Not at sea, where nobody
		# lights a fire nor finds company.
		var tier: AnimoTier = meters.shown().animo_tier_data()
		# al-caido-lo-suyo: nor whoever lies on the ground, who can only wait for a drink.
		if not session.has_left(local_peer) and not _is_down() and tier != null and tier.display_name(locale) == word and not tier.means(locale).is_empty():
			line = "%s. %s" % [line, tier.means(locale)]
		notice.show_line(line, ANIMO_NOTICE_S, HudNotice.Priority.NEWS)
		return
	_visions_untold = true
	# la-ultima-lectura: the sun's come with the stroke, which the body tells on this frame or the next; on a phone
	# that takes turns (PhoneThrift), after this HUD's own look at this very frame.
	_visions_wait = 1 if _local_body.meters.sunstroke else 0
	if _visions_wait == 0:
		_say_visions()


# la-ultima-lectura: that they see things waits until what they are saying was read, for as long as it is true (the
# mark goes with the visions), and stays up for as long as it takes to read.
func _say_visions() -> void:
	if not _visions_untold or not is_instance_valid(session):
		return
	if _visions_wait > 0:
		_visions_wait -= 1
		return
	if OwnVoice.busy(session, local_peer):
		return
	_visions_untold = false
	var locale: String = CoopSession.locale_of(session)
	# de-corrido: they come back two or three times a run, so the notice has more than one way to say it.
	var ways: PackedStringArray = _text.lines.get(&"seeing_things", PackedStringArray())
	var way: int = session.way_of("visiones", LineWays.count(ways))
	notice.show_line(LineWays.way(ways, way, locale), HudNotice.AUTO_S, HudNotice.Priority.NEWS)


func _on_player_rebound(_old_peer: int, new_peer: int, player: PlayerBody) -> void:
	if new_peer != local_peer:
		refresh_watching()
		return
	var tag := player.get_node_or_null(NodePath(TAG_NAME))
	if tag != null:
		player.remove_child(tag)
		tag.queue_free()
	_bind_local(player)
	# A body that died while its player was away: they watch at once.
	refresh_watching()


# Everything that shows or acts for the local player follows `player` from now on.
func _bind_local(player: PlayerBody) -> void:
	_local_body = player
	if not player.robbed.is_connected(_on_robbed):
		player.robbed.connect(_on_robbed)
	if not player.fished.is_connected(_on_fished):
		player.fished.connect(_on_fished)
	if not player.fed_site.is_connected(_on_fed_site):
		player.fed_site.connect(_on_fed_site)
	if not player.meters.free_revive_used.is_connected(_on_free_revive_used):
		player.meters.free_revive_used.connect(_on_free_revive_used)
	if not player.keepsake_acted.is_connected(_on_keepsake_acted):
		player.keepsake_acted.connect(_on_keepsake_acted)
	spectate.set_own(player)
	meters.bind(player.meters)
	# la-promesa: the local player's own promise lines on the notice row.
	PromiseMark.announce(player.meters, notice, session)
	strip.bind(player, session)
	prompt.bind(player, session)
	craft_list.bind(player, session)
	sign_note.bind(player, session)
	needle.bind(player, session)
	needle.covered = under_paper
	note_label.bind(session)
	_follow_practica(Practica.of(player))


# dicho-a-tiempo: a creature took food out of the local player's bag: what, and which. The first time in
# a run it adds how to keep the next one (la-gaviota-de-verdad).
func _on_robbed(item_id: StringName, thief: StringName) -> void:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	var creature := GameState.content.get_entry(&"creatures", thief) as CreatureData
	if item == null or creature == null or not is_instance_valid(session):
		return
	var locale: String = CoopSession.locale_of(session)
	var told: String = _text.line(&"stolen", locale) % [creature.get_display_name(locale), item.get_display_name(locale)]
	# a-oscuras-no-se-lee: two gulls at once: the second line keeps the tip nobody has read yet.
	if creature.theft_tip_ways() > 0 and (not _thieves_told.has(thief) or notice.has_line(_thieves_told[thief])):
		told += " " + creature.theft_tip(locale, session.way_of("robo_%s" % thief, creature.theft_tip_ways()))
		_thieves_told[thief] = told
	notice.show_line(told, HudNotice.AUTO_S, HudNotice.Priority.ALERT)


# lo-que-pico: the local player's try at fishing brought nothing up, or more than their bag holds.
func _on_fished(line_key: StringName) -> void:
	if not is_instance_valid(session):
		return
	# la-ultima-lectura: the line comes up empty many times running, so a word with several ways takes them by turns.
	var ways: PackedStringArray = _text.lines.get(line_key, PackedStringArray())
	var count: int = LineWays.count(ways)
	notice.show_line(LineWays.way(ways, session.way_of("pesca_%s" % line_key, count) if count > 1 else 0, CoopSession.locale_of(session)))


# primero-el-remiendo: the local player's press put things in a build or a raft's job, or had nothing for it.
func _on_fed_site(units: Dictionary[StringName, int]) -> void:
	if not is_instance_valid(session):
		return
	var locale: String = CoopSession.locale_of(session)
	if units.is_empty():
		AudioManager.play_sfx(InventoryStrip.REFUSE_SOUND)
		notice.show_line(_text.refusal(&"nothing_for_it", locale))
		return
	# On a client the host's word may come after the tap was already answered.
	var tapped: bool = notice.shown_text() == _hold_line()
	_put_in_said = PutInLine.text(units, _text, locale)
	notice.show_line(_put_in_said)
	if tapped:
		_say_hold()


# la-caridad-te-levanto: the medal stood the local player up, and it will not again this run.
func _on_free_revive_used() -> void:
	if not is_instance_valid(session):
		return
	var tuning: PromesaTuning = PromesaTuning.standard()
	notice.show_line(_text.line(&"medal_raised", CoopSession.locale_of(session)), MEDAL_LINE_S, HudNotice.Priority.ALERT)
	PromiseMark.play_cue(tuning.kept_cue)


# los-recuerdos-hablan: a keepsake of the local player's did its work, once a run.
func _on_keepsake_acted(id: StringName) -> void:
	var way: int = session.way_of("recuerdo_%s" % id, Recuerdos.acted_ways(id)) if is_instance_valid(session) else 0
	notice.show_line(Recuerdos.acted_text(id, way), HudNotice.AUTO_S, HudNotice.Priority.NEWS)


# la-practica: the notice row says when the local player's practice gains a level ("Le vas cogiendo
# la vuelta: Pesca 2"), on this peer alone, from its own copy of the host's state.
func _follow_practica(next: Practica) -> void:
	if is_instance_valid(_practica) and _practica.leveled.is_connected(_on_practica_leveled):
		_practica.leveled.disconnect(_on_practica_leveled)
	_practica = next
	_levels_due.clear()
	if is_instance_valid(_practica):
		_practica.leveled.connect(_on_practica_leveled)


func _on_practica_leveled(skill: DataEnums.Skill, level: int) -> void:
	if notice == null or not is_instance_valid(notice) or not is_instance_valid(_practica):
		return
	# la-ultima-lectura: every run reaches the last level anew, so its notice has another way each time.
	var way: int = session.way_of("maestria", LineWays.count(_practica.tuning.top_line)) if level >= _practica.cap(skill) else 0
	var line: String = _practica.news_line(skill, level, CoopSession.locale_of(session), way)
	if not line.is_empty():
		_levels_due[line] = 0.0
		notice.show_line(line, _practica.tuning.line_s, HudNotice.Priority.NEWS)


# la-ultima-lectura: a level comes in the middle of a mend or a landing, when the row has alerts to show, and it is said
# once a run: one the row dropped before it could be read is said again as soon as the row is free.
func _say_levels(delta: float) -> void:
	if _levels_due.is_empty() or not is_instance_valid(_practica) or screen_covered():
		return
	var on_show: String = notice.shown_text()
	if _levels_due.has(on_show):
		_levels_due[on_show] += delta
		if _levels_due[on_show] >= _practica.tuning.line_s * HudNotice.READ_SHARE:
			_levels_due.erase(on_show)
		return
	if notice.shown_priority() >= 0 or not notice.waiting_text().is_empty() or notice.pages.busy.call():
		return
	var due: String = _levels_due.keys()[0]
	_levels_due[due] = 0.0
	notice.show_line(due, _practica.tuning.line_s, HudNotice.Priority.NEWS)


# A name can arrive after its player spawned (a join during the run): the tags follow the roster.
func _rename_tags() -> void:
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		var tag := player.get_node_or_null(NodePath(TAG_NAME)) as NameTag if player != null else null
		if tag != null:
			tag.player_name = session.player_name(peer_id)


# The local player's meters fill the meters panel; every other player gets a name tag.
func _follow(peer_id: int) -> void:
	var player := session.body(peer_id)
	if player == null:
		return
	if peer_id == local_peer:
		_bind_local(player)
		return
	if player.has_node(NodePath(TAG_NAME)):
		return
	var tag := NAME_TAG_SCENE.instantiate() as NameTag
	tag.name = TAG_NAME
	tag.player_name = session.player_name(peer_id)
	tag.meters = player.meters
	tag.lost = HardToSee.is_so.bind(session, local_peer, player)
	player.add_child(tag)
