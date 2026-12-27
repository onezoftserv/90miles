class_name DominoTable
extends Sprite2D
## la-gente-tambien (art-pass "The dominoes have a table"): the table a night of dominoes is played on, one in
## the session on every peer, seen only while a player sits at a game. Each peer finds who sits and where the
## table stands from what it already has (who is at the dominoes, the party's companions), and plays a game of
## its own: a tile goes from each hand in turn and is slapped down, the board jumps, and when the hand is out
## they wash the tiles. Drawing only: no tile here is anybody's, and the game's rules never ask it anything.

## A tile hits the board: the sound's moment.
signal slapped

const NODE_NAME: StringName = &"DominoTable"
const GROUP: StringName = &"domino_tables"
const LOOK: PackedScene = preload("res://scenes/art/domino_table.tscn")
const NOWHERE: Vector2 = Vector2.INF
const ASK_EVERY_S: float = 0.2
## The seats round it, from the table's place: west, east, north and south, and the way each one faces.
const SEATS: Array[Vector2] = [Vector2(-21, 0), Vector2(21, 0), Vector2(0, -11), Vector2(0, 18)]
const FACES: Array[Vector2] = [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]
const ACROSS: Array[int] = [1, 0, 3, 2]
## A player is drawn at most this far from their own place, a companion this far.
const DRAWN_OFF_PX: float = 14.0
const COMPANION_OFF_PX: float = 40.0
## A turn, from one slap to the next, and its last moments: the lean and the tile on its way.
const TURN_S: Vector2 = Vector2(1.5, 3.2)
const LEAN_S: float = 0.24
const FLY_S: float = 0.12
const LEAN_PX: float = 2.0
const JUMP_S: float = 0.1
const RAYS_S: float = 0.16
## The hand played out: the tiles are washed for this long, a step this often.
const WASH_S: float = 1.8
const WASH_STEP_S: float = 0.125
## The table is set down from this high, and goes in quarters.
const SET_S: float = 0.14
const SET_PX: float = 8.0
const GO_S: float = 0.3
const IVORY: Color = Color("ffedde")
const PIP: Color = Color("847e87")
const UNDER: Color = Color("663931")
## Where the tiles go, from the table's place, in the order they are played: a line that turns at its ends.
const LINE: Array[Vector2] = [
	Vector2(-2, -6), Vector2(3, -6), Vector2(-7, -6), Vector2(8, -6), Vector2(-12, -6),
	Vector2(9, -9), Vector2(-12, -9), Vector2(4, -9), Vector2(-7, -9),
]
const TILE_SIZE: Vector2 = Vector2(4, 2)
## The tiles each one holds, standing before them.
const HELD: Array[Vector2] = [Vector2(-14, -11), Vector2(13, -11), Vector2(-4, -11), Vector2(-4, -4)]
## The board's picture, from the table's place: its top row.
const BOARD_Y: float = -12.0

## Who sits at it now, a seat of SEATS each (null: free).
var sitters: Array[Node2D] = [null, null, null, null]
## How many tiles lie on it.
var laid: int = 0
var _ask_in_s: float = 0.0
var _turn: int = 0
var _turn_s: float = 0.0
var _turn_lasts_s: float = 0.0
var _wash_s: float = 0.0
var _slapped_s: float = INF
var _shown_s: float = 0.0
var _gone_s: float = INF
var _drawn: int = -1


## The session's table, made once.
static func furnish(session: CoopSession) -> DominoTable:
	var found := session.get_node_or_null(NodePath(NODE_NAME)) as DominoTable
	if found != null:
		return found
	var made := LOOK.instantiate() as DominoTable
	made.name = NODE_NAME
	session.add_child(made)
	return made


## The table `body` sits at, or null.
static func of(body: Node2D) -> DominoTable:
	if body == null or not body.is_inside_tree():
		return null
	for node: Node in body.get_tree().get_nodes_in_group(GROUP):
		var table := node as DominoTable
		if table != null and table.visible and table.sitters.has(body):
			return table
	return null


func _ready() -> void:
	add_to_group(GROUP)
	visible = false


# el-sueno-cunde: a night at the table runs several times faster, and the game on it is there to be watched:
# its tiles go at the pace a hand moves.
func _process(delta: float) -> void:
	step(EarClock.s(delta))


## One frame of the game, or a look for one a few times a second.
func step(delta: float) -> void:
	_ask_in_s -= delta
	if _ask_in_s <= 0.0:
		_ask_in_s = ASK_EVERY_S
		_look_who_sits()
	if not visible:
		return
	if _gone_s < GO_S:
		_gone_s += delta
		modulate.a = 1.0 - ceilf(_gone_s / GO_S * 4.0) / 4.0
		visible = _gone_s < GO_S
		return
	var landed: bool = _shown_s >= SET_S
	_shown_s += delta
	_slapped_s += delta
	if not landed:
		offset.y = BOARD_Y - roundf(SET_PX * (1.0 - minf(_shown_s / SET_S, 1.0)))
		if _shown_s >= SET_S:
			for side: float in [-12.0, 12.0]:
				BeastFx.stamp(self, position + Vector2(side, 4.0), BeastFx.Kind.PUFF, 1.0)
		return
	_play(delta)
	offset.y = BOARD_Y - (1.0 if _slapped_s < JUMP_S else 0.0)
	_redraw_on_a_step()


