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

const HOST_TAG: String = " (anfitrión)"
## The host's lobby while the backend opens the session (show_opening()).
const OPENING: String = "Abriendo la partida…"
const SEATS: int = 4
const FREE_SEAT: String = "Libre"
## A seat's share of the picture, as wide as LobbyCrew's step from one player to the next.
const SEAT_WIDTH: float = LobbyCrew.STEP_X
const HEADING: String = "A bordo"
const HEADING_COUNT: String = "A bordo (%d/%d)"
const REMATCH_LINE: String = "Otro viaje con el mismo grupo."
## seguir-juntos: a lobby that goes on with a run left for later.
const KEPT_LINE: String = "Sigue el viaje: isla %d, día %d."
const MISSING_LINE: String = "Faltan: %s. Pueden entrar después."
const NOBODY_ALIVE: String = "En este viaje te moriste: espera a que entre alguien vivo."
const LEAVE_TEXT: String = "Salir"
const CLOSE_TEXT: String = "Cerrar partida"
const CLOSE_QUESTION: String = "¿Cerrar la partida?"
const CLOSE_LINE: String = "Los demás vuelven al inicio."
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
## quien-toca: who knocked and could not come in, for the host (show_turned_away()).
const KNOCK_VERSION: String = "Alguien quiso entrar con la versión %s y la tuya es la %s. El del número más bajo tiene que bajar el juego nuevo."
const KNOCK_BUILD: String = "Alguien quiso entrar con otra copia de la misma versión. Instalen todos el mismo zip."
const KNOCK_FULL: String = "%s quiso entrar, pero ya son cuatro."
## quien-toca: under the address once the host has been alone for ALONE_S: where the permission is that
## Windows asks for only once.
const NOBODY_COMES: String = "¿No entra nadie? Busca en Windows «Permitir una aplicación a través del Firewall» y marca 90 Millas. Y tengan todos la misma versión."
const ALONE_S: float = 45.0
const OFICIO_TEXT: String = "Tu oficio: %s"
## la-pinta: loaded when the button is pressed, never preloaded.
const PINTA_SCENE: String = "res://scenes/shell/pinta_screen.tscn"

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
## The host's close question while it is open, else null.
var confirm: ConfirmBox = null
## oficio-cierto: the install's settings (the shell sets them); without them there is no oficio row.
var settings: GameSettings = null:
	set(value):
		settings = value
		_refresh_oficio()
## oficio-cierto: the oficio window while it is open, else null.
var oficio_screen: OficioScreen = null
## la-invitacion: the window for friends in other houses while it is open, else null.
var invite_screen: InviteScreen = null
## la-pinta: the look window while it is open, else null.
var pinta_screen: PintaScreen = null

# The host's session is still opening: no roster, no start, only Salir.
var _opening: bool = false
# What a friend types to join, and whether there are more addresses to try.
var _spoken: String = ""
var _has_others: bool = false
# la-invitacion: this computer's address at home and the port opened, for the window about other houses.
var _home_address: String = ""
var _port: int = 0
# How many seats are filled.
var _aboard: int = 0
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


func _ready() -> void:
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
	match reason:
		NetFailure.Reason.VERSION_DIFFERS:
			knock.text = Habla.t(KNOCK_VERSION) % [who, NetVersion.version()]
		NetFailure.Reason.FULL:
			knock.text = Habla.t(KNOCK_FULL) % who
		_:
			knock.text = KNOCK_BUILD
	knock.visible = true


# Esc leaves a client's lobby. The host's lobby closes for everyone, so only Salir does that; on a phone
# the back button and gesture press it (con-los-dedos).
func _unhandled_input(event: InputEvent) -> void:
	if oficio_screen != null or pinta_screen != null or invite_screen != null:
		return
	if event.is_action_pressed(&"ui_cancel") and (not is_host or TouchNames.on):
		_on_leave()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


