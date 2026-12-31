class_name LobbyScreen
extends Control
## ui-shell "Lobby": who is aboard (the host first and marked), the host's start button and the
## addresses others join, or, on a client, that it waits for the host. While a slower backend
## opens the host's session it says OPENING and offers only Salir. Leaving goes back to the title
## (back_requested); the shell does the network side.
## menu-clarity design D7: four seats under "A bordo (n/4)", empty ones "Libre"; the host's own
## addresses first; a lobby opened by "Otra vez" says so; and the host's "Cerrar partida" asks first
## while anyone else is aboard, with "Cancelar" focused.
## oficio-cierto: "Tu oficio: <name>" opens the oficio window over the lobby, so each player picks
## what they start the run as right before it starts; the pick is kept in the install's settings
## and sent to the host as the run begins.
## cuatro-en-la-balsa: the seats are places on a raft (LobbyCrew), each name under its player, who stands
## there in the look the run will give them; `looks` are read from the session (CoopSession.looks_aboard).

signal start_requested
signal back_requested

const HOST_TAG: String = " (hospeda)"
## The host's lobby while the backend opens the session (show_opening()).
const OPENING: String = "Abriendo la partida…"
const SEATS: int = 4
const FREE_SEAT: String = "Libre"
## A seat's share of the picture, as wide as LobbyCrew's step from one player to the next.
const SEAT_WIDTH: float = LobbyCrew.STEP_X
const HEADING: String = "A bordo"
const HEADING_COUNT: String = "A bordo (%d/%d)"
## la-balsa-con-nombre: the host's raft has a name.
const HEADING_NAMED: String = "A bordo de %s (%d/%d)"
const REMATCH_LINE: String = "Otro viaje con el mismo grupo."
## los-viajes-del-grupo: what the group has behind it, in place of the line above.
const PARTY_LINE: String = "Viaje %d de este grupo. Lo más lejos: milla %d."
const PARTY_ASHORE: String = "Viaje %d de este grupo. Lo más lejos: todavía se ve Cuba."
const PARTY_LANDED: String = "Viaje %d de este grupo, que ya sabe llegar."
## tu-mejor-viaje: from its second landing on.
const PARTY_LANDED_TIMES: String = "Viaje %d de este grupo. Ya llegaron %d veces."
## seguir-juntos: a lobby that goes on with a run left for later.
const KEPT_LINE: String = "Sigue el viaje: isla %d, día %d."
## sigue-no-empieza: its host's button, where a new run reads "Empezar viaje".
const GO_ON: String = "Seguir el viaje"
const MISSING_LINE: String = "Faltan: %s. Pueden entrar después."
const MISSING_ONE: String = "Falta: %s. Puede entrar después."
const NOBODY_ALIVE: String = "En este viaje te moriste: espera a que entre alguien vivo."
const LEAVE_TEXT: String = "Salir"
const CLOSE_TEXT: String = "Cerrar partida"
const CLOSE_QUESTION: String = "¿Cerrar la partida?"
const CLOSE_LINE: String = "Quien esté a bordo vuelve al inicio."
const CLOSE_ACTION: String = "Cerrar"
const CONFIRM_SCENE: PackedScene = preload("res://scenes/ui/confirm_box.tscn")
const OFICIO_SCENE: PackedScene = preload("res://scenes/shell/oficio_screen.tscn")
const ADDRESS_TEXT: String = "Para unirse: %s"
const OTHER_ADDRESSES_TEXT: String = "Si no entran con esa: %s"
const NO_NETWORK: String = "Esta computadora no está en ninguna red: nadie podrá unirse."
const INVITE_SCENE: PackedScene = preload("res://scenes/shell/invite_screen.tscn")
const COPY_TEXT: String = "Copiar invitación"
const COPIED_TEXT: String = "Copiada"
const MAX_OTHER_ADDRESSES: int = 2
## quien-toca: under the address once the host has been alone for ALONE_S: where the permission is that
## Windows asks for only once.
const NOBODY_COMES: String = "¿No entra nadie? Busca en Windows «Permitir una aplicación a través del Firewall» y marca 90 Millas. Y tengan todos la misma versión."
const ALONE_S: float = 45.0
const OFICIO_TEXT: String = "Tu oficio: %s"
## la-clave (coop-networking "The party's clave"): the line everybody in the lobby reads.
const TRIP_LINE: String = "Viaje con clave: %s. No suma, pero se goza."
## la-pinta: loaded when the button is pressed, never preloaded.
const PINTA_SCENE: String = "res://scenes/shell/pinta_screen.tscn"
const CLAVE_SCENE: String = "res://scenes/shell/clave_screen.tscn"
## al-bote: loaded when the button is pressed too.
const RECUERDOS_SCENE: String = "res://scenes/shell/recuerdos_screen.tscn"
## al-bote: beside a friend still on the summary of the run before (the host's lobby only).
const READING_TAG: String = " (mirando lo que ganó)"

