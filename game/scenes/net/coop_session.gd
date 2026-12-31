class_name CoopSession
extends Node2D
## A co-op session on one island (coop-networking): the players and their spawner, the
## entities and theirs, and the RPCs between host and clients. It uses only the multiplayer
## API of its own branch (`multiplayer`), never the tree's default one, so tests can run a host
## and clients in one process. A level instances it, sets terrain, spawn_points and
## world_state, then calls start() once the peer is set (NetManager in the game, NetHarness in
## tests). Solo is the same code on the offline peer.
##
## RPC rules (review item 17): clients send intents only to the host (rpc_id(1)); every intent
## handler returns unless it runs on the host; the acting player is the sender's own, never one
## named in the message; host-to-client calls are authority-only and also check the sender.
##
## Past the 800-line soft ceiling on purpose: it is the one RPC hub, so every intent and host
## message, and its checks, sit together. Logic that needs no RPC lives elsewhere: placement and
## the site and structure payloads in SitePlacer, use checks in UsePlan and ItemUser.

## A player body entered this session's tree (on every peer).
signal player_spawned(peer_id: int, body: PlayerBody)
## Client: the host's world state arrived.
signal world_state_received(state: Dictionary)
## Client, una-sola-cuenta: the host says the run has lasted `seconds` (on a join, then with the sky).
signal run_age_received(seconds: float)
## Host: a client dropped; its player is now downed for DISCONNECT_DOWNED_S.
signal player_disconnected(peer_id: int)
## Host: a dropped player was removed. Its inventory is dropped at `last_position` (session
## coordinates) once players carry inventories (crafting-inventory).
signal player_removed(peer_id: int, last_position: Vector2)
## Client: the host went away; the session has ended and its players go right after this.
signal host_lost
## me-estan-llamando, a client: the host's phone stopped the game for everybody (`host_away`), or lets it go on.
signal host_away_changed
## A quick-chat phrase is shown over `peer_id`'s player (on every peer).
signal quick_chat_shown(peer_id: int, slot: int)
## mira-pa-lla: `peer_id`'s player points at `at` (session coordinates), on every peer.
signal party_pointed(peer_id: int, at: Vector2)
## art-guardacostas D6: a loudhailer line or a squad call is shown over `speaker` (on this peer); the
## HUD's call windows show it.
signal call_shown(speaker: Node2D, text: String)
## en-la-cosa: companion `npc_id` of the party died, ashore or at sea (on this peer, as it hears of it); the HUD tells it.
signal companion_died(npc_id: StringName)
## la-habladera: `text` is shown over `speaker` in a bubble that has no recorded voice of its own (on this peer).
signal bubble_shown(speaker: Node2D, text: String)
## The solo pause started or ended.
signal paused_changed(paused: bool)
## The roster changed (a name arrived or a lobby player left).
signal roster_updated
## Client: the host answered the join request; `in_run` says whether its run has started.
signal lobby_received(in_run: bool)
## The host started the run (on every peer).
signal run_started
## seguir-juntos, host: a dropped player is about to be taken out of the run.
signal player_leaving(peer_id: int, body: PlayerBody)
## uno-se-apura, host: the guard rowed `peer_id`'s player away, and `bag` (what it held, by item id) went with them.
signal bag_taken(peer_id: int, bag: Dictionary[StringName, int])
## A dropped player was removed and now counts as dead for the run (on every peer).
signal removal_recorded(peer_id: int, player_name: String)
## A rejoined player took back its body: it now belongs to `new_peer` (on every peer).
signal player_rebound(old_peer: int, new_peer: int, body: PlayerBody)
## Every peer: the host loads island `island_id` (a handmade layout, or a chain generated as island
## number `index` from the run seed, whose hash must be `island_hash`) with these arrivals (peer id
## -> {health, energy}) and a beached raft of `raft_integrity` (0: none), as island number `index` of
## the run (guardacostas-capture "Island history"). IslandTravel does it.
signal island_travel_requested(island_id: StringName, arrivals: Dictionary, raft_integrity: float, index: int, island_hash: String)
## Host (island-generator design §6): `peer_id` built another island than the host's `island_id`
## number `index` and asks for its canonical text, once per island.
signal island_text_requested(peer_id: int, island_id: StringName, index: int)
## Client: the host's canonical text of the island it asked for.
signal island_text_received(text: String)
## Every peer: the host released the party from an island that names no next one (guardacostas-capture
## "Release at the next island"); IslandTravel ends the run as leaving that island does.
signal off_the_chain_requested
## Host: an effect asks the island keeper to release the party at the next island (`onward`) or to
## restart the previous one (guardacostas-capture TRAVEL_NEXT_ISLAND and TRAVEL_PREVIOUS_ISLAND).
signal party_travel_requested(onward: bool)
## Host, la-leccion: `player` held Caridad's charts up to the night sky (a LOOK_UP use). Her lesson's
## role opens the sky for them (ItemUser names no NPC role: the role listens here).
signal looked_up(player: PlayerBody)
## Host, el-diario-y-el-sobre: `player` read the found text `text_id` from their inventory (a READ use
## of a TextData). The run's reading (Lectura) shows them its pages; ItemUser names no run node.
signal text_read(player: PlayerBody, text_id: StringName)
## Host, el-domino: `player` dealt the dominoes (a DEAL use). The island's game (DominoNight) seats a
## table round them or tells them why not; ItemUser names no island node.
signal dealt(player: PlayerBody)
## Host: the capture keeper took captives or ended a scene; the island keeper checks the party again.
signal capture_state_changed
## Host: a joiner or a rejoined player was sent the world state and its lobby reply; what it must
## hear once its island has loaded goes now (structure-state-sync design D6: the palms' counts).
signal join_state_sent(peer_id: int)
## Every peer (coop-hands "Hand-over"): the host moved one unit of `item_id` from `from_peer`'s
## player to `to_peer`'s. The HUD floats it over both.
signal item_handed(from_peer: int, to_peer: int, item_id: StringName)
## la-cama-de-verdad: every peer: `to_peer`, with a full bag, drank `item_id` from `from_peer`'s hand.
signal item_sipped(from_peer: int, to_peer: int, item_id: StringName)
## Every peer (ahi-te-va): `from_peer` threw one unit of `item_id` to `to_peer`, who caught it or not.
signal item_tossed(from_peer: int, to_peer: int, item_id: StringName, caught: bool)
## This peer's hand-over was refused by the host (a HandOver.Reason), naming `to_peer`'s player.
signal give_refused(reason: int, to_peer: int)
## rutas-claras, on the peer whose player asked: the host did not start `route_id` (or take a care
## step of its carrier) for `key` (RouteRefusal), naming `ref` and `amount`.
signal route_refused(route_id: StringName, key: StringName, ref: StringName, amount: int)
## rutas-claras, every peer: the host found the route `route_id` on this island (its hint shows).
signal route_found(route_id: StringName)
## los-restos, every peer: the raft that came ashore on this island was taken apart by the landing;
## what was left of it lies on the site.
signal raft_salvaged
## el-que-vuelve, every peer: the party has landed on its next island and the dead players of `peers`
## are alive again on it.
signal friends_back(peers: Array[int])
## Every peer, anima: the dead player of `peer_id` did `act` (an Anima.Act) at `at`; `to` is where
## the threat warned of stands or where the nudged item lies now (session coordinates).
signal anima_shown(peer_id: int, act: int, at: Vector2, to: Vector2)
## Every peer, la-botija (audio "A noise with a sound is heard on every screen"): a noise was made on the
## host's bus at `position` (session coordinates) whose `source` the creature cues map to a sound (the
## botija's note). Sound only: nothing in the simulation reads it.
signal noise_heard(position: Vector2, source: StringName)
## el-canal-68 (coop-networking "A flag's line on every peer"): run flag `id` was set during play: on
## the host as it sets it (offline too), on a client as the host's message about it arrives; never for
## the whole set a joiner receives. The note label reads the line the flag carries (HudText.flag_lines).
signal run_flag_set_live(id: StringName)
## los-avisos: every peer: a feat of the party was told (FeatLines key), for the libreta and for the ear.
signal feat_heard(key: StringName)

## LOBBY gathers names and spawns nobody; RUN spawns every player (and every joiner at once).
enum Phase {
	LOBBY,
	RUN,
}

## coop-full-run: the most creature kinds, and kills of one kind, a join's kill list may carry.
const MAX_KILL_KINDS: int = 64
const MAX_KILLS_OF_A_KIND: int = 9999
## los-finales: the most run flags a joiner's set carries, and the longest flag id a message may name.
const MAX_RUN_FLAGS: int = 256
const MAX_FLAG_LENGTH: int = 64
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SPEECH_BUBBLE_SCENE: PackedScene = preload("res://scenes/ui/speech_bubble.tscn")
const WORLD_ITEM_SCENE: PackedScene = preload("res://scenes/items/world_item.tscn")
const BUBBLE_NAME: StringName = &"SpeechBubble"
## los-rincones: the name an animal dies under when nobody counts its death: a puff with no name at all is a thing's.
const UNCOUNTED_KILL: StringName = &"-"
## The entity spawner's payload kinds (creatures-ai's creatures, inventory-hud's sites and
## structures); a payload with no kind is a creature.
const KIND_CREATURE: String = "creature"
const KIND_SITE: String = SitePlacer.KIND_SITE
const KIND_STRUCTURE: String = SitePlacer.KIND_STRUCTURE
const HOST_ID: int = 1
## The language text shows in until a settings screen picks one: Spanish first.
const DEFAULT_LOCALE: String = "es"
## Connected players at most (dropped players waiting to be removed do not count).
const MAX_PLAYERS: int = NetPeers.MAX_PLAYERS
## Look slots 0-3, one per player (art-pass "Player look slots").
const LOOK_SLOTS: int = NetPeers.MAX_PLAYERS
## cuatro-en-la-balsa: the least time between two shares of the looks picked in the lobby.
const LOOK_SHARE_S: float = 0.25
## A peer may shoo a creature at most this often.
const SHOO_INTERVAL_S: float = 0.25
## suelta-al-caer: how long a client waits for a host that has gone silent, the longest the host itself waits
## for a client.
const HOST_GIVEN_UP_S: float = NetPeers.TIMEOUT_MAX_MS / 1000.0
## A dropped client's player stays downed this long before it is removed.
const DISCONNECT_DOWNED_S: float = 90.0
## me-estan-llamando: the wait for a phone that said it was leaving the game (a call, another app): the host's
## for a player, whose body stays that long instead, and everybody's for a host.
const AWAY_S: float = 180.0
## A connected peer that sends no join request within this time is disconnected.
const JOIN_TIMEOUT_S: float = 10.0
## quien-toca: how long a player told that the party is full has to hang up on their own. A close sent right
## behind the refusal is read with it, and the engine throws away what came before a close.
const REFUSED_LEAVES_S: float = 2.0
## An intent may claim at most this much time (one slow frame).
const MAX_INTENT_DELTA_S: float = 0.1
## Squared length an intent's direction may reach (1 plus float slack).
const MAX_DIRECTION_LENGTH_SQUARED: float = 1.001
## una-sola-cuenta: the run's length in seconds, in every state a client gets.
const RUN_AGE_KEY: String = "run_s"
## aunque-se-vaya-la-luz: the furthest mile the party has sailed to, for whoever joins.
const SEA_MILE_KEY: String = "sea_mile"
## aunque-se-caiga: 1 in the state of a client whose player is in the body it had in this run before.
const OWN_BODY_KEY: String = "own_body"
## ese-ya-me-lo-se: the summary's one-liners the host had read when the run began, the last at the end.
const TOLD_KEY: String = "told"
## la-ultima-lectura: how often each companion had landed with the host's player when the run began (Finales.landings),
## and how many of them there may be.
const LANDED_KEY: String = "landed_with"
const MAX_LANDED: int = 64
## World-state keys a joiner accepts, with their types; anything else is dropped. The sky keys
## are WorldSky.to_state().
const WORLD_STATE_TYPES: Dictionary[String, int] = {
	# que-viaje-es: which trip it is (RunKind).
	RunKind.KIND_KEY: TYPE_INT,
	RunKind.DATE_KEY: TYPE_INT,
	RunKind.ID_KEY: TYPE_INT,
	"island_seed": TYPE_INT,
	# The run's seed (endings-progression "One-liner picked by the run seed") and how many
	# islands the party has stood on (run summary totals).
	"run_seed": TYPE_INT,
	# la-experiencia: the run's Experiencia level (the host's profile).
	"experiencia": TYPE_INT,
	# cada-llegada-su-cuento: the telling of each ending this run reads (the host's profile; Finales).
	"tellings": TYPE_INT,
	# el-cuerpo-no-se-repite: where each line set of the meter voices starts (the host's profile; VoiceTurns).
	"voice_turns": TYPE_PACKED_BYTE_ARRAY,
	"voice_counts": TYPE_PACKED_BYTE_ARRAY,
	"islands": TYPE_INT,
	# una-sola-cuenta: seconds the run has lasted, by the host.
	RUN_AGE_KEY: TYPE_FLOAT,
	SEA_MILE_KEY: TYPE_INT,
	OWN_BODY_KEY: TYPE_INT,
	TOLD_KEY: TYPE_PACKED_STRING_ARRAY,
	LANDED_KEY: TYPE_PACKED_STRING_ARRAY,
	"weather": TYPE_STRING_NAME,
	"time_of_day_s": TYPE_FLOAT,
	"day": TYPE_INT,
	"weather_left_s": TYPE_FLOAT,
	"pending": TYPE_STRING_NAME,
	"pending_in_s": TYPE_FLOAT,
	# squall-pressure: 1 while a squall is forecast (WorldSky.FORECAST_KEY).
	"forecast": TYPE_INT,
	# el-norte: the norte level of the island the party is on (WorldSky.NORTE_KEY).
	"norte": TYPE_INT,
	# The island the host is on (an id in game/resources/islands/, or a chain in chains/ for a
	# generated island, with its index and hash) and the peers waiting out of play on it, for a
	# joiner or a rejoined player.
	"island": TYPE_STRING_NAME,
	"island_index": TYPE_INT,
	"island_hash": TYPE_STRING_NAME,
	# lo-que-se-perdio: the islands stood on, oldest first, as "index|id" (IslandTravel.history_text).
	"history": TYPE_PACKED_STRING_ARRAY,
	"waiting": TYPE_ARRAY,
	"raft": TYPE_FLOAT,
	# los-rumbos: the party's heading at each stop of the journey (the island id, stop 1 first, empty
	# where none was chosen) and 1 once a crossing has left the island, so its heading holds.
	"headings": TYPE_PACKED_STRING_ARRAY,
	"heading_locked": TYPE_INT,
	# el-rumbo-puesto: whether the crossing that locked it left for the secret cay.
	"heading_needle": TYPE_INT,
	# seguir-la-aguja: the indexes of the islands whose departure the party turned away from the needle.
	"needle_declined": TYPE_PACKED_INT32_ARRAY,
	# el-ultimo-en-llegar: how the run ended without a landing (IslandTravel.Ended), 0 while it goes on.
	"ended": TYPE_INT,
}
## The most players in a `waiting` list or an arrivals message: a sanity bound on a host message,
## not the player cap. Dropped bodies hold no place in the cap, so four connected players and dropped
## ones waiting can arrive together (dropped-teammate-state D5).
const MAX_ARRIVALS: int = 2 * MAX_PLAYERS
## The highest island index a travel message may carry (island-generator design §6): a run's chain
## is far shorter, and a chain's island is generated from its index.
const MAX_ISLAND_INDEX: int = 8
## la-clave: the ranges of a trip the host says (`receive_trip`): a date as 99991231, a run's number of 32 bits.
const MAX_DATE: int = 99991231
const MAX_RUN_NUMBER: int = 0xFFFFFFFF
## lo-que-se-perdio: the most islands in a `history` entry, each counted once: every stop and detour
## several times over.
const MAX_HISTORY: int = 32
## primero-el-remiendo: the most kinds of thing one press may be told to have put in a build.
const MAX_FED_IDS: int = 32
## The longest island text a client accepts from the host: 128 rows of 128 cells and the legend.
const MAX_ISLAND_TEXT: int = 65536

## Where players appear, in join order (the host first). Set by the level.
@export var spawn_points: Array[Vector2] = [Vector2.ZERO]
## Ground and current for every player body. Set by the level.
var terrain: TerrainQuery = TerrainQuery.new()
## Clock and weather every player's meters read. Set by the level (the sky's climate).
var climate: ClimateState = ClimateState.new()
## The clock and weather (weather-daynight). The host owns it and sends it to clients; a client
## follows it and never rolls. Set by the level (WeatherManager.sky in the game); without one the
## session sends no clock.
var sky: WorldSky = null
## Host: what each joiner receives (island seed, weather, time of day). Client: what arrived.
var world_state: Dictionary = {}
## Host, una-sola-cuenta: seconds since the run began (the shell sets it).
var run_age: Callable
## que-cuadre: whether the player of a look slot has something to say that this screen has yet to show (the HUD's
## MeterVoices sets it; with none, whether they are saying something).
var yet_to_say: Callable
## Host: more world state computed when a joiner is told it (the island, who waits, the raft);
## returns a Dictionary. IslandTravel sets it.
var join_extras: Callable
## Player names by peer id (ui-shell). The host sets its own; the lobby fills in the others.
var roster: Dictionary[int, String] = {}
## al-bote: host, in a lobby: the clients still on the summary of the run before (peer id -> true), so the host
## can wait for them.
var reading: Dictionary[int, bool] = {}
## al-bote: this client joined the new lobby from its summary, which is still up.
var local_reading: bool = false
## The name this peer plays under (the host's goes into the roster at start(); a client sends
## it in its join request). Set by the shell from the settings.
var local_name: String = GameSettings.DEFAULT_NAME
## This install's player id and secret, sent with the join request (coop-reconnect); null joins
## without one, as a new player every time. Set by the shell from the settings.
var local_identity: PlayerIdentity
## atencion-atencion: picks a way for `way_of`; the run's memory sets it (RecuerdosKeeper.turn). The session and
## the creatures cannot name that class themselves: its scripts load the island, which loads them.
var next_way: Callable = Callable()
## la-pinta: the look this peer picked (Pinta, "" for the slot's own), sent with the join request
## and, in the lobby, whenever it changes. Set by the shell from the settings.
var local_pinta: String = ""
## Host (la-pinta): each peer's checked pinta, by peer id; the spawner hands it to every peer.
var _pintas: Dictionary[int, String] = {}
## cuatro-en-la-balsa, client: how everybody aboard looks, as the host last said (CrewLooks).
var _crew_looks: Dictionary[int, Array] = {}
## Host: a look picked in the lobby has not been shared yet, and how long until it may be: somebody who
## runs through the looks sends the others a few a second at most.
var _look_picked: bool = false
var _look_share_in: float = 0.0
var phase: Phase = Phase.RUN
## Host (el-ultimo-en-llegar): this run has its summary up. A dropped player still takes its body back
## and sees the summary; anyone else who joins waits in the lobby for the rematch, with no body.
var run_over: bool = false
## seguir-juntos, host: called once the host's player is in the run and before anybody else is, when the
## run that begins is one left for later.
var before_the_rest: Callable = Callable()
## seguir-juntos: the run the lobby goes on with, {island, day, mine, arrival} (`mine`: this player was in it;
## `arrival`: what KeptIsland reads, so every peer has its island made meanwhile); empty for a new one.
var kept_run: Dictionary = {}
## la-clave, client in a lobby: which trip is coming, {kind, date, number} (`receive_trip`); empty until the host
## says it. The host reads its own world state (`trip_kind`, `trip_number`).
var trip: Dictionary = {}
## los-viajes-del-grupo: the runs this group has ended with its host (x), the furthest mile it got to (y) and how many
## of them landed (z), for its lobby to say; the host tells whoever joins there.
var group: Vector3i = Vector3i.ZERO
## seguir-juntos, host: the ids of the players who were in it.
var kept_ids: Dictionary[String, bool] = {}
## seguir-juntos, client: the host left the run for later before it went away.
var put_away: bool = false
## se-acabo-pa-todos, client: the host gave the run up before it went away, so nobody will open it again.
var called_off: bool = false
## Where creature ids are read from (the game's content unless a test sets another).
var creature_catalog: ContentCatalog = null
## Host time in seconds for the rate limits. Tests replace it.
var clock: Callable
## sin-brincos, client: what time it is on the host, for drawing everything the host moves.
var host_clock: HostClock = HostClock.new()
## The quick-chat phrases (the quick-chat content file unless a level or test sets others).
var phrases: QuickChatPhrases
## Language of bubble and HUD text; Spanish first until a settings screen exists.
var locale: String = DEFAULT_LOCALE
## The world event bus (guardacostas-stealth): a child node, added in _ready; acts on the host only.
var events: WorldEvents = null
## The capture keeper and scene runner (guardacostas-capture): a child node, added in _ready.
var capture: CaptureScene = null
var run_record: RunRecord = RunRecord.new()  # Host: this run's flags, creature counts and effect limits; a client keeps the kills it is shown (coop-full-run) and the host's flags (los-finales).
## los-finales, host: how many run-flag messages it has sent (a set to a joiner counts once).
var run_flags_sent: int = 0
## Host (art-pass "Look slots in a rematch", cual-es-cual): the look slot of each peer who has one, by peer id. The
## shell sets it before start() from the old session's look_slots(), whose ids stay, or from a kept run's host; the
## lobby adds whoever comes in (_keep_seat).
var carried_looks: Dictionary[int, int] = {}
## Host (no-ha-pasado): the look slot of each player who was in this run and is away, by player id: whoever comes
## back, on this evening or another, is drawn as the person they were, whatever the order they come in.
## cual-es-cual: and of everybody who has been here since the host opened the lobby, the lobbies of "Otra vez" included.
var looks_away: Dictionary[String, int] = {}
## Host (cual-es-cual): the look slot each friend had the last time they played with this host (GameSettings.crew), by
## player id: theirs again unless somebody of `looks_away` has it.
var looks_before: Dictionary[String, int] = {}
# cual-es-cual, host: the look each player who was in the lobby goes into the run with (CrewLooks.deal).
var _dealt: Dictionary[int, String] = {}
## quien-mira-oye: the teammate this peer watches while its own player is dead or waits on the shore (SpectateView), or null.
## This peer's view only: never sent, never read by the simulation.
var watched: PlayerBody = null