## Four seats: the host first, then the others in join order, then "Libre"; the heading counts
## who is aboard. While the session opens there are no seats. `looks` is each peer's [look slot, pinta]
## (CoopSession.looks_aboard); a peer without one stands in the look of their seat.
func show_roster(roster: Dictionary[int, String], host_id: int = CoopSession.HOST_ID, looks: Dictionary[int, Array] = {}) -> void:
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
	for peer_id: int in order:
		_add_row(roster[peer_id] + (Habla.t(HOST_TAG) if peer_id == host_id else ""))
		standing.append(looks.get(peer_id, [standing.size(), ""]))
	_aboard = _rows.get_child_count()
	if _aboard != before:
		knock.visible = false
	if _aboard > 1 and not _usual_note.is_empty():
		note.text = _usual_note
		_usual_note = ""
	crew.show_crew(standing)
	if _opening:
		heading.text = HEADING
		return
	for i: int in range(_aboard, SEATS):
		_add_row(FREE_SEAT, true)
	heading.text = Habla.t(HEADING_COUNT) % [_aboard, SEATS]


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
	copy_button.text = PhoneNet.SEND_TEXT if TouchNames.on else COPY_TEXT
	copy_button.visible = not _spoken.is_empty()
	var rest: PackedStringArray = []
	for address: String in list.slice(1, 1 + MAX_OTHER_ADDRESSES):
		rest.append(NetPeers.spoken_address(address, port))
	other_addresses.text = Habla.t(OTHER_ADDRESSES_TEXT) % ", ".join(rest)
	_has_others = not rest.is_empty()
	_refresh_role()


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
	invite_button.grab_focus()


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


## seguir-juntos: `text` under the heading.
func show_line(text: String) -> void:
	rematch_line.text = text
	rematch_line.visible = true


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


func _add_row(text: String, free: bool = false) -> void:
	var row := Label.new()
	row.theme_type_variation = &"PanelQuiet" if free else &"PanelLabel"
	row.custom_minimum_size.x = SEAT_WIDTH
	row.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.text = text
	if free:
		row.set_meta(&"free", true)
	_rows.add_child(row)


## la-pinta: the player picked a new look in the lobby (already saved); the shell tells the host.
signal pinta_changed(pinta: String)


## la-pinta: opens the look window over the lobby.
func ask_pinta() -> void:
	if pinta_screen != null or oficio_screen != null or settings == null:
		return
	pinta_screen = (load(PINTA_SCENE) as PackedScene).instantiate() as PintaScreen
	add_child(pinta_screen)
	MenuLook.hold_behind(panel, true)
	pinta_screen.changed.connect(pinta_changed.emit)
	pinta_screen.closed.connect(_on_pinta_closed)
	pinta_screen.ask(settings)


func _on_pinta_closed() -> void:
	MenuLook.hold_behind(panel, false)
	if pinta_screen != null:
		pinta_screen.queue_free()
		pinta_screen = null
	if pinta_button.visible:
		pinta_button.grab_focus()


## oficio-cierto: opens the oficio window over the lobby; closing it shows the oficio kept.
func ask_oficio() -> void:
	if oficio_screen != null or settings == null:
		return
	oficio_screen = OFICIO_SCENE.instantiate() as OficioScreen
	add_child(oficio_screen)
	MenuLook.hold_behind(panel, true)
	oficio_screen.closed.connect(_on_oficio_closed)
	oficio_screen.ask(settings)


func _on_oficio_closed() -> void:
	MenuLook.hold_behind(panel, false)
	if oficio_screen != null:
		oficio_screen.queue_free()
		oficio_screen = null
	_refresh_oficio()
	if oficio_button.visible:
		oficio_button.grab_focus()


func _refresh_oficio() -> void:
	if not is_node_ready():
		return
	var data: BackgroundData = null
	if settings != null and GameState.content != null:
		data = GameState.content.get_entry(OficioScreen.CONTENT_TYPE, settings.background_id) as BackgroundData
	oficio_button.text = Habla.t(OFICIO_TEXT) % (Habla.field(data, "name") if data != null else String(GameSettings.DEFAULT_BACKGROUND))
	oficio_button.visible = settings != null and not _opening
	pinta_button.visible = oficio_button.visible
	_yours_rule.visible = oficio_button.visible


func _refresh_role() -> void:
	if not is_node_ready():
		return
	var host_view: bool = is_host and not _opening
	start_button.visible = host_view
	note.visible = host_view
	address_row.visible = host_view and not addresses.text.is_empty()
	other_addresses.visible = host_view and _has_others
	# A backend with no port is joined by invite of its own: no router to open.
	invite_button.visible = host_view and _port > 0 and not _spoken.is_empty()
	note_row.visible = host_view
	waiting.visible = not host_view
	leave_button.text = CLOSE_TEXT if host_view else LEAVE_TEXT
	if _opening:
		waiting.text = OPENING
	_refresh_oficio()
	# dos-tocayos: a friend who just came in lands on their own trade, so one press more of the button
	# that connected them does not take them out again.
	(start_button if host_view else oficio_button if oficio_button.visible else leave_button).grab_focus()