## Set before the screen enters the tree, or later (the buttons follow).
var is_host: bool = true:
	set(value):
		is_host = value
		_refresh_role()

## A lobby opened by "Otra vez" (the shell sets it): a line under the heading says so.
var rematch: bool = false:
	set(value):
		rematch = value
		if is_node_ready():
			rematch_line.visible = value
## la-clave: the window the host's button opens, while it is open; else null.
var clave_screen: ClaveScreen = null
## The host's close question while it is open, else null.
var confirm: ConfirmBox = null
## oficio-cierto: the install's settings (the shell sets them); without them there is no oficio row.
var settings: GameSettings = null:
	set(value):
		var changed: bool = settings != value
		settings = value
		# al-bote: with the oficio row there, the focus is on it (dos-tocayos), whichever came first.
		if changed:
			_refresh_role()
## oficio-cierto: the oficio window while it is open, else null.
var oficio_screen: OficioScreen = null
## la-invitacion: the window for friends in other houses while it is open, else null.
var invite_screen: InviteScreen = null
## la-pinta: the look window while it is open, else null.
var pinta_screen: PintaScreen = null
## al-bote: reads this install's profile for "Recuerdos" (the shell sets it); without it the button hides.
var perfil_source: Callable = Callable():
	set(value):
		perfil_source = value
		_refresh_oficio()
## la-balsa-con-nombre: the name of the raft they are getting on, "" for none (`follow_raft`).
var raft_name: String = "":
	set(value):
		raft_name = value
		_refresh_heading()
## al-bote: the Recuerdos page while it is open, else null.
var recuerdos: RecuerdosScreen = null
## se-ve-el-cambio: this window's own peer id (the shell sets it) and the look slot dealt to it, which the look
## window shows.
var own_id: int = CoopSession.HOST_ID
var _own_slot: int = 0
# cual-es-cual: the look the host dealt this player, and what the look window shows of everybody else aboard.
var _own_look: String = ""
var _friends: Array[Array] = []

# The host's session is still opening: no roster, no start, only Salir.
var _opening: bool = false
# What a friend types to join, and whether there are more addresses to try.
var _spoken: String = ""
var _has_others: bool = false
# la-invitacion: this computer's address at home and the port opened, for the window about other houses.
var _home_address: String = ""
var _port: int = 0
# How many seats are filled, and by whom.
var _aboard: int = 0
var _seated: Array[int] = []
# quien-toca: seconds this host has waited with nobody else aboard, until NOBODY_COMES shows.
var _alone_s: float = 0.0
# The note it took the place of, back once somebody boards.
var _usual_note: String = ""

@onready var panel: Control = $Panel
@onready var start_button: Button = %Start
@onready var leave_button: Button = %Leave
@onready var waiting: Label = %Waiting
@onready var note: Label = %Note
@onready var knock: Label = %Knock
@onready var addresses: Label = %Addresses
@onready var address_row: Control = %AddressRow
@onready var note_row: Control = %NoteRow
@onready var _yours_rule: Control = %YoursRule
@onready var copy_button: Button = %Copy
@onready var invite_button: Button = %Invite
@onready var other_addresses: Label = %OtherAddresses
@onready var heading: Label = %Heading
@onready var rematch_line: Label = %RematchLine
@onready var crew: LobbyCrew = %Crew
@onready var _rows: HBoxContainer = %Rows
@onready var oficio_button: Button = %Oficio
@onready var pinta_button: Button = %Pinta
@onready var recuerdos_button: Button = %Recuerdos
@onready var trip_line: Label = %TripLine
@onready var clave_button: Button = %Clave

# la-clave: the trip coming, and whether the line under the title is a kept trip's, which stays under the trip's.
var _trip_number: int = 0
var _kept_line: bool = false