var _bodies: Dictionary[int, PlayerBody] = {}
## Host: the island asks already answered ("peer|island|index"); request_island answers each once.
var _island_asks: Dictionary[String, bool] = {}
## The most island asks the host keeps: a sanity bound, far above a run's islands and peers.
const MAX_ISLAND_ASKS: int = 256
## Host: each peer's rate limits.
var _limits: Dictionary[int, PeerLimits] = {}
# el-recomendado: peer -> the voice the host told before that peer's body spawned here.
var _voices_told: Dictionary[int, String] = {}
# la-practica: skill XP the host told before the body spawned here.
var _practica_told: Dictionary[int, PackedInt32Array] = {}
# los-nombretes: the same for what a player has been up to.
var _fechorias_told: Dictionary[int, PackedInt32Array] = {}
## Host: seconds left before each dropped client's player is removed.
var _dropped: Dictionary[int, float] = {}
# amigo-sin-senal: the host's count of each client's silence; on a client, seconds to its next sign of life.
var _line: LineWatch = LineWatch.new()
# uno-se-apura, host: who has let go of the keyboard.
var _idle: IdleWatch = IdleWatch.new()
## me-estan-llamando, a client: the host's phone said that it was leaving the game and has not come back.
var host_away: bool = false
var _patience: LinePatience = LinePatience.new()
var _beat_left_s: float = 0.0
## Host: seconds left for each connected peer to send its join request, or to hang up once refused.
var _awaiting: Dictionary[int, float] = {}
## Client (la-firma): it has asked to come in, and the host has not asked who they are nor let them in yet.
var _at_the_door: bool = false
## Host (la-firma): who has been asked to prove who they are: peer -> {question, name, id, public}.
var _asked: Dictionary[int, Dictionary] = {}
## Host: which player id belongs to which peer this run.
var _identities: IdentityRegistry = IdentityRegistry.new()
## Host: new peers whose takeover waits for the end of the network poll (takeover-after-poll).
var _taking_over: Dictionary[int, bool] = {}
## The peer each body first spawned under, by its current peer (they differ after a rebind).
var _spawn_peer: Dictionary[int, int] = {}
## Names of the players removed after their 90 s, in removal order (on every peer).
var _removed: Array[String] = []
## el-que-quedo, host: somebody else is in this run or was, on another evening too: whoever is left is not `lone`.
var had_company: bool = false
## Why each of them is gone, parallel to `_removed` (a DeathCause id).
var _removed_causes: Array[StringName] = []
# seguir-juntos, host: the peers whose player was given back the part the run kept.
var _returned: Dictionary[int, bool] = {}
# seguir-juntos, host: how many of its last words (`tell_put_away`) each peer has not said that it heard.
var _unaware: Dictionary[int, int] = {}
var _joined: int = 0
## Host: numbers the pick-ups it spawns, so every peer gives a node the same name.
var _pickup_serial: int = 0
# las-manos-en-la-obra: the last flight shown of each item: [peer, physics frame].
var _took: Dictionary[StringName, Array] = {}
# ahi-te-va: the host counts the throws (each picks the next line); everybody, by thrower, when they may call
# out again.
var _toss_count: int = 0
var _toss_call_at: Dictionary[int, float] = {}
## Host: the same for creatures, build sites and structures.
var _creature_serial: int = 0
var _companion_serial: int = 0
# el-entierro: the graves the host spawned this run, for their names.
var _grave_serial: int = 0
var _site_serial: int = 0
var _structure_serial: int = 0
## Host: paths, in this session, of the level's synced sites built and gone. A joiner's own copy of
## one stands unbuilt until it asks; a site placed again at that path answers for itself.
var _built_sites: Dictionary[String, bool] = {}
## Host, anima: what the dead may still do, and when each last did it.
var anima: Anima = Anima.new()
## Host: when each peer last shooed a creature.
var _shoo_at_s: Dictionary[int, float] = {}
## Host (la-pelea): every player's swings and how soon each may swing again. On a client, its own player's.
var pelea: Pelea = Pelea.new()
## golpe-al-momento (client): when each swing of its own that it has drawn was pressed, until the host shows
## the same one.
var _own_swings: Array[float] = []
## Host: seconds until the next periodic clock message.
var _resync_left_s: float = 0.0
var _started: bool = false

@onready var players: Node2D = $Players
@onready var player_spawner: MultiplayerSpawner = $PlayerSpawner
@onready var entities: Node2D = $Entities
@onready var entity_spawner: MultiplayerSpawner = $EntitySpawner
@onready var pickups: Node2D = $Pickups
@onready var pickup_spawner: MultiplayerSpawner = $PickupSpawner


func _init() -> void:
	clock = _ticks_s


func _ready() -> void:
	player_spawner.spawn_function = _spawn_player
	pickup_spawner.spawn_function = _spawn_pickup
	entity_spawner.spawn_function = _spawn_entity
	events = WorldEvents.new()
	events.name = &"WorldEvents"
	add_child(events)
	events.noise_made.connect(_on_noise_made)
	capture = CaptureScene.new()
	capture.name = CaptureScene.NODE_NAME
	add_child(capture)
	# la-chismosa, bengala, smouldering-scrub: the session's lights and smoke, on every peer.
	LightKeeper.of(self)
	# fruta-roja: the identify game's looks and what the party knows, on every peer.
	IdentifyKeeper.of(self)
	# de-cangrejo: the dead who walk as crabs, on every peer.
	Cangrejos.of(self)
	# a-quien-le-toca: rock, paper, scissors between two of them.
	Suertes.of(self)
	AlBate.of(self)
	# se-te-ve-en-el-cuerpo: who holds something out to whom.
	Giving.of(self)
	Llegadas.of(self)
	SinGasolina.of(self)
	SeguirSin.of(self)
	if phrases == null:
		phrases = QuickChatPhrases.from_catalog(GameState.content)


## Starts the session on the branch's current peer. The host (or solo) spawns its own player
## and then one per joining peer; a client receives everything from the host.
func start(lobby: bool = false) -> void:
	if _started:
		return
	_started = true
	if multiplayer.is_server():
		phase = Phase.LOBBY if lobby else Phase.RUN
		roster[multiplayer.get_unique_id()] = GameSettings.clean_name(local_name)
		_pintas[multiplayer.get_unique_id()] = Pinta.checked(local_pinta)
		if local_identity != null:
			_identities.reserve(local_identity.id, local_identity.proof(), multiplayer.get_unique_id())
		if phase == Phase.LOBBY and not carried_looks.has(multiplayer.get_unique_id()):
			carried_looks[multiplayer.get_unique_id()] = 0
		multiplayer.peer_connected.connect(_on_peer_connected)
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
		# los-finales: every run flag the host sets or clears reaches the clients.
		if not run_record.flag_changed.is_connected(_on_run_flag_changed):
			run_record.flag_changed.connect(_on_run_flag_changed)
		if phase == Phase.RUN:
			_add_player(multiplayer.get_unique_id())
		# Peers that connected before start() are handled now.
		for peer_id: int in multiplayer.get_peers():
			_on_peer_connected(peer_id)
		if sky != null:
			sky.changed.connect(send_sky)
	else:
		multiplayer.server_disconnected.connect(_on_server_disconnected)
		if sky != null:
			sky.weather.rolls_enabled = false
		multiplayer.connected_to_server.connect(_request_join)
		if multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
			_request_join()


## Host: ends the lobby and spawns every player, the host first, then in join order. Returns
## false on a client or outside the lobby.
func begin_run() -> bool:
	if not multiplayer.is_server() or phase != Phase.LOBBY:
		return false
	var looks: Dictionary[int, Array] = looks_aboard()
	for peer_id: int in looks:
		_dealt[peer_id] = looks[peer_id][1]
	phase = Phase.RUN
	_add_player(multiplayer.get_unique_id())
	if before_the_rest.is_valid():
		before_the_rest.call()
	# Identified peers spawn in roster order; one still unidentified spawns when it asks.
	for peer_id: int in roster:
		if multiplayer.get_peers().has(peer_id):
			_admit(peer_id)
	# la-firma: whoever is still proving who they are hears it as they are let in (receive_lobby): the party may be full.
	for peer_id: int in roster:
		if multiplayer.get_peers().has(peer_id):
			run_begun.rpc_id(peer_id)
	_catch_up_all()
	run_started.emit()
	return true


## Client: sends this peer's name and identity to the host (once; the host ignores repeats).
func _request_join() -> void:
	var player_id: String = local_identity.id if local_identity != null else ""
	var public_key: PackedByteArray = local_identity.public_key() if local_identity != null else PackedByteArray()
	_at_the_door = true
	request_join.rpc_id(HOST_ID, local_name, player_id, public_key, local_pinta)


# Host: a joiner's name and who they say they are, once per peer. la-firma: whoever brings an id and a key is
# asked to prove it before anything else is done about them; anybody else comes in as a guest.
@rpc("any_peer", "call_remote", "reliable")
func request_join(player_name: String, player_id: String, public_key: PackedByteArray, pinta: String = "") -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == HOST_ID or roster.has(sender) or _asked.has(sender) or _taking_over.has(sender) or not multiplayer.get_peers().has(sender):
		return
	_pintas[sender] = Pinta.checked(pinta)
	# Into a full party only somebody who is of it already may come, so nobody else is kept waiting for their no.
	var is_of_it: bool = not _identities.peer_for(player_id) in [IdentityRegistry.NOBODY, HOST_ID]
	if not PlayerIdentity.is_hex(player_id, PlayerIdentity.ID_LENGTH) or not PlayerIdentity.is_public_key(public_key) or party_full() and not is_of_it:
		_let_in(sender, player_name, "", PackedByteArray())
		return
	_asked[sender] = {"question": PlayerIdentity.new_question(), "name": player_name, "id": player_id, "public": public_key}
	_awaiting[sender] = JOIN_TIMEOUT_S
	receive_question.rpc_id(sender, _asked[sender]["question"])


## Client (la-firma): the host asks this player to prove who they are. The key stays here. Answered once, at the
## door: a host who went on asking all evening could be passing on what another host asks.
@rpc("authority", "call_remote", "reliable")
func receive_question(question: PackedByteArray) -> void:
	if not _is_from_host() or not _at_the_door or local_identity == null:
		return
	_at_the_door = false
	var signature: PackedByteArray = local_identity.answer(question)
	# An empty one is no question of ours; and Godot cannot send bytes that are empty and alone.
	if not signature.is_empty():
		answer_question.rpc_id(HOST_ID, signature)


# Host (la-firma): the answer to its question, good for once. A wrong one is no crime: they come in as a guest.
@rpc("any_peer", "call_remote", "reliable")
func answer_question(signature: PackedByteArray) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if not multiplayer.is_server() or not _asked.has(sender) or not multiplayer.get_peers().has(sender):
		return
	var asked: Dictionary = _asked[sender]
	_asked.erase(sender)
	var proven: bool = PlayerIdentity.is_answer(signature, asked["question"], asked["id"], asked["public"])
	_let_in(sender, asked["name"], asked["id"], PlayerIdentity.proof_of(asked["public"]) if proven else PackedByteArray())


# Host: `sender` is `player_id` by `proof` (empty: a guest). In the run it spawns the joiner, or hands it back its
# dropped body (coop-reconnect); in the lobby it only joins the roster.
func _let_in(sender: int, player_name: String, player_id: String, proof: PackedByteArray) -> void:
	_awaiting.erase(sender)
	var outcome := _identities.claim(player_id, proof, sender, _is_dropped_peer)
	# coop-party-run: the network has room for one connection past a full party, so a player whose
	# game crashed can come back before the host notices (TAKEOVER); anyone else is told the party
	# is full and let go.
	var takes_back := outcome.kind == IdentityRegistry.Claim.RECLAIM or outcome.kind == IdentityRegistry.Claim.TAKEOVER
	if not takes_back and party_full():
		if outcome.kind == IdentityRegistry.Claim.NEW:
			_identities.release_peer(sender)
		receive_join_refused.rpc_id(sender, NetFailure.Reason.FULL)
		NetManager.turned_away.emit(NetFailure.Reason.FULL, GameSettings.clean_name(player_name))
		_awaiting[sender] = REFUSED_LEAVES_S
		return
	if outcome.kind == IdentityRegistry.Claim.TAKEOVER:
		# This runs inside the engine's network poll, which may still hold packets from the old
		# connection after this request. Closing it now makes the engine log each of them, so the
		# takeover waits until the poll is done (the old copy plays its body until then).
		_taking_over[sender] = true
		_take_over.call_deferred(sender, player_name, outcome)
		return
	_answer_join(sender, player_name, outcome)


## Host (coop-party-run): whether the party has MAX_PLAYERS already: the lobby's names, or in the
## run the players still connected (a dropped player keeps its body but not its place).
func party_full() -> bool:
	if phase == Phase.RUN and _started and not run_over:
		return _bodies.size() - _dropped.size() >= MAX_PLAYERS
	var present: int = 0
	for peer_id: int in roster:
		if _is_connected_peer(peer_id):
			present += 1
	return present >= MAX_PLAYERS