## Where `body`'s seat is from its own place, in whole pixels, no farther than a drawn body may be from it.
func seat_px(body: Node2D) -> Vector2:
	var seat: int = sitters.find(body)
	if seat < 0:
		return Vector2.ZERO
	var most: float = DRAWN_OFF_PX if body is PlayerBody else COMPANION_OFF_PX
	return (global_position + SEATS[seat] - body.global_position).limit_length(most).round()


## How far `body` leans over the board from its seat now: to lay its tile, or with its hands on them.
func lean_px(body: Node2D) -> Vector2:
	var seat: int = sitters.find(body)
	return _lean(seat) if seat >= 0 else Vector2.ZERO


## The way `body` faces at its seat.
func facing_of(body: Node2D) -> Vector2:
	var seat: int = sitters.find(body)
	return FACES[seat] if seat >= 0 else Vector2.DOWN


## Whose turn it is, a seat.
func seat_to_play() -> int:
	var taken: Array[int] = []
	for seat: int in [0, 2, 1, 3]:
		if sitters[seat] != null:
			taken.append(seat)
	return taken[_turn % taken.size()] if not taken.is_empty() else 0


func washing() -> bool:
	return _wash_s > 0.0


# --- who sits, and where it stands -----------------------------------------------------------------

func _look_who_sits() -> void:
	var players: Array[PlayerBody] = []
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP) if is_inside_tree() else []:
		var body := node as PlayerBody
		if body != null and body.multiplayer == multiplayer and body.rest_state == PlayerBody.REST_TABLE and not body.is_queued_for_deletion():
			players.append(body)
	players.sort_custom(func(a: PlayerBody, b: PlayerBody) -> bool: return String(a.name) < String(b.name))
	if players.is_empty():
		if visible and _gone_s == INF:
			sitters = [null, null, null, null]
			_gone_s = 0.0
			queue_redraw()
		return
	var at_it: Array[Node2D] = []
	at_it.assign(players)
	var first: bool = not visible or _gone_s < INF
	var mate: Node2D = null
	if players.size() == 1:
		mate = _companion_of(players[0])
		if mate != null:
			at_it.append(mate)
	for seat: int in sitters.size():
		if not first and is_instance_valid(sitters[seat]) and at_it.has(sitters[seat]):
			at_it.erase(sitters[seat])
		else:
			sitters[seat] = null
	if first:
		global_position = _place(players, mate)
		_begin()
	for body: Node2D in at_it:
		if body == mate and sitters.has(players[0]):
			# Across the board from the player.
			sitters[ACROSS[sitters.find(players[0])]] = mate
		else:
			_seat(body)


# With nobody beside them a companion holds the other hand: the one who did, else the nearest who may.
func _companion_of(player: PlayerBody) -> Node2D:
	var tuning: DominoTuning = DominoTuning.standard()
	var best: CompanionBody = null
	var best_px: float = tuning.table_tiles * IslandLayout.TILE
	for node: Node in get_tree().get_nodes_in_group(CompanionState.GROUP):
		var body := node as CompanionBody
		if body == null or body.multiplayer != multiplayer or body.is_queued_for_deletion() or not body.alive or body.afraid or body.fled:
			continue
		if sitters.has(body):
			return body
		var gap: float = body.global_position.distance_to(player.global_position)
		if gap <= best_px:
			best = body
			best_px = gap
	return best


# In the middle of the players; with one, before them on the side of whoever plays with them.
func _place(players: Array[PlayerBody], mate: Node2D) -> Vector2:
	var middle: Vector2 = Vector2.ZERO
	for body: PlayerBody in players:
		middle += body.global_position / players.size()
	if players.size() > 1 and GroundLook.is_dry(self, middle):
		return middle.round()
	var here: Vector2 = players[0].global_position
	var to: Vector2 = mate.global_position - here if mate != null else Vector2.RIGHT
	# To either side of them, where the board hides nobody, before over or under them.
	var seats: Array[int] = [0, 1, 2, 3]
	if to.x < 0.0:
		seats = [1, 0, 2, 3]
	for seat: int in seats:
		if GroundLook.is_dry(self, here - SEATS[seat]) and GroundLook.is_dry(self, here - SEATS[seat] * 2.0):
			return (here - SEATS[seat]).round()
	return (here - SEATS[seats[0]]).round()