func _ready() -> void:
	MenuLook.keep_rows(self)
	start_button.pressed.connect(start_requested.emit)
	leave_button.pressed.connect(_on_leave)
	copy_button.pressed.connect(_on_copy)
	invite_button.pressed.connect(ask_invite)
	if TouchNames.on:
		note.text = PhoneNet.LOBBY_NOTE
	rematch_line.text = REMATCH_LINE
	rematch_line.visible = rematch
	oficio_button.pressed.connect(ask_oficio)
	pinta_button.pressed.connect(ask_pinta)
	recuerdos_button.pressed.connect(ask_recuerdos)
	clave_button.pressed.connect(_on_clave_pressed)
	_refresh_oficio()
	_refresh_role()


# quien-toca: nobody has come in for a while, so the note says where Windows keeps the permission.
func _process(delta: float) -> void:
	if not is_host or _opening or _port <= 0 or _aboard > 1 or TouchNames.on:
		return
	var before: float = _alone_s
	_alone_s += delta
	if before < ALONE_S and _alone_s >= ALONE_S:
		_usual_note = note.text
		note.text = NOBODY_COMES


## quien-toca, host: somebody knocked and could not come in, `reason` and `who` as NetManager.turned_away
## gives them. The line goes when somebody boards or leaves.
func show_turned_away(reason: NetFailure.Reason, who: String) -> void:
	if not is_host:
		return
	knock.text = NetFailure.turned_away_line(reason, who)
	knock.visible = true
	# quien-toca-se-oye: the host waits with the chat before them, not this window.
	MenuSounds.say(MenuSoundTuning.Said.KNOCKED)


# Esc leaves the lobby, as Salir does: a host with somebody aboard is asked first, since it closes for
# everyone (a-la-primera: it sounded like a button and did nothing). On a phone the back button and gesture
# press it (con-los-dedos).
func _unhandled_input(event: InputEvent) -> void:
	if _window_open():
		return
	if event.is_action_pressed(&"ui_cancel"):
		_on_leave()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


func _window_open() -> bool:
	return oficio_screen != null or pinta_screen != null or invite_screen != null or recuerdos != null or clave_screen != null


## mijo-y-mija: this player's own seat, as far as the roster has said.
func own_slot() -> int:
	return _own_slot


## Four seats: the host first, then the others by their look slot (cual-es-cual: whoever left and came back stands where
## they stood), or as they joined where the looks do not say, then "Libre"; the heading counts who is aboard. While the session opens there are no seats. `looks` is each peer's [look slot, pinta]
## (CoopSession.looks_aboard); a peer without one stands in the look of their seat. al-bote: the peers in `reading`
## are still on the summary of the run before: their rows say so, and their place on the raft waits for them.
func show_roster(roster: Dictionary[int, String], host_id: int = CoopSession.HOST_ID, looks: Dictionary[int, Array] = {}, reading: Dictionary[int, bool] = {}) -> void:
	for child: Node in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	var before: int = _aboard
	_aboard = 0
	var standing: Array[Array] = []
	var order: Array[int] = []
	if roster.has(host_id):
		order.append(host_id)
	for peer_id: int in roster:
		if peer_id != host_id:
			order.append(peer_id)
	if order.all(func(peer_id: int) -> bool: return looks.has(peer_id)):
		order.sort_custom(func(a: int, b: int) -> bool: return b != host_id and (a == host_id or looks[a][0] < looks[b][0]))
	_friends.clear()
	for peer_id: int in order:
		var tag: String = HOST_TAG if peer_id == host_id else READING_TAG if reading.has(peer_id) else ""
		var look: Array = looks.get(peer_id, [standing.size(), ""])
		var called: String = GameSettings.called(roster[peer_id], Pinta.is_woman(look[1], look[0]))
		_add_row(called + (Habla.t(tag) if not tag.is_empty() else ""))
		standing.append([] if tag == READING_TAG else look)
		if peer_id != own_id:
			_friends.append([called, look[0], look[1]])
			continue
		# Each time, also as it was: a look picked and given back forgets the host's (PintaScreen._keep), which may be the same.
		if pinta_screen != null:
			pinta_screen.sit(look[0], look[1])
		if look[0] != _own_slot or look[1] != _own_look:
			_own_slot = look[0]
			_own_look = look[1]
			_refresh_oficio()
	if pinta_screen != null:
		pinta_screen.meet(_friends)
	_seated = order
	_aboard = _rows.get_child_count()
	if _aboard != before:
		knock.visible = false
	if _aboard > 1 and not _usual_note.is_empty():
		note.text = _usual_note
		_usual_note = ""
	crew.show_crew(standing, order.find(own_id) if order.size() > 1 else -1)
	if _opening:
		heading.text = HEADING
		return
	for i: int in range(_aboard, SEATS):
		_add_row(FREE_SEAT, true)
	_refresh_heading()