## Client (coop-party-run): the host turned this join away (a full party): the join fails with
## that reason, as one the network refused would.
@rpc("authority", "call_remote", "reliable")
func receive_join_refused(reason: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or reason <= NetFailure.Reason.NONE or reason >= NetFailure.Reason.size():
		return
	NetManager.refuse_join(reason as NetFailure.Reason)


# Host, after the poll that brought `sender`'s join request: the old connection is dead or a
# second copy, not timed out yet. Close it first, treat it as a drop, then answer `sender`.
func _take_over(sender: int, player_name: String, outcome: IdentityRegistry.Outcome) -> void:
	_taking_over.erase(sender)
	_close_peer(outcome.old_peer)
	_on_peer_disconnected(outcome.old_peer)
	_answer_join(sender, player_name, outcome)


# Host: the rest of a join request, once any takeover is done: the body back or a new player,
# then the reply.
func _answer_join(sender: int, player_name: String, outcome: IdentityRegistry.Outcome) -> void:
	var known_as: String = player_id_of(sender)
	if looks_away.has(known_as):
		carried_looks[sender] = looks_away[known_as]
	elif looks_before.has(known_as) and not looks_away.values().has(looks_before[known_as]):
		carried_looks[sender] = looks_before[known_as]
	var takes_back := outcome.kind == IdentityRegistry.Claim.RECLAIM or outcome.kind == IdentityRegistry.Claim.TAKEOVER
	var reclaimed := takes_back and _started and phase == Phase.RUN and _reclaim(outcome.old_peer, sender)
	var came: bool = false
	if not reclaimed:
		roster[sender] = free_name(player_name, roster)
		if phase == Phase.LOBBY:
			_keep_seat(sender)
		if _started and phase == Phase.RUN and not run_over:
			_admit(sender)
			came = body(sender) != null
	# el-polizon: before they hear of the crossings under way, so they find themselves in theirs.
	var how: Llegadas.How = Llegadas.of(self).place(sender) if came else Llegadas.How.ASHORE
	if phase == Phase.LOBBY and not kept_run.is_empty():
		var landing: Dictionary = kept_run["arrival"]["landing"]
		receive_kept_run.rpc_id(sender, kept_run["island"], kept_run["day"], kept_ids.has(player_id_of(sender)), kept_run["arrival"]["seed"], landing.get("to", &""))
	# la-clave: and which trip it is, before the lobby shows.
	if phase == Phase.LOBBY:
		receive_trip.rpc_id(sender, RunKind.of(self), RunKind.date(self), RunDice.number_of(self))
	if phase == Phase.LOBBY and group.x > 0:
		receive_group.rpc_id(sender, group.x, group.y, group.z)
	# la-balsa-con-nombre: the lobby says which raft they are getting on.
	if phase == Phase.LOBBY and not LaBalsa.painted_on(run_record).is_empty():
		_send_run_flags(sender)
	receive_lobby.rpc_id(sender, CrewLooks.with_roster(roster, looks_aboard()), phase == Phase.RUN and (reclaimed or not run_over), owner_map(), _removed, _removed_causes)
	# After the reply, whose owner map puts every body under its current peer (crossing-late-join).
	if _started and phase == Phase.RUN:
		_catch_up(sender)
	_share_roster(sender)
	if came:
		Llegadas.of(self).welcome(sender, how)


# Host: everybody from the lobby hears what anybody who joins later does. seguir-juntos: a run left for
# later was already going (so they hear once the island it began on is gone). la-ven-todos: a new one stands
# from the moment the lobby opens, before there is anybody to tell who waits on its first island.
func _catch_up_all() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	for peer_id: int in multiplayer.get_peers():
		if roster.has(peer_id):
			_catch_up(peer_id)


# Host: what a peer whose player is in the run now has missed of it.
func _catch_up(peer_id: int) -> void:
	if body(peer_id) == null:
		return
	if has_node(^"Routes"):
		(get_node(^"Routes") as IslandRoutes).send_progress(peer_id)
	_send_kills(peer_id)
	join_state_sent.emit(peer_id)


## seguir-juntos, host: a player of the run being gone on with who may come back, by their id.
func remember_player(id: String, proof: PackedByteArray) -> void:
	_identities.remember(id, proof)
	kept_ids[id] = true


## Host: the player id `peer_id` plays under ("" for a guest), the proof an id is known by, and the peer a
## player id is played by (0 for nobody).
func player_id_of(peer_id: int) -> String:
	return _identities.id_of(peer_id)


func player_proof_of(id: String) -> PackedByteArray:
	return _identities.proof_of(id)


func peer_playing(id: String) -> int:
	return _identities.peer_for(id)


## seguir-juntos, host: `peer_id`'s player has the part the run kept, so nothing its profile brings is
## added to it.
func note_returned(peer_id: int) -> void:
	_returned[peer_id] = true


func has_returned(peer_id: int) -> bool:
	return _returned.has(peer_id)


## seguir-juntos, host: players of the kept run who are not in it any more (as `removed_names`). Whoever waited in
## the lobby hears it now (quien-ya-no-viene); a later joiner does as they join (receive_lobby).
func restore_removed(names: Array, causes: Array) -> void:
	had_company = had_company or not names.is_empty()
	for index: int in names.size():
		_removed.append(names[index])
		_removed_causes.append(causes[index])
	for peer_id: int in roster:
		if multiplayer.get_peers().has(peer_id):
			receive_removed.rpc_id(peer_id, _removed, _removed_causes)


@rpc("authority", "call_remote", "reliable")
func receive_removed(names: Array, causes: Array) -> void:
	if _is_from_host():
		_take_removed(names, causes)


# Client: the host's whole list of removed players in place of this peer's.
func _take_removed(names: Array, causes: Array) -> void:
	_removed.clear()
	_removed_causes.clear()
	for index: int in names.size():
		var removed_name: Variant = names[index]
		if removed_name is String:
			_removed.append(GameSettings.clean_name(removed_name))
			var sent: Variant = causes[index] if index < causes.size() else null
			_removed_causes.append(DeathCause.checked(sent, _catalog(), DeathCause.REMOVED))


## seguir-juntos, host: `removed_name` is among the players again, dead as they were.
func forget_removed(removed_name: String) -> void:
	_drop_removed(removed_name)
	if not multiplayer.get_peers().is_empty():
		receive_not_removed.rpc(removed_name)


@rpc("authority", "call_remote", "reliable")
func receive_not_removed(removed_name: String) -> void:
	if _is_from_host():
		_drop_removed(removed_name)


func _drop_removed(removed_name: String) -> void:
	var at: int = _removed.find(removed_name)
	if at >= 0:
		_removed.remove_at(at)
		_removed_causes.remove_at(at)


## seguir-juntos, host: every client hears that the run is kept, before the host goes. se-acabo-pa-todos: or, not
## `kept`, that it is over.
func tell_put_away(kept: bool = true) -> void:
	for peer_id: int in multiplayer.get_peers():
		_unaware[peer_id] = _unaware.get(peer_id, 0) + 1
	if _unaware.is_empty():
		return
	receive_put_away.rpc(kept)


## seguir-juntos, host: whether somebody still connected has not heard it yet.
func waits_to_be_heard() -> bool:
	for peer_id: int in multiplayer.get_peers():
		if _unaware.has(peer_id):
			return true
	return false


@rpc("authority", "call_remote", "reliable")
func receive_put_away(kept: bool) -> void:
	if _is_from_host():
		put_away = kept
		called_off = not kept
		note_put_away.rpc_id(HOST_ID)


@rpc("any_peer", "call_remote", "reliable")
func note_put_away() -> void:
	if multiplayer.is_server():
		var peer_id: int = multiplayer.get_remote_sender_id()
		_unaware[peer_id] = _unaware.get(peer_id, 0) - 1
		if _unaware[peer_id] <= 0:
			_unaware.erase(peer_id)


@rpc("authority", "call_remote", "reliable")
func receive_kept_run(island_index: int, day: int, mine: bool, run_seed: int, to: StringName) -> void:
	if _is_from_host():
		var island: int = clampi(island_index, 1, MAX_ISLAND_INDEX)
		var landing: Dictionary = {"to": to, "index": island} if not to.is_empty() else {}
		kept_run = {"island": island, "day": maxi(day, 1), "mine": mine, "arrival": {"seed": run_seed, "landing": landing}}


# la-clave (coop-networking "The party's clave"): from the host alone, and only a trip there can be.
@rpc("authority", "call_remote", "reliable")
func receive_trip(kind: int, date: int, number: int) -> void:
	if _is_from_host() and kind >= 0 and kind < RunKind.Kind.size() and date >= 0 and date <= MAX_DATE \
			and number > 0 and number <= MAX_RUN_NUMBER:
		trip = {"kind": kind, "date": date, "number": number}


## The kind of the trip this peer's lobby is waiting for.
func trip_kind() -> int:
	return RunKind.of(self) if multiplayer.is_server() else int(trip.get("kind", RunKind.Kind.NORMAL))


## The number of the trip this peer's lobby is waiting for, or 0 while a client has not heard it.
func trip_number() -> int:
	return RunDice.number_of(self) if multiplayer.is_server() else int(trip.get("number", 0))


@rpc("authority", "call_remote", "reliable")
func receive_group(runs: int, mile: int, landings: int) -> void:
	if _is_from_host():
		group = Vector3i(maxi(runs, 0), clampi(mile, 0, Journey.total_miles()), clampi(landings, 0, maxi(runs, 0)))


@rpc("authority", "call_remote", "reliable")
func receive_lobby(roster_data: Dictionary, in_run: bool, owners: Dictionary, removed: Array, removed_causes_data: Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	_at_the_door = false
	_take_removed(removed, removed_causes_data)
	# Bodies re-bound before this peer joined still carry their first peer in the spawn data.
	for spawned_as: Variant in owners:
		var current: Variant = owners[spawned_as]
		if spawned_as is int and current is int:
			_rebind_body(spawned_as, current)
	roster = clean_roster(roster_data)
	_crew_looks = CrewLooks.read(roster_data)
	phase = Phase.RUN if in_run else Phase.LOBBY
	if local_reading and not in_run:
		note_reading.rpc_id(HOST_ID, true)
	lobby_received.emit(in_run)


## al-bote, client: this player is done with their summary.
func done_reading() -> void:
	if not local_reading:
		return
	local_reading = false
	if phase == Phase.LOBBY and not multiplayer.is_server():
		note_reading.rpc_id(HOST_ID, false)


# al-bote, host: a client in the lobby is still on the summary of the run before, or is done with it.
@rpc("any_peer", "call_remote", "reliable")
func note_reading(on: bool) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if not multiplayer.is_server() or phase != Phase.LOBBY or not roster.has(sender) or reading.has(sender) == on:
		return
	if on:
		reading[sender] = true
	else:
		reading.erase(sender)
	roster_updated.emit()


@rpc("authority", "call_remote", "reliable")
func record_removed(peer_id: int, removed_name: String, cause: StringName) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	# The host's despawn follows; the player is already gone from this session's players.
	_bodies.erase(peer_id)
	_spawn_peer.erase(peer_id)
	_record_removal(peer_id, GameSettings.clean_name(removed_name), DeathCause.checked(cause, _catalog(), DeathCause.REMOVED))


## The players removed after their 90 s, in removal order. They count as dead for the rest of
## the run: the run summary lists them, and they are not survivors for the ending or Experiencia.
func removed_names() -> Array[String]:
	return _removed.duplicate()


## Why each removed player is gone, in removal order: `removed`, or the cause their meters died
## of while they were away.
func removed_causes() -> Array[StringName]:
	return _removed_causes.duplicate()


func _record_removal(peer_id: int, removed_name: String, cause: StringName) -> void:
	_removed.append(removed_name)
	_removed_causes.append(cause)
	removal_recorded.emit(peer_id, removed_name)


@rpc("authority", "call_remote", "reliable")
func rebind_player(old_peer: int, new_peer: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	_rebind_body(old_peer, new_peer)


## Host: spawn peer → current peer for every body that changed hands, for a joiner.
func owner_map() -> Dictionary:
	var owners: Dictionary = {}
	for peer_id: int in _spawn_peer:
		if _spawn_peer[peer_id] != peer_id:
			owners[_spawn_peer[peer_id]] = peer_id
	return owners


# Host: hands `old_peer`'s dropped body to `new_peer` everywhere. False if it is gone.
func _reclaim(old_peer: int, new_peer: int) -> bool:
	var reclaimed := body(old_peer)
	if reclaimed == null or not _dropped.has(old_peer):
		return false
	_dropped.erase(old_peer)
	_line.forget(old_peer)
	_idle.forget(old_peer)
	reclaimed.net.net_dropped = false
	reclaimed.net.net_away = false
	_limits.erase(old_peer)
	_limits[new_peer] = PeerLimits.new()
	_rebind_body(old_peer, new_peer)
	_stand_again(reclaimed)
	PeerBook.move(_returned, old_peer, new_peer)
	rebind_player.rpc(old_peer, new_peer)
	# lo-que-se-perdio: the flags first, as for a joiner (_admit).
	_send_run_flags(new_peer)
	_tell_world(new_peer, true)
	return true


# Down only because the client dropped: it stands again. Meters that downed it keep it down.
func _stand_again(player: PlayerBody) -> void:
	var meters := player.meters
	if not (meters.downed or meters.last_stand or meters.dead):
		player.set_downed(false)


# Every peer: the body of `old_peer` now belongs to `new_peer` (the name goes with it).
func _rebind_body(old_peer: int, new_peer: int) -> void:
	var moved := body(old_peer)
	if moved == null or old_peer == new_peer:
		return
	_bodies.erase(old_peer)
	_bodies[new_peer] = moved
	_spawn_peer[new_peer] = _spawn_peer.get(old_peer, old_peer)
	_spawn_peer.erase(old_peer)
	if roster.has(old_peer):
		roster[new_peer] = roster[old_peer]
		roster.erase(old_peer)
	var role := PlayerNet.role_for(multiplayer.is_server(), multiplayer.get_unique_id(), new_peer)
	moved.rebind(new_peer, role, send_intents)
	player_rebound.emit(old_peer, new_peer, moved)


func _is_dropped_peer(peer_id: int) -> bool:
	return _dropped.has(peer_id)


# Host: closes `peer_id`'s connection and forgets the peer at once, so nothing more is sent to
# a connection that is closing. SceneMultiplayer emits no peer_disconnected for it.
func _close_peer(peer_id: int) -> void:
	if not multiplayer.get_peers().has(peer_id):
		return
	var scene_api := multiplayer as SceneMultiplayer
	if scene_api != null:
		scene_api.disconnect_peer(peer_id)
	else:
		multiplayer.multiplayer_peer.disconnect_peer(peer_id)


## irse-tambien-cuenta, the host: hangs up on every client, before the session goes. Were it freed first, the players
## would leave each client's screen with the line still up, and nobody could add up what the run was worth to them.
func hang_up() -> void:
	if multiplayer.get_peers().is_empty() or not multiplayer.is_server():
		return
	for peer_id: int in multiplayer.get_peers():
		_close_peer(peer_id)


@rpc("authority", "call_remote", "reliable")
func update_roster(roster_data: Dictionary) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	roster = clean_roster(roster_data)
	_crew_looks = CrewLooks.read(roster_data)
	roster_updated.emit()


@rpc("authority", "call_remote", "reliable")
func run_begun() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	_at_the_door = false
	phase = Phase.RUN
	run_started.emit()


## The name for a player who gave none: "Balsero N" with the first N from the lobby's size up
## that nobody in the lobby already has.
static func default_name(current: Dictionary[int, String]) -> String:
	var number := current.size() + 1
	while current.values().has("%s %d" % [GameSettings.DEFAULT_NAME, number]):
		number += 1
	return "%s %d" % [GameSettings.DEFAULT_NAME, number]


## dos-tocayos: the name a player goes by aboard: `raw` cleaned, with the first number that makes it
## nobody else's when somebody aboard already has it, and a "Balsero N" when it is empty. cual-es-cual: "jose" and
## "José" are the same name to whoever reads them (GameSettings.same_name).
static func free_name(raw: String, current: Dictionary[int, String]) -> String:
	var asked := GameSettings.called(GameSettings.clean_name(raw, default_name(current)), false)
	var given := asked
	var number: int = 2
	while current.values().any(func(other: String) -> bool: return GameSettings.same_name(other, given)):
		var tail := " %d" % number
		given = asked.left(GameSettings.MAX_NAME_LENGTH - tail.length()).strip_edges() + tail
		number += 1
	return given


## The int → cleaned-name pairs of a roster that arrived over the network; anything else is
## dropped.
static func clean_roster(data: Dictionary) -> Dictionary[int, String]:
	var cleaned: Dictionary[int, String] = {}
	for key: Variant in data:
		var value: Variant = data[key]
		if key is int and value is String:
			cleaned[key] = GameSettings.clean_name(value)
	return cleaned


# Host: sends the roster to every client but `except` (which already has it) and tells itself.
func _share_roster(except: int = 0) -> void:
	var sent: Dictionary = CrewLooks.with_roster(roster, looks_aboard())
	for peer_id: int in multiplayer.get_peers():
		if peer_id != except:
			update_roster.rpc_id(peer_id, sent)
	roster_updated.emit()


## cuatro-en-la-balsa (coop-networking "Looks in the lobby"): each player aboard's [look slot, pinta] while the
## lobby is open, by peer id: the host deals them as `begin_run` will spawn them; a client has what the
## host last sent. Empty once the run began, where the bodies carry them.
func looks_aboard() -> Dictionary[int, Array]:
	if phase != Phase.LOBBY:
		return {}
	if not multiplayer.is_server():
		return _crew_looks
	var aboard: Array[int] = [multiplayer.get_unique_id()]
	for peer_id: int in roster:
		if peer_id != aboard[0] and multiplayer.get_peers().has(peer_id):
			aboard.append(peer_id)
	return CrewLooks.deal(aboard, carried_looks, _pintas)


# Host: shares a look picked in the lobby, LOOK_SHARE_S after the one before at the earliest.
func _share_looks(delta: float) -> void:
	_look_share_in = maxf(_look_share_in - delta, 0.0)
	if not _look_picked or _look_share_in > 0.0:
		return
	_look_picked = false
	if phase == Phase.LOBBY:
		_look_share_in = LOOK_SHARE_S
		_share_roster()


# Host: counts down the dropped players and removes each one when its time is up, and
# disconnects peers that never sent their join request.
func _physics_process(delta: float) -> void:
	_resync_sky(delta)
	_share_looks(delta)
	_step_line(EarClock.s(delta))
	_cross_strokes(delta)
	# el-sueno-cunde: who is at the door, dropped or away waits in real seconds, however fast the sleepers' night runs.
	var real_s: float = EarClock.s(delta)
	for peer_id: int in _awaiting.keys():
		var waiting: float = _awaiting[peer_id] - real_s
		if waiting > 0.0:
			_awaiting[peer_id] = waiting
		else:
			_awaiting.erase(peer_id)
			_asked.erase(peer_id)
			_close_peer(peer_id)
	for peer_id: int in _dropped.keys():
		var left: float = _dropped[peer_id] - real_s
		if left > 0.0:
			_dropped[peer_id] = left
		else:
			_dropped.erase(peer_id)
			_remove_player(peer_id)
			# Away and not gone: nobody is left for that connection to play.
			_close_peer(peer_id)


## Whether `peer_id` dropped and its player is waiting out the countdown. The host owns the
## countdown; a client reads the flag the host writes into the body's synced state, so every peer
## (a late joiner too) agrees.
func is_dropped(peer_id: int) -> bool:
	if multiplayer.is_server():
		return _dropped.has(peer_id)
	var player := body(peer_id)
	return player != null and player.net.net_dropped


## irse-tambien-cuenta: whether anybody but `peer_id`'s player is alive and playing: not a body whose player is gone.
func others_play_on(peer_id: int) -> bool:
	return peer_ids().any(func(id: int) -> bool: return id != peer_id and not body(id).meters.dead and not is_dropped(id))


## amigo-sin-senal: whether nothing has come from `peer_id`'s client for PlayerNet.SILENCE_S while the
## connection still stands. False for the host, for a dropped player and solo. Every peer agrees, as
## with `is_dropped`.
func is_silent(peer_id: int) -> bool:
	var player := body(peer_id)
	return player != null and player.net.net_silent and not is_dropped(peer_id)


## me-estan-llamando: whether `peer_id` is dropped because their phone said so (a call, another app). Every peer
## agrees, as with `is_dropped`.
func is_away(peer_id: int) -> bool:
	var player := body(peer_id)
	return player != null and player.net.net_away and is_dropped(peer_id)


## me-estan-llamando: this peer's phone is about to stop the game (`away`), or lets it go on: it says so at once,
## for after this frame it may say nothing more. Nobody is told solo.
func say_away(away: bool) -> void:
	var line: MultiplayerPeer = multiplayer.multiplayer_peer
	if line == null or line.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED or multiplayer.get_peers().is_empty():
		return
	if multiplayer.is_server():
		_patience.wait(line, away)
		receive_host_away.rpc(away)
	else:
		receive_away.rpc_id(HOST_ID, away)
	NetPeers.send_now(line)


# Host: `sender`'s phone took them out of the run, or they are back on the same line. Their body waits as a
# dropped one does, longer.
@rpc("any_peer", "call_remote", "reliable")
func receive_away(away: bool) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	var player := body(sender)
	if not multiplayer.is_server() or phase != Phase.RUN or player == null:
		return
	if away and not _dropped.has(sender):
		player.net.net_away = true
		_keep_body(sender, AWAY_S)
	elif not away and player.net.net_away:
		if party_full():
			# Somebody else took the place: as a join that finds the party full.
			_close_peer(sender)
			return
		_dropped.erase(sender)
		_line.forget(sender)
		player.net.net_dropped = false
		player.net.net_away = false
		_limits[sender] = PeerLimits.new()
		_stand_again(player)


# Client: the run waits for the host's phone.
@rpc("authority", "call_remote", "reliable")
func receive_host_away(away: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or away == host_away:
		return
	host_away = away
	_patience.wait(multiplayer.multiplayer_peer, away)
	var mine := body(multiplayer.get_unique_id())
	if mine != null:
		# It stands and waits from now, not once the silence is noticed; and goes on as soon.
		mine.net.silent_s = PlayerNet.SILENCE_S if away else 0.0
	host_away_changed.emit()


# suelta-al-caer: a client whose host has said nothing for HOST_GIVEN_UP_S hangs up itself, and the poll
# tells everyone as it does when the host hangs up (`_on_server_disconnected`). ENet asks again after twice as
# long each time, so after a line that stuttered it could take over a minute to say so, of the 90 s the
# player's place is kept.
func _give_host_up(line: MultiplayerPeer) -> void:
	if line.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		line.close()
		multiplayer.poll()


# amigo-sin-senal. Host: counts every client's silence and writes it into their bodies' synced state.
# Client: says it is here, whatever its player is doing (a downed or captive one sends no intents),
# unless it waits for the host itself: then it is as good as gone to the others. `delta` is in real seconds:
# el-sueno-cunde: a friend's line is no quieter because the sleepers' night runs fast.
func _step_line(delta: float) -> void:
	# A session whose connection has just closed has nobody to count nor to tell.
	var line: MultiplayerPeer = multiplayer.multiplayer_peer
	if line == null or line.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	_patience.step(line, delta)
	if multiplayer.is_server():
		_line.step(delta)
		for peer_id: int in _bodies:
			if is_instance_valid(_bodies[peer_id]):
				_bodies[peer_id].net.net_silent = _line.is_silent(peer_id)
				var hides: bool = _bodies[peer_id].stealth_state != MovementStep.Stealth.VISIBLE and RestKeeper.island_threat(self)
				_idle.step(peer_id, _bodies[peer_id], delta, hides or has_left(peer_id) or IdleWatch.waits_out_the_storm(self, _bodies[peer_id]))
				_bodies[peer_id].net.net_idle = _idle.is_idle(peer_id)
		return
	_beat_left_s -= delta
	var mine := body(multiplayer.get_unique_id())
	var given_up: bool = mine != null and mine.net.waits_for_host() and mine.net.silent_s >= HOST_GIVEN_UP_S
	if host_away:
		given_up = _patience.waited_s >= AWAY_S
	if given_up:
		# Once this frame is over: the session is not half a client and half offline in the middle of it.
		_give_host_up.call_deferred(line)
		return
	if _beat_left_s > 0.0 or mine == null or mine.net.waits_for_host():
		return
	_beat_left_s = LineWatch.BEAT_S
	still_here.rpc_id(HOST_ID)


## amigo-sin-senal: a client's sign of life.
@rpc("any_peer", "call_remote", "unreliable")
func still_here() -> void:
	_hear(multiplayer.get_remote_sender_id())


# Host: something came from `sender`, if they are playing.
func _hear(sender: int) -> void:
	if multiplayer.is_server() and sender != HOST_ID and body(sender) != null and not _dropped.has(sender):
		_line.hear(sender)


## Host: seconds before a dropped client's player is removed (0 if it is not dropped).
func disconnect_time_left(peer_id: int) -> float:
	return _dropped.get(peer_id, 0.0)


## Host: cuts a dropped player's time left to at most `at_most_s` (escape-routes "Split parties":
## IslandTravel does it when dropped players are all that keep riders waiting). Nothing elsewhere.
func shorten_drop(peer_id: int, at_most_s: float) -> void:
	if multiplayer.is_server() and _dropped.has(peer_id):
		_dropped[peer_id] = minf(_dropped[peer_id], at_most_s)


## lo-prometido: how long the host keeps the place of `own`, whose line just went, as far as their screen can tell:
## less when everybody else already waits on the next shore (IslandTravel cuts it then).
func place_kept_s(own: PlayerBody) -> float:
	var waited_for: bool = false
	for peer_id: int in _bodies:
		var other: PlayerBody = body(peer_id)
		if other == null or other == own or other.meters.dead or other.net.net_dropped:
			continue
		if not other.left_island:
			return DISCONNECT_DOWNED_S
		waited_for = true
	# Whoever is at sea has left: the host waits for them the whole time.
	var ashore: bool = own != null and not own.left_island and not has_left(peer_of(own))
	return IslandTravel.DROPPED_HOLD_S if waited_for and ashore else DISCONNECT_DOWNED_S


## Host: the difficulty for an island set up now, from the living, connected players (dropped
## players do not count). `alive` decides who is alive; by default every connected player is,
## until the meters say a player is dead.
func island_difficulty(alive: Callable = Callable()) -> DifficultyScaling:
	var living: int = 0
	for peer_id: int in peer_ids():
		if _dropped.has(peer_id):
			continue
		var player := body(peer_id)
		var counts: bool = alive.call(player) if alive.is_valid() else is_alive(player)
		if counts:
			living += 1
	return DifficultyScaling.for_players(living)


## Whether a player is alive: true unless its meters report it dead.
static func is_alive(player: PlayerBody) -> bool:
	return player.meters == null or not player.meters.dead


## Whether this session may pause: only solo (the offline peer, one player). Co-op, and a host
## waiting alone for joiners, never pause.
func can_pause() -> bool:
	return multiplayer.multiplayer_peer is OfflineMultiplayerPeer and peer_ids().size() <= 1


## Pauses or resumes the whole simulation (every node that inherits the tree's pause: players,
## meters, creatures, patrols, weather and clock). Returns false when pausing is not allowed.
func set_paused(value: bool) -> bool:
	if value and not can_pause():
		return false
	get_tree().paused = value
	paused_changed.emit(value)
	return true


## The session `node` belongs to (itself or its nearest CoopSession ancestor), or null.
static func of(node: Node) -> CoopSession:
	var at: Node = node
	while at != null and not at is CoopSession:
		at = at.get_parent()
	return at as CoopSession


## Host (coop-party-run): the clients a node of the island may send its own messages to: those
## with a player in the run. A player still joining has only the island it started on, and builds the
## host's from the join reply (asking for live state then); a message naming a node of the host's
## island before that finds no node there, which is an engine error on that client. Every connected
## client when `node` is under no session (a bare test).
static func run_peers(node: Node) -> Array[int]:
	var out: Array[int] = []
	if node == null or not node.is_inside_tree():
		return out
	var connected: PackedInt32Array = node.multiplayer.get_peers()
	var session := of(node)
	if session == null:
		out.assign(Array(connected))
		return out
	for peer: int in session.peer_ids():
		if peer != HOST_ID and connected.has(peer):
			out.append(peer)
	return out


## The language `session` shows its text in, or Spanish without a session (or a freed one).
static func locale_of(session: CoopSession) -> String:
	return session.locale if is_instance_valid(session) else Habla.locale


## The body of `peer_id`'s player in this session, or null.
func body(peer_id: int) -> PlayerBody:
	var found: Variant = _bodies.get(peer_id)
	return found as PlayerBody if is_instance_valid(found) else null


## The peer whose player `player` is now, or 0 if it is not in this session. Ask this, not the
## node name: a reclaimed body keeps the name of the peer it first spawned under.
func peer_of(player: PlayerBody) -> int:
	for peer_id: int in _bodies:
		if _bodies[peer_id] == player:
			return peer_id
	return 0


## mijo-y-mija: whether `peer_id`'s player is a woman; false for nobody.
func is_woman(peer_id: int) -> bool:
	var player := body(peer_id)
	return player != null and player.is_woman()


## The name `peer_id` plays under ("Balsero", or "Balsera", until one is known).
func player_name(peer_id: int) -> String:
	return GameSettings.called(roster.get(peer_id, GameSettings.DEFAULT_NAME), is_woman(peer_id))


## Peer ids with a player in this session, sorted.
func peer_ids() -> Array[int]:
	var ids: Array[int] = []
	for id: int in _bodies:
		if is_instance_valid(_bodies[id]):
			ids.append(id)
	ids.sort()
	return ids


## cual-es-cual: the same by the place each has in the party, which is one order on every screen and in every trip: a
## peer's number is drawn anew each time they come in.
func peers_by_place() -> Array[int]:
	var ids: Array[int] = peer_ids()
	ids.sort_custom(func(a: int, b: int) -> bool:
		var places := Vector2i(body(a).look_slot, body(b).look_slot)
		return places.x < places.y if places.x != places.y else a < b)
	return ids


## la-misma-suerte (coop-networking "Players in seat order before a die"): the bodies in this session by their
## seats (look slots, the host's first), and between two who hold one seat, who joined first. The number of a
## connection is new every time, so whatever is ordered before a die is rolled over it is ordered by this.
func bodies_by_seat() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for peer_id: int in _bodies:
		if is_instance_valid(_bodies[peer_id]):
			found.append(_bodies[peer_id])
	return in_seat_order(found)


## `bodies` in that order. A body keeps its place among its parent's children when it changes hands, so whoever
## joined first comes first there.
static func in_seat_order(bodies: Array[PlayerBody]) -> Array[PlayerBody]:
	var ordered: Array[PlayerBody] = bodies.duplicate()
	ordered.sort_custom(func(a: PlayerBody, b: PlayerBody) -> bool:
		return a.look_slot < b.look_slot or a.look_slot == b.look_slot and a.get_index() < b.get_index())
	return ordered


## Sends one message of this peer's own player's intents to the host (PlayerNet calls it with the
## unacknowledged ones, oldest first). Unreliable: a lost message's intents come again with the next.
func send_intents(intents: Array[PendingIntent]) -> void:
	if not intents.is_empty():
		var own := body(multiplayer.get_unique_id())
		submit_intents.rpc_id(HOST_ID, IntentRuns.pack(intents, own.net.net_step if own != null else 0))


@rpc("any_peer", "call_local", "unreliable")
func submit_intents(message: PackedByteArray) -> void:
	if not multiplayer.is_server():
		return
	_hear(multiplayer.get_remote_sender_id())
	_receive_intents(multiplayer.get_remote_sender_id(), message)


## Host: whether `peer_id` may have one more intent claiming `delta` seconds now (its intent
## count and simulated-time limits). The host's own player is trusted and never limited, so a
## solo player never loses input. Over-limit intents are dropped without a log line.
func accept_intent(peer_id: int, delta: float) -> bool:
	if peer_id == HOST_ID:
		return true
	var limits: PeerLimits = _limits.get(peer_id)
	return limits != null and limits.allow_intent(delta, clock.call())


# Host: one intent message from `sender` (resolved from the RPC, never from its payload). A message that
# is not one of ours (IntentRuns) or that holds an invalid intent is dropped whole. The numbers the body has
# already queued (repeats from an earlier message, or a late message) are not even read.
func _receive_intents(sender: int, message: PackedByteArray) -> void:
	var target := body(sender)
	if target == null:
		return
	var intents: Array[PendingIntent] = IntentRuns.unpack(message, target.net.last_queued_seq())
	for pending: PendingIntent in intents:
		if not is_valid_intent(pending.intent.direction, pending.delta):
			return
	if sender != HOST_ID and not intents.is_empty() and body(sender) != null:
		body(sender).net.line.take(IntentRuns.seen_step(message), HostClock.step_now())
	for pending: PendingIntent in intents:
		_receive_intent(sender, pending)


# Host: one intent from `sender`. A number the body has already queued (a repeat from an
# earlier message, or a late message) is skipped before the rate limits, so it costs nothing.
func _receive_intent(sender: int, pending: PendingIntent) -> void:
	var target := body(sender)
	if target == null or pending.seq <= target.net.last_queued_seq() or not accept_intent(sender, pending.delta):
		return
	target.net.enqueue(pending.seq, pending.intent, pending.delta, pending.presses)


## Host, seguir-sin: `peer_id`'s player is at the keys, whatever they are doing there.
func stir(peer_id: int) -> void:
	_idle.stir(peer_id)
	var player := body(peer_id)
	if player != null:
		player.net.net_idle = false


## This peer's player says the quick-chat phrase in `slot` (the wheel calls it).
func say(slot: int) -> void:
	request_quick_chat.rpc_id(HOST_ID, slot)


@rpc("any_peer", "call_local", "reliable")
func request_quick_chat(slot: int) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if body(sender) == null or slot < 0 or slot >= phrases.size():
		return
	var limits: PeerLimits = _limits.get(sender)
	if limits == null or not limits.allow_quick_chat(clock.call()):
		return
	_idle.stir(sender)
	show_quick_chat.rpc(sender, slot)


@rpc("authority", "call_local", "reliable")
func show_quick_chat(peer_id: int, slot: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	var speaker := body(peer_id)
	if speaker == null or slot < 0 or slot >= phrases.size():
		return
	# el-recomendado: a background with a voice of its own says its own line for the slot.
	var own_line: String = Oficio.quick_line(speaker, slot, locale)
	var said: SpeechBubble = show_bubble(Cangrejos.figure_of(self, peer_id), own_line if not own_line.is_empty() else phrases.text(slot, locale, speaker.is_woman()), phrases.voice(slot))
	said.called = true
	quick_chat_shown.emit(peer_id, slot)


## mira-pa-lla (coop-networking "Pointing for the party"): this peer's player points at `at` (session
## coordinates). Alone there is nobody to point for.
func point_at(at: Vector2) -> void:
	request_point.rpc_id(HOST_ID, at)


@rpc("any_peer", "call_local", "reliable")
func request_point(at: Vector2) -> void:
	if not multiplayer.is_server() or multiplayer.get_peers().is_empty():
		return
	var sender: int = _sender()
	if not PartyMark.may_point(self, sender, at):
		return
	# It shares the phrases' limit: both are a player calling out.
	var limits: PeerLimits = _limits.get(sender)
	if limits == null or not limits.allow_quick_chat(clock.call()):
		return
	_idle.stir(sender)
	Fechorias.tally(body(sender), Fechorias.Deed.POINTED)
	show_point.rpc(sender, at)


@rpc("authority", "call_local", "reliable")
func show_point(peer_id: int, at: Vector2) -> void:
	if _is_from_host() and body(peer_id) != null and at.is_finite():
		party_pointed.emit(peer_id, at)


## anima (coop-networking "Ánima"): this peer's dead player asks to do `act` (an Anima.Act) at `at`
## (session coordinates). The host decides; nothing happens here until it answers.
func ask_anima(act: int, at: Vector2) -> void:
	request_anima.rpc_id(HOST_ID, act, at)


@rpc("any_peer", "call_local", "reliable")
func request_anima(act: int, at: Vector2) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = _sender()
	if _allow_request(sender):
		answer_anima(sender, act, at)


## Host: does `act` for the dead player of `peer` and shows it to everybody. Whether there was anything to do.
func answer_anima(peer: int, act: int, at: Vector2) -> bool:
	var shown: Dictionary = anima.answer(self, peer, act, at, clock.call())
	if not shown.is_empty():
		show_anima.rpc(peer, act, shown["at"], shown["to"])
	return not shown.is_empty()


@rpc("authority", "call_local", "reliable")
func show_anima(peer_id: int, act: int, at: Vector2, to: Vector2) -> void:
	if not _is_from_host() or not Anima.is_act(act) or not at.is_finite() or not to.is_finite():
		return
	anima_shown.emit(peer_id, act, at, to)


## This peer's player crafts `recipe_id` at the workbench at `station_path` (relative to this
## session). The host checks and runs it; nothing changes here until the host's inventory syncs.
func craft(recipe_id: StringName, station_path: NodePath) -> void:
	request_craft.rpc_id(HOST_ID, recipe_id, station_path)


## This peer's player uses the item in `slot` (use number `use_index`), on `target_peer`'s player
## or, with 0, on themself.
func use_item(slot: int, use_index: int, target_peer: int = 0) -> void:
	request_use.rpc_id(HOST_ID, slot, use_index, target_peer)


## tool-verbs: this peer's player takes the item in inventory `slot` in hand (-1: nothing). The
## host keeps it on that player's body and reads it when an interaction asks for the tool's verb.
func hold_slot(slot: int) -> void:
	request_hold.rpc_id(HOST_ID, slot)


@rpc("any_peer", "call_local", "reliable")
func request_hold(slot: int) -> void:
	if not multiplayer.is_server():
		return
	var holder := body(_sender())
	if holder != null and slot >= -1 and slot < holder.inventory.slots.size():
		holder.held_slot = slot


## recetas-de-oficio: this peer's player plays background `id`. These two messages go through the
## session, not the player's body: the session's path exists on both peers for the whole
## connection, while one peer can still hold a body the other has freed (a rematch, a body that is
## leaving), and a message addressed to a missing node is an engine error on the receiver. A
## message that arrives after its run ended finds no body and is dropped.
func ask_background(id: StringName) -> void:
	request_background.rpc_id(HOST_ID, String(id))


@rpc("any_peer", "call_remote", "reliable")
func request_background(id: String) -> void:
	if not multiplayer.is_server():
		return
	var oficio := Oficio.of(body(multiplayer.get_remote_sender_id()))
	if oficio != null:
		oficio.asked(id)


## Host: `peer`'s own client hears what its player is and has learned, unless that peer is the host
## itself, has dropped or is not connected.
func tell_background(peer: int, id: String, learned_list: PackedStringArray) -> void:
	if not multiplayer.is_server() or peer == multiplayer.get_unique_id() or body(peer) == null:
		return
	if is_dropped(peer) or not multiplayer.get_peers().has(peer):
		return
	receive_background.rpc_id(peer, id, learned_list)


## los-recuerdos, la-herencia: this peer's player brings what its profile carries: keepsakes `ids`
## (its choice), the skill XP `row` (one count per DataEnums.Skill value) and the recipes a run
## taught, and (los-puntos) the boost ranks it bought. The host bounds them (Recuerdos.checked, Practica.carry, Oficio.learn) and equips the
## keepsakes once; like the background, the message goes through the session. A message after its
## run ended finds no body and is dropped.
func ask_carried(ids: Array[StringName], row: PackedInt32Array, recipes: PackedStringArray, boosts: PackedStringArray, plants: PackedStringArray = PackedStringArray(), known: Dictionary[StringName, int] = {}, heard: PackedInt32Array = PackedInt32Array(), landed: Dictionary[StringName, int] = {}) -> void:
	var names := PackedStringArray()
	for id: StringName in ids:
		names.append(String(id))
	# te-conozco: who the client's profile has met, as two rows.
	var people := PackedStringArray()
	var times := PackedInt32Array()
	for id: StringName in known:
		people.append(String(id))
		times.append(known[id])
	# en-la-cosa: and with whom it has landed.
	var mates := PackedStringArray()
	var landings := PackedInt32Array()
	for id: StringName in landed:
		mates.append(String(id))
		landings.append(landed[id])
	request_carried.rpc_id(HOST_ID, names, row, recipes, boosts, plants, people, times, heard, mates, landings)


@rpc("any_peer", "call_remote", "reliable")
func request_carried(ids: PackedStringArray, row: PackedInt32Array, recipes: PackedStringArray, boosts: PackedStringArray, plants: PackedStringArray, people: PackedStringArray, times: PackedInt32Array, heard: PackedInt32Array, mates: PackedStringArray, landings: PackedInt32Array) -> void:
	if not multiplayer.is_server() or ids.size() > Recuerdos.MAX_CHOSEN or recipes.size() > Perfil.MAX_TAUGHT or plants.size() > Perfil.MAX_PLANTS or heard.size() > YaDicho.MAX_LINES:
		return
	var holder := body(multiplayer.get_remote_sender_id())
	if holder == null or _returned.has(multiplayer.get_remote_sender_id()):
		return
	# que-viaje-es: what the profile won stays home unless the run takes it, whatever the client's copy believes.
	if RunKind.brings(self):
		Recuerdos.equip(holder, Recuerdos.checked(Array(ids)))
		Herencia.apply(holder, row, recipes)
		# los-puntos: the boosts the client's profile bought.
		Puntos.apply(holder, Puntos.checked(boosts))
	# te-conozco: the people the client's profile has met greet them so.
	if holder.known_by.is_empty():
		holder.known_by = Conocidos.checked(people, times)
	if holder.landed_with.is_empty():
		holder.landed_with = Conocidos.checked(mates, landings)
	# nadie-empieza-de-cero: and start with what the client has not heard.
	if holder.heard_before.is_empty():
		holder.heard_before = YaDicho.places(heard)
	# fruta-roja: the plants the client's profile knows, known to the party (unknown plants only).
	var keeper := IdentifyKeeper.of(self)
	if keeper != null and RunKind.brings(self):
		keeper.bring(plants)


@rpc("authority", "call_remote", "reliable")
func receive_background(id: String, learned_list: PackedStringArray) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	var oficio := Oficio.of(body(multiplayer.get_unique_id()))
	if oficio != null:
		oficio.take_state(id, learned_list)


## el-recomendado: host, to every other peer: `peer_id`'s player speaks the lines of the dialogue
## `voice_id` (their meter lines and quick chat show the same on every screen). The background
## itself stays between the host and its owner.
func tell_voice(peer_id: int, voice_id: String) -> void:
	if not multiplayer.is_server() or body(peer_id) == null or multiplayer.get_peers().is_empty():
		return
	receive_voice.rpc(peer_id, voice_id)


@rpc("authority", "call_remote", "reliable")
func receive_voice(peer_id: int, voice_id: String) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	var oficio := Oficio.of(body(peer_id))
	if oficio != null:
		oficio.take_voice(voice_id)
	elif voice_id.length() <= GameSettings.MAX_BACKGROUND_LENGTH:
		# The body has not spawned here yet (a peer still joining): kept until it does.
		_voices_told[peer_id] = voice_id


## sabor: host, to every other peer: the Sabor meter of `peer_id`'s player, the song that plays
## (empty: none) and its seconds left. Drawing only on the receivers.
func tell_sabor(peer_id: int, value: float, song: String, left_s: float) -> void:
	if not multiplayer.is_server() or body(peer_id) == null or multiplayer.get_peers().is_empty():
		return
	receive_sabor.rpc(peer_id, value, song, left_s)


@rpc("authority", "call_remote", "reliable")
func receive_sabor(peer_id: int, value: float, song: String, left_s: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	var sabor := Sabor.of(body(peer_id))
	if sabor != null:
		sabor.take_state(value, song, left_s)


## la-botija, host: a noise on this session's bus whose source the creature cues' tuning maps to a
## sound (CreatureSoundTuning.noise_sound_ids) is heard here and told to every other peer once, by its
## place and source; a noise the map does not name is told to nobody (the bus only ever speaks on the
## host). Solo, or a host alone, sends nothing.
func _on_noise_made(position: Vector2, _radius_tiles: float, source: StringName) -> void:
	var tuning: CreatureSoundTuning = CreatureSoundTuning.standard()
	if tuning == null or not tuning.noise_sound_ids.has(source):
		return
	noise_heard.emit(position, source)
	if multiplayer.get_peers().is_empty():
		return
	receive_noise.rpc(position, String(source))


@rpc("authority", "call_remote", "reliable")
func receive_noise(position: Vector2, source: String) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	noise_heard.emit(position, StringName(source))


## la-practica: host, to every other peer: the skill XP of `peer_id`'s player (Practica.to_net);
## `quiet` for a state that is no news (the run's start, a peer that joined). There is no message
## the other way: a client never reports XP.
func tell_practica(peer_id: int, xp: PackedInt32Array, quiet: bool) -> void:
	if not multiplayer.is_server() or body(peer_id) == null or multiplayer.get_peers().is_empty():
		return
	receive_practica.rpc(peer_id, xp, quiet)


@rpc("authority", "call_remote", "reliable")
func receive_practica(peer_id: int, xp: PackedInt32Array, quiet: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	var practica := Practica.of(body(peer_id))
	if practica != null:
		practica.take_state(xp, quiet)
	elif xp.size() == Practica.SKILL_COUNT:
		# The body has not spawned here yet (a peer still joining): kept until it does.
		_practica_told[peer_id] = xp


## los-nombretes, host, to every other peer: what `peer_id`'s player has been up to (Fechorias.counts).
func tell_fechorias(peer_id: int, counts: PackedInt32Array) -> void:
	if multiplayer.is_server() and body(peer_id) != null and not multiplayer.get_peers().is_empty():
		receive_fechorias.rpc(peer_id, counts)


@rpc("authority", "call_remote", "reliable")
func receive_fechorias(peer_id: int, counts: PackedInt32Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	if body(peer_id) != null:
		Fechorias.of(body(peer_id)).take(counts)
	else:
		# The body has not spawned here yet (a peer still joining): kept until it does.
		_fechorias_told[peer_id] = counts


## This peer's player deposits what they carry into the build site at `site_path` and works it.
func deposit(site_path: NodePath) -> void:
	request_deposit.rpc_id(HOST_ID, site_path)


@rpc("any_peer", "call_local", "reliable")
func request_craft(recipe_id: StringName, station_path: NodePath) -> void:
	if multiplayer.is_server():
		craft_for(_sender(), recipe_id, station_path)


@rpc("any_peer", "call_local", "reliable")
func request_use(slot: int, use_index: int, target_peer: int) -> void:
	if multiplayer.is_server():
		use_for(_sender(), slot, use_index, target_peer)


@rpc("any_peer", "call_local", "reliable")
func request_deposit(site_path: NodePath) -> void:
	if multiplayer.is_server():
		deposit_for(_sender(), site_path)


## el-cajon: this peer's player puts the stack in their `slot` in the raft's locker `locker`. The
## host checks and moves it; the locker's new stacks then reach every peer.
func cajon_put(locker: RaftLocker, slot: int) -> void:
	request_cajon_put.rpc_id(HOST_ID, get_path_to(locker), slot)


## el-cajon: this peer's player takes the stack in the locker's slot `index`.
func cajon_take(locker: RaftLocker, index: int) -> void:
	request_cajon_take.rpc_id(HOST_ID, get_path_to(locker), index)


@rpc("any_peer", "call_local", "reliable")
func request_cajon_put(locker_path: NodePath, slot: int) -> void:
	if multiplayer.is_server():
		cajon_put_for(_sender(), locker_path, slot)


@rpc("any_peer", "call_local", "reliable")
func request_cajon_take(locker_path: NodePath, index: int) -> void:
	if multiplayer.is_server():
		cajon_take_for(_sender(), locker_path, index)


## Host (el-cajon): `peer` puts the stack in their own slot `slot` in the locker at `locker_path`
## (in this session), standing within reach of it. Returns how many units went in.
func cajon_put_for(peer: int, locker_path: NodePath, slot: int) -> int:
	var player := _acting_body(peer)
	var locker := _locker_in_reach(player, locker_path)
	return locker.put_from(player, slot) if locker != null else 0


## Host (el-cajon): `peer` takes the stack in the locker's slot `index`. Returns how many units.
func cajon_take_for(peer: int, locker_path: NodePath, index: int) -> int:
	var player := _acting_body(peer)
	var locker := _locker_in_reach(player, locker_path)
	return locker.take_to(player, index) if locker != null else 0


# The locker at `locker_path` in this session when `player` may use it (in reach), else null.
func _locker_in_reach(player: PlayerBody, locker_path: NodePath) -> RaftLocker:
	if player == null or locker_path.is_empty():
		return null
	var locker := get_node_or_null(locker_path) as RaftLocker
	if locker == null or not _is_own(locker):
		return null
	if player.global_position.distance_to(locker.global_position) > PlayerBody.HOLD_REACH_PX:
		return null
	return locker


## This peer's player hands one unit of the item in `slot` to `target_peer`'s player (coop-hands
## "Hand-over"). The host checks and moves it; nothing changes here until its inventories sync.
func give_item(slot: int, target_peer: int) -> void:
	request_give.rpc_id(HOST_ID, slot, target_peer)


@rpc("any_peer", "call_local", "reliable")
func request_give(slot: int, target_peer: int) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = _sender()
	var reason: HandOver.Reason = give_for(sender, slot, target_peer)
	if reason == HandOver.Reason.OK:
		return
	if sender == HOST_ID:
		give_refused.emit(reason, target_peer)
	elif _is_connected_peer(sender):
		receive_give_refused.rpc_id(sender, reason, target_peer)


## Host: moves one unit of `peer`'s own slot `slot` to `target_peer`'s player, who must stand
## within reach with room for it (`HandOver.check`, the check the HUD runs too). The request names
## a slot and a peer only; which item, whose inventories and every check are the host's. Returns
## why it was refused, or OK once the unit moved and every peer was told (`show_handed`).
func give_for(peer: int, slot: int, target_peer: int) -> HandOver.Reason:
	var giver := _acting_body(peer)
	if giver == null:
		return HandOver.Reason.DOWN
	var to: PlayerBody = body(target_peer) if target_peer != peer else null
	var reason: HandOver.Reason = HandOver.check(giver, slot, to, has_left(peer))
	if reason != HandOver.Reason.OK:
		return reason
	if _sip_for(peer, slot, target_peer):
		return HandOver.Reason.OK
	var item_id: StringName = HandOver.give(giver, slot, to)
	if item_id.is_empty():
		return HandOver.Reason.FULL
	Fechorias.tally(giver, Fechorias.Deed.GAVE)
	show_handed.rpc(peer, target_peer, String(item_id))
	return HandOver.Reason.OK


# Host: `target_peer`, whose bag is full, drinks what `peer` holds out (`HandOver.sip`), and every peer is told.
# la-mano-a-la-vista: or what they threw (`thrown`).
func _sip_for(peer: int, slot: int, target_peer: int, thrown: bool = false) -> bool:
	var id: StringName = HandOver.sip(body(peer), slot, body(target_peer))
	if id.is_empty():
		return false
	Fechorias.tally(body(peer), Fechorias.Deed.GAVE)
	show_sipped.rpc(peer, target_peer, String(id), thrown)
	return true


## Every peer: `to_peer` drank one `item_id` out of `from_peer`'s hand. la-mano-a-la-vista: `thrown`, it comes as any throw does.
@rpc("authority", "call_local", "reliable")
func show_sipped(from_peer: int, to_peer: int, item_id: String, thrown: bool = false) -> void:
	if not _is_from_host() or item_id.length() > 64:
		return
	item_sipped.emit(from_peer, to_peer, StringName(item_id))
	var giver := body(from_peer)
	var to := body(to_peer)
	if thrown and giver != null and to != null:
		_swing_at(giver, to, StringName(item_id))
		_draw_caught(StringName(item_id), giver, to)
		var look := to.get_node_or_null(^"Look") as PlayerLook
		if look != null:
			look.sip_comes(TossTuning.standard().fly_s(giver.global_position.distance_to(to.global_position)))
	else:
		TakeFly.hand_over(self, giver, to, StringName(item_id))


## Every peer: the host moved one unit of `item_id` from `from_peer` to `to_peer`.
@rpc("authority", "call_local", "reliable")
func show_handed(from_peer: int, to_peer: int, item_id: String) -> void:
	if not _is_from_host() or item_id.length() > 64:
		return
	item_handed.emit(from_peer, to_peer, StringName(item_id))
	TakeFly.hand_over(self, body(from_peer), body(to_peer), StringName(item_id))


## The asking client: the host refused its hand-over.
@rpc("authority", "call_remote", "reliable")
func receive_give_refused(reason: int, to_peer: int) -> void:
	if not _is_from_host() or reason <= HandOver.Reason.OK or reason >= HandOver.Reason.size():
		return
	give_refused.emit(reason, to_peer)


## ahi-te-va: this peer's player throws one unit of the item in `slot` to `target_peer`'s player, a few
## tiles away. As for a hand-over, the host checks and moves it.
func toss_item(slot: int, target_peer: int) -> void:
	request_toss.rpc_id(HOST_ID, slot, target_peer)


@rpc("any_peer", "call_local", "reliable")
func request_toss(slot: int, target_peer: int) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = _sender()
	var reason: HandOver.Reason = toss_for(sender, slot, target_peer)
	if reason == HandOver.Reason.OK:
		return
	if sender == HOST_ID:
		give_refused.emit(reason, target_peer)
	elif _is_connected_peer(sender):
		receive_give_refused.rpc_id(sender, reason, target_peer)


## Host (coop-networking "Throwing to a teammate"): one unit of `peer`'s own slot `slot` goes to
## `target_peer`'s player when their hands are free, else it lies at their feet, as it was in the bag.
## Returns why it was refused (`Toss.check`), or OK.
func toss_for(peer: int, slot: int, target_peer: int) -> HandOver.Reason:
	var giver := _acting_body(peer)
	if giver == null:
		return HandOver.Reason.DOWN
	var to: PlayerBody = body(target_peer) if target_peer != peer else null
	var tuning := TossTuning.standard()
	var reason: HandOver.Reason = Toss.check(giver, slot, to, has_left(peer), tuning, tuning.leeway_tiles)
	if reason != HandOver.Reason.OK:
		return reason
	var item_id: StringName = giver.inventory.slots[slot].item_id
	# al-bate: a ball to somebody with a stick in hand is a pitch.
	if AlBate.of(self).would_pitch(item_id, to):
		AlBate.of(self).pitch(peer, slot, target_peer)
		Fechorias.tally(giver, Fechorias.Deed.THREW)
		return HandOver.Reason.OK
	var caught: bool = Toss.catches(to)
	if caught and _sip_for(peer, slot, target_peer, true):
		return HandOver.Reason.OK
	if caught:
		if HandOver.give(giver, slot, to).is_empty():
			return HandOver.Reason.FULL
	else:
		_lay_stack(giver.inventory.take_one(slot), giver, to)
	Fechorias.tally(giver, Fechorias.Deed.THREW if caught else Fechorias.Deed.BONKED)
	if not caught:
		Fechorias.tally(to, Fechorias.Deed.GOT_BONKED)
	_toss_count += 1
	show_tossed.rpc(peer, target_peer, String(item_id), caught, _toss_count)
	return HandOver.Reason.OK


## Every peer: the host let `from_peer` throw one unit of `item_id` to `to_peer`. A caught one flies to the
## hands here; one that lands on somebody busy is drawn by the pick-up it became.
@rpc("authority", "call_local", "reliable")
func show_tossed(from_peer: int, to_peer: int, item_id: String, caught: bool, nth: int) -> void:
	if not _is_from_host() or item_id.length() > 64:
		return
	var giver := body(from_peer)
	var to := body(to_peer)
	if giver == null or to == null:
		return
	var tuning := TossTuning.standard()
	_swing_at(giver, to, StringName(item_id))
	var now: float = clock.call()
	if now >= _toss_call_at.get(from_peer, -INF):
		_toss_call_at[from_peer] = now + tuning.call_every_s
		show_bubble(giver, TossTuning.pick(tuning.calls_es, tuning.calls_en, nth, locale_of(self), giver.is_woman()))
	if caught:
		_draw_caught(StringName(item_id), giver, to)
	else:
		# Nobody complains before it has landed on them.
		create_tween().tween_callback(_say_missed.bind(to, nth)).set_delay(WorldItem.FLY_S)
	item_tossed.emit(from_peer, to_peer, StringName(item_id), caught)


# The arm of `giver` goes back and over: they throw an `item_id` to `to`.
func _swing_at(giver: PlayerBody, to: PlayerBody, item_id: StringName) -> void:
	var look := giver.get_node_or_null(^"Look") as PlayerLook
	if look != null:
		look.bounce_swing(giver.global_position.direction_to(to.global_position))
		look.let_go_of(item_id)


# What `giver` throws flies out of that hand into the near one of `to`, in a throw's own time and as high.
func _draw_caught(item_id: StringName, giver: PlayerBody, to: PlayerBody) -> void:
	var tuning := TossTuning.standard()
	var toward: Vector2 = to.global_position - giver.global_position
	_fly_to(item_id, TakeFly.thrown_from(giver, toward), to, tuning.fly_s(toward.length()), tuning.hop_px, false, Facing.way_of(-toward))


func _say_missed(to: PlayerBody, nth: int) -> void:
	if is_instance_valid(to):
		var tuning := TossTuning.standard()
		show_bubble(to, TossTuning.pick(tuning.missed_es, tuning.missed_en, nth, locale_of(self), to.is_woman()))


## suelta-algo: this peer's player sets down the stack in their own slot `slot`. The host checks and lays
## it; nothing changes here until the inventory syncs.
func set_down_item(slot: int) -> void:
	request_set_down.rpc_id(HOST_ID, slot)


@rpc("any_peer", "call_local", "reliable")
func request_set_down(slot: int) -> void:
	if multiplayer.is_server():
		set_down_for(_sender(), slot)


## Host (suelta-algo, crafting-inventory "Setting a stack down"): lays the whole stack of `peer`'s own slot
## `slot` at their feet, as it is: the uses left, the freshness, what is tied up in it. The request names a
## slot only. Returns what lies there now, or null when it was refused (`SetDown.check`, as the HUD ran).
## bota-algo: from a deck at sea it goes over the side instead, and null too.
func set_down_for(peer: int, slot: int) -> WorldItem:
	var player := _acting_body(peer, false, true)
	if player == null or SetDown.check(player, slot, has_left(peer)) != SetDown.Reason.OK:
		return null
	var stack: InventorySlot = player.inventory.take_whole(slot)
	var deck: Node = player.aboard_of()
	if deck != null:
		deck.call(&"throw_over", player, stack)
		return null
	return _lay_stack(stack, player, player)


# Host: lays `stack`, just taken out of `player`'s bag, at the feet of `beside`, flying from `player`'s hands.
func _lay_stack(stack: InventorySlot, player: PlayerBody, beside: PlayerBody) -> WorldItem:
	var lying: Array[Vector2] = []
	for node: Node in pickups.get_children():
		if node is WorldItem and not node.is_queued_for_deletion():
			lying.append((node as WorldItem).position)
	# de-la-mano-al-sitio: on the side they face first, as the host knows it.
	var light := LightKeeper.of(self) if beside == player else null
	var way: Vector2i = Facing.way_of(light.facing_of(player)) if light != null else Vector2i.DOWN
	var at: Vector2 = Bulkheads.clear_of(terrain, SetDown.spot_for(beside, lying, way))
	_pickup_serial += 1
	var item := pickup_spawner.spawn({
		"name": "Pickup%d" % _pickup_serial, "item_id": stack.item_id, "count": stack.count, "position": at,
		"from": player.position + PlayerBody.HANDS_PX, "set_down": true, "heft": player.inventory.heft_of(stack.bundle),
		"by": peer_of(player) if beside == player else 0,
	}) as WorldItem
	item.hold_stack(stack, player.inventory)
	return item


## Host: starts `peer`'s craft, or places the site of a build-site structure by that peer's own
## player at the bench (`_place_site`). Only that peer's own inventory, reach and recipe count; the
## request names no one else and no position. Returns whether it started.
func craft_for(peer: int, recipe_id: StringName, station_path: NodePath) -> bool:
	var player := _acting_body(peer)
	if player == null:
		return false
	var recipe := player.crafter.recipe_for(recipe_id)
	var station := get_node_or_null(station_path) as Node2D
	# island-stop: a mend or a fitting chosen at a raft opens that raft's job.
	if station is Raft and Raft.is_job_recipe(recipe):
		return (station as Raft).open_job_for(player, recipe)
	if Raft.is_job_recipe(recipe):
		return false
	if recipe != null and recipe.build_site:
		return _place_site(player, recipe, station)
	return player.crafter.start(recipe, station)


# Host (crafting-inventory "Placing a build site"): an empty site of `recipe` on the free cell
# nearest `player` within 1 tile, chosen at the workbench `station` in reach; at most one
# unfinished site per recipe. The spawner puts it on every peer, joiners included.
func _place_site(player: PlayerBody, recipe: RecipeData, station: Node2D) -> bool:
	if not SitePlacer.places(recipe) or not station is Workbench or has_unfinished_site(recipe.id):
		return false
	if not (station as Workbench).in_reach(player.global_position):
		return false
	var bench_cell := SitePlacer.cell_at(to_local(station.global_position))
	var cells := SitePlacer.free_cell(to_local(player.global_position), bench_cell, recipe, terrain, _taken_spots())
	if cells.is_empty():
		return false
	_site_serial += 1
	var payload: Dictionary = {"kind": KIND_SITE, "name": "Site%d" % _site_serial, "recipe_id": recipe.id, "position": IslandLayout.cell_center(cells[0])}
	return entity_spawner.spawn(payload) != null


## Whether a site of `recipe_id` stands unfinished in this session (as this peer has it).
func has_unfinished_site(recipe_id: StringName) -> bool:
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site != null and _is_own(site) and not site.built and site.recipe != null and site.recipe.id == recipe_id:
			return true
	return false


## Host: the finished structure of `recipe` at `at` (session coordinates), spawned once on every
## peer; its build effects (`on_built`: a fire lights and cheers whoever is near) run here alone.
## Null on a client.
func spawn_structure(recipe: RecipeData, at: Vector2) -> Node2D:
	if not multiplayer.is_server():
		return null
	_structure_serial += 1
	var payload: Dictionary = {"kind": KIND_STRUCTURE, "name": "Structure%d" % _structure_serial, "recipe_id": recipe.id, "position": at, "lit": true}
	var made := entity_spawner.spawn(payload) as Node2D
	if made != null and made.has_method(&"on_built"):
		made.call(&"on_built", recipe)
	return made


## Host: the level's synced `site` became its structure and leaves the tree; a joiner whose copy
## asks later is told it was built (`request_site_state`).
func record_site_built(site: BuildSite) -> void:
	if multiplayer.is_server() and is_ancestor_of(site):
		_built_sites[String(get_path_to(site))] = true


## Client: asks the host for the live state of this peer's synced `site`, or of a raft (island-stop:
## its integrity, maximum, fittings and job).
func ask_site_state(site: Node) -> void:
	request_site_state.rpc_id(HOST_ID, get_path_to(site))


## Host: a client asks for the live state of the synced site at `site_path` (in this session); it
## gets it alone, within its action limit. A level site built and gone is answered as built, and a
## path the host has never had a site at is dropped.
@rpc("any_peer", "call_remote", "reliable")
func request_site_state(site_path: NodePath) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if not multiplayer.is_server() or not multiplayer.get_peers().has(sender) or not _allow_request(sender):
		return
	var node := get_node_or_null(site_path)
	var site := node as BuildSite
	var raft := node as Raft
	if site != null and _is_own(site):
		site.send_state_to(sender)
	elif raft != null and _is_own(raft):
		raft.send_state_to(sender)
	elif _built_sites.has(String(site_path)):
		receive_site_built.rpc_id(sender, site_path)


## Client: the host built the level site at `site_path` before this peer asked, so this peer's copy
## becomes its structure too.
@rpc("authority", "call_remote", "reliable")
func receive_site_built(site_path: NodePath) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	var site := get_node_or_null(site_path) as BuildSite
	if site != null and _is_own(site):
		site.complete_from_host()


## Host: whether `peer` may ask for one more thing now (its requests are counted).
func may_ask(peer: int) -> bool:
	return _allow_request(peer)


# Host: whether `peer` may ask for something now (a site's live state): the host always, a client
# within its action limit.
func _allow_request(peer: int) -> bool:
	if peer == HOST_ID:
		return true
	var limits: PeerLimits = _limits.get(peer)
	return limits != null and limits.allow_action(clock.call())


# Where the sites and finished structures of this session stand, in its coordinates.
func _taken_spots() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for group: StringName in [BuildSite.GROUP, PlayerBody.STRUCTURE_GROUP]:
		for node: Node in get_tree().get_nodes_in_group(group):
			if node is Node2D and _is_own(node):
				spots.append(to_local((node as Node2D).global_position))
	return spots


# Under this session and staying: tests run a host and clients in one tree.
func _is_own(node: Node) -> bool:
	return is_ancestor_of(node) and not node.is_queued_for_deletion()


## Host: `peer` uses an item from their own slot on `target_peer`'s player (0: themself), who
## must be within reach. Downed means immobile: only a last stand, or (en-el-suelo) a downed player with
## nobody left standing to help, may act, and only to stand themself up (`UsePlan.actor_reason`, the check
## the HUD runs too).
func use_for(peer: int, slot: int, use_index: int, target_peer: int) -> bool:
	var player := _acting_body(peer, true)
	if player == null:
		return false
	var target: PlayerBody = null
	if target_peer != 0 and target_peer != peer:
		target = body(target_peer)
		if target == null:
			return false
	if UsePlan.actor_reason(player, has_left(peer), slot, use_index, target, UsePlan.may_stand_self(player, self)) != ItemUser.Reason.OK:
		return false
	var was_downed: bool = target != null and target.meters.downed
	var used: bool = ItemUser.use(player, slot, use_index, target)
	# coop-hands "Revive pays": standing a downed teammate up lifts the reviver's morale.
	if used and was_downed and not target.meters.downed and not target.meters.dead:
		player.meters.add(DataEnums.Meter.MORALE, PartyTuning.standard().revive_morale)
	return used


## hasta-aqui: this peer's player, down with nobody to come and nothing to drink, asks to end the wait.
func let_go() -> void:
	request_let_go.rpc_id(HOST_ID)


@rpc("any_peer", "call_local", "reliable")
func request_let_go() -> void:
	if multiplayer.is_server():
		let_go_for(_sender())


## Host, hasta-aqui: `peer`'s seconds on the ground run out now, if nothing is left to wait for
## (UsePlan.may_let_go); what a timer that ran out does follows. Returns whether they did.
func let_go_for(peer: int) -> bool:
	var player := _acting_body(peer, true)
	if not UsePlan.may_let_go(player, self):
		return false
	player.meters.downed_time_left_s = 0.0
	return true


## This peer's player asks to start the route `route_id`; the host decides and picks the riders.
func start_route(route_id: StringName) -> void:
	request_start_route.rpc_id(HOST_ID, route_id)


@rpc("any_peer", "call_local", "reliable")
func request_start_route(route_id: StringName) -> void:
	if multiplayer.is_server():
		start_route_for(_sender(), route_id)


## Host: starts `route_id` for `peer`'s player. The request names only the route; the player,
## the riders and every check are the host's. Returns whether it started.
func start_route_for(peer: int, route_id: StringName) -> bool:
	var routes := get_node_or_null("Routes") as IslandRoutes
	if routes == null or _acting_body(peer) == null:
		return false
	return routes.start_for(peer, route_id)


## Host: `peer` feeds the build site at `site_path` from their own inventory and works it.
func deposit_for(peer: int, site_path: NodePath) -> bool:
	var player := _acting_body(peer)
	var site := get_node_or_null(site_path) as BuildSite
	if player == null or site == null or site.built:
		return false
	if site.interactable.distance_from(player.global_position) > PlayerBody.HOLD_REACH_PX:
		return false
	site.feed(player)
	return player.crafter.start_work(site)


## Whether `peer`'s player left the island by a route (escape-routes): from the moment the
## route starts, so for the whole crossing too.
func has_left(peer: int) -> bool:
	var routes := get_node_or_null("Routes") as IslandRoutes
	return routes != null and routes.has_left(peer)


## letra-entera: whether `peer`'s player is away from the island: launched by a route (at sea, or
## waiting on the next shore) or held off it (a taken captive). The island's warnings and calls are
## not theirs to see or hear.
func off_island(peer: int) -> bool:
	if has_left(peer):
		return true
	var player := body(peer)
	return player != null and player.left_island


## la-tropa-entera: whether the island's clocks are no news to `peer`: a living player goes by where they are; whoever died
## and looks on by where the friend they watch is, or by the shore they walk as a crab. Only this peer's own.
func view_off_island(peer: int) -> bool:
	if EarSpot.as_crab(self, peer):
		return false
	var player := body(peer)
	if player != null and player.meters.dead and is_instance_valid(watched) and watched != player:
		return off_island(peer_of(watched))
	return off_island(peer)


# The sender of the RPC being handled; a call to ourselves (solo, or the host) has none.
func _sender() -> int:
	var sender: int = multiplayer.get_remote_sender_id()
	return HOST_ID if sender == 0 else sender


# `peer`'s body if it may act now: alive and on their feet (a downed player or one in a last
# stand lies still, unless `allow_last_stand` and nobody is left to help them), and not a captive (guardacostas-capture: a captive
# keeps only quick chat, which does not ask here); the host is trusted, a client is rate limited. bota-algo: nor on
# a crossing, unless `at_sea_too`.
func _acting_body(peer: int, allow_last_stand: bool = false, at_sea_too: bool = false) -> PlayerBody:
	var player := body(peer)
	if player == null or player.meters.dead or player.captive or (has_left(peer) and not at_sea_too):
		return null
	if (player.meters.downed or player.meters.last_stand) and not (allow_last_stand and UsePlan.may_stand_self(player, self)):
		return null
	if peer != HOST_ID:
		var limits: PeerLimits = _limits.get(peer)
		if limits == null or not limits.allow_action(clock.call()):
			return null
	return player


## Host: lays `count` of `item_id` on the ground at `at` (session coordinates). The spawner shows
## it to every client and removes it there when it is taken. Returns null on a client.
## tuning-pass-1: `hold_s` above 0 is the pick-up's harvest hold (CraftingTuning.harvest_hold).
## loot-fling: a finite `from` has every peer draw it flying from there to `at`. el-casco-por-dentro:
## what would come to rest in a bulkhead lies beside it instead (Bulkheads.clear_of); al-pie-de-la-flecha:
## and what would on the arrow post's cell, beside the post. de-la-mano-al-sitio: `by`'s hands let go of it, and it goes down
## from them on every peer, with a `from` or without.
func spawn_pickup(item_id: StringName, count: int, at: Vector2, hold_s: float = 0.0, from: Vector2 = Vector2.INF, by: PlayerBody = null) -> WorldItem:
	if not multiplayer.is_server():
		return null
	_pickup_serial += 1
	var rest: Vector2 = Bulkheads.clear_of(terrain, at)
	var rumbos := RumboKeeper.of(self)
	var data: Dictionary = {"name": "Pickup%d" % _pickup_serial, "item_id": item_id, "count": count, "position": rumbos.clear_of_post(rest) if rumbos != null else rest}
	if hold_s > 0.0:
		data["hold_s"] = hold_s
	if from.is_finite():
		data["from"] = from
	if by != null:
		data["by"] = peer_of(by)
	return pickup_spawner.spawn(data) as WorldItem


## Host: puts a creature of `data` at `at` (session coordinates). The spawner shows it to every
## client, which draws it and never runs it. Returns null on a client.
func spawn_creature(data: CreatureData, at: Vector2) -> Creature:
	if not multiplayer.is_server():
		return null
	_creature_serial += 1
	return entity_spawner.spawn({"name": "Creature%d" % _creature_serial, "id": data.id, "position": at}) as Creature


## Host (papo): puts the companion NPC `npc_id` at `at` (session coordinates) on every peer, under a
## fresh name, through the entity spawner. Returns null on a client or for an id that is no companion.
func spawn_companion(npc_id: StringName, at: Vector2) -> CompanionBody:
	if not multiplayer.is_server():
		return null
	_companion_serial += 1
	return entity_spawner.spawn({"kind": CompanionBody.KIND, "name": "Companion%d" % _companion_serial, "id": npc_id, "position": at}) as CompanionBody


## el-entierro (coop-networking "The funeral on every peer"): the host spawns companion `npc_id`'s grave
## at `at`, drawing the companion's figure when `with_figure` (a washed-up body); every peer and a joiner
## get it, and the host frees it with the island. Null on a client.
func spawn_grave(npc_id: StringName, at: Vector2, with_figure: bool) -> Sepultura:
	if not multiplayer.is_server():
		return null
	_grave_serial += 1
	return entity_spawner.spawn({"kind": Sepultura.KIND, "name": "Grave%d" % _grave_serial, "id": npc_id, "position": at, "figure": with_figure}) as Sepultura


## This peer's player shoos the creature named `creature_name`; the host checks the reach.
func shoo(creature_name: String) -> void:
	request_shoo.rpc_id(HOST_ID, creature_name)


@rpc("any_peer", "call_local", "reliable")
func request_shoo(creature_name: String) -> void:
	if not multiplayer.is_server():
		return
	if _is_unsafe_node_name(creature_name):
		return
	var sender := multiplayer.get_remote_sender_id()
	var now: float = clock.call()
	if now - _shoo_at_s.get(sender, -SHOO_INTERVAL_S) < SHOO_INTERVAL_S and sender != HOST_ID:
		return
	_shoo_at_s[sender] = now
	var player := body(sender)
	var creature := entities.get_node_or_null(NodePath(creature_name)) as Creature
	if player != null and creature != null:
		creature.shoo(player)


## golpe-al-momento: a swing the host has not shown after this long is one it refused. A press just before the
## host stops is answered when it goes on, and a client counts it as gone only after PlayerNet.SILENCE_S.
const OWN_SWING_S: float = 4.0


## la-pelea: this peer's player swings what they have in hand; the host picks the target. al-bate: at a pitch on
## its way the host's word draws the swing, with the ball.
func attack() -> void:
	if not multiplayer.is_server() and not AlBate.of(self).is_coming():
		var player := body(multiplayer.get_unique_id())
		if player == null or pelea.wait_left(player, clock.call()) > 0.0:
			return
		if _can_swing(player) and not has_left(multiplayer.get_unique_id()) and not player.net.is_cut_off():
			_swing_at_once(player, clock.call())
	request_attack.rpc_id(HOST_ID)


# golpe-al-momento (client): its own player's swing is drawn as the button is pressed, at what this copy of
# the game shows within reach. What it does is the host's. A ball is thrown when the host says so: whether
# there was anything in its reach is the host's to say, and arm, ball and mark go together.
func _swing_at_once(player: PlayerBody, now: float) -> void:
	var weapon: ItemData = Pelea.weapon_of(player)
	pelea.begin(player, weapon, now)
	if Pelea.is_thrown(weapon):
		return
	var target := pelea.target_for(player, weapon, _own_creatures())
	_own_swings.append(now)
	_draw_swing(player, target.global_position - player.global_position if target != null else Vector2.ZERO, target != null, weapon)
	if target == null:
		pelea.keep_open(player, weapon)


# Whether `player` is in a state to swing.
func _can_swing(player: PlayerBody) -> bool:
	return player != null and not player.meters.dead and not player.meters.downed and not player.meters.last_stand \
		and not player.captive and not player.left_island and player.rest_state == 0 and player.movement_state != MovementStep.Move.DIVE


func _own_creatures() -> Array[Node]:
	var found: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		if _is_own(node):
			found.append(node)
	return found


@rpc("any_peer", "call_local", "reliable")
func request_attack() -> void:
	if not multiplayer.is_server():
		return
	attack_for(_sender())


## Host (la-pelea): `peer`'s player swings now. A player who cannot act, or who is still recovering
## from the last swing, does nothing. Every peer is shown the swing.
func attack_for(peer: int) -> Pelea.Outcome:
	var player := _acting_body(peer)
	if not _can_swing(player):
		return Pelea.Outcome.REFUSED
	# al-bate: with a pitch on its way, the press is a swing at the ball.
	if AlBate.of(self).swing(peer):
		return Pelea.Outcome.MISSED
	# el-golpe: what was in hand as the swing began (a swing may wear it out).
	var weapon: ItemData = Pelea.weapon_of(player)
	var outcome: Pelea.Outcome = pelea.swing(player, _own_creatures(), clock.call(), 0.0 if peer == HOST_ID else Pelea.LINE_SLACK_S)
	if outcome == Pelea.Outcome.REFUSED:
		return outcome
	show_swing.rpc(peer, _follow_blow(player, weapon), outcome != Pelea.Outcome.MISSED, String(weapon.id) if weapon != null else "")
	return outcome


# Host: where the blow `player` has just struck went, from them (ZERO for a miss); a thrown weapon goes with it.
func _follow_blow(player: PlayerBody, weapon: ItemData) -> Vector2:
	if pelea.last_target == null or not is_instance_valid(pelea.last_target):
		return Vector2.ZERO
	if Pelea.is_thrown(weapon):
		_land_thrown(player, weapon.id, to_local(pelea.last_target.global_position))
	return pelea.last_target.global_position - player.global_position


# bicho-que-se-ve-venir (player-movement "The attack button"): the swings that found nobody at the press look once
# more as their stroke is drawn across. The host strikes; a client only turns its own player's stroke to what its
# copy of the game shows in reach, as it does at the press.
func _cross_strokes(delta: float) -> void:
	for open: Pelea.Open in pelea.crossing(delta):
		if not is_instance_valid(open.body) or not _can_swing(open.body):
			continue
		var player: PlayerBody = open.body
		var peer: int = peer_of(player)
		if peer <= 0 or has_left(peer):
			continue
		if not multiplayer.is_server():
			var target := pelea.target_for(player, open.weapon, _own_creatures())
			if target != null:
				_land_swing(player, target.global_position - player.global_position, open.weapon)
		elif pelea.look_again(player, open.weapon, _own_creatures()) != Pelea.Outcome.MISSED:
			show_late_blow.rpc(peer, _follow_blow(player, open.weapon), String(open.weapon.id) if open.weapon != null else "")


## bicho-que-se-ve-venir: the swing of `peer_id`'s player, which every peer has drawn as a miss, has struck something
## `toward` them after all.
@rpc("authority", "call_local", "reliable")
func show_late_blow(peer_id: int, toward: Vector2, weapon_id: String) -> void:
	var player := body(peer_id)
	if player == null or not toward.is_finite():
		return
	_land_swing(player, toward, GameState.content.get_entry(&"items", StringName(weapon_id)) as ItemData if not weapon_id.is_empty() else null)


func _land_swing(player: PlayerBody, toward: Vector2, weapon: ItemData) -> void:
	for node: Node in player.get_children():
		var arc := node as SwingArc
		if arc != null and not arc.is_queued_for_deletion() and not arc.landed:
			arc.lands(toward, weapon)


# Host (la-pelota): the weapon `player` threw leaves the hand and lies by what it hit, for whoever
# fetches it. With no ground on the way it stays in the hand.
func _land_thrown(player: PlayerBody, item_id: StringName, target: Vector2) -> void:
	var spot: Vector2 = Pelea.landing_spot(player.terrain, player.position, target)
	var slot: int = ToolVerbs.held_slot(player)
	if not spot.is_finite() or slot == ToolVerbs.NO_SLOT or player.inventory.slots[slot].item_id != item_id:
		return
	if player.inventory.take_from_slot(slot, 1) > 0:
		spawn_pickup(item_id, 1, spot, 0.0, player.position + PlayerBody.HANDS_PX)


## el-golpe: `weapon_id` is the item swung ("" a bare hand), drawn sweeping with the arc. golpe-al-momento:
## a swing this client drew as it was pressed is not drawn again.
@rpc("authority", "call_local", "reliable")
func show_swing(peer_id: int, toward: Vector2, landed: bool, weapon_id: String) -> void:
	var player := body(peer_id)
	if player == null:
		return
	var weapon: ItemData = GameState.content.get_entry(&"items", StringName(weapon_id)) as ItemData if not weapon_id.is_empty() else null
	if peer_id == multiplayer.get_unique_id() and not Pelea.is_thrown(weapon) and _drew_own_swing():
		if landed:
			# cada-golpe-a-su-tiempo: one that found nobody on this screen: what it did waits for its stroke all the same.
			_land_swing(player, toward, weapon)
		return
	_draw_swing(player, toward, landed, weapon)


func _drew_own_swing() -> bool:
	while not _own_swings.is_empty() and clock.call() - _own_swings[0] > OWN_SWING_S:
		_own_swings.pop_front()
	return _own_swings.pop_front() != null


## golpe-al-momento (client, al-bate): what was pressed and is not shown yet as a pitch leaves for this peer's player.
## The host had thrown the ball when it heard it, so it is a swing at the ball, and is drawn with it.
func leave_swings_to_host() -> void:
	_own_swings.clear()


func _draw_swing(player: PlayerBody, toward: Vector2, landed: bool, weapon: ItemData) -> void:
	var arc := SwingArc.new()
	arc.direction = toward.normalized()
	arc.landed = landed
	if landed and toward != Vector2.ZERO:
		arc.struck_at = player.global_position + toward
	arc.arm(weapon)
	player.add_child(arc)


## la-hazana: this peer's libreta keeper (LibretaPage.KEEPER_PATH).
const LIBRETA_PATH: NodePath = ^"Travel/Libreta"


## Host (la-hazana): the party did the feat `key`; every peer writes its line in its libreta (once a
## run). Nothing when `key` has no line. lo-vivido-cuenta: the run remembers it too.
func tell_feat(key: StringName) -> void:
	if not multiplayer.is_server() or not FeatLines.standard().has_feat(key):
		return
	run_record.set_flag(StringName(RunRecord.FEAT_FLAG % key))
	hear_feat.rpc(key)


@rpc("authority", "call_local", "reliable")
func hear_feat(key: StringName) -> void:
	if FeatLines.standard().has_feat(key):
		feat_heard.emit(key)
	# By path, not by class: naming the libreta keeper's class here closes a preload cycle through
	# the island scenes (build_site.tscn came back empty in some load orders).
	var libreta: Node = get_node_or_null(LIBRETA_PATH)
	if libreta != null and FeatLines.standard().has_feat(key):
		libreta.call(&"feat", key)


## Host (el-recogido): `taker` took `item_id` from the ground at `at` (global pixels); every peer
## draws its icon flying into their hands. las-manos-en-la-obra: `fished`, it comes out of the water where each
## peer drew the line; nothing else that reaches an angler does.
func show_take(item_id: StringName, at: Vector2, taker: PlayerBody, fished: bool = false) -> void:
	if not multiplayer.is_server() or taker == null:
		return
	var peer: int = peer_of(taker)
	if peer <= 0:
		return
	_took[item_id] = [peer, Engine.get_physics_frames()]
	draw_take.rpc(item_id, at, peer, fished)


## las-manos-en-la-obra: whether the flight of `item_id` to `taker` was already shown on this tick.
func took_now(item_id: StringName, taker: PlayerBody) -> bool:
	return _took.get(item_id, []) == [peer_of(taker), Engine.get_physics_frames()]


@rpc("authority", "call_local", "reliable")
func draw_take(item_id: StringName, at: Vector2, peer_id: int, fished: bool = false) -> void:
	var player := body(peer_id)
	if player == null or not at.is_finite():
		return
	# cada-cual-en-su-fila: what is taken again while it is still on its way there comes from where it is by then.
	var on_the_way: Array[Vector2] = PutFly.call_back(self, item_id, at)
	for from: Vector2 in on_the_way:
		_fly_to(item_id, from, player, 0.0, 0.0)
	if on_the_way.is_empty():
		_fly_to(item_id, at, player, 0.0, 0.0, fished)


# Draws `item_id` flying from `at` (global pixels) into `player`'s hands, in its own time and as high as it asks
# with 0 (TakeFly). de-mano-a-mano: `side` of `player` is where whoever threw it stands.
func _fly_to(item_id: StringName, at: Vector2, player: PlayerBody, life_s: float, hop_px: float, fished: bool = false, side: Vector2i = Vector2i.ZERO) -> void:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData if GameState.content != null else null
	var fly := TakeFly.new()
	fly.from = at
	fly.life_s = life_s
	fly.hop_px = hop_px
	fly.target = player
	fly.fished = fished
	fly.side = side
	# fruta-roja: an unknown plant flies as its run's look.
	fly.texture = PlantLooks.shown_icon(item, self) if item != null else null
	add_child(fly)


## Host (de-la-mano-al-sitio): `giver` has just put things into `into`, a node of this session: of each kind how many
## lay there (`had`) and how many went in (`put`). Every peer draws them going out of the giver's hands, or from
## `from` (global pixels) what was never in them. Told before the state that has them, so a client never sees
## them there first.
func show_put(into: Node2D, giver: PlayerBody, had: Dictionary[StringName, int], put: Dictionary[StringName, int], from: Vector2 = Vector2.INF) -> void:
	var peer: int = peer_of(giver)
	if not multiplayer.is_server() or peer <= 0 or not is_ancestor_of(into):
		return
	var ids := PackedStringArray()
	var before := PackedInt32Array()
	var counts := PackedInt32Array()
	for id: StringName in put:
		if put[id] > 0:
			ids.append(id)
			before.append(had.get(id, 0))
			counts.append(put[id])
	if not ids.is_empty():
		draw_put.rpc(get_path_to(into), ids, before, counts, peer, from)


@rpc("authority", "call_local", "reliable")
func draw_put(path: NodePath, ids: PackedStringArray, had: PackedInt32Array, counts: PackedInt32Array, peer_id: int, from: Vector2) -> void:
	var giver := body(peer_id)
	var into := get_node_or_null(path) as Node2D
	if giver == null or into == null or had.size() != ids.size() or counts.size() != ids.size():
		return
	for index: int in ids.size():
		var id := StringName(ids[index])
		var item := GameState.content.get_entry(&"items", id) as ItemData if GameState.content != null else null
		var fly := PutFly.new()
		fly.giver = giver
		fly.into = into
		fly.item_id = id
		fly.had = had[index]
		fly.count = counts[index]
		fly.place = into.call(&"put_spot", id, had[index], counts[index]) if into.has_method(&"put_spot") else into.global_position + PutFly.MIDDLE_PX
		fly.from = from if from.is_finite() else Vector2.INF
		fly.wait_s = index * PutFly.NEXT_S
		fly.texture = PlantLooks.shown_icon(item, self) if item != null else null
		add_child(fly)


## Host (la-pelea): a creature of `id` died at `at` (global pixels); every peer draws the puff, and
## each client counts the kill in its own run record, so its album keeps the run's kills as the
## host's does (coop-full-run). With no `id` it is a thing that came apart (los-rincones). los-bichos-vivos:
## `who` is the creature's node name, the same on every peer: a client's copies stand where they were a moment
## ago, so in a bunch the place alone names the wrong one.
func show_kill(at: Vector2, id: StringName = &"", who: StringName = &"") -> void:
	if multiplayer.is_server():
		draw_kill.rpc(at, String(id), String(who))


@rpc("authority", "call_local", "reliable")
func draw_kill(at: Vector2, id: String = "", who: String = "") -> void:
	if not at.is_finite():
		return
	var puff := DeathPuff.new()
	# los-rincones: with no creature's name it is a thing that came apart, and sounds like one.
	puff.of_thing = id.is_empty()
	# los-bichos-vivos: an animal that is seen to fall raises its own dust as it lands.
	# la-pantalla-responde: the body may go before its last health comes. Its bar knows how it went.
	var gone := entities.get_node_or_null(NodePath(who)) as Creature if not _is_unsafe_node_name(who) else null
	# cuando-toca-el-agua: one nobody counts (the shark of a crossing's pass) falls as what it is, and its pass is over.
	var kind: StringName = gone.data.id if id == String(UNCOUNTED_KILL) and gone != null and gone.data != null else StringName(id)
	var fallen := FallenLook.lay(entities, at, kind, who if not _is_unsafe_node_name(who) else "")
	puff.quiet = fallen != null and fallen.death != CreatureArtEntry.Death.PUFF
	add_child(puff)
	puff.global_position = at
	if gone != null:
		gone.slain = true
	# The host counted it where it died. A client counts only a kind it knows.
	if not multiplayer.is_server() and not id.is_empty() and _catalog().has_entry(&"creatures", StringName(id)):
		run_record.count_kill(StringName(id))


# A client-sent name must be one plain child name, never a path to look up.
func _is_unsafe_node_name(node_name: String) -> bool:
	if node_name.is_empty():
		return true
	for bad: String in ["/", ":", ".", "@"]:
		if node_name.contains(bad):
			return true
	return false


## Every peer: the host loads the island `island_id` for everyone, as island number `island_index`
## of the run (1 to MAX_ISLAND_INDEX), with `arrivals` (peer id -> {health, energy}) landing on its
## landing cells in peer order and `raft_integrity` for the raft beached at its build site (0: none),
## so every peer counts the same islands reached. A handmade layout's `island_hash` is empty; a
## chain's is the 64 lowercase hex characters of the island the host generated (island-generator
## design §6), and so is a dressed handmade layout's (los-parajes). Anything not from the host, or
## not shaped like this, is ignored: a client never loads an island on its own.
@rpc("authority", "call_local", "reliable")
func travel_to(island_id: String, island_index: int, island_hash: String, arrivals: Dictionary, raft_integrity: float) -> void:
	if not _is_from_host():
		return
	var id := StringName(island_id)
	var clean: Variant = checked_arrivals(arrivals)
	if clean == null or not is_finite(raft_integrity) or not is_travel(id, island_index, island_hash):
		return
	island_travel_requested.emit(id, clean, maxf(raft_integrity, 0.0), island_index, island_hash)


## Host (los-restos): the raft that came ashore was taken apart by the landing; this peer and every
## client hear it (after the travel that landed it, which went first on the same reliable channel).
func tell_raft_salvaged() -> void:
	if not multiplayer.is_server():
		return
	raft_salvaged.emit()
	if not multiplayer.get_peers().is_empty():
		receive_raft_salvaged.rpc()


## Clients (los-restos): the host's word that the landed raft came apart. Anything not from the host
## is ignored.
@rpc("authority", "call_remote", "reliable")
func receive_raft_salvaged() -> void:
	if _is_from_host():
		raft_salvaged.emit()


## Whether a travel message may name (`island_id`, `index`, `island_hash`): a known handmade layout
## with an empty hash (or, when it is dressed from the run seed, los-parajes, a well-formed one), or
## a known chain with a well-formed one, at an index from 1 to MAX_ISLAND_INDEX.
static func is_travel(island_id: StringName, index: int, island_hash: String) -> bool:
	if index < 1 or index > MAX_ISLAND_INDEX:
		return false
	# get_entry, not has_entry: a test's fixture island lives in the catalog's cache, not its folder.
	var handmade := GameState.content.get_entry(&"islands", island_id) as IslandLayoutData
	if handmade != null:
		return island_hash.is_empty() or IslandSource.is_dressable(handmade) and IslandSource.is_digest(island_hash)
	return IslandSource.is_chain(island_id) and IslandSource.is_digest(island_hash)


## Whether island `island_id` has a canonical text a client may ask the host for: a chain's, or a
## handmade layout dressed from the run seed (los-parajes).
static func has_island_text(island_id: StringName) -> bool:
	if IslandSource.is_chain(island_id):
		return true
	return IslandSource.is_dressable(GameState.content.get_entry(&"islands", island_id) as IslandLayoutData)


## Host, from a client whose island's hash differs from the host's (island-generator design §6):
## answered once per peer and island with the host's canonical text; any other ask is ignored.
@rpc("any_peer", "call_remote", "reliable")
func request_island(island_id: String, index: int) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	var key: String = "%d|%s|%d" % [sender, island_id, index]
	if sender == 0 or _island_asks.has(key) or _island_asks.size() >= MAX_ISLAND_ASKS:
		return
	if index < 1 or index > MAX_ISLAND_INDEX or not has_island_text(StringName(island_id)):
		return
	_island_asks[key] = true
	island_text_requested.emit(sender, StringName(island_id), index)


## Client, from the host: the canonical text of the island it asked for. IslandTravel parses it with
## its size limit and checks it against the host's hash before building it.
@rpc("authority", "call_remote", "reliable")
func receive_island(text: String) -> void:
	if not _is_from_host() or multiplayer.is_server() or text.length() > MAX_ISLAND_TEXT:
		return
	island_text_received.emit(text)


## Every peer, from the host (guardacostas-capture "Release at the next island"): the party was
## released from an island that names no next one, so the run ends as leaving it does.
@rpc("authority", "call_local", "reliable")
func end_off_the_chain() -> void:
	if _is_from_host():
		off_the_chain_requested.emit()


# The RPC being handled came from the host, or is the host calling itself (a local call has no sender).
func _is_from_host() -> bool:
	var sender: int = multiplayer.get_remote_sender_id()
	return sender == HOST_ID or (sender == 0 and multiplayer.is_server())


## The arrivals of a message with every key a peer id and every value {health, energy} finite
## numbers, with an optional landing `cell` (a Vector2i the host picked) and an optional `back` (true for
## a dead player who lands alive, el-que-vuelve), or null when anything is not (or there are too many).
static func checked_arrivals(arrivals: Dictionary) -> Variant:
	if arrivals.size() > MAX_ARRIVALS:
		return null
	var clean: Dictionary = {}
	for peer: Variant in arrivals:
		var entry: Variant = arrivals[peer]
		if not peer is int or not entry is Dictionary:
			return null
		var health: Variant = (entry as Dictionary).get("health")
		var energy: Variant = (entry as Dictionary).get("energy")
		if not (health is float or health is int) or not (energy is float or energy is int):
			return null
		if not is_finite(float(health)) or not is_finite(float(energy)):
			return null
		var kept: Dictionary = {"health": float(health), "energy": float(energy)}
		if (entry as Dictionary).has("cell"):
			var cell: Variant = (entry as Dictionary)["cell"]
			if not cell is Vector2i:
				return null
			kept["cell"] = cell
		if (entry as Dictionary).has("back"):
			var back: Variant = (entry as Dictionary)["back"]
			if not back is bool:
				return null
			kept["back"] = back
		clean[peer] = kept
	return clean


## atencion-atencion: what the coast guard calls out to this peer's player: one of `ways` (the plain one first),
## remembered as `stem`; "" with none. A player away from the island reads no call (CallWindows), so nothing
## counts as said.
func called(stem: String, ways: PackedStringArray) -> String:
	if ways.is_empty():
		return ""
	return Habla.said(ways[0] if off_island(multiplayer.get_unique_id()) else ways[way_of(stem, ways.size())])


## atencion-atencion: which of `count` ways of the line remembered as `stem` this peer shows now: the first never
## read, else the one read longest ago; it counts as said. Without a memory, `from` (how many times it came up).
func way_of(stem: String, count: int, from: int = 0) -> int:
	return next_way.call(stem, count) if next_way.is_valid() and count > 0 else from


## art-guardacostas D6: shows a coast guard call of `text` over `speaker` in the HUD's call windows.
func show_call(speaker: Node2D, text: String) -> void:
	call_shown.emit(speaker, text)


## Puts `text` over `speaker` (replacing a bubble already there) and plays `voice` if given.
func show_bubble(speaker: Node2D, text: String, voice: AudioStream = null, show_s: float = SpeechBubble.SHOW_S) -> SpeechBubble:
	var old := speaker.get_node_or_null(NodePath(BUBBLE_NAME))
	var bubble := SPEECH_BUBBLE_SCENE.instantiate() as SpeechBubble
	if old != null:
		var cut := old as SpeechBubble
		if cut != null:
			bubble.after = cut.after
			# acaba-de-decirlo: what waited for its turn and was cut before it was understood is said after this.
			if cut.in_turn and not cut.is_understood():
				bubble.say_after(cut.text, cut.show_s, true, cut.up_s(), cut.warns)
		speaker.remove_child(old)
		old.queue_free()
	bubble.name = BUBBLE_NAME
	bubble.text = text
	bubble.voice = voice
	bubble.show_s = show_s
	speaker.add_child(bubble)
	if voice == null:
		bubble_shown.emit(speaker, text)
	return bubble


## acaba-de-decirlo: puts `text` over `speaker` once what they are saying has been read: at once when they say
## nothing. For what can wait (the sky, an island seen first, smoke far off). A danger, an answer and a chat phrase go
## through show_bubble, which waits for nobody; what one of those cuts short here is said after it.
## las-letras-en-su-sitio: and it waits while something hunts whoever would say it, unless it `warns` of a danger too.
## primero-lo-que-pasa: and while the storm that has just come in is still to be told (HurricaneWatch.owes).
## Whoever has news that may be old by then asks first (OwnVoice.must_wait).
func say_in_turn(speaker: Node2D, text: String, show_s: float = SpeechBubble.SHOW_S, warns: bool = false) -> void:
	if not warns and (Hunt.after(speaker as PlayerBody) or HurricaneWatch.owes(self)):
		var waiting := SpeechBubble.Waiting.new()
		waiting.text = text
		waiting.show_s = show_s
		HeldThoughts.of(speaker, true).lines.append(waiting)
		return
	var up := speaker.get_node_or_null(NodePath(BUBBLE_NAME)) as SpeechBubble
	if up != null and not up.is_queued_for_deletion() and not (up.is_read() and up.after.is_empty()):
		up.say_after(text, show_s, false, 0.0, warns)
		return
	var said: SpeechBubble = show_bubble(speaker, text, null, show_s)
	said.in_turn = true
	said.warns = warns


## acaba-de-decirlo: `speaker`'s bubble has been read: the next line that waits behind it, if they can speak.
func say_next(speaker: Node2D) -> void:
	var up := speaker.get_node_or_null(NodePath(BUBBLE_NAME)) as SpeechBubble
	if up == null or up.after.is_empty():
		return
	if speaker is PlayerBody and not ConditionCheck.can_speak(speaker as PlayerBody):
		up.after.clear()
		return
	if Hunt.after(speaker as PlayerBody):
		var thoughts: Array[SpeechBubble.Waiting] = up.after.filter(func(line: SpeechBubble.Waiting) -> bool: return not line.warns)
		if not thoughts.is_empty():
			HeldThoughts.of(speaker, true).lines.append_array(thoughts)
		up.after = up.after.filter(func(line: SpeechBubble.Waiting) -> bool: return line.warns)
		if up.after.is_empty():
			return
	var next: SpeechBubble.Waiting = up.after.pop_front()
	var bubble: SpeechBubble = show_bubble(speaker, next.text, null, next.show_s)
	bubble.in_turn = true
	bubble.warns = next.warns
	bubble.seen_s = next.seen_s


## las-letras-en-su-sitio: what `speaker` held back while something hunted them (primero-lo-que-pasa: or while the storm
## came in), the first of `lines` now.
func say_waiting(speaker: Node2D, lines: Array[SpeechBubble.Waiting]) -> void:
	var up := speaker.get_node_or_null(NodePath(BUBBLE_NAME)) as SpeechBubble
	if up == null or up.is_queued_for_deletion():
		var first: SpeechBubble.Waiting = lines.pop_front()
		up = show_bubble(speaker, first.text, null, first.show_s)
		up.in_turn = true
		up.warns = first.warns
		up.seen_s = first.seen_s
	up.after.append_array(lines)


## acaba-de-decirlo: `speaker` is somewhere else now (taken to sea, set down on a beach): what they were saying
## and what waited behind it was about where they were.
static func fall_silent(speaker: Node2D) -> void:
	var up := speaker.get_node_or_null(NodePath(BUBBLE_NAME))
	if up != null:
		speaker.remove_child(up)
		up.queue_free()
	var held: HeldThoughts = HeldThoughts.of(speaker)
	if held != null:
		# At once: a guest's departure comes in the frame's own beginning, and it would still speak in that frame.
		held.lines.clear()
		speaker.remove_child(held)
		held.queue_free()


@rpc("authority", "call_remote", "reliable")
func receive_world_state(state: Dictionary) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	world_state = checked_world_state(state)
	if sky != null:
		sky.apply_state(world_state)
	world_state_received.emit(world_state)
	_tell_run_age(world_state)
	# Joined (or back): every synced site asks for its live state, the level's made before the
	# connection included.
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		if node is BuildSite and _is_own(node):
			(node as BuildSite).ask_for_state()
	# And every raft, for its integrity, maximum, fittings and job (island-stop).
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
		if node is Raft and _is_own(node):
			(node as Raft).ask_for_state()


## Host: sends the clock and weather to every client. Solo has no client, so nothing is sent.
func send_sky() -> void:
	if sky == null or not multiplayer.is_server() or multiplayer.get_peers().is_empty():
		return
	_resync_left_s = sky.tuning.resync_s
	var state: Dictionary = sky.to_state()
	_add_run_age(state)
	# el-cuerpo-no-se-repite: a screen that missed a line, or said one more, counts with the host again.
	if world_state.has(VoiceTurns.COUNTS_KEY):
		state[VoiceTurns.COUNTS_KEY] = world_state[VoiceTurns.COUNTS_KEY]
	receive_sky.rpc(state)


@rpc("authority", "call_remote", "reliable")
func receive_sky(state: Dictionary) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or sky == null:
		return
	var clean: Dictionary = checked_world_state(state)
	sky.apply_state(clean)
	if clean.has(VoiceTurns.COUNTS_KEY):
		VoiceTurns.level(world_state, clean[VoiceTurns.COUNTS_KEY], _slots_to_hear(), MeterVoices.CONTENT_ID, GameState.content)
	_tell_run_age(clean)


# que-cuadre: the look slots whose players have a line waiting on this screen, for a bubble to end or a window to close.
func _slots_to_hear() -> Array[int]:
	var slots: Array[int] = []
	for peer_id: int in peer_ids():
		var each := body(peer_id)
		if each != null and (yet_to_say.call(each) == true if yet_to_say.is_valid() else each.has_node(NodePath(BUBBLE_NAME))):
			slots.append(each.look_slot)
	return slots


# Host, una-sola-cuenta: how long the run has lasted, in every state a client gets.
func _add_run_age(state: Dictionary) -> void:
	var age: float = float(run_age.call()) if run_age.is_valid() else -1.0
	if age >= 0.0:
		state[RUN_AGE_KEY] = age


# Client: the host's run length, so every summary shows the same one.
func _tell_run_age(state: Dictionary) -> void:
	var age: Variant = state.get(RUN_AGE_KEY)
	if age is float and is_finite(age) and age >= 0.0:
		run_age_received.emit(age)


## Whether an intent's payload is in range (finite, direction length ≤ 1, a sane time step).
static func is_valid_intent(direction: Vector2, delta: float) -> bool:
	return direction.is_finite() and direction.length_squared() <= MAX_DIRECTION_LENGTH_SQUARED \
		and is_finite(delta) and delta > 0.0 and delta <= MAX_INTENT_DELTA_S


## The known world-state keys of `state`, with their types enforced.
static func checked_world_state(state: Dictionary) -> Dictionary:
	var clean: Dictionary = {}
	for key: String in WORLD_STATE_TYPES:
		if not state.has(key):
			continue
		var value: Variant = state[key]
		match WORLD_STATE_TYPES[key]:
			TYPE_INT:
				if value is int:
					clean[key] = value
			TYPE_FLOAT:
				if value is float or value is int:
					clean[key] = float(value)
			TYPE_STRING_NAME:
				if value is StringName or value is String:
					clean[key] = StringName(value)
			TYPE_ARRAY:
				if value is Array and (value as Array).size() <= MAX_ARRIVALS:
					var peers: Array[int] = []
					for entry: Variant in value:
						if entry is int:
							peers.append(entry)
					clean[key] = peers
			TYPE_PACKED_STRING_ARRAY:
				# los-rumbos: one entry per journey stop at most (an island index is never past MAX_ISLAND_INDEX).
				# lo-que-se-perdio: the history holds more than one island a stop.
				var most: int = MAX_HISTORY if key == "history" else Perfil.MAX_READ if key == TOLD_KEY else MAX_LANDED if key == LANDED_KEY else MAX_ISLAND_INDEX
				if value is PackedStringArray and (value as PackedStringArray).size() <= most:
					clean[key] = (value as PackedStringArray).duplicate()
			TYPE_PACKED_BYTE_ARRAY:
				# el-cuerpo-no-se-repite: a byte a line set; any number is a place in it (DeathLines.line_for).
				if value is PackedByteArray and (value as PackedByteArray).size() <= VoiceTurns.MAX_BYTES:
					clean[key] = (value as PackedByteArray).duplicate()
			TYPE_PACKED_INT32_ARRAY:
				# seguir-la-aguja: island indexes, one per stop at most, each in the journey's range.
				if value is PackedInt32Array and (value as PackedInt32Array).size() <= MAX_ISLAND_INDEX:
					var indexes := PackedInt32Array()
					for index: int in value:
						if index >= 1 and index <= MAX_ISLAND_INDEX:
							indexes.append(index)
					clean[key] = indexes
	return clean


# The join request brings the name and identity; a peer that asked before start() is admitted
# now (in the run), any other one has JOIN_TIMEOUT_S to ask.
func _on_peer_connected(peer_id: int) -> void:
	if not roster.has(peer_id):
		_awaiting[peer_id] = JOIN_TIMEOUT_S
	elif phase == Phase.RUN and not run_over:
		_admit(peer_id)


# Host, run: spawns a joiner's player and sends it the world state.
func _admit(peer_id: int) -> void:
	_add_player(peer_id)
	if body(peer_id) != null:
		# lo-que-se-perdio: the flags first: the island and the crossing the world state brings are
		# built by them (the almendrón's gate, Caridad's lamp).
		_send_run_flags(peer_id)
		# que-cuadre: a place that still has counts here is a dropped player's, shared: whoever comes back never passes by here.
		VoiceTurns.forget(world_state, body(peer_id).look_slot, MeterVoices.CONTENT_ID, GameState.content)
		VoiceTurns.join(world_state, body(peer_id).look_slot, MeterVoices.CONTENT_ID, [MeterVoices.STILL_HINT_KEY], GameState.content)
		_tell_world(peer_id, _returned.has(peer_id))
		# que-cuadre: the friends who were here count the newcomer from there too: the sky that says so goes out now.
		_resync_left_s = 0.0


# Host: the run as it is, and whether `peer_id` plays the body it had in it before (aunque-se-caiga).
func _tell_world(peer_id: int, own_body: bool) -> void:
	var state: Dictionary = join_state()
	if own_body:
		state[OWN_BODY_KEY] = 1
	receive_world_state.rpc_id(peer_id, state)


# Host (coop-full-run): the run's kills so far, to a joiner or a player back in the run, so its
# album keeps them.
func _send_kills(peer_id: int) -> void:
	var kills: Dictionary = {}
	for id: StringName in run_record.kills:
		kills[String(id)] = run_record.kills[id]
	receive_kills.rpc_id(peer_id, kills)


## Clients (coop-full-run): the run's kills so far, from the host on a join; kinds this peer does
## not know, counts out of range and anything past MAX_KILL_KINDS are dropped.
@rpc("authority", "call_remote", "reliable")
func receive_kills(kills: Dictionary) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	run_record.kills.clear()
	for raw: Variant in kills.keys().slice(0, MAX_KILL_KINDS):
		var count: Variant = kills[raw]
		if (raw is String or raw is StringName) and count is int and count > 0 and count <= MAX_KILLS_OF_A_KIND and _catalog().has_entry(&"creatures", StringName(raw)):
			run_record.kills[StringName(raw)] = count


# Host, los-finales (coop-networking "Run flags on every peer"): a run flag set or cleared goes to
# every client in the run; an offline player has nobody to send it to.
func _on_run_flag_changed(id: StringName, now_set: bool) -> void:
	# el-canal-68: the host's own player reads a flag's line, offline too.
	if now_set and multiplayer.is_server():
		run_flag_set_live.emit(id)
	if not multiplayer.is_server() or multiplayer.multiplayer_peer is OfflineMultiplayerPeer or multiplayer.get_peers().is_empty():
		return
	run_flags_sent += 1
	receive_run_flag.rpc(String(id), now_set)


## Clients, los-finales: the host set (or cleared) run flag `id`. Anything not from the host, or not
## shaped like a flag, changes nothing.
@rpc("authority", "call_remote", "reliable")
func receive_run_flag(id: String, now_set: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or not is_flag_name(id):
		return
	if now_set:
		# el-canal-68: a flag set just now on the host carries its line here too, once.
		var fresh: bool = not run_record.has_flag(StringName(id))
		run_record.set_flag(StringName(id))
		if fresh:
			run_flag_set_live.emit(StringName(id))
	else:
		run_record.clear_flag(StringName(id))


# Host, los-finales: the run's flags so far, to a joiner or a player back in the run.
func _send_run_flags(peer_id: int) -> void:
	var ids := PackedStringArray()
	for id: StringName in run_record.flags:
		if run_record.flags[id]:
			ids.append(String(id))
	run_flags_sent += 1
	receive_run_flags.rpc_id(peer_id, ids)


## Clients, los-finales: the host's whole set of run flags, on a join: this peer's flags become those
## (a rejoined client's old ones that the host cleared meanwhile go). Past MAX_RUN_FLAGS, or not shaped
## like a flag, an id is dropped.
@rpc("authority", "call_remote", "reliable")
func receive_run_flags(ids: PackedStringArray) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	var kept: Dictionary[StringName, bool] = {}
	for id: String in ids.slice(0, MAX_RUN_FLAGS):
		if is_flag_name(id):
			kept[StringName(id)] = true
	for id: StringName in run_record.flags.keys():
		if not kept.has(id):
			run_record.clear_flag(id)
	for id: StringName in kept:
		run_record.set_flag(id)


## los-finales: whether `id` can name a run flag in a message (1 to MAX_FLAG_LENGTH characters).
static func is_flag_name(id: String) -> bool:
	return not id.is_empty() and id.length() <= MAX_FLAG_LENGTH


## Host: what a joiner (or a rejoined player) receives: the world state with the clock and
## weather merged in.
func join_state() -> Dictionary:
	var state: Dictionary = world_state.duplicate()
	if sky != null:
		state.merge(sky.to_state(), true)
	if join_extras.is_valid():
		state.merge(join_extras.call(), true)
	_add_run_age(state)
	return state


# The player stays in the world, downed (draggable), until the countdown removes it. The same
# player joining again within the countdown takes it back (coop-reconnect).
func _on_peer_disconnected(peer_id: int) -> void:
	_awaiting.erase(peer_id)
	_asked.erase(peer_id)
	if phase == Phase.LOBBY:
		# Nobody is in the world yet: the name just leaves the roster.
		_limits.erase(peer_id)
		_identities.release_peer(peer_id)
		reading.erase(peer_id)
		# Their place is in looks_away: theirs again if they come back, and nobody moves up into it meanwhile.
		carried_looks.erase(peer_id)
		if roster.erase(peer_id):
			_share_roster()
		return
	if body(peer_id) != null and not _dropped.has(peer_id):
		_keep_body(peer_id, DISCONNECT_DOWNED_S)


# Host: `peer_id`'s player is not at the keys: the body stays in the world, down, for `seconds`.
func _keep_body(peer_id: int, seconds: float) -> void:
	var dropped := body(peer_id)
	dropped.set_downed(true)
	dropped.net.net_dropped = true
	dropped.net.net_silent = false
	_line.forget(peer_id)
	_idle.forget(peer_id)
	_limits.erase(peer_id)
	_dropped[peer_id] = seconds
	player_disconnected.emit(peer_id)


func _remove_player(peer_id: int) -> void:
	var leaving := body(peer_id)
	if leaving == null:
		return
	player_leaving.emit(peer_id, leaving)
	_returned.erase(peer_id)
	var last_position: Vector2 = leaving.position
	# secret-cay: the secret never leaves the run with a removed player.
	SecretRules.lay_down_for_leaver(self, peer_id, leaving, last_position)
	var removed_name := player_name(peer_id)
	# A player whose meters died while they were away keeps that cause.
	var cause: StringName = DeathCause.REMOVED
	if leaving.meters.dead and not leaving.meters.death_cause.is_empty():
		cause = leaving.meters.death_cause
	_bodies.erase(peer_id)
	_spawn_peer.erase(peer_id)
	_identities.release_peer(peer_id)
	player_removed.emit(peer_id, last_position)
	record_removed.rpc(peer_id, removed_name, cause)
	_record_removal(peer_id, removed_name, cause)
	# Nobody aboard has the name now: the same friend joins again under it.
	roster.erase(peer_id)
	_share_roster()
	# Freed on the host; the spawner removes it on every client.
	leaving.queue_free()


# Client: the session is over. Players and entities go; the level shows the host-lost screen.
func _on_server_disconnected() -> void:
	# aunque-se-caiga: told while everybody still stands, so the shell can add up what the run was worth.
	host_lost.emit()
	_bodies.clear()
	_spawn_peer.clear()
	for child: Node in players.get_children():
		child.queue_free()
	for child: Node in entities.get_children():
		child.queue_free()
	for child: Node in pickups.get_children():
		child.queue_free()


func _add_player(peer_id: int) -> void:
	if _bodies.has(peer_id):
		return
	# Dropped players keep their body until removed but not their place: a reconnect is a new
	# peer and must fit (a join request past a full party is refused first, coop-party-run).
	if _bodies.size() - _dropped.size() >= MAX_PLAYERS:
		multiplayer.multiplayer_peer.disconnect_peer(peer_id)
		return
	var spot: Vector2 = Vector2.ZERO
	if not spawn_points.is_empty():
		spot = spawn_points[_joined % spawn_points.size()]
	_joined += 1
	had_company = had_company or peer_id != HOST_ID
	_limits[peer_id] = PeerLimits.new()
	var slot: int = _look_slot_for(peer_id)
	if peer_id != multiplayer.get_unique_id():
		_note_place(peer_id, slot)
	player_spawner.spawn({"peer": peer_id, "position": spot, "look": slot, "pinta": _look_worn(peer_id, slot)})


# cual-es-cual, host: the look `peer_id` is spawned with in look slot `slot`: as the lobby showed it, or for whoever
# comes later, told apart from everybody already there (CrewLooks.unlike).
func _look_worn(peer_id: int, slot: int) -> String:
	if _dealt.has(peer_id):
		return _dealt[peer_id]
	var worn: Array[StringName] = []
	for other: int in _bodies:
		if other != peer_id:
			worn.append(CrewLooks.hair_in(_bodies[other].look_slot, _bodies[other].pinta))
	return CrewLooks.unlike(slot, _pintas.get(peer_id, ""), worn)


# cual-es-cual, host: the place in the lobby of `peer_id`, who has just come in: the look slot they had the last
# time they were with this host, or one to spare (`_slot_to_spare`). They keep it for as long as they stay, whoever
# leaves: a friend who went out to change something used to leave everybody after them in other clothes, and those
# who picked no look with another body.
func _keep_seat(peer_id: int) -> void:
	var held: Dictionary[int, bool] = {}
	for other: int in carried_looks:
		if other != peer_id and _is_connected_peer(other):
			held[carried_looks[other]] = true
	if not carried_looks.has(peer_id) or held.has(carried_looks[peer_id]):
		carried_looks[peer_id] = _slot_to_spare(held)
	_note_place(peer_id, carried_looks[peer_id])


func _note_place(peer_id: int, slot: int) -> void:
	var id: String = player_id_of(peer_id)
	if not id.is_empty():
		looks_away[id] = slot


# The lowest look slot out of `held`: while there is one, none that somebody away had in this party, and then none that
# somebody away had with this host on another evening.
func _slot_to_spare(held: Dictionary[int, bool]) -> int:
	var spoken_for: Dictionary[int, bool] = held.duplicate()
	var found: int = _lowest_not_in(held)
	for kept: Dictionary[String, int] in [looks_away, looks_before]:
		for id: String in kept:
			if peer_playing(id) == IdentityRegistry.NOBODY:
				spoken_for[kept[id]] = true
		if spoken_for.size() < LOOK_SLOTS:
			found = _lowest_not_in(spoken_for)
	return found


static func _lowest_not_in(taken: Dictionary[int, bool]) -> int:
	for slot: int in LOOK_SLOTS:
		if not taken.has(slot):
			return slot
	return LOOK_SLOTS - 1


## la-pinta: this peer picked `pinta` (the shell calls it when the lobby's picker changes it).
## Before the run the host keeps it for the spawn; once bodies exist the look is fixed.
func change_pinta(pinta: String) -> void:
	local_pinta = Pinta.checked(pinta)
	if multiplayer.is_server():
		if phase == Phase.LOBBY or not _started:
			_keep_pinta(multiplayer.get_unique_id(), local_pinta)
	elif multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		request_pinta.rpc_id(HOST_ID, local_pinta)


## Host (la-pinta): a joined peer's new pinta, or one's who is being asked who they are, kept while the lobby is
## open; ignored in the run.
@rpc("any_peer", "call_remote", "reliable")
func request_pinta(pinta: String) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if not multiplayer.is_server() or phase != Phase.LOBBY or not (roster.has(sender) or _asked.has(sender)):
		return
	_keep_pinta(sender, Pinta.checked(pinta))


func _keep_pinta(peer_id: int, pinta: String) -> void:
	_look_picked = _look_picked or _pintas.get(peer_id, "") != pinta
	_pintas[peer_id] = pinta


## Host (la-pinta): the pinta kept for `peer_id`, or "".
func pinta_of(peer_id: int) -> String:
	return _pintas.get(peer_id, "")


## Host: the look slot of the host and of every connected player with a body, by peer id: what a
## rematch keeps (art-pass "Look slots in a rematch"). A dropped player is not connected and keeps
## nothing. Empty on a client.
func look_slots() -> Dictionary[int, int]:
	var slots: Dictionary[int, int] = {}
	if not multiplayer.is_server():
		return slots
	for peer_id: int in _bodies:
		if is_instance_valid(_bodies[peer_id]) and _is_connected_peer(peer_id) and not _dropped.has(peer_id):
			slots[peer_id] = _bodies[peer_id].look_slot
	return slots


# art-pass "Look slots in a rematch": the slot `peer_id` kept from the run that ended, unless a body
# holds it; otherwise the lowest that is free and waits for nobody away.
func _look_slot_for(peer_id: int) -> int:
	var kept: int = carried_looks.get(peer_id, -1)
	if kept >= 0 and kept < LOOK_SLOTS:
		for other: int in _bodies:
			if _bodies[other].look_slot == kept:
				return _free_look_slot()
		return kept
	return _free_look_slot()


# art-pass "Player look slots" (design.md D5): the lowest slot no body holds, skipping slots kept in
# a rematch for connected peers not spawned yet and, while there is another, those that wait for somebody
# away (`_slot_to_spare`), as a removed friend's does; with every slot held (four players, one of them
# dropped and waiting), the lowest slot a dropped body holds, shared until that body is removed.
func _free_look_slot() -> int:
	var held: Dictionary[int, bool] = {}
	for peer_id: int in _bodies:
		held[_bodies[peer_id].look_slot] = true
	var kept: Dictionary[int, bool] = held.duplicate()
	for peer_id: int in carried_looks:
		if not _bodies.has(peer_id) and _is_connected_peer(peer_id):
			kept[carried_looks[peer_id]] = true
	if kept.size() < LOOK_SLOTS:
		return _slot_to_spare(kept)
	for slot: int in LOOK_SLOTS:
		if not held.has(slot):
			return slot
	for slot: int in LOOK_SLOTS:
		for peer_id: int in _dropped:
			if _bodies.has(peer_id) and _bodies[peer_id].look_slot == slot:
				return slot
	return 0


# This peer itself, or a peer with an open connection to it.
func _is_connected_peer(peer_id: int) -> bool:
	return peer_id == multiplayer.get_unique_id() or multiplayer.get_peers().has(peer_id)


# Runs on every peer: on the host through spawn(), on clients when the host's spawn arrives.
func _spawn_player(data: Variant) -> Node:
	var info: Dictionary = data if data is Dictionary else {}
	var peer_id: int = info.get("peer", 0) if info.get("peer", 0) is int else 0
	var spot: Vector2 = info.get("position") if info.get("position") is Vector2 else Vector2.ZERO
	if not spot.is_finite():
		spot = Vector2.ZERO
	var look: Variant = info.get("look", 0)
	var new_body := PLAYER_SCENE.instantiate() as PlayerBody
	new_body.name = str(peer_id)
	new_body.position = spot
	new_body.look_slot = look if look is int and look >= 0 and look < LOOK_SLOTS else 0
	var pinta: Variant = info.get("pinta", "")
	new_body.pinta = Pinta.checked(pinta) if pinta is String else ""
	new_body.terrain = terrain
	new_body.climate = climate
	var role := PlayerNet.role_for(multiplayer.is_server(), multiplayer.get_unique_id(), peer_id)
	var body_net := new_body.get_node(^"PlayerNet") as PlayerNet
	body_net.attach(peer_id, role, send_intents)
	body_net.host_clock = host_clock
	_bodies[peer_id] = new_body
	_spawn_peer[peer_id] = peer_id
	new_body.tree_exiting.connect(_on_body_exiting.bind(new_body))
	new_body.ready.connect(_on_body_ready.bind(peer_id, new_body), CONNECT_ONE_SHOT)
	new_body.fell.connect(_on_body_fell.bind(new_body))
	new_body.robbed.connect(_on_body_robbed.bind(new_body))
	new_body.fished.connect(_on_body_fished.bind(new_body))
	new_body.fed_site.connect(_on_body_fed_site.bind(new_body))
	new_body.keepsake_acted.connect(_on_keepsake_acted.bind(new_body))
	return new_body


# Runs on every peer, like _spawn_player; the payload is checked because a client receives it.
func _spawn_pickup(data: Variant) -> Node:
	var info: Dictionary = data if data is Dictionary else {}
	var item_id: Variant = info.get("item_id")
	var count: Variant = info.get("count")
	var spot: Variant = info.get("position")
	var item_name: Variant = info.get("name")
	if not item_id is StringName or not count is int or count < 1 or not spot is Vector2 or not spot.is_finite() or not item_name is String:
		return null
	var item := WORLD_ITEM_SCENE.instantiate() as WorldItem
	item.name = item_name
	item.item_id = item_id
	item.count = count
	item.position = spot
	var hold: Variant = info.get("hold_s", 0.0)
	if hold is float and is_finite(hold):
		item.harvest_hold_s = clampf(hold, 0.0, WorldItem.MAX_HARVEST_HOLD_S)
	var from: Variant = info.get("from")
	if from is Vector2 and from.is_finite():
		item.fly_from = from
	# suelta-algo: what a player set down, and the weight of what is tied up in it.
	item.set_down = info.get("set_down", false) == true
	var heft: Variant = info.get("heft", 0.0)
	if heft is float and is_finite(heft):
		item.heft = maxf(heft, 0.0)
	_let_go_of(item, info.get("by"))
	item.attach_sync()
	return item


# de-la-mano-al-sitio: `item` leaves the hands of the player of `peer_id`: it goes down on the side their figure faces on
# this peer, or the figure turns to the side it lies on, and they bend. A joiner is sent all that ever lay here: nobody
# lets go of that now.
func _let_go_of(item: WorldItem, peer_id: Variant) -> void:
	var giver: PlayerBody = body(peer_id) if peer_id is int else null
	if giver == null or (not multiplayer.is_server() and world_state.is_empty()):
		return
	item.low_hand = PutFly.low_hand(giver, item.position)
	item.giver = giver
	item.giver_way = PutFly.down_way(giver, item.position)
	PutFly.bend(giver, Vector2(item.giver_way) * PlayerLook.FACE_PX)


# Runs on every peer; the payload is checked because a client receives it: a kind of the fixed
# set, a finite position and one plain name, then what that kind needs.
func _spawn_entity(data: Variant) -> Node:
	var info: Dictionary = data if data is Dictionary else {}
	var kind: Variant = info.get("kind", KIND_CREATURE)
	var spot: Variant = info.get("position")
	var entity_name: Variant = info.get("name")
	if not kind is String or not spot is Vector2 or not spot.is_finite():
		return null
	if not entity_name is String or _is_unsafe_node_name(entity_name):
		return null
	match kind:
		KIND_CREATURE:
			return _make_creature(info.get("id"), entity_name, spot)
		KIND_SITE, KIND_STRUCTURE:
			return SitePlacer.from_payload(kind, info, entity_name, spot, climate)
		CompanionBody.KIND:
			# papo: a companion travelling with the party; its id must name an NPC with a companion block.
			return CompanionBody.make(info.get("id"), entity_name, spot, _catalog())
		Sepultura.KIND:
			# el-entierro: a dead companion's grave; its id must name a companion, its figure a bool.
			return Sepultura.make(info.get("id"), entity_name, spot, info.get("figure"), _catalog())
	return null


func _make_creature(id: Variant, entity_name: String, spot: Vector2) -> Creature:
	var catalog: ContentCatalog = _catalog()
	if not id is StringName or not catalog.has_entry(&"creatures", id):
		return null
	var made := Creature.make(catalog.get_entry(&"creatures", id) as CreatureData)
	made.name = entity_name
	made.position = spot
	made.attach_sync()
	return made


# Where creature ids are read from.
func _catalog() -> ContentCatalog:
	return creature_catalog if creature_catalog != null else GameState.content


func _on_body_ready(peer_id: int, spawned: PlayerBody) -> void:
	spawned.meters.free_revive_used.connect(_on_free_revive_used.bind(spawned))
	# el-recomendado: a voice the host told before this body spawned here.
	if _voices_told.has(peer_id):
		var oficio := Oficio.of(spawned)
		if oficio != null:
			oficio.take_voice(_voices_told[peer_id])
		_voices_told.erase(peer_id)
	# la-practica: the same for the skill XP.
	if _practica_told.has(peer_id):
		var practica := Practica.of(spawned)
		if practica != null:
			practica.take_state(_practica_told[peer_id], true)
		_practica_told.erase(peer_id)
	if _fechorias_told.has(peer_id):
		Fechorias.of(spawned).take(_fechorias_told[peer_id])
		_fechorias_told.erase(peer_id)
	spawned.meters.downed_changed.connect(func(down: bool) -> void:
		if down:
			Fechorias.tally(spawned, Fechorias.Deed.WENT_DOWN))
	player_spawned.emit(peer_id, spawned)


# la-piedra: host, a body fell off a cliff: every other peer counts the fall on its copy of the body
# (the notice and the splash on its owner's screen). A client's own step never counts one.
func _on_body_fell(fallen: PlayerBody) -> void:
	if not multiplayer.is_server() or multiplayer.get_peers().is_empty():
		return
	var peer_id: int = peer_of(fallen)
	if peer_id != 0:
		receive_fall.rpc(peer_id)


# dicho-a-tiempo, host: a client's player was robbed: that client alone is told.
func _on_body_robbed(item_id: StringName, thief: StringName, victim: PlayerBody) -> void:
	if not multiplayer.is_server():
		return
	var peer_id: int = peer_of(victim)
	if peer_id != multiplayer.get_unique_id() and multiplayer.get_peers().has(peer_id):
		receive_robbed.rpc_id(peer_id, item_id, thief)


@rpc("authority", "call_remote", "reliable")
func receive_robbed(item_id: StringName, thief: StringName) -> void:
	var own: PlayerBody = body(multiplayer.get_unique_id())
	if multiplayer.get_remote_sender_id() == HOST_ID and own != null:
		own.robbed.emit(item_id, thief)


# los-recuerdos-hablan, host: a client's keepsake did its work for the first time: that client alone is told.
func _on_keepsake_acted(id: StringName, holder: PlayerBody) -> void:
	if not multiplayer.is_server():
		return
	var peer_id: int = peer_of(holder)
	if peer_id != multiplayer.get_unique_id() and multiplayer.get_peers().has(peer_id):
		receive_keepsake_acted.rpc_id(peer_id, id)


@rpc("authority", "call_remote", "reliable")
func receive_keepsake_acted(id: StringName) -> void:
	var own: PlayerBody = body(multiplayer.get_unique_id())
	if multiplayer.get_remote_sender_id() == HOST_ID and own != null:
		own.hear_keepsake(id)


## uno-se-apura, every peer, from the host: the sea laid again the raft materials that left the island in
## `who`'s bag. Whoever is on the island reads it.
@rpc("authority", "call_local", "reliable")
func show_tide_back(who: String) -> void:
	if off_island(multiplayer.get_unique_id()):
		return
	NoteLabel.show_read(self, HudText.load_default().line(&"tide_back", locale_of(self)) % who.left(GameSettings.MAX_NAME_LENGTH))


# lo-que-pico, host: a client's player fished and has no fish to show for it: that client alone is told.
func _on_body_fished(line_key: StringName, fisher: PlayerBody) -> void:
	if not multiplayer.is_server():
		return
	var peer_id: int = peer_of(fisher)
	if peer_id != multiplayer.get_unique_id() and multiplayer.get_peers().has(peer_id):
		receive_fished.rpc_id(peer_id, line_key)


@rpc("authority", "call_remote", "reliable")
func receive_fished(line_key: StringName) -> void:
	var own: PlayerBody = body(multiplayer.get_unique_id())
	if multiplayer.get_remote_sender_id() == HOST_ID and own != null and HandWork.CATCH_LINES.has(line_key):
		own.fished.emit(line_key)


# primero-el-remiendo, host: a client's press put things in a build, or had nothing for it: that client alone is
# told which, as two rows of ids and counts.
func _on_body_fed_site(units: Dictionary[StringName, int], builder: PlayerBody) -> void:
	if not multiplayer.is_server():
		return
	var peer_id: int = peer_of(builder)
	if peer_id != multiplayer.get_unique_id() and multiplayer.get_peers().has(peer_id):
		var ids := PackedStringArray()
		var counts := PackedInt32Array()
		for id: StringName in units:
			ids.append(String(id))
			counts.append(units[id])
		receive_fed_site.rpc_id(peer_id, ids, counts)


@rpc("authority", "call_remote", "reliable")
func receive_fed_site(ids: PackedStringArray, counts: PackedInt32Array) -> void:
	var own: PlayerBody = body(multiplayer.get_unique_id())
	if multiplayer.get_remote_sender_id() != HOST_ID or own == null or ids.size() != counts.size() or ids.size() > MAX_FED_IDS:
		return
	var units: Dictionary[StringName, int] = {}
	for i: int in ids.size():
		if counts[i] < 1 or not GameState.content.has_entry(&"items", StringName(ids[i])):
			return
		units[StringName(ids[i])] = counts[i]
	own.fed_site.emit(units)


# la-caridad-te-levanto, host: a client's medal stood them up: that client alone is told.
func _on_free_revive_used(raised: PlayerBody) -> void:
	if not multiplayer.is_server():
		return
	var peer_id: int = peer_of(raised)
	if peer_id != multiplayer.get_unique_id() and multiplayer.get_peers().has(peer_id):
		receive_free_revive.rpc_id(peer_id)


@rpc("authority", "call_remote", "reliable")
func receive_free_revive() -> void:
	var own: PlayerBody = body(multiplayer.get_unique_id())
	if multiplayer.get_remote_sender_id() == HOST_ID and own != null:
		# la-medalla-avisa: their card says from now on that it is spent.
		own.meters.hear_free_revive()


@rpc("authority", "call_remote", "reliable")
func receive_fall(peer_id: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	var fallen: PlayerBody = body(peer_id)
	if fallen != null:
		fallen.record_fall()


# By the body, not its peer: a re-bound body is no longer under the peer it spawned for.
func _on_body_exiting(leaving: PlayerBody) -> void:
	for peer_id: int in _bodies.keys():
		if _bodies[peer_id] == leaving:
			_bodies.erase(peer_id)
			_spawn_peer.erase(peer_id)


# Host: the periodic clock message between changes.
func _resync_sky(delta: float) -> void:
	if sky == null or not multiplayer.is_server():
		return
	_resync_left_s -= delta
	if _resync_left_s <= 0.0:
		send_sky()
		_resync_left_s = sky.tuning.resync_s


func _ticks_s() -> float:
	return Time.get_ticks_usec() / 1000000.0