# The nearest free seat.
func _seat(body: Node2D) -> void:
	var best: int = -1
	var best_px: float = INF
	for seat: int in SEATS.size():
		var gap: float = (global_position + SEATS[seat]).distance_to(body.global_position)
		if sitters[seat] == null and gap < best_px:
			best = seat
			best_px = gap
	if best >= 0:
		sitters[best] = body


# --- the hand --------------------------------------------------------------------------------------

func _begin() -> void:
	visible = true
	modulate.a = 1.0
	offset.y = BOARD_Y - SET_PX
	laid = 0
	_turn = 0
	_wash_s = 0.0
	_shown_s = 0.0
	_gone_s = INF
	_slapped_s = INF
	_next_turn()


func _next_turn() -> void:
	_turn_s = 0.0
	# Its own number, not a roll: some think longer than others.
	_turn_lasts_s = lerpf(TURN_S.x, TURN_S.y, float(posmod(hash(_turn * 7 + laid), 101)) / 100.0)


func _play(delta: float) -> void:
	if _wash_s > 0.0:
		_wash_s -= delta
		if _wash_s <= 0.0:
			laid = 0
			_next_turn()
		return
	_turn_s += delta
	if _turn_s < _turn_lasts_s:
		return
	if laid >= LINE.size():
		_wash_s = WASH_S
		return
	laid += 1
	_turn += 1
	_slapped_s = 0.0
	_next_turn()
	slapped.emit()


# A body comes forward to lay its tile, and both hands go round while they wash.
func _lean(seat: int) -> Vector2:
	if _wash_s > 0.0:
		return FACES[seat] * (LEAN_PX if floori(_wash_s / (WASH_STEP_S * 2.0)) % 2 == seat % 2 else 1.0)
	if laid >= LINE.size():
		return Vector2.ZERO
	var left: float = _turn_lasts_s - _turn_s
	if seat == seat_to_play() and left < LEAN_S:
		return FACES[seat] * (LEAN_PX if left < FLY_S else 1.0)
	return Vector2.ZERO


# Twelve drawn steps a second at most, and none while nothing on it moves.
func _redraw_on_a_step() -> void:
	var now: int = hash([laid, ceili(_wash_s / WASH_STEP_S), _slapped_s < JUMP_S, _slapped_s < RAYS_S,
		ceili(clampf(_turn_lasts_s - _turn_s, 0.0, FLY_S) * 24.0) if laid < LINE.size() else 0, sitters.count(null)])
	if now != _drawn:
		_drawn = now
		queue_redraw()


func _draw() -> void:
	if _gone_s < GO_S or _shown_s < SET_S:
		return
	var up: Vector2 = Vector2(0.0, offset.y - BOARD_Y)
	for index: int in laid:
		_tile(LINE[index] + up + _washed(index))
	if _wash_s > 0.0:
		return
	for seat: int in SEATS.size():
		if sitters[seat] != null:
			for index: int in 3:
				var step_px: Vector2 = Vector2(0.0, 3.0) if seat < 2 else Vector2(3.0, 0.0)
				draw_rect(Rect2(HELD[seat] + up + step_px * index, Vector2(1.0, 2.0) if seat < 2 else Vector2(2.0, 1.0)), IVORY)
	if laid >= LINE.size():
		return
	var left: float = _turn_lasts_s - _turn_s
	if left < FLY_S:
		var hand: Vector2 = SEATS[seat_to_play()] * 0.6 + Vector2(0.0, -8.0)
		_tile(hand.lerp(LINE[laid] + Vector2(0.0, -3.0), 1.0 - left / FLY_S).round())
	if _slapped_s < RAYS_S and laid > 0:
		var at: Vector2 = LINE[laid - 1] + up
		for ray: Rect2 in [Rect2(-3, -1, 2, 1), Rect2(5, -1, 2, 1), Rect2(1, -4, 1, 2), Rect2(-2, -3, 1, 1), Rect2(5, -3, 1, 1)]:
			draw_rect(Rect2(at + ray.position, ray.size), IVORY)


func _tile(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(0.0, TILE_SIZE.y), Vector2(TILE_SIZE.x, 1.0)), UNDER)
	draw_rect(Rect2(at, TILE_SIZE), IVORY)
	draw_rect(Rect2(at + Vector2(1.0, 0.0), Vector2.ONE), PIP)
	draw_rect(Rect2(at + Vector2(3.0, 1.0), Vector2.ONE), PIP)


# Where the tile is while the hands go round on them.
func _washed(index: int) -> Vector2:
	if _wash_s <= 0.0:
		return Vector2.ZERO
	var turn: float = (ceilf(_wash_s / WASH_STEP_S) + index * 3) * TAU / 8.0
	return Vector2(roundf(cos(turn) * 2.0), roundf(sin(turn)))