## la-balsa-con-nombre: the heading says the name of `record`'s raft, and goes on saying it as it changes.
func follow_raft(record: RunRecord) -> void:
	raft_name = LaBalsa.name_in(record)
	record.flag_changed.connect(_on_flag_changed.bind(record))


func _on_flag_changed(_id: StringName, _now: bool, record: RunRecord) -> void:
	raft_name = LaBalsa.name_in(record)


func _refresh_heading() -> void:
	if not is_node_ready() or _opening:
		return
	if raft_name.is_empty():
		heading.text = Habla.t(HEADING_COUNT) % [_aboard, SEATS]
	else:
		heading.text = Habla.t(HEADING_NAMED) % [raft_name, _aboard, SEATS]


## The host's lobby while a slower backend opens the session: nobody listed, no "Empezar viaje",
## note or addresses, Waiting says OPENING and Salir (which cancels) has the focus. The shell shows
## a new lobby once hosting is ready.
func show_opening() -> void:
	_opening = true
	is_host = true
	if is_node_ready():
		show_roster({} as Dictionary[int, String])


## How a friend on the same network joins: `list` with the likeliest address first, whose invitation
## the button beside it copies, and the rest under it. `port` is named only when it is not the usual one.
func set_addresses(list: PackedStringArray, port: int = NetPeers.DEFAULT_PORT) -> void:
	_spoken = NetPeers.spoken_address(list[0], port) if not list.is_empty() else ""
	_home_address = list[0] if not list.is_empty() else ""
	_port = port
	if not _spoken.is_empty():
		addresses.text = Habla.t(ADDRESS_TEXT) % _spoken
	else:
		# A backend with no port is joined by invite: it has no address to miss.
		addresses.text = (PhoneNet.NO_WIFI if TouchNames.on else NO_NETWORK) if port > 0 else ""
	_offer_copy()
	copy_button.visible = not _spoken.is_empty()
	var rest: PackedStringArray = []
	for address: String in list.slice(1, 1 + MAX_OTHER_ADDRESSES):
		rest.append(NetPeers.spoken_address(address, port))
	other_addresses.text = Habla.t(OTHER_ADDRESSES_TEXT) % ", ".join(rest)
	_has_others = not rest.is_empty()
	_refresh_role()


func _offer_copy() -> void:
	copy_button.text = PhoneNet.SEND_TEXT if TouchNames.on else COPY_TEXT


func _on_copy() -> void:
	if TouchNames.on and PhoneNet.send(NetPeers.invitation(_spoken)):
		return
	DisplayServer.clipboard_set(NetPeers.invitation(_spoken))
	copy_button.text = COPIED_TEXT


## la-invitacion: opens the window about friends in other houses over the lobby.
func ask_invite() -> void:
	if invite_screen != null:
		return
	invite_screen = INVITE_SCENE.instantiate() as InviteScreen
	add_child(invite_screen)
	panel.visible = false
	invite_screen.back_requested.connect(_on_invite_closed)
	invite_screen.bind(settings, _port, _home_address)


func _on_invite_closed() -> void:
	panel.visible = true
	if invite_screen != null:
		invite_screen.queue_free()
		invite_screen = null
	# lo-que-quedaba-suelto: the one copied last may be the other house's by now.
	_offer_copy()
	invite_button.grab_focus()


## los-menus-contestan: this peer's own seat, or -1 while it has none.
func own_seat() -> int:
	return _seated.find(multiplayer.get_unique_id())


## cada-cosa-a-su-hora: who sits in each filled seat, by peer id, left to right.
func seated() -> Array[int]:
	return _seated


## The filled seats' names, top to bottom.
func rows() -> Array[String]:
	var texts: Array[String] = []
	for child: Node in _rows.get_children():
		if not child.has_meta(&"free"):
			texts.append((child as Label).text)
	return texts


## Every seat's text, filled or "Libre".
func seats() -> Array[String]:
	var texts: Array[String] = []
	for child: Node in _rows.get_children():
		texts.append((child as Label).text)
	return texts


## los-viajes-del-grupo: a rematch's line for a group about to set out on its `trip`th run, that got to `mile` at
## the furthest (the last mile only by landing: GameShell._furthest_mile) and has landed `landings` times.
func show_party(trip: int, mile: int, landings: int = 1) -> void:
	if mile >= Journey.total_miles() and landings > 1:
		show_line(Habla.t(PARTY_LANDED_TIMES) % [trip, landings])
	elif mile >= Journey.total_miles():
		show_line(Habla.t(PARTY_LANDED) % trip)
	elif mile <= 0:
		show_line(Habla.t(PARTY_ASHORE) % trip)
	else:
		show_line(Habla.t(PARTY_LINE) % [trip, mile])


## seguir-juntos: `text` under the heading.
func show_line(text: String) -> void:
	rematch_line.text = text
	rematch_line.visible = _trip_number == 0 or _kept_line


## la-clave: the line of a kept trip, which shows under the trip's line too; that trip's number is its own.
func show_kept_line(text: String) -> void:
	_kept_line = true
	show_line(text)
	_refresh_role()


## la-clave: which trip is coming. Only a clave is told.
func show_trip(kind: int, number: int) -> void:
	_trip_number = number if kind == RunKind.Kind.CLAVE else 0
	trip_line.visible = _trip_number != 0
	trip_line.text = Habla.t(TRIP_LINE) % Clave.words_of(_trip_number) if _trip_number != 0 else ""
	if _trip_number != 0 and not _kept_line:
		rematch_line.visible = false
	_refresh_role()


## la-clave: the host's button: a clave goes in, or the one that is in goes out.
func _on_clave_pressed() -> void:
	if _trip_number != 0:
		clave_chosen.emit(0)
	else:
		ask_clave()


## la-clave: opens the window where a clave is typed, over the lobby.
func ask_clave() -> void:
	if _window_open():
		return
	clave_screen = (load(CLAVE_SCENE) as PackedScene).instantiate() as ClaveScreen
	add_child(clave_screen)
	MenuLook.hold_behind(panel, true)
	clave_screen.chosen.connect(func(number: int) -> void: clave_chosen.emit.call_deferred(number))
	clave_screen.closed.connect(_on_clave_closed)


func _on_clave_closed() -> void:
	if clave_screen == null:
		return
	clave_screen.queue_free()
	clave_screen = null
	MenuLook.hold_behind(panel, false)
	clave_button.grab_focus()


# The host's "Cerrar partida" asks first while anyone else is aboard; a client's (or an opening
# lobby's) "Salir" leaves at once.
func _on_leave() -> void:
	if is_host and not _opening and _aboard > 1:
		ask_close()
	else:
		back_requested.emit()


## Opens the host's close question, "Cancelar" focused.
func ask_close() -> void:
	if confirm != null:
		return
	confirm = CONFIRM_SCENE.instantiate() as ConfirmBox
	add_child(confirm)
	MenuLook.hold_behind(panel, true)
	confirm.ask(CLOSE_QUESTION, CLOSE_LINE, CLOSE_ACTION, true)
	confirm.confirmed.connect(func() -> void:
		_close_confirm()
		back_requested.emit())
	confirm.cancelled.connect(func() -> void:
		_close_confirm()
		leave_button.grab_focus())


func _close_confirm() -> void:
	if confirm != null:
		confirm.queue_free()
		confirm = null
		MenuLook.hold_behind(panel, false)


func _add_row(text: String, free: bool = false) -> void:
	var row := Label.new()
	row.theme_type_variation = &"PanelQuiet" if free else &"PanelLabel"
	row.custom_minimum_size.x = SEAT_WIDTH
	row.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# ultima-vuelta: under its figure also beside a name of three rows.
	row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.text = text
	if free:
		row.set_meta(&"free", true)
	else:
		# cual-es-cual: a name is nobody's to translate, whoever is called "Salir" or "Libre".
		row.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	HudStyle.keep_rows(row)
	_rows.add_child(row)


## la-clave: the host put in the clave of `number`, or took the one there was out (0).
signal clave_chosen(number: int)


## la-pinta: the player picked a new look in the lobby (already saved); the shell tells the host.
signal pinta_changed(pinta: String)


## la-balsa-con-nombre: the player changed on the Recuerdos page what their raft is called or what they fly on it
## (already saved). At once: the host may start the run with the page still open.
signal raft_changed

## la-pinta: opens the look window over the lobby.
func ask_pinta() -> void:
	if _window_open() or settings == null:
		return
	pinta_screen = (load(PINTA_SCENE) as PackedScene).instantiate() as PintaScreen
	add_child(pinta_screen)
	MenuLook.hold_behind(panel, true)
	pinta_screen.changed.connect(pinta_changed.emit)
	pinta_screen.closed.connect(_on_pinta_closed)
	pinta_screen.ask(settings, _own_slot, _own_look)
	pinta_screen.meet(_friends)


func _on_pinta_closed() -> void:
	MenuLook.hold_behind(panel, false)
	if pinta_screen != null:
		pinta_screen.queue_free()
		pinta_screen = null
	_refresh_oficio()
	if pinta_button.visible:
		pinta_button.grab_focus()


## oficio-cierto: opens the oficio window over the lobby; closing it shows the oficio kept.
func ask_oficio() -> void:
	if _window_open() or settings == null:
		return
	oficio_screen = OFICIO_SCENE.instantiate() as OficioScreen
	add_child(oficio_screen)
	MenuLook.hold_behind(panel, true)
	oficio_screen.closed.connect(_on_oficio_closed)
	oficio_screen.ask(settings, _own_slot, _own_look)


func _on_oficio_closed() -> void:
	MenuLook.hold_behind(panel, false)
	if oficio_screen != null:
		oficio_screen.queue_free()
		oficio_screen = null
	_refresh_oficio()
	if oficio_button.visible:
		oficio_button.grab_focus()


## al-bote: opens the Recuerdos page over the lobby: what goes along, the points and the endings.
func ask_recuerdos() -> void:
	if _window_open() or not perfil_source.is_valid():
		return
	recuerdos = (load(RECUERDOS_SCENE) as PackedScene).instantiate() as RecuerdosScreen
	panel.visible = false
	add_child(recuerdos)
	recuerdos.back_requested.connect(_on_recuerdos_closed)
	recuerdos.raft_changed.connect(raft_changed.emit)
	recuerdos.pinta = settings.pinta if settings != null and not settings.pinta.is_empty() else _own_look
	recuerdos.slot = _own_slot
	recuerdos.show_profile(perfil_source.call())


func _on_recuerdos_closed() -> void:
	panel.visible = true
	if recuerdos != null:
		recuerdos.queue_free()
		recuerdos = null
	if recuerdos_button.visible:
		recuerdos_button.grab_focus()


func _refresh_oficio() -> void:
	if not is_node_ready():
		return
	var data: BackgroundData = null
	if settings != null and GameState.content != null:
		data = GameState.content.get_entry(OficioScreen.CONTENT_TYPE, settings.background_id) as BackgroundData
	# cada-oficio-su-lugar: with the tool of the trade beside its name.
	oficio_button.icon = data.icon if data != null else null
	oficio_button.text = Habla.t(OFICIO_TEXT) % (Habla.field(data, "name", Pinta.is_woman(settings.pinta, _own_slot)) if data != null else String(GameSettings.DEFAULT_BACKGROUND))
	oficio_button.visible = settings != null and not _opening
	pinta_button.visible = oficio_button.visible
	_yours_rule.visible = oficio_button.visible
	recuerdos_button.visible = oficio_button.visible and perfil_source.is_valid()


func _refresh_role() -> void:
	if not is_node_ready():
		return
	var host_view: bool = is_host and not _opening
	start_button.visible = host_view
	clave_button.visible = host_view and not _kept_line
	clave_button.text = OficioScreen.DROP_TEXT if _trip_number != 0 else OficioScreen.CLAVE_TEXT
	note.visible = host_view
	address_row.visible = host_view and not addresses.text.is_empty()
	other_addresses.visible = host_view and _has_others
	# A backend with no port is joined by invite of its own: no router to open.
	invite_button.visible = host_view and _port > 0 and not _spoken.is_empty()
	note_row.visible = host_view
	waiting.visible = not host_view
	leave_button.text = CLOSE_TEXT if host_view else LEAVE_TEXT
	# con-ojos-frescos: with "Empezar viaje" beside it both rows of buttons are as wide; alone it is as wide as its word.
	leave_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL if host_view else Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
	if _opening:
		waiting.text = OPENING
	_refresh_oficio()
	# cual-es-cual: down from what is one's own goes to the start of the trip. The nearest button under "Tu pinta" was
	# "Cerrar partida", one press from sending everybody home.
	for button: Button in [oficio_button, pinta_button, recuerdos_button]:
		button.focus_neighbor_bottom = ^"%Start" if host_view else ^""
	# dos-tocayos: a friend who just came in lands on their own trade, so one press more of the button
	# that connected them does not take them out again.
	(start_button if host_view else oficio_button if oficio_button.visible else leave_button).grab_focus()
