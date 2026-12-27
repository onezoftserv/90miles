# coop-networking

## Purpose
Host-and-join co-op for 1–4 players using Godot high-level multiplayer through a platform backend (ENet by default).

## Requirements

### Requirement: Host and join
A player SHALL host a session through the active platform backend (net-platform) and up to three others SHALL join it; with the default ENet backend the host listens on a port (default 7777) and others join by IP. A fifth player is turned away with a "full" answer, which their join screen shows; the network takes one connection more than a full party so that a player whose game crashed can come back before the host notices (see Reclaiming a player). Solo play runs the same code path with the host as the only peer and opens no network port: a run that neither hosts nor joins is solo, and nothing waits for a second peer. A co-op session first gathers in a lobby: each client sends its player name once when it joins, and players spawn when the host starts the run; a client that joins once the run has started spawns at once. A joining client receives the host's world state (island seed, current weather, time of day) and every spawned entity, and its player spawns at one of the island's beach spawn points.

#### Scenario: Second player joins mid-island
- GIVEN a host on island 2
- WHEN a client connects
- THEN the client receives the island seed, current weather, time of day and all entity states, and spawns on the beach

#### Scenario: Solo session
- **GIVEN** a player who starts a run without hosting or joining
- **WHEN** the session starts
- **THEN** no network port is open and no second peer is waited for, their player spawns at once on the beach, simulated by the same host code as in co-op, and it moves and interacts exactly as player-movement specifies (running 10 s from energy 50 covers 60 tiles and leaves energy 45)

#### Scenario: Fifth player refused
- **GIVEN** a session with four players
- **WHEN** a fifth client tries to join
- **THEN** it is told the party is full and let go, its join screen says so, and the four players stay in the session

#### Scenario: Players spawn when the run starts
- **GIVEN** a host and two clients in the lobby
- **WHEN** the host starts the run
- **THEN** all three players spawn on the beach on every peer, and none was spawned before

### Requirement: Host authority
All world state (meters, inventory, creature positions, weather, patrol state) SHALL live on the host. Clients send input intents; the host validates and applies them and runs every interaction. The host's state of each player (position, energy, movement state) reaches clients 20 times per second. Each client predicts its own player from its own intents and, when host state arrives, takes it and re-applies the intents the host has not processed yet. Other players are drawn between the host's states, a moment behind them (see "What the host moves is drawn by the host's clock"). The host's own player, and so the solo player, is simulated from its input on the same frame and is never predicted or corrected.

#### Scenario: Client claims an item it is not near
- GIVEN a client whose player is 10 tiles from a coconut
- WHEN it sends a pick-up intent for that coconut
- THEN the host rejects the intent and the coconut stays

#### Scenario: Own player responds at once
- **GIVEN** a client whose round trip to the host is 150 ms
- **WHEN** its player starts walking east
- **THEN** its own player moves on that same frame, before any answer from the host

#### Scenario: Correction from the host
- **GIVEN** a client's player that the host has moved somewhere the client did not predict
- **WHEN** the host's state for that player arrives
- **THEN** the client's player is at the host's position plus the movement of the intents the host has not processed yet, and once the host has processed all of them the client's player is exactly where the host has it

#### Scenario: Teammate drawn between host states
- **GIVEN** host states for a teammate at x = 0 tiles and, 50 ms later in the host's time, at x = 1 tile
- **WHEN** a client draws the teammate at the host's time 25 ms after the first
- **THEN** the teammate is drawn at x = 0.5 tiles

#### Scenario: Solo player moves without networking delay
- **GIVEN** a solo player and a player body with no session, on the same terrain with the same energy
- **WHEN** both get the same intents for 2 s
- **THEN** they end at the same position with the same energy

#### Scenario: Downed player is not predicted
- **GIVEN** a client whose own player is downed
- **WHEN** a teammate drags that player
- **THEN** the client draws its player where the host's state puts it and sends no movement intents

### Requirement: Spawning
Players, creatures, items and NPCs SHALL be spawned through `MultiplayerSpawner` so late joiners receive them.

#### Scenario: Late joiner sees existing entities
- GIVEN players, creatures, items and NPCs already spawned on the island
- WHEN a client joins
- THEN the client receives all of them through `MultiplayerSpawner`

### Requirement: Disconnect handling
If a client disconnects, its player SHALL stay in the world as downed for 90 s, then be removed from every peer; the host announces the removal with the player's last position so its inventory can be dropped there. Every peer, a client joining later included, SHALL know that the player is disconnected until it is removed or taken back. If the same player joins again before its 90 s are up (see "Player identity"), it takes back that same body, standing again unless its meters had it downed. When a dropped player's body still on the island is all that keeps the party from landing on the next island (escape-routes "Split parties"), its time left is cut to at most 30 s. A removed player who was alive counts as dead while they are away. In a run its host keeps ("A friend who leaves first") one who was on their feet and free comes back as themselves; anybody else joins as somebody new. One whose meters had died comes in as that same dead player, so leaving is no way back to life. The run summary counts a removed player as dead (they are not a survivor for the ending, and they earn no further Experiencia), and their row says that they went home ("Cause of death on the run summary"). A dropped player does not hold a place in the player cap. If the host disconnects, the session ends and clients see a "host lost" screen; migration is out of scope for v1. Solo has no client to drop and no host to lose, so none of this applies with one player.

#### Scenario: Client drops
- **GIVEN** a client's player on the island
- **WHEN** that client disconnects
- **THEN** the player stays in the world downed for 90 s, then is removed from every peer, and the removal is announced with the player's last position so its inventory can be dropped there

#### Scenario: Every peer knows who dropped
- **GIVEN** a host and two clients, Dayana and Papo, on the sandbar
- **WHEN** Papo's client disconnects
- **THEN** the host and Dayana's client both hold Papo's player as disconnected, and a third client that joins during Papo's 90 s holds it as disconnected too

#### Scenario: Rejoin within 90 s
- **GIVEN** Papo's player at health 60 and thirst 40, standing on the beach, and Papo's client drops
- **WHEN** Papo's client joins again 20 s later from the same install
- **THEN** Papo controls the same body again, standing where it lay, with health 60 and thirst 40, and every other player sees that body come back as Papo's and no longer disconnected

#### Scenario: The hold is cut when it alone keeps the party waiting
- **GIVEN** a 2-player run where the host's crossing has ended and they wait, and the client's player is on the sandbar
- **WHEN** the client disconnects
- **THEN** the client's player is removed 30 s later, not 90 s, and counts as dead

#### Scenario: Reconnect into a full session
- **GIVEN** a session with four players
- **WHEN** one client drops and a client from another install connects before the 90 s are up
- **THEN** it joins as a new player while the dropped player is still downed in the world

#### Scenario: Rejoin after removal
- **GIVEN** a run nobody keeps, or one where the guard had Papo, whose client dropped and whose player was removed after 90 s
- **WHEN** Papo's client joins again
- **THEN** Papo joins as a new player at a spawn point, and the run summary still counts the removed player as dead

#### Scenario: Removed player in the summary
- **GIVEN** a co-op run in which Papo was removed after a disconnect
- **WHEN** every remaining player dies
- **THEN** the run summary lists Papo with the others, his row reads "Se desconectó", and nobody has survived

#### Scenario: Host drops
- **GIVEN** a session with a host and a client
- **WHEN** the host disconnects
- **THEN** the client's session ends and it shows the "host lost" screen

#### Scenario: Solo run stays closed
- **GIVEN** a solo run, offline
- **WHEN** another game tries to join it mid-run
- **THEN** there is no port to reach, and the solo player keeps playing alone

#### Scenario: The dead who leave come back dead
- **GIVEN** Papo died, his client dropped and his player was removed after 90 s
- **WHEN** Papo's client joins again
- **THEN** he watches, dead of the same cause and listed once, and lands alive with the others on the next island if he had not come back before

### Requirement: Difficulty scaling
Difficulty SHALL be counted from the living, connected players when each island is set up (`CoopSession.island_difficulty`); dropped and dead players do not count. What an island holds and what the raft asks scale per head (island-generation "Per-head island contents" and "The raft's cost per head"): consumables (coconuts and food pick-ups) are the layout's units × (1 + 1 per player past the first), a full share a head (×1, ×2, ×3, ×4; island-generation "Consumables per extra player"); a water pick-up gives 1 more cup per player past the first; the raft asks 2 more driftwood and 1 more rope per player past the first, and an island with a raft site holds that many more. The numbers are in `party_tuning.tres`. This replaces "resource spawn rates multiply by 0.8 per player beyond the first", which nothing read. The patrol count still adds 1 per 2 such players, rounded down, from the patrol boat's creature data (`party_extra_count_every_n_players`). A player who joins later brings their share at once, and nothing is taken back on that island when a player dies or drops. One player (solo, or the last survivor of a party) gets the layout's own units, the raft's base cost and +0 patrols. Solo uses the same base numbers as co-op but for thirst, which drains a fifth faster for a player alone in the run, with nothing off at night (survival-meters "Thirst"); there is no other separate solo tuning. The secret cay (secret-cay) is never scaled: its handmade contents are the same for 1–4 players and it has no patrols.

#### Scenario: Three players
- **GIVEN** a session with 3 players
- **WHEN** an island with a raft site is set up
- **THEN** its consumables are ×3, a seep of 2 cups gives 4, the raft asks 10 driftwood, 2 inner tubes and 5 rope, and the patrol count is +1

#### Scenario: Solo island
- **GIVEN** a solo session, offline, with exactly 1 player
- **WHEN** an island is set up
- **THEN** it holds the layout's own units, the raft asks 6 driftwood, 2 inner tubes and 3 rope, and the patrol count is unchanged

#### Scenario: Last survivor of four
- **GIVEN** a 4-player run in which 3 players are dead
- **WHEN** the next island is set up
- **THEN** it holds the layout's own units, the raft asks its base cost, and the patrol count is unchanged

#### Scenario: A player joins later
- **GIVEN** a host alone on an island laid for 1 player
- **WHEN** a second player joins
- **THEN** the island gains that player's share at once and the raft asks 8 driftwood, 2 inner tubes and 4 rope

#### Scenario: The cay is not scaled
- **GIVEN** a session with 4 players
- **WHEN** the secret cay is set up
- **THEN** it holds the same pick-ups, palms and coconuts as for one player, and no patrol

### Requirement: Quick chat
Players SHALL have a radial quick-chat, opened by holding the quick-chat button, with 8 phrases that say yes, give me water, watch out, come here, wait, help, thanks and let's go (¡Dale!, ¡Dame agua!, ¡Cuidao!, ¡Ven pa'cá!, ¡Espérate!, ¡Ayuda!, ¡Gracias, asere!, ¡Vámonos!). With a gamepad the right stick alone points at a phrase, never the mouse beside it, and with the stick at its centre nothing is picked; with "Un toque en vez de mantener la tecla" the phrase it pointed at stays picked for 1.5 s after the stick springs back. The phrases are content data. A picked phrase goes through the host, which shows it to every player as a speech bubble over the speaker, or over their crab while they walk as one; a player who is somewhere else (at sea, on the island left behind, waiting on the next shore) reads it with the speaker's name in the notice row. Each phrase also plays its short voice clip once that clip exists; recorded voice lines arrive with Milestone G. The wheel is a dial round the player's place on the HUD: a disc whose arrow points at the phrase that would be picked, and each phrase in a small window of its own as wide as its words, none touching another, with the world showing between them; the picked phrase has the selected slot's look, and a mouse over a phrase picks it. While it is open the interact prompt is hidden and a hold under way goes on. In solo the wheel is hidden: the button does nothing and no bubble shows (decided 2026-11-05).

#### Scenario: A warning
- GIVEN a player with the radial quick-chat open
- WHEN they pick ¡Cuidao!
- THEN every player sees a ¡Cuidao! speech bubble over that player, and its short voice clip plays if one exists for that phrase

#### Scenario: Rewording a phrase
- **WHEN** a writer changes a phrase in the quick-chat content file
- **THEN** the wheel and the bubbles show the new wording with no script change

#### Scenario: No quick chat in solo
- **GIVEN** a solo player
- **WHEN** they hold the quick-chat button
- **THEN** no wheel opens and no bubble shows

#### Scenario: The mouse beside the gamepad
- **GIVEN** a player on a gamepad whose mouse rests over ¡Dame agua!
- **WHEN** they hold the quick-chat button and let it go without touching the stick
- **THEN** nothing is said

#### Scenario: Room between the phrases
- **GIVEN** a player with the wheel open, in Spanish or English, with normal or large letters
- **WHEN** it is drawn
- **THEN** no phrase's window touches another's, the disc or the hint under them, and all lie inside the 640×360 view

#### Scenario: One hand
- **GIVEN** a player on a gamepad with one press instead of a hold
- **WHEN** they press the quick-chat button, point at ¡Ayuda!, let the stick go and press again within a second
- **THEN** every player sees ¡Ayuda! over them

#### Scenario: No voice call, one of them down
- **GIVEN** two friends with no call, on land or at sea, one of them on the ground
- **WHEN** that one picks ¡Dame agua! and, once up, ¡Gracias, asere!
- **THEN** the other reads each over them, or at the edge of the view when they are out of it on land

#### Scenario: From the crab
- **GIVEN** a client whose player died and walks as a crab
- **WHEN** they pick ¡Ven pa'cá!
- **THEN** the bubble, or the arrow at the edge of the view, is at the crab and not where they fell

#### Scenario: From the shore to the sea
- **GIVEN** two friends, one of them ashore and the other on a crossing
- **WHEN** the one ashore picks ¡Espérate!
- **THEN** the one at sea reads "Papo: ¡Espérate!" in the notice row

### Requirement: Intents reach only the host and act only for their sender
A client SHALL send intents only to the host. The host SHALL ignore intents that arrive anywhere but on the host and SHALL apply each intent only to the sending peer's own player, whatever the intent contains. Messages from the host to clients SHALL be accepted only from the host, and clients SHALL NOT relay messages to each other. The host's own (and the solo) player's intents take the same path. A client's join request, which carries its player name, is accepted once per peer; later ones are ignored, and the name is cleaned (unprintable, direction and invisible characters removed, at most 16 characters; when empty, "Balsero N" with the first N from the lobby's size up that no one in the lobby has).

#### Scenario: Client acts as a teammate
- **GIVEN** a session with clients A and B
- **WHEN** client A sends movement intents, including ones addressed to B's player
- **THEN** only A's player moves and B's player stays where B's own intents put it

#### Scenario: Client forges a host message
- **GIVEN** a session with clients A and B
- **WHEN** client A sends a message only the host may send, such as showing a quick-chat bubble
- **THEN** no peer shows the bubble

#### Scenario: Client renames itself over and over
- **GIVEN** a client that has joined as "Papo"
- **WHEN** it sends 50 more join requests with other names
- **THEN** the roster still shows "Papo" and the host sends no further roster updates for those requests

### Requirement: Pause
The pause button SHALL open the run menu (ui-shell "Run menu") in every mode, unless a HUD panel is open (inventory-hud's crafting list, the sign note), which it closes instead. In a solo session (one player, offline) the menu also freezes the whole simulation (clock, meters, creatures, patrols, weather) until the player resumes. In co-op, or while hosting, nothing pauses: while the menu is open the local player moves, runs, interacts and uses nothing, and keeps a crouch they held. Saving and quitting from it is ui-shell "Leaving a run for later".

#### Scenario: Solo pause
- **GIVEN** a solo player
- **WHEN** they press pause
- **THEN** the run menu shows and nothing in the simulation advances, and when they resume it runs again from where it stopped

#### Scenario: No pause in co-op
- **GIVEN** a host with a client
- **WHEN** the client presses pause
- **THEN** the run menu shows on the client only, nothing pauses on either peer, and the host's player and the clock keep going

#### Scenario: Held still while the menu is open
- **GIVEN** a host with a client whose player walks east, crouched
- **WHEN** the client opens the run menu
- **THEN** within 0.2 s the host has that player standing still and still crouched, its meters keep running on the host, and once the client closes the menu it moves again

#### Scenario: Pause closes a panel in co-op
- **GIVEN** a host with a client whose crafting list is open
- **WHEN** the client presses pause
- **THEN** the list closes, nothing pauses and the run menu stays closed

#### Scenario: A host alone pauses nothing
- **GIVEN** exactly 1 player hosting a run with nobody joined
- **WHEN** they press pause
- **THEN** the run menu shows with the "Menú" tab and the clock keeps going

### Requirement: Per-peer rate limits
The host SHALL limit each client to 90 intents per second with a burst of 150, and to 1 s of simulated movement per second of real time with 2.5 s of slack, each intent counting at least one 1/60 s frame and at most 0.1 s. An intent counts once, when the host first applies it; repeats of it cost nothing. Every player, solo included, gets 3 quick-chat phrases in a burst, then one every 2 s. Over-limit messages are dropped. The host's own (solo) player's intents are never limited.

#### Scenario: Client claims extra time
- **GIVEN** a client whose player is walking east
- **WHEN** it sends, within 1 s, 60 intents that each claim 0.1 s
- **THEN** the host moves that player at most 14 tiles (3.5 s of walking at 4 tiles/s)

#### Scenario: Client after a host hitch
- **GIVEN** a client walking east whose host has been sending states every frame
- **WHEN** one host frame lasts 1 s, so the client's 60 intents of that second arrive together
- **THEN** the host applies all 60 and the client's player is not corrected

#### Scenario: Jitter after a hitch
- **GIVEN** a client walking east whose host has just had a 1 s frame and applied the backlog
- **WHEN** the client walks on for 30 s at one intent per 1/60 s frame, with arrivals up to 20 ms early or late
- **THEN** the host applies every intent

#### Scenario: Solo player during a long frame
- **GIVEN** a solo player walking east
- **WHEN** 120 frames of input are stepped at once
- **THEN** all 120 are applied and the player walked 8 tiles

#### Scenario: Quick-chat spam
- **GIVEN** a player who has not used quick chat
- **WHEN** they pick 5 phrases at once
- **THEN** 3 bubbles are shown and the next phrase is accepted 2 s later

### Requirement: Removed player's cause
A player removed after their 90 s SHALL count as dead with the cause `removed`, unless their meters had already died while they were away, in which case that cause stays. Every peer keeps the causes with the removed names, in removal order, and a client that joins later receives both. When a kept run goes on, every client that waited in the lobby SHALL receive both too, as the run kept them. Solo has no client to remove, so this never applies with 1 player.

#### Scenario: Removed after 90 s
- **GIVEN** a host, Dayana and Papo in a run
- **WHEN** Papo drops and 90 s pass
- **THEN** the host and Dayana list Papo as removed with the cause `removed`

#### Scenario: Drowned while away
- **GIVEN** Papo dropped while swimming in a crossing, and his player drowned before his 90 s were up
- **WHEN** his 90 s run out
- **THEN** every peer lists Papo as removed with the cause `drowning`

#### Scenario: A later joiner
- **GIVEN** a run in which Papo was removed
- **WHEN** Yuni joins
- **THEN** Yuni's session lists Papo as removed with the cause `removed`

#### Scenario: Going on another day
- **GIVEN** a host Yuni, Papo and Marta, whose run was left for another day after Marta was removed
- **WHEN** Yuni goes on with it with Papo in the lobby, and that run ends
- **THEN** both summaries have a row for Marta

### Requirement: Player identity
Each install SHALL keep a random player id and a private key of its own, made on first launch and kept across launches. The game SHALL send the key to nobody (a phone's own backup takes it along with the rest: phone-play). A client's join request carries the id and the public half of the key, and the client proves that the key is its own by signing a question the host has just made up ("Join request"). What is signed SHALL name what it is for, the question, the player's id and their public half. So what a host keeps of a player opens no other party, nor the same one twice.

For the run, and in the party's kept run, the host SHALL remember which player each id belongs to and a hash of that player's public half. It SHALL never send a player's id to anybody.

An install from before SHALL gain a key and keep its id, and its old secret SHALL be sent to nobody. An install whose key cannot be read SHALL get a new id with its new key. One whose key cannot be saved SHALL join as somebody new for as long as the game is open, and what is theirs waits. Two copies of the game opened at once on a computer with no key yet SHALL end up with the same id and the same key.

Solo sends no join request, is asked nothing and signs nothing; its one player is always the host's own.

#### Scenario: The id is kept
- **GIVEN** a fresh install that is launched, closed and launched again
- **WHEN** it joins a session
- **THEN** it presents the same player id and the same public half both times

#### Scenario: An install from before
- **GIVEN** a settings file with a player id and a secret and no key
- **WHEN** the game is opened, closed and opened again
- **THEN** the id is the one it had and the key is the same both times

#### Scenario: A disk that keeps nothing
- **GIVEN** a settings file with a player id and no key, on a disk that is full
- **WHEN** that player joins a party that keeps their part
- **THEN** they come in as a new player, get their body back if the line drops that evening, and their part waits for the day the disk has room

#### Scenario: A host who tries to pass for a friend
- **GIVEN** Papo has played at Marta's, and Marta kept everything his game sent
- **WHEN** Marta joins Yuni's party with Papo's id, his public half and the signature he gave her
- **THEN** she comes in as a new player, and what Papo has at Yuni's waits for Papo

#### Scenario: Two windows at the first launch
- **GIVEN** two copies of the game opened at once on a computer with no settings file
- **WHEN** both have saved
- **THEN** both play under the id and the key the file holds

#### Scenario: Exactly 1 player, offline
- **GIVEN** one player who plays alone
- **WHEN** their run starts
- **THEN** nothing was asked nor signed, and their settings file has an id and a key

### Requirement: Reclaiming a player
A join request SHALL reclaim a player only when it is proven to come from a player who is still in the world ("Player identity"): one who dropped, or one whose old connection the host still holds (a client that crashed and came back before the host noticed; the host closes the old connection first). The host's own player is never reclaimed. Otherwise the client joins as a new player: no id, no key, a signature that does not check, an id that belongs to another key, or the host's id (a host and a client started from the same install). Solo has nobody to reclaim.

#### Scenario: Someone else's id
- **GIVEN** Papo's client dropped and his player lies downed
- **WHEN** another client joins presenting Papo's id with a key of its own
- **THEN** it joins as a new player and Papo's body stays downed, waiting for Papo

#### Scenario: Someone else's id while he plays
- **GIVEN** Papo is playing
- **WHEN** another client joins with Papo's id and his public half and answers with a signature that is not his
- **THEN** it joins as a new player, and Papo's connection and his body are left alone

#### Scenario: Back before the host noticed
- **GIVEN** Papo's client crashed and the host still holds his old connection
- **WHEN** Papo's client joins again from the same install
- **THEN** the host closes the old connection and Papo takes back the same body

#### Scenario: The host's id
- **GIVEN** a host and a client started from the same install
- **WHEN** the client joins presenting the host's id and signing with the same key
- **THEN** it joins as a new player and the host keeps its own player

#### Scenario: Rejoin during a crossing
- **GIVEN** Papo is a rider on a raft crossing when his client drops
- **WHEN** he rejoins within 90 s
- **THEN** the host keeps him as the same rider: his state on the raft, his own climb point, a teammate's pull handle on him, and his entry in the crossing's result

#### Scenario: Rejoin after leaving by a route
- **GIVEN** Papo left the island by a route and his client drops
- **WHEN** he rejoins within 90 s
- **THEN** he still counts as gone by that route, so the run can end without him

### Requirement: Join request
A joining client's player SHALL spawn when the host has settled who is asking, not when the client connects. To a join request that brings an id and a public half, the host SHALL answer with one question, 32 random bytes made for it. A good answer brings the client in as the player of that id, unless the id is known by another key. That, a wrong answer, or a request that brings no id or no public half (which is asked nothing) brings it in as a guest: a new player under the name they typed, whom the host will not know again. Neither side is told. Whether the party is full SHALL be looked at after the answer when the id is of somebody still in it, because they come in all the same; anybody else is told at once that it is full, and asked nothing.

While its question is out a client is in no list, a second request from it SHALL be ignored, and a look picked meanwhile SHALL be kept for its player. A question serves once and is forgotten when its client goes. An answer nobody asked for SHALL be ignored.

A peer that has not asked to join within 10 s of connecting, or has not answered within 10 s of being asked, is disconnected, and its slot is free again. A client SHALL answer one question for each join request it sends, and only the host's: once it is in, it answers none.

The host's start of the run spawns only players it has settled, and only they are told of it: whoever is still being asked hears it as they are let in. Solo has no joiners: its one player spawns at once.

#### Scenario: A peer that never asks to join
- **GIVEN** a host in a run
- **WHEN** a peer connects and sends no join request for 10 s
- **THEN** the host disconnects it, no player spawned for it, and another client can take the slot

#### Scenario: A peer that is asked and never answers
- **GIVEN** a host in a run and a peer that sent its join request
- **WHEN** 10 s have passed since the question and it has not answered
- **THEN** the host disconnects it, no player spawned for it, and nothing of it is remembered

#### Scenario: A signature from another day
- **GIVEN** a client that answers with the signature Papo gave this same host the last time he came in
- **WHEN** the host checks it
- **THEN** the client is a guest

#### Scenario: Asked again in the middle of the run
- **GIVEN** a friend who is in the party
- **WHEN** the host's game asks them another question
- **THEN** their game answers nothing

#### Scenario: Asked twice at once
- **GIVEN** a client whose join request reaches the host twice in a row
- **WHEN** the host reads both
- **THEN** it asks one question, and the client comes in once

#### Scenario: The host starts while a friend is being asked
- **GIVEN** a host in the lobby and Papo's answer on its way
- **WHEN** the host picks "Empezar viaje"
- **THEN** nothing changes on Papo's screen until his answer arrives, and then he comes into the run under way, as any joiner does

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting, with nobody at the door
- **WHEN** they pick "Empezar viaje"
- **THEN** their player spawns at once and nobody was asked anything

#### Scenario: Solo spawns at once
- **GIVEN** a player who starts a solo run, offline
- **WHEN** the session starts
- **THEN** their player spawns at once, with no join request and no wait

### Requirement: Structure state on every peer
The host's state of each palm (coconuts left), fire (lit or out) and rain catcher (cups waiting) SHALL reach every client in the run when it changes, and a client SHALL show that state in its look; a fire also counts as lit there, and can be put out there, only while it is lit on the host. A client never changes these itself. Exactly 1 player, offline, is their own host: their structures behave as before and nothing is sent.

#### Scenario: A solo player's structures
- **GIVEN** one offline player on the sandbar beside a palm with 2 coconuts, a lit fire they built and a rain catcher
- **WHEN** they climb the palm, a squall fills the catcher for 30 s, they take the cup and they put the fire out
- **THEN** the palm has 1 coconut, they carry the rain cup and the catcher holds none, the fire is out and no longer a lit fire, and no structure message was sent

#### Scenario: A client sees a palm climbed on the host
- **GIVEN** a host and a client on the sandbar, a palm with 2 coconuts on both
- **WHEN** the host's player climbs it
- **THEN** the client's palm has 1 coconut and draws 1

#### Scenario: A client sees a fire go out
- **GIVEN** a host and a client, and a fire the host built, lit on both
- **WHEN** a player puts it out on the host, or it burns its 360 s out there
- **THEN** on the client it is out: drawn as embers, not a lit fire, and no "[E] Apagar" prompt over it

#### Scenario: A client sees the catcher fill and empty
- **GIVEN** a host and a client, and a rain catcher the host built
- **WHEN** a squall fills it on the host and later the host's player takes the cup
- **THEN** the client's catcher first holds 1 cup and draws water, then holds none and draws empty

### Requirement: Structure state for joiners
A client that joins the run, or rejoins and takes back its player, SHALL get the host's current palm, fire and rain-catcher state once it stands on the host's island, also when that island is not the first. Raft sites and rafts keep reaching joiners as the host has them (crafting-inventory "Placed sites on every peer"). Exactly 1 player, offline, has no joiner and sends nothing.

#### Scenario: A late joiner sees what was used
- **GIVEN** a host who climbed a palm from 2 coconuts to 1, put out a fire it built and has a filled rain catcher
- **WHEN** a client joins the run
- **THEN** the client's palm has 1 coconut, its fire is out and its catcher holds 1 cup

#### Scenario: A rejoined player sees what changed while away
- **GIVEN** a client that dropped, and a palm the host climbed while it was away
- **WHEN** the client rejoins within 90 s and takes back its player
- **THEN** its palm has the host's count

#### Scenario: A joiner on the second island
- **GIVEN** a host whose party travelled to the coast cay, where the host's player climbed a palm
- **WHEN** a client joins the run
- **THEN** the client builds the coast cay and its palm has the host's count, not the layout's

#### Scenario: A joiner during the crossing
- **GIVEN** a host who built the raft at the sandbar's raft site and launched it, so the sandbar has a fresh, empty site and the raft is at sea
- **WHEN** a client joins during the crossing
- **THEN** the client's sandbar has an unbuilt raft site with nothing deposited and no raft, as the host's has

#### Scenario: A joiner before the launch
- **GIVEN** a host who built the raft at the sandbar's raft site and has not launched it
- **WHEN** a client joins the run
- **THEN** the client has the raft and no site

### Requirement: Structure messages come only from the host
A client SHALL apply a structure message only when the host sent it, and only to a structure on its own current island or in its own session, with a palm's count held between 0 and its layout's count. Anything else is dropped. A client cannot change another peer's structures, by a message or by changing its own copy. Exactly 1 player, offline, receives no messages.

#### Scenario: A client forges a structure message
- **GIVEN** a host and two clients
- **WHEN** one client sends the host and the other client a message saying a palm has 0 coconuts, and puts out its own copy of a lit fire
- **THEN** the host's and the other client's palm and fire are unchanged

#### Scenario: A count out of range
- **GIVEN** a client on the sandbar
- **WHEN** a message from the host gives a palm 9 coconuts, more than its layout's 2, or a negative count
- **THEN** the palm shows 2, or 0

### Requirement: Intent delivery
Each intent message a client sends SHALL carry its newest movement intent and the intents before it that the host has not acknowledged, equal ones in a row told once: up to 16 such runs, and all of them once the host has acknowledged nothing new for 0.1 s and until it has what was walked meanwhile. A client SHALL keep every unacknowledged intent, up to 150 (2.5 s); its player stands still while there is room for no more, and is told so as with a silent host. After 10 s of that while the host is heard and hears them, the client gives those intents up and goes on from where the host has its player. The message SHALL NOT depend on ordered or reliable delivery. The host SHALL apply each intent once, the first time it arrives, and ignore older and repeated ones, and those made before the player was last set down on an island; a message that is not whole or holds an invalid intent is dropped whole. The host's own player, and so the solo player, sends one intent per frame and applies it on that frame, with no copies.

#### Scenario: A lost message costs no movement
- **GIVEN** a client walking east whose host has acknowledged nothing for its last 3 frames
- **WHEN** the messages of 2 of those frames are lost and the third arrives
- **THEN** the host moves the player for all 3 frames, and once the host's state arrives the client's player is exactly where the host has it, with no correction

#### Scenario: The line is cut for two seconds
- **GIVEN** a client whose player walks on, turning, while nothing passes either way for just under 2 s
- **WHEN** the line is back
- **THEN** the host walks the player along every step taken in the cut, and the client's player is never moved by the host's states

#### Scenario: Only the way to the host is dead
- **GIVEN** a client that hears the host while nothing of its own gets there
- **WHEN** its player has walked for 2.5 s
- **THEN** the player stands still, their notice row says the signal is gone, and when the host has their steps they are where it has them and walk on

#### Scenario: Only the way to the host is cut for a second
- **GIVEN** a client on a stick that turns all the time, which hears the host while nothing of its own gets there for a second
- **WHEN** the way is back
- **THEN** the host walks the player along every step taken, and the client's player is never moved by the host's states

#### Scenario: The raft lands during a cut
- **GIVEN** a client whose player walks on the raft's deck while its line is cut, and a host that sets the party down on the next island meanwhile
- **WHEN** the line is back
- **THEN** the player stands on their landing cell until the client has landed too, however many steps it made before, and then walks its own steps on the island

#### Scenario: A repeated intent is applied once
- **GIVEN** a host that has applied a client's intents up to number 40
- **WHEN** a message arrives carrying intents 38 to 42
- **THEN** the host applies 41 and 42 once each and nothing else, and the rate limits are charged for those two only

#### Scenario: Messages arrive out of order
- **GIVEN** a host that has applied a client's intents up to number 9, and a client that sends a message carrying intents 10 to 12 and then one carrying 10 to 13
- **WHEN** the second arrives before the first
- **THEN** the host applies 10, 11, 12 and 13 once each and ignores the first message when it comes

#### Scenario: Solo player sends one intent a frame
- **GIVEN** a solo player, offline, walking east for 60 frames
- **WHEN** each frame's input is made
- **THEN** each intent is applied once, on the frame it was made, and no intent is ever sent or applied twice

### Requirement: Unreliable traffic is not thinned on a lossless link
On a link that loses no packets, the transport SHALL deliver every unreliable message (intents and host states), however the round trip varies. On ENet, this means the host keeps ENet's packet throttle open on every connection. Solo uses no transport and is unaffected.

#### Scenario: Round trips slow down after a calm start
- **GIVEN** a client that joined over a calm link with round trips of about 2 ms
- **WHEN** both machines' frames slow to 120 ms for 16 frames while the client walks and sends requests
- **THEN** the host receives every intent the client sent in those frames and the client receives one host state per host frame

#### Scenario: A solo run
- **GIVEN** a solo player, offline
- **WHEN** they play
- **THEN** no transport exists and nothing is throttled

### Requirement: Finishing a takeover
When a client proves to be a player whose old connection the host still holds ("Reclaiming a player"), the host SHALL finish the takeover only after it has read every packet that arrived with that client's answer ("Join request"). Until then the old connection still plays that player, and from the answer on nothing new is sent to it. The host then closes the old connection first, and the new one takes back the player. No packet from either connection logs an error on the host. Solo has nobody to take over.

#### Scenario: A second copy while the first still sends
- **GIVEN** Papo's game is connected in the run and still sends his moves every frame
- **WHEN** a second copy of his game, from the same install, joins
- **THEN** the host closes the first copy's connection, the second copy takes back the same body, and the host's log has no error

#### Scenario: A repeated join request during the takeover
- **GIVEN** Papo's game is connected and still sending
- **WHEN** a second copy of his game sends its join request twice before the host has finished taking over
- **THEN** the second request is ignored: the second copy takes back the body once and stays connected

#### Scenario: A second copy in the lobby
- **GIVEN** Papo's game is in the lobby and still connected
- **WHEN** a second copy of his game joins the lobby
- **THEN** the host closes the first copy's connection, the roster lists Papo once, under the second copy, and the host's log has no error

#### Scenario: Solo has nobody to take over
- **GIVEN** one player plays offline
- **WHEN** a join request reaches the session
- **THEN** it is ignored, nothing is taken over, and the player keeps their own body

### Requirement: Rematch with the same party
A co-op host's rematch SHALL start a new run with every client still connected, on the connections they already have. The host opens a new lobby. Each connected client ends its run, sends its join request again with the same name and player id, and answers a new question, so the host knows each player as before and nothing about who proved what is carried over. Nobody reconnects and the port stays open. A client still on its summary joins the new lobby the same way, behind it, and tells the host once that its player is reading and once when they are done (endings-progression "Rematch from a co-op summary"); the host takes either only from a player in its lobby. Solo has no rematch: its "Otra vez" starts a solo run at once (endings-progression "Restart from the summary").

#### Scenario: Two players again
- **GIVEN** a host Yuni and a client Papo, both on their run summaries
- **WHEN** Yuni picks "Otra vez"
- **THEN** once Papo picks "Al bote", both lobbies list Yuni (hospeda) and Papo, Papo's client opened no new connection, and the host knows Papo by the same player id as in the run that ended

#### Scenario: An answer to the lobby before
- **GIVEN** a client whose answer was on its way when the host picked "Otra vez"
- **WHEN** that answer reaches the new lobby
- **THEN** it is ignored, and the client comes in by the request it makes for the new lobby

#### Scenario: A client still in its run
- **GIVEN** a host whose run has ended and a client whose summary has not shown yet
- **WHEN** the host picks "Otra vez"
- **THEN** the client's run ends and its lobby shows, as everyone's does

#### Scenario: The host starts at once
- **GIVEN** a host who picks "Otra vez" and then "Empezar viaje" before a client's join request has arrived
- **WHEN** that join request arrives
- **THEN** the client joins the new run under way with its HUD, as any joiner does

#### Scenario: A client that never asks again
- **GIVEN** a host who picked "Otra vez"
- **WHEN** a connected client sends no join request for 10 s
- **THEN** the host disconnects it, as it does any peer that never asks to join

#### Scenario: Solo again
- **GIVEN** exactly 1 player, offline, whose run has ended
- **WHEN** they pick "Otra vez"
- **THEN** a solo run starts at once with no lobby, and nothing is sent over the network

### Requirement: Rematch is the host's call
Only the host SHALL start a rematch. A rematch message from anyone else is ignored, and a client's summary never offers one. Only clients connected when the host starts it follow it. A client that left before, or a dropped player still waiting out their 90 s, is not brought back; they can join the new lobby as anyone joins.

#### Scenario: A rematch message not from the host is ignored
- **GIVEN** a host and a client on their run summaries
- **WHEN** a rematch message reaches the client from anyone but the host, or reaches the host itself
- **THEN** nobody's run ends and every summary stays

#### Scenario: A client who left is not pulled back
- **GIVEN** a host and two clients, Papo and Dayana, on their run summaries
- **WHEN** Dayana picks "Volver al inicio" and the host then picks "Otra vez"
- **THEN** the new lobbies list only the host and Papo, and Dayana stays on her title screen

#### Scenario: A dropped player joins later
- **GIVEN** a client who dropped during the run and whose body died before it was removed, so the run ended without them
- **WHEN** the host picks "Otra vez", and afterwards that player joins the host again from the join screen
- **THEN** the rematch lobby did not list them until they joined, and they join it as a new joiner

### Requirement: Rematch message order
In a rematch, the host's old run SHALL be gone on every client before anything of the new run reaches that client, so each client receives the new island whole: the same pick-ups, creatures, sites and structures as the host. What a client's old run sent before it ended is ignored by the host's new run: no player spawns from it and nothing changes. No peer logs an engine error during a rematch.

#### Scenario: The new island is whole on the client
- **GIVEN** a host and a client after a rematch
- **WHEN** the client's lobby shows and the host starts the run
- **THEN** the client's sandbar has the same pick-ups and creatures as the host's, and neither peer logged an engine error

#### Scenario: An old message reaches the new lobby
- **GIVEN** a client whose old run sent movement and actions just before the host's rematch
- **WHEN** those messages reach the host's new lobby
- **THEN** the host ignores them: no body spawns and no state changes

### Requirement: Hand-over
A player SHALL be able to hand one unit of an item they carry to a teammate. The client sends the host a request that names only one of its own inventory slots and the teammate's peer, through an RPC marked `@rpc("any_peer", "call_local")`; the host decides everything else. The host moves the unit only when the giver is alive, standing, not a captive and not on a crossing; the slot holds an item that is not a keepsake; the receiver is another player of the run who is alive, standing, not a captive and in play; the two are within 1 tile (16 px, with the same 2 px leeway as a held press); and the receiver has the weight and a slot for one more unit. A receiver with no room, and thirsty enough for all of it, SHALL drink a drink of a second at most that only does good (clean water, a milordo, a serum; never the pool's water, the sea's or rum) from the giver's hand instead, handed, or thrown when their hands are free to catch it: the giver has one less, and every peer sees it. The unit keeps the uses it has left. Exactly one unit moves per request, both inventories change on the host and reach every peer through the inventory sync, and the host tells every peer who gave what to whom. A request that fails any check changes nothing, and the host answers the asking client with the reason. The request counts against the sender's action rate limit.

With exactly 1 player there is no teammate: a request can only name the player themself or a peer that is not in the run, and the host refuses both.

#### Scenario: Host to client
- **GIVEN** a host and a client standing half a tile apart, the host's player carrying 2 coconuts
- **WHEN** the host's player hands a coconut to the client's
- **THEN** the host's player has 1 coconut, the client's has 1 on the host and on the client, and both peers are told a coconut went from the host to the client

#### Scenario: Client to host
- **GIVEN** a host and a client standing half a tile apart, the client's player carrying 3 coconuts
- **WHEN** the client asks to hand the coconut in its slot 1 to the host's player
- **THEN** the host moves one coconut, the client's inventory changes only when the host's state arrives, and the client's player has 2

#### Scenario: Refused when the receiver is over weight
- **GIVEN** a client's player with 1 coconut beside the host's player, who carries 30 of 30 weight
- **WHEN** the client asks to hand the coconut over
- **THEN** nothing moves and the host answers the client that the receiver cannot carry more

#### Scenario: Refused when the receiver is full
- **GIVEN** a receiver whose every slot is taken by items the coconut cannot stack with
- **WHEN** a teammate asks to hand them a coconut
- **THEN** nothing moves and the reason is that the receiver has no room

#### Scenario: A forged request
- **GIVEN** a client's player with 1 coconut in slot 1
- **WHEN** the client asks to hand over an empty slot, a slot that does not exist, to a peer that is not in the run, and to itself
- **THEN** the host changes no inventory and tells no peer of a hand-over

#### Scenario: Downed players neither give nor receive
- **GIVEN** two players within reach, one of them downed
- **WHEN** either asks to hand the other an item
- **THEN** the host refuses both

#### Scenario: A half-used tool
- **GIVEN** a player whose knife has 7 uses left
- **WHEN** they hand it to a teammate
- **THEN** the teammate's knife has 7 uses left

#### Scenario: Solo
- **GIVEN** a 1-player run, offline, the player carrying 2 coconuts
- **WHEN** a hand-over is asked for, to the player themself or to any other peer id
- **THEN** the host refuses, the player still has 2 coconuts and no hand-over is announced

#### Scenario: A full bag and a cup of water
- **GIVEN** a receiver at 20 thirst with no free slot, and a teammate beside them with two cups of rain water
- **WHEN** the teammate hands one over
- **THEN** the receiver is at 45, the giver has one cup left, and the receiver's bag is as it was; with 1 player there is nobody to hand it to

### Requirement: Rest on every peer
Resting SHALL be host state. A peer asks to lie down or to get up for its own player only (`RestKeeper.request_rest`, `request_wake`); a completed hold on a bed is the host's interaction, and the host lies that player down in the bed or tells them why not. The host decides and tells every peer in the run who rests and how (siesta, sleep, a bed or a wait for the dark), with how many of the party sleep and how many must, whenever that changes, and tells a joiner once its island has loaded. The host tells one peer alone why its player was refused or what woke it, and a player who slept a whole day in a bed reads its waking line. A client applies only what the host sends (lists that pair up, real states), sets each body's rest state from it so its own player lies still in its prediction, and never changes the host by changing its own copy. While some but not all of the party sleep, each sleeper's screen reads "X de N durmiendo"; a player in a bed counts as asleep, and one in a siesta or a wait reads "X de N descansando". While the party sleeps and the host's world runs faster, the host SHALL still count in real seconds what waits on a person or a line: how long since a client was last heard, how long someone at the door has to come in, how long a dropped or away player has to come back, how long a speech bubble stays up, and the steps of a dead friend's crab. While a friend is out on a crossing, whoever lies down reads in place of the count that the time goes at its own pace, with the friend's name when it is one ("Papo 'tá en la mar: el tiempo va a su paso") and "Hay gente en la mar: el tiempo va a su paso" when there are more, and whoever is up is not called to lie down. Solo has no client: nothing is sent, and no count is shown for a party of one.

#### Scenario: A client lies down
- **GIVEN** a host and a client at night by a lit fire
- **WHEN** the client presses rest
- **THEN** the host has the client's player asleep, the client's own body lies still, both peers draw the mark over that body and the client reads "1 de 2 durmiendo"

#### Scenario: A threat wakes both
- **GIVEN** both players asleep and the pace at 20
- **WHEN** a raid is warned
- **THEN** both are awake on both peers, the pace is 1 and the client reads what woke it

#### Scenario: A client's own copy changes nothing
- **GIVEN** a host and a client, both awake
- **WHEN** the client marks both players asleep in its own keeper
- **THEN** the host has nobody asleep and the pace is 1

#### Scenario: A good line is not taken for a silent one
- **GIVEN** a host and a client asleep, the pace 20
- **WHEN** a quarter of a real second passes between two of the client's signs of life
- **THEN** the host does not show the client's player as silent

#### Scenario: Dropped while the others sleep
- **GIVEN** a dead player's line drops while the living sleep and the pace is 20
- **WHEN** one real second passes
- **THEN** one second of their time to come back is gone

#### Scenario: A client's own bar
- **GIVEN** a host and a client asleep by a fire
- **WHEN** the host gives the client's player energy
- **THEN** the bar over the client's closed eyes rises with it

#### Scenario: Solo sends nothing
- **GIVEN** one offline player
- **WHEN** they sleep and wake
- **THEN** the rules run on their own peer with no message and no count

#### Scenario: A client sleeps a day in the bed
- **GIVEN** a host and a client on the storm key after the hurricane, both in the family's house
- **WHEN** the client holds interact on the bed, then the host's player does too
- **THEN** both are in the bed on both peers, the client read "1 de 2 durmiendo" until the host lay down, the pace is 20, and after a whole day both get up restored, each reading the waking line

#### Scenario: A joiner sees the bed
- **GIVEN** a host asleep in the family's bed
- **WHEN** a client joins and its island loads
- **THEN** the client's copy has the host's player in the bed and draws the mark over that body

### Requirement: Ánima
A player who is dead, or who waits alive on the next shore, in a run with at least one other player alive and in play MAY ask the host to do one of three things at a spot: point, warn, or nudge. The host SHALL answer only when the asker's player is dead or waits so (never one the coast guard rowed away), the spot is within 9 tiles of a living player in play, that act's cooldown (6 s, 20 s, 30 s) has run out for that player, and 2 s have passed since that player's last answered ask; the limits are data. An answered ask is shown on every peer; an unanswered one changes nothing and costs nothing.
- Point: every peer shows a faint mark at the spot for a short time.
- Warn: only when a hostile creature or a patrol is within 6 tiles of the spot, every peer shows a cold gust at the spot blowing from that threat. With no threat there the ask is not answered.
- Nudge: the nearest loose pick-up within 1.5 tiles of the spot that weighs 1 or less, is a stack of 3 or fewer, takes no hold and is not concealed moves 12 px toward the nearest living player in play, on every peer and for any later joiner. It never moves onto water or onto ground nobody walks on, and an item already at that player's feet does not move. The moved item keeps its uses and its freshness, and a set trap goes on counting its night.
Neither SHALL change anything else: no player's meters, inventory or position, no creature, no structure, no noise. Clients never decide any of it. Solo: with exactly 1 player a dead player's run is over; every ask is refused, nothing is sent and nothing changes.

#### Scenario: A dead player points
- **GIVEN** a host and a client whose player is dead, the host's player alive
- **WHEN** the client asks to point at a spot 1 tile from the host's player
- **THEN** both peers show the mark at that spot, and the same ask 1 s later is not answered

#### Scenario: A warning is never false
- **GIVEN** a dead player and no threat within 6 tiles of the spot they look at
- **WHEN** they ask to warn
- **THEN** nothing is shown and their warning is still ready; with a raid crab 4 tiles from the spot, the gust is shown and the cooldown starts

#### Scenario: A nudge brings a coconut a little closer
- **GIVEN** a coconut lying 3 tiles east of the only living player
- **WHEN** a dead teammate asks to nudge at the coconut
- **THEN** one coconut lies 12 px nearer that player, on every peer, and nothing else changed

#### Scenario: A nudge cannot move what is heavy or put anything in the water
- **GIVEN** a piece of driftwood, or a coconut whose way toward the living player is water
- **WHEN** a dead teammate asks to nudge it
- **THEN** it stays where it is and the nudge is still ready

#### Scenario: The living cannot ask
- **GIVEN** a living client who is still on the island
- **WHEN** it asks to point
- **THEN** nothing is shown on any peer

#### Scenario: Solo, nothing changes
- **GIVEN** one offline player who has died
- **WHEN** any of the three is asked
- **THEN** it is refused, no mark is shown and nothing was sent

#### Scenario: A nudged snare still catches
- **GIVEN** a set snare that has noted a crab during the night
- **WHEN** a dead teammate nudges it
- **THEN** it is still a set trap with the same night and the same visitors

#### Scenario: A nudge does not freshen food
- **GIVEN** a rotten raw crab lying on the ground
- **WHEN** a dead teammate nudges it
- **THEN** it lies 12 px nearer and is still rotten

#### Scenario: From the next shore
- **GIVEN** a client who has crossed and waits alive on the next shore, and the host's player still on the island
- **WHEN** the client asks to point at a spot 1 tile from the host's player
- **THEN** both peers show the mark, with the same cooldown as an ánima's

#### Scenario: Rowed away
- **GIVEN** a friend whom the coast guard rowed away
- **WHEN** they ask for any of the three
- **THEN** it is not answered

### Requirement: Every peer reads a player's own voice
When the host sets a background that has a `voice_dialogue_id`, it SHALL tell every other peer that player's peer id and the dialogue id, and tell them again whenever a peer joins; the player's background itself stays between the host and its owner. A receiver SHALL accept the message only from the host, drop an id that is not a dialogue file, keep it until that player's body has spawned if it has not yet, and use it only to pick that player's spoken lines. With exactly one player, offline, nothing is sent.

#### Scenario: The client reads the host's slogans
- **GIVEN** a host playing El Recomendado and a client playing a Médico
- **WHEN** the run starts and the host's player says quick-chat slot 5
- **THEN** on the client the bubble over the host's player reads "¡Espere su turno! ¡La cola se respeta!", and the client still does not know the host's background

#### Scenario: A forged voice is dropped
- **GIVEN** a client that holds the host's player's voice
- **WHEN** that body is told a voice id that is no dialogue file
- **THEN** the voice it holds is unchanged

### Requirement: Sabor is the host's
The Sabor meter and the playing song SHALL be host state. The host SHALL tell every other peer the Músico's meter, the song and its seconds left when the song changes, when the meter has moved 2 points (at most once a second) and every 5 s while either is held; a receiver SHALL accept it only from the host, drop a value that is not a finite number or a song the data does not have, and use it for drawing only. A client SHALL never start a song itself: playing is the host-checked item use. Every peer SHALL show the Músico's call over him as a song starts; only the Músico's own peer SHALL draw his Sabor mark. With exactly one player, offline, nothing is sent and the mark and the call show the same.

#### Scenario: The client hears the song
- **GIVEN** a host Músico with Sabor 34 and a client in the run
- **WHEN** the host's player plays the maracas
- **THEN** the client's copy of his Sabor names the son, and calling `play` on that copy starts nothing

#### Scenario: Only the Músico sees his mark
- **GIVEN** a host Músico and a client Mecánico
- **WHEN** both screens draw
- **THEN** the host's screen has the three pips under the Músico and the client's screen has no Sabor mark on any player

### Requirement: Spoken lines are legible
A speech bubble SHALL show its words in the HUD's font, cream on a dark plate with a cream edge, as wide as its words up to 160 px and wrapped past that (up to 256 px where those rows have no room: art-pass "Speech bubbles keep clear of the HUD's windows"). It SHALL stay the longer of the time it was given and 1.5 s plus 0.07 s for each glyph. When an interact prompt lies where the bubble would be drawn, the bubble sits above the prompt.

#### Scenario: One player says a long line
- **GIVEN** one player offline
- **WHEN** a line of 46 glyphs is shown over them
- **THEN** it wraps to more than one row on its plate
- **AND** it stays longer than a quick-chat phrase's 2.5 s

#### Scenario: A short phrase
- **GIVEN** the phrase "¡Dale!"
- **WHEN** it is shown
- **THEN** it stays 2.5 s

### Requirement: Run flags on every peer
Each run flag the host sets or clears SHALL reach every client in the run, and a client that joins the run, or rejoins and takes back its player, SHALL get the host's whole set, before the world state that builds its island or crossing, so the ending and every flag-gated line read the same flags on every peer. A client never sets or clears a run flag itself; a message not from the host, or naming an empty or overlong flag, changes nothing. Exactly 1 player, offline, is their own host: their flags work as before and nothing is sent.

#### Scenario: A solo player's flags
- **GIVEN** one offline player who crosses in the almendrón
- **WHEN** the crossing starts
- **THEN** `almendron_a_bordo` is set in their run and no flag message was sent

#### Scenario: A client sees a flag the host set
- **GIVEN** a host and a client in the run
- **WHEN** the host sets `galleguito_a_bordo`, and later clears a flag it had set
- **THEN** the client's run has `galleguito_a_bordo` set, and the cleared flag is cleared there too

#### Scenario: A joiner gets the flags so far
- **GIVEN** a host whose run has set `rode_with_ramon` and `almendron_a_bordo`
- **WHEN** a client joins the run
- **THEN** the client's run has both flags set

#### Scenario: The same ending on both
- **GIVEN** a host and a client who land together with `almendron_a_bordo` set on the host
- **WHEN** each shows its summary
- **THEN** both cards show the almendrón line

#### Scenario: The island and the crossing are built with them
- **GIVEN** a host whose run has `almendron_hundido` set on an island that rolled the almendrón, or `caridad_lamp` set on the final crossing
- **WHEN** a client joins, or drops and rejoins
- **THEN** the client's island offers no car and draws none, or its crossing draws the beam and rides the host's current

### Requirement: Set pieces on every peer
The host SHALL decide every set piece: a client's pick is an ask the host checks (the player can act, stands within 3 tiles of the site, the piece is open, the choice's needs hold for them with the players within the piece's party radius of them who could lend a hand, alive, standing and not captive, as the party) and applies once; anything else changes nothing and is not answered. Once a choice is taken, every peer SHALL show the piece closed and drawn as that choice left it, with its line, and a client that joins or rejoins while the island stands SHALL get the piece's state once the world state that loads its island has gone to it, drawn the same, with no line. Run flags carry the taken choice to later visits. One player offline: nothing is sent.

#### Scenario: A client's pick
- **GIVEN** a host and a client at the living-room raft, the client's player at the door
- **WHEN** the client picks *Desarmarla*
- **THEN** the host lays the parts once, and both peers show the piece closed and read its line

#### Scenario: Two asks at once
- **GIVEN** a host and a client at the door
- **WHEN** both pick a choice in the same frame
- **THEN** only the first the host takes applies, and the second changes nothing

#### Scenario: A joiner sees the fallen wall
- **GIVEN** a host whose party knocked the living-room raft's wall down
- **WHEN** a client joins the run on the village
- **THEN** its house is drawn with the wall down, the piece is closed there, and it read no line

#### Scenario: Out of reach
- **GIVEN** a client's player 4 tiles from the door
- **WHEN** it asks for a choice
- **THEN** the host applies nothing and the piece stays open

### Requirement: The generator on every peer
The host SHALL decide the generator: a start, a stop, a fix, the fuel and the apagón. Every client in the run hears each change of its state (off, running, cut, with its fuel), counts the fuel down itself while it runs, and draws the light from it; a client that joins or rejoins while the island stands hears the state once the world state that loads its island has gone to it. A client's hold is an interaction the host checks as any other (the player can act, stands within reach, carries the jug when one is needed). One player offline: nothing is sent.

#### Scenario: A client starts it and both see the light
- **GIVEN** a host and a client on the resort at night, the client carrying a fuel jug at the generator
- **WHEN** the client holds interact 6 s
- **THEN** the jug leaves the client's bag on the host, and both peers show the generator running and the hotel's light

#### Scenario: A joiner after the apagón
- **GIVEN** a host whose generator was cut by the apagón
- **WHEN** a client joins the run on the resort
- **THEN** its generator is cut and no light stands on its hotel

### Requirement: A flag's line on every peer
When the host sets a run flag that has a line (content-data "Flag lines"), the host's player SHALL read it, and so SHALL every client that receives the flag as it is set (the run flag's own message; nothing more is sent). A joiner or a player back in the run who receives the run's whole set of flags SHALL read none of their lines. Solo: the one player reads it; nothing is sent.

#### Scenario: The client hears the radio
- **GIVEN** a host and a client, the client holding the VHF handset on island 5
- **WHEN** the client calls
- **THEN** both read the fisherman's answer once

#### Scenario: A joiner reads no old line
- **GIVEN** a run in which `pescador_radio` was set
- **WHEN** a client joins and receives the run's flags
- **THEN** it holds the flag and reads no line

### Requirement: The buoy's lamp and the fisherman on every peer
The buoy's lamp SHALL be the generator's fitting on every peer (coop-networking "The generator on every peer"): the host decides, every client in the run hears its state with the fuel left, and a joiner after its join state, with no line. The fisherman's beat SHALL reach every peer in the final crossing's plan, as every beat does, and each peer SHALL show his pages and the opening from the plan it holds. Solo: nothing is sent.

#### Scenario: A client lights the lamp
- **GIVEN** a host and a client on the buoy at night, the client holding a fuel jug in hand
- **WHEN** the client holds interact at the mast for 6 s
- **THEN** both see the lamp burning and its light, and the host has set `pescador_farol`

#### Scenario: The client's Strait has him
- **GIVEN** a host and a client on the final crossing of a run that met the fisherman
- **WHEN** the client receives the plan
- **THEN** the client's plan holds the fisherman's beat and no cutter beat

### Requirement: A spoken line points at its speaker
A speech bubble SHALL have a tail under its plate pointing down at its speaker, or over it pointing up while the plate hangs under them (art-pass "Speech bubbles keep clear of the HUD's windows"), SHALL rise into its place over its first 0.1 s from 3 px below, and SHALL fade out over its last 0.25 s.

#### Scenario: Solo quick chat
- **WHEN** one player offline says a quick-chat phrase
- **THEN** the plate shows over the head with its tail pointing down, and fades as it ends

### Requirement: A frozen peer is not a lost peer
A connection SHALL be dropped only after at least 15 seconds without an answer, on both the host's end and the client's.

#### Scenario: A few seconds' freeze
- **WHEN** the host's game freezes for 7 seconds and then runs again
- **THEN** the client is still in the run and nobody sees the host-lost screen

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** there is no connection and nothing changes

### Requirement: A crash in a full party
A player whose game crashed SHALL be able to take their player back while the host still holds their old connection, also when the party has four players.

#### Scenario: Back before the host noticed, four players
- **GIVEN** four players, and Cuca's game crashed while the host still holds her old connection
- **WHEN** Cuca starts the game again and joins
- **THEN** the host closes the old connection, Cuca takes back the same player with everything it carried, and the party is still four

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** there is no connection to lose and nothing changes

### Requirement: Island messages reach players in the run
The host SHALL send a node's own messages for the island (a raft, its locker and stove, a synced build site) only to clients that have a player in the run. A client still joining gets that node's state once it has built the host's island and asks for it. Exactly 1 player, offline, sends nothing.

#### Scenario: A joiner without the raft yet
- **GIVEN** a host whose beached raft has a locker and a stove, and a client connecting that has no raft yet
- **WHEN** the host's locker and stove send their state as the client connects
- **THEN** nothing reaches the client for the raft, no error is logged there, and the client joins the run

#### Scenario: A raft launched with its locker
- **GIVEN** a host and a client, and a built raft with el cajón holding 2 cocos
- **WHEN** the raft launches and the client frees its raft as it hears the departure
- **THEN** no message for that raft reaches the client afterwards and no error is logged there

### Requirement: The drone on every peer
The drone's keeper SHALL stand on every peer of the run, at the same path in the session, from the same roll. The host SHALL start the pass and send every client in the run the point it comes for, its heading and its turn; each peer flies the same path from that, draws the drone and hears it. A client's wave is its own body's interaction, held on the host, and the host decides it with the drone where the host has it; the host then tells every client that the wave was seen, and every peer's drone stops blinking and keeps its two lamps lit. The flag reaches every peer as a run flag, with its line. A player who joins or comes back during a pass SHALL receive it with the seconds already flown and whether a wave was seen, after the world state that loads its island, and read no line. Solo: nothing is sent.

#### Scenario: A client waves
- **GIVEN** a host and a client on a far island during the drone's pass, the client standing in the open under it
- **WHEN** the client holds interact 1.5 s
- **THEN** the host sets `pescador_dron`, both drones keep two lamps lit, and both players read the flag's line

#### Scenario: A joiner during a pass
- **GIVEN** a pass 10 s along on the host's island
- **WHEN** a client joins
- **THEN** its drone flies on from 10 s along the same path, and it reads no line

### Requirement: The radio contest on every peer
The contest's keeper SHALL stand on every peer of the run, at the same path in the session, from the same roll. The host SHALL start the show and send every client in the run that it is on the air with the seconds it has left; each peer counts them down, draws the radio's glow and notes and plays its music. A client's call is its own body's interaction, held on the host, and the host decides it with the client's inventory as the host holds it; the host then tells every client that the show was won, and every peer's radio goes quiet. The flag reaches every peer as a run flag, with its line, and the Ánimo through each player's meters as the host keeps them. When the show runs out with no call, the host tells every client so, and each player on the island reads the closing line. A player who joins or comes back during the show SHALL receive the seconds it has left after the world state that loads its island, and read no line; one who joins after it is over hears nothing of it. Solo: nothing is sent.

#### Scenario: A client calls
- **GIVEN** a host and a client on the rocky key while the show is on the air, the client carrying the VHF at the radio
- **WHEN** the client holds interact 3 s
- **THEN** the host sets `pescador_concurso` and takes the VHF from the client's inventory, the client's Ánimo is 15 higher, both radios go quiet, and both players read the flag's line

#### Scenario: A joiner during the show
- **GIVEN** a show 40 s on the air on the host's island
- **WHEN** a client joins
- **THEN** its radio is on the air with 110 s left, and it reads no line

### Requirement: El Loco's radio on every peer
El Loco's radio SHALL stand on every peer of the run at the same path in the session (`Radio_<poi id>`), and the cave's battery at the same index of every peer's heavy finds. A client's tune is its own body's interaction, held on the host, and the host decides it with the battery where the host has it. The host SHALL send a broadcast only to the clients whose players are listeners (on the island, within 8 tiles of the radio), and each of them shows it on its own note label and plays the tuning sound; the Ánimo reaches each listener through the meters the host keeps. A refusal line goes only to the tuner's peer, and El Loco's quip only to the listeners' peers. Each peer draws the radio's dial light from its own copy of the battery's place. A player who joins or comes back during a stay SHALL be sent nothing of the radio: they hear the next broadcast if they are a listener then. Solo: nothing is sent.

#### Scenario: A client tunes
- **GIVEN** a host and a client on the rocky key with the battery at the radio, the client at the radio and the host's player 12 tiles away
- **WHEN** the client holds interact 3 s
- **THEN** the client reads the broadcast and its Ánimo rises by 10, and the host's player reads nothing and gains nothing

#### Scenario: A refusal is the tuner's
- **GIVEN** the same peers, both at the radio, with the battery where it lies
- **WHEN** the client holds interact 3 s
- **THEN** only the client reads that the radio has no power

#### Scenario: Solo sends nothing
- **GIVEN** one offline player who brings the battery and tunes in a broadcast
- **WHEN** the radio plays
- **THEN** no message was sent

### Requirement: The floating cooler on every peer
The floating cooler's keeper SHALL stand on every peer of the run, at the same path in the session, from the same roll, and every peer SHALL find the same cell for it from the built island with nothing sent. Its two reef sharks are the host's creatures and reach the clients as every island creature does. A client's grab is its own body's interaction, held on the host; the host decides it with the client's body and inventory as the host has them, hands the closed cooler to the client's inventory (which reaches the client as its inventory does), sets the run flag and tells every client that the cooler was taken, and every peer stops drawing it and offering it. A refusal is read by the player who held. The first-sight line is each peer's own player's, with nothing sent. A player who joins or comes back to the island SHALL receive whether the cooler still floats after the world state that loads its island, and read no line for it until they come within sight. Solo: nothing is sent.

#### Scenario: A client grabs it
- **GIVEN** a host on land and a client swimming beside the floating cooler, the client with free strip slots
- **WHEN** the client holds interact 1 s on it
- **THEN** the client's strip holds the closed cooler with its contents, the run flag is set on the host, and the cooler no longer floats on either peer

#### Scenario: The same cell on both
- **GIVEN** a host and a client on an island where the cooler's roll holds
- **WHEN** both have furnished the island
- **THEN** both draw it on the same cell

#### Scenario: A joiner after the grab
- **GIVEN** a host who took the cooler on their island
- **WHEN** a client joins
- **THEN** no cooler floats on the client's island and nothing offers its grab

### Requirement: Someone else's fire on every peer
The signal fire's keeper SHALL stand on every peer of the run, at the same path in the session, from the same roll. The host SHALL light the fire and send every client in the run the point where it stands; the fire itself is a structure the session spawns on every peer, lit, and its burning reaches each peer as any fire's does. The host SHALL tell every client when the guard starts and stops being busy with it, and when it went out before any boat docked for it. Each peer reads the launch rule ("The guard busy at someone else's fire") from that point and that state, so a client's launch prompt and the host's launch check give the same answer. A client puts the fire out with its own body's hold, decided on the host as for any fire. Each player on the island reads each line on their own screen, the compass point from their own place. A player who joins or comes back during the stay SHALL receive the point, whether the guard is busy and whether it went out unseen, after the world state that loads its island, and read no line. Solo: nothing is sent.

#### Scenario: A client in the window
- **GIVEN** a host and a client on the coast cay by day, the signal fire lit and a boat docked for it with its squad ashore
- **WHEN** the client's launch prompt is read beside the raft, more than 12 tiles from the fire, and the client asks to launch
- **THEN** the prompt shows no warning, and the host starts the client's launch

#### Scenario: A client puts it out
- **GIVEN** a host and a client on an island where the fire was lit and no boat has docked for it
- **WHEN** the client holds the fire's put-out
- **THEN** the fire is out on both peers and both players read that it went out before it was seen

#### Scenario: A joiner while the guard is busy
- **GIVEN** a squad out for the fire on the host's island
- **WHEN** a client joins
- **THEN** its keeper has the fire's point and the guard busy, its launch prompt agrees with the host, and it reads no line

### Requirement: The guard's dinghy on every peer
The patrol dinghy's keeper SHALL stand on every peer at the same path from the same roll (the run seed, the island's number and its family), with nothing sent. The host alone decides when the dinghy is left alone, when it is no longer offered and when it is stolen. The route's grant reaches each client with its carrier's cell, and a joiner before it hears who left by which route (escape-routes "A route granted by an effect"); the carrier's going reaches each client and each joiner as a tended carrier's does; the dinghy left alone reaches each client in the run by the keeper's own message, with where it lies, and each reads its own line; a joiner, or a player back after its join state, gets the keeper's state with no line. Every peer reads whether a soldier stands within the guard radius of the carrier from the soldiers' synced places, so the prompt and the host's check agree. A client's theft is its own hold on the carrier, sent as any interaction and decided on the host. The boat's `dinghy_stolen` is synced with its other squad fields, so every peer, a joiner too, stops drawing that dinghy. Anything about the keeper not from the host is ignored. Solo: nothing is sent.

#### Scenario: A client takes it
- **GIVEN** a host and a client on an island where the dinghy was left alone, the client's player beside its carrier and no soldier within 4 tiles
- **WHEN** the client's player holds on it
- **THEN** the host starts the route for the client's player, the client is in the crossing, and on both peers the carrier is gone and the boat's dinghy is no longer drawn

#### Scenario: Both read where it lies
- **GIVEN** a host and a client on the island, the client's player east of the dinghy and the host's player north of it
- **WHEN** the dinghy is left alone
- **THEN** the client's player reads that it lies to the west and the host's player that it lies to the south

#### Scenario: A joiner while it waits
- **GIVEN** a host whose dinghy was left alone and not yet taken
- **WHEN** a player joins
- **THEN** the joiner offers the route with its carrier at the same cell, reads no line, and can take it

#### Scenario: A soldier on the client's screen
- **GIVEN** a host and a client, the dinghy offered, a soldier walking to within 3 tiles of its carrier
- **WHEN** both peers read the carrier
- **THEN** neither offers its prompt until the soldier is more than 4 tiles off

### Requirement: The dominoes table on every peer
The table SHALL be host state carried by the rest's own messages (coop-networking "Rest on every peer"): a player's `DOMINO` state reaches every peer in the run with the other rest states, and a joiner or a player back in the run receives them once its island has loaded. A client's dealt use is a use request like any other: the host checks it and seats the table. Each peer draws a mark over every seated body; a seated player's own screen reads «Jugando dominó…», with «X de N jugando o durmiendo» in co-op (a party of more than one), and «Cualquier tecla o botón pa' levantarte (se acaba la partida)», over the island, which is not darkened, and the table's short lines (why they sat, why the game ended) show with them. A press on a seated client asks the host to get it up, and the host ends the game for the whole table. The lines of the table reach only the player each is for; the crabs' line reaches every player on the island. A client applies only what the host sends. Solo has no client: nothing is sent.

#### Scenario: A client deals
- **GIVEN** a host and a client by a lit fire at night, 2 tiles apart, both standing still, the client holding the dominoes
- **WHEN** the client uses *Jugar*
- **THEN** both are at the table on both peers, both peers draw the mark over both bodies, the client's screen reads «Jugando dominó…» and the pace is 6

#### Scenario: A client gets up
- **GIVEN** a host and a client at the table
- **WHEN** the client presses a key
- **THEN** both are on their feet on both peers and both read «Alguien se paró de la mesa. Se acabó la partida.»

#### Scenario: A joiner sees the table
- **GIVEN** a host and a client at the table at night
- **WHEN** a second client joins and its island loads
- **THEN** the joiner has both at the table, draws the mark over both bodies, is on its own feet and its hint row reads «2 de 3 descansan» and how to join them or what is missing (ui-shell "Friends who rest say so")

#### Scenario: The feast on every screen
- **GIVEN** a host and a client at the table the whole night, a raw fish lying by the fire
- **WHEN** dawn begins
- **THEN** the fish is gone on both peers and both read the crabs' line

### Requirement: The funeral on every peer
A companion's grave SHALL be an entity the host spawns through the session's entity spawner, so every peer has it at the same path and a joiner gets it, with the work dug, the gulls and whether it is closed, with its first sync; the host frees it with the island when the party travels. Only the host digs: a client's hold is the host's to complete, and its spadeful, energy and the tool's use are the host's. The cross on a closed grave is the luto's (`AnimoPlaces.raise_cross`), which a joiner receives with the island's other crosses. The burial, gulls and departure lines reach every player on the island, each with the companion's name in that peer's own locale; the first sight of a washed-up body is each peer's own, with no message. Solo has no client: nothing is sent.

#### Scenario: A client digs
- **GIVEN** a host and a client at Marisol's open grave, the client holding interact
- **WHEN** the client's hold completes
- **THEN** the grave holds one spadeful more on both peers and the client's energy is 1.5 lower on both

#### Scenario: Both read the burial
- **GIVEN** a host and a client, the grave one spadeful from closed
- **WHEN** the host digs it
- **THEN** both peers have it closed with a cross on it and both read «Marisol ya descansa bajo la arena.»

#### Scenario: A joiner finds the gulls
- **GIVEN** a host whose open grave has the gulls over it and 4 spadefuls dug
- **WHEN** a client joins and its island loads
- **THEN** the client has the grave with the figure, 4 spadefuls and the gulls

### Requirement: The patrol that stops on every peer
The anchored boat's keeper SHALL stand at the same path in every peer's session on an island where the piece stands. When the boat anchors, the host SHALL send every client in the run the anchor point, the stern point, the crew's circles (radius, start angle and direction each) and the island-clock second the swim began; each peer SHALL place the swimmers from that and the shared island clock, with nothing more sent while they swim, and SHALL draw them only while the boat's synced state is `ANCHORED`. A joiner SHALL receive the anchor while the boat still holds it, and whether it was robbed, with its join state and no line. Only the host sees, takes and decides: a client's hold at the stern is completed on the host, which gives the items into that player's bag (synced as every bag) and tells every peer the stern is robbed; a refusal is told to the holder only. The lines reach every player on the island. Solo has no client: nothing is sent.

#### Scenario: Both see the crew
- **GIVEN** a host and a client on an island where the boat anchors
- **WHEN** it anchors
- **THEN** both peers place each swimmer at the same point at the same clock second and both read the anchor line

#### Scenario: A client robs it
- **GIVEN** a host and a client, the client's player at the surface by the stern, unseen
- **WHEN** the client's hold completes
- **THEN** the flare and the life vest are in the client's bag on both peers and neither peer offers the stern again

#### Scenario: A joiner finds it anchored
- **GIVEN** a host whose boat is anchored and was robbed
- **WHEN** a client joins and its island loads
- **THEN** the client draws the crew in the water and offers no theft

### Requirement: The bale on every peer
The bale's beat SHALL travel to every peer in the crossing's plan, so every rider and a joiner see it float; a client's grab hold on it SHALL be completed on the host, which alone takes it, sets the run flag and names the taker in the crossing's play state, from which every peer shows the taken line and hides the piece. A joiner during the crossing gets the plan and the taken map, and no line for a take that came before it joined. The bale's owners show, call and leave on every peer through the smugglers' messages, and their arrival notice SHALL be sent by the host to every peer when their boat comes ashore; a joiner after it gets them ashore with no notice. Solo: nothing is sent.

#### Scenario: A client takes the bale
- **GIVEN** a host and a client aboard one raft with the bale passing within the client's reach
- **WHEN** the client holds interact on it
- **THEN** the host puts the bale in the client's bag and sets the run flag, and both peers show the taken line and no longer draw the piece

#### Scenario: Their arrival on every peer
- **GIVEN** a host and a client on an island where the bale's owners stand, at dusk
- **WHEN** night falls and their boat comes ashore
- **THEN** both peers show the arrival notice once

### Requirement: A sign's reading on every peer
A sign whose POI names read effects SHALL tell the host when a peer's sign note opens at it, by an RPC on the sign node, which stands at the same path on every peer; the host checks the sender's own player on its own copy (never a position or a meter the client reports) and lands the effects there. The Ánimo reaches the reader's screen through the meters' sync and the flag through the run record's mirror; nothing else is sent. A teammate's reading stays on the reader's screen. A joiner reads the board like anyone.

#### Scenario: A client reads the board
- **GIVEN** a host and a client with the piling's board standing at the same path on both, the client within reach of it
- **WHEN** the client presses E at it
- **THEN** the host's copy of the client gains 5 Ánimo and the client's own meter shows it, the host's run record has `pilote_leido` and the client's mirror has it too, and the host's HUD shows no note

#### Scenario: A client far from the board claims a read
- **GIVEN** a host and a client whose player stands at the board on its own screen and 3 tiles from it on the host's
- **WHEN** the client's note opens at the board
- **THEN** nothing lands, and the host's own player reading it after gains 5 Ánimo on the host at once while the client's player gains nothing from it

### Requirement: A dropped player's time is real time
A player whose connection drops while resting, in a bed or at the dominoes SHALL get up at once on the host, so the faster night stops and their countdown runs in ordinary seconds. A dropped player SHALL NOT be given a seat at the dominoes. Solo is unchanged: the lone player is never dropped.

#### Scenario: Dropped in the night
- **GIVEN** a host and a client both asleep, the night running fast
- **WHEN** the client's connection drops
- **THEN** the client's player is awake, the host's sleeps on at the ordinary pace, and the client has its 90 s to come back

#### Scenario: Solo sleeps on
- **GIVEN** one offline player asleep
- **WHEN** the night passes
- **THEN** it runs at the faster pace as before

### Requirement: A companion's rider who rejoins is the same rider
When a player rejoins under a new peer id, every peer SHALL hold them as the rider of each companion they sail with, so the companion is drawn beside them, lands with them and counts as arrived at the end.

#### Scenario: Rejoined at sea
- **GIVEN** a client alone at sea with Papo
- **WHEN** they drop, rejoin and land
- **THEN** Papo lands beside them, alive

### Requirement: Joining a run that is over
Once the host's summary shows, a player who joins and has no body to take back SHALL wait in the lobby, without a body in the run that ended, and SHALL be in the rematch the host starts. Those waiting hold a place in the party. A dropped player still takes their body back and sees the summary. Solo has nobody to join it.

#### Scenario: A friend arrives at the summary
- **GIVEN** a host and a client on their summaries
- **WHEN** a third player joins
- **THEN** they see the lobby, have no body, and are in the run when the host picks "Otra vez" and "Empezar viaje"

### Requirement: Back to a run that ended without a landing
A player who takes their body back after the run ended as devuelto, or by a release from the last island, SHALL be told how it ended before the crossing's results reach them, so their summary, keepsakes and profile never count a landing.

#### Scenario: Back after the cutter
- **GIVEN** a client who dropped on the final crossing before the cutter took the whole party
- **WHEN** they rejoin within 90 s
- **THEN** their summary says devuelto, as the host's does, and nothing counts as a win

### Requirement: A sign's exchange on every peer
The host SHALL decide when a sign's exchange starts and with whom, from its own copies of the players, and tell every peer once: the POI, the NPC and the reader's peer. Each peer SHALL show the lines in turn over its own copies of the two, in its own language, and SHALL hold them while its own HUD shows a screen, a note or a panel. A peer drops the lines left when either speaker's body is gone or its own player is off the island. A message that is not from the host, or that names a POI or NPC the content does not pair, SHALL be ignored. With exactly 1 player, offline, the same path runs with nothing sent.

#### Scenario: A client reads the board
- **GIVEN** a host and a client on an island with the board and Ramón, the client having read it
- **WHEN** the client's player comes within 8 tiles of Ramón on the host
- **THEN** both peers show Ramón's two lines over him and the player's line over the client's player, once

#### Scenario: The reader's note is still open
- **GIVEN** a client whose sign note is open as the host starts the exchange
- **WHEN** time passes
- **THEN** that client shows no line until the note closes, while the host's screen goes on

### Requirement: The other balseros on every peer
The host SHALL decide where the camp stands, who is in it, the mates' trips, the pile and the robbery, and tell every peer; a client's hold on the pile is completed on the host. A joiner SHALL get the camp as it stands (its mates at their spots, the one out gathering where the host has it with what is left of its walk, its goods, robbed or not) with no line read. With one offline player nothing is sent.

#### Scenario: A client robs the camp
- **GIVEN** a host and a client on an island with the camp
- **WHEN** the client completes the hold on the pile
- **THEN** the client's bag holds the goods, both players lose 20 Ánimo and the pile is gone on both screens

#### Scenario: Solo sends nothing
- **GIVEN** one offline player on an island with the camp
- **WHEN** a mate walks and the pile is robbed
- **THEN** it all happens locally with no other peer

### Requirement: A wait at a set piece on every peer
The host SHALL decide every wait. It SHALL send each peer the choice and the time it is due, and a joiner the same with no line; each peer counts it down from its own copy of the run's clock. One offline player sends nothing.

#### Scenario: A joiner during the wait
- **GIVEN** a client waiting for their turn
- **WHEN** another player joins and the time comes with the client at the well
- **THEN** the joiner had the same due time, and the queue goes on all three screens

#### Scenario: Solo offline
- **GIVEN** one offline player
- **WHEN** they ask who is last
- **THEN** the wait starts and pays with no message sent

### Requirement: Staying is everyone's word
The host SHALL decide a stay. A player's hold on the chair gives their word, and the run ends only once every living player of the run has given it and still keeps it, so no player is ever kept there by the others. The host SHALL take a word back from a player who walks more than 5 tiles away, goes down, is caught, leaves, drops or dies. A downed or dropped living player holds the stay until they are up again or gone. Every peer SHALL hear each word given or taken back (who wants to stay, and how many have still to sit; the one player whose word is the last missing reads that it is theirs; who is not staying after all, that player included, in words that hold whatever took the word back, unless it was their death), and the end, from the host alone. A player who was away when the others stayed SHALL get the same ending when they come back. Solo: the one player's word is everyone's, and nothing is sent.

#### Scenario: One word of two
- **GIVEN** a host and a client on the storm key with the chair open
- **WHEN** the client's player sits
- **THEN** the run goes on, the client reads that one has still to sit, and the host reads who wants to stay and that only their own word is missing

#### Scenario: Walking away
- **GIVEN** the client's player has given their word
- **WHEN** they walk more than 5 tiles from the chair before the host's player sits
- **THEN** the word is taken back on both peers, the client reads "Ya no te quedas a vivir aquí. El viaje sigue." and the host "Papo ya no se queda a vivir aquí. El viaje sigue.", and the host's player sitting ends nothing

#### Scenario: Both sit
- **GIVEN** both players by the chair
- **WHEN** both have held it to the end
- **THEN** the run ends on both peers with *Los que se quedan*

#### Scenario: Dead and away
- **GIVEN** the client's player is dead and their game has lost the connection
- **WHEN** the host's player sits, and the client connects again
- **THEN** the run ends on the client too, with *Los que se quedan*

### Requirement: The promise's candle on every peer
When the host accepts a promise, the candle at that island's promise point SHALL be lit on every peer in the run, and on a player who joins or returns while the party is on that island. Offline it is lit for the 1 player with no message.

#### Scenario: Someone promises
- **WHEN** the host's player makes the promise with a client on the island
- **THEN** the candle burns on both screens

#### Scenario: A joiner
- **WHEN** a player joins after the promise was made on this island
- **THEN** the candle burns on their screen

### Requirement: A held player on their own screen
The host SHALL send each player's held state to every peer. While it holds, a client SHALL predict no step of its own player, so the body stays where the host's creature has it, and its interact presses SHALL still reach the host's escape roll. Solo, the one peer is the host and the rule changes nothing.

#### Scenario: A client dragged by a crocodile
- **GIVEN** a host and a client, a crocodile holding the client's player
- **WHEN** the client holds a direction key
- **THEN** its own screen shows its player where the host drags them, and its mash frees them on the host and then on its screen

### Requirement: The patrol plane on every peer
The plane's keeper SHALL stand on every peer at the same path from the same roll. The host SHALL decide when it comes, whom it flies over, what it sees and where the box lies, and SHALL send each pass, the sighting and its going to every client in the run; a joiner during a pass SHALL get it as far along as it is and read no line. Solo: nothing is sent.

#### Scenario: A client in the open
- **GIVEN** a host under a roof and a client standing in the open
- **WHEN** the plane passes over the client
- **THEN** both read that it has seen them, both see the drop, and the same pick-ups lie on both

#### Scenario: A joiner during a pass
- **GIVEN** a pass 5 s along
- **WHEN** a player joins
- **THEN** their plane flies on from there on the same line, and they read nothing

### Requirement: A press is not lost with its intent
When a client's interact button goes down in intents the host never applies, the host SHALL make that press with the next intent of that client it applies. A press still under way SHALL end first. Several such presses SHALL count as one, and a button held all through SHALL not count as a new press.

#### Scenario: A tap while the host stood still
- **GIVEN** a client's player beside a rope, and a host that stands still for 2 s
- **WHEN** the client taps interact in the part of those seconds the rate limits refuse
- **THEN** the player takes the rope once the host goes on

#### Scenario: Let go and pressed again
- **GIVEN** a client holding the button when the host stops
- **WHEN** it lets go and presses again meanwhile, beside a rope
- **THEN** the host sees a new press and the player takes the rope

#### Scenario: Held all through
- **GIVEN** a client holding the button from before the host stopped until after
- **WHEN** a rope lands at its feet meanwhile
- **THEN** the rope stays on the ground

#### Scenario: One offline player
- **GIVEN** one offline player beside two ropes
- **WHEN** they tap interact once
- **THEN** they take one

### Requirement: A solo run waits for its player
When the game's window loses the focus, or a gamepad is unplugged, a solo run that is going SHALL open its menu, which stops the simulation, and SHALL go on only when the player closes the menu. A co-op run, or a host alone, SHALL never stop or open a menu for this. A solo run that finishes loading after its player has left the game's window for another, and has not come back, SHALL begin with its menu open and stopped, as one the player leaves does, and its map, its day and its miles SHALL be its own from then on. A game that has not had the focus since it opened SHALL begin its runs going.

#### Scenario: Another window in front
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player switches to another window and comes back
- **THEN** the menu shows "Pausa", nothing moved meanwhile, and "Seguir" goes on

#### Scenario: Co-op
- **GIVEN** a host with a client in a run
- **WHEN** the client's window loses the focus
- **THEN** no menu opens on either side and the run goes on

#### Scenario: Away while the run loads
- **GIVEN** a solo player who asks to go on with a run and goes to another window while it loads
- **WHEN** the run is there
- **THEN** its menu is open, its clock stands still, its map has the island they stand on, the HUD behind reads its own day and miles, and it goes on when they press "Seguir"

### Requirement: Broken plates on every peer
The host alone SHALL decide that a plate gives. It SHALL send each broken cell, and who fell, to every client with a player in the run; each client changes the same cell of its ground, so its own prediction swims the hole, and tells its own player when it was they who fell. A joiner or a returning player SHALL get every broken cell after the island loads. A message from anyone but the host changes nothing.

#### Scenario: A client's fall
- **GIVEN** a host and a client on the shipwreck reef
- **WHEN** the client's player walks upright down the passage
- **THEN** the host breaks one plate and harms that player once, and on both peers the same cell is shallows

#### Scenario: A joiner's ship
- **GIVEN** a host whose player broke two plates
- **WHEN** another player joins on the island
- **THEN** the joiner's copy of the ground has the same two holes

### Requirement: A teammate's work is shown
The host SHALL send each player's timed hold to every peer with that player's state: the work's prompt id, where the worked thing stands, the seconds held and the seconds the hold takes, or nothing when no timed hold is under way (none started, released, done, or on a thing gone or disabled). While a player holds nothing and crafts at a bench, the same state SHALL carry the craft: the bench's prompt id, where the bench stands, the seconds worked, the seconds it takes and, as a fifth value, the id of the recipe. While they work a build's site or a raft job, it SHALL carry that they do and where, and nothing else: the site sends its own progress. It SHALL be sent at the player's spawn, so a joiner has it. A client SHALL keep the newest such state and run its seconds on by its own clock until the next one, and SHALL show nothing for a state that is malformed, not finite, longer than 120 s, held past its length, or whose fifth value is not a short id. A craft or a build SHALL show no ring over anybody (inventory-hud "A teammate's hold ring"): the thing filling on the bench says it (art-pass "What is made shows on the bench"), and the site its own progress. A client SHALL NOT use, finish or cancel anything because of it; the host still runs every hold. With exactly one player, offline, the hold runs as before and nothing is sent.

#### Scenario: A client sees the host's take-down
- **GIVEN** a host and a client, and the host's player holding interact on a rain catcher's take-down point
- **WHEN** the client has the host's next player state
- **THEN** on the client that player is shown working, the catcher's prompt id and place are known, and how far along it is rises with the hold

#### Scenario: Letting go
- **GIVEN** a client showing the host's player half way through a take-down
- **WHEN** the host's player lets go before it is done
- **THEN** after the next player state the client shows that player working on nothing, and the catcher still stands

#### Scenario: A bad state
- **GIVEN** a client
- **WHEN** a player state names a hold of 500 s, or a hold held past its length, or a position that is not finite
- **THEN** the client shows that player working on nothing

#### Scenario: A client sees what the host makes
- **GIVEN** a host and a client, and the host's player making a snare at a bench
- **WHEN** the client has the host's next player state
- **THEN** on the client that player is shown working at the bench, the recipe is known to be the snare's, how far along it is rises, and nothing is shown once the host's player stops or is done

#### Scenario: A client sees who works a build
- **GIVEN** a host and a client, and a fire's site on the sand
- **WHEN** the host's player works it, and then the client's own player, whose work only the host runs
- **THEN** on the client each is drawn with both hands at work, turned to the site, with no ring, until they stop

#### Scenario: A bad recipe
- **GIVEN** a client
- **WHEN** a player state names a craft whose fifth value is a number, or an id longer than 32 letters, or has a sixth value
- **THEN** the client shows that player working on nothing

#### Scenario: Solo at the bench
- **GIVEN** exactly 1 player, offline, making a snare at a bench
- **WHEN** the work goes on
- **THEN** the same is read from their own work, and nothing is sent

### Requirement: The trail on every peer
The machete's trail SHALL be kept on every peer by a keeper at the same path in the session, furnished with the island where its ground has mangrove. The host decides every cut and sends each physics frame's new cells to every client with a player in the run in one reliable message. A player who joins or comes back during a stay SHALL be sent the whole trail after the join state. Each peer reads its own copy for its players' steps, so a client predicts its own walk on the trail and, with a cutting tool in hand, on uncut roots. Solo: nothing is sent.

#### Scenario: A client hears the host's trail
- **GIVEN** a host and a client on the mangrove key
- **WHEN** the host's player cuts three cells with the machete in hand
- **THEN** the client's copy has the three cells cut, and the client's player wades them at the trail's share while the roots beside stay at half

#### Scenario: A joiner finds the whole trail
- **GIVEN** a trail cut on the host
- **WHEN** a third player joins the run on the key
- **THEN** their copy holds every cell of the host's trail

### Requirement: The freighter's nails on every peer
The freighter's plates SHALL stand on every peer at the same path in the session (`Pry_<poi id>`). A client's pull is its own body's interaction, held on the host with the tool in that body's hand; the host gives the nails into the client's bag there, which reaches the client as its inventory does, and sends every client with a player the count left. A player who joins or comes back during a stay SHALL be sent the count left after the join state. Solo: nothing is sent.

#### Scenario: A client pries
- **GIVEN** a host and a client on the shipwreck reef, the client's player with pliers in hand
- **WHEN** the client's pull completes on the host
- **THEN** the client's bag holds two nails and the client's copy of the plates has six left

#### Scenario: A joiner finds what is left
- **GIVEN** plates with six nails left on the host
- **WHEN** a third player joins the run on the reef
- **THEN** their copy has six left

### Requirement: What a player did before a drop is still theirs
When a player rejoins under a new peer id, the host SHALL hold as theirs what it had written down for them: the seconds slept this night and in a bed this stay, the found texts read this run, the first hearing of a radio, the time an inspector leaves them alone, the rocks and debris that have already cut them in this crossing, and, on every peer, their place in the crossings that ended before the party moves on. Nothing paid once SHALL be paid again for having dropped, and nothing earned SHALL be lost. A game of dominoes ends with the drop. Solo is unchanged: the lone player never drops.

#### Scenario: Slept before the drop
- **GIVEN** Papo has slept a full night's seconds by a fire, before dawn
- **WHEN** his connection drops, he rejoins, and dawn comes
- **THEN** he keeps the energy he slept back, and if he is asleep he reads that he slept the night through

#### Scenario: Read before the drop
- **GIVEN** Papo has read the diary and gained its Ánimo
- **WHEN** his connection drops, he rejoins and reads it again
- **THEN** its page opens and he gains no Ánimo

#### Scenario: Ashore before the others
- **GIVEN** Papo's crossing has ended and he waits for a rider still at sea
- **WHEN** his connection drops and he rejoins
- **THEN** every peer reads his crossing's result under his new peer id

#### Scenario: Solo
- **GIVEN** one offline player who sleeps in two stretches of one night and reads the diary twice
- **WHEN** dawn comes
- **THEN** both stretches count toward the night and the diary paid once

### Requirement: A silent host is said
When a client has heard nothing from the host about its own player for 2 seconds, its player SHALL stand still, sending no intents, and its notice row SHALL say that the signal with the host is cut, not whose fault it is, for as long as that lasts. When the host is heard again the player SHALL move again and the row SHALL say once that the signal is back. The host shows nothing, and solo has no host to wait for.

#### Scenario: The line stops and comes back
- **GIVEN** Papo walking on his client in a run Yuni hosts
- **WHEN** nothing arrives from Yuni's game for more than 2 seconds, and then it does
- **THEN** Papo's player stands and his row says the signal is gone, and then he walks again and the row says it is back, while Yuni's row says nothing

#### Scenario: A short gap
- **WHEN** nothing arrives for 1 second
- **THEN** Papo's player walks on and the row says nothing

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they play
- **THEN** their player never waits and the line never shows

### Requirement: A silent teammate is said
When the host has heard nothing from a client for 2 seconds and has not given it up as disconnected, every peer SHALL hold that player as silent, and every other player's notice row SHALL say once that their signal is gone, and once that it is back when they are heard again. One given up as disconnected gets no line then, whether they were silent first or not: their row says so. When they take their body back the others SHALL read that their signal is back, and when the wait for them ends without them, that it is over ("Se acabó la espera: Papo no volvió."), unless they died meanwhile, which is told as a death. One whose phone took them out of the game has lines of their own. Solo has no client, so nobody is ever silent.

#### Scenario: A friend's line stops and comes back
- **GIVEN** Yuni hosting, Dayana and Papo in a run
- **WHEN** nothing arrives from Papo's game for more than 2 seconds, and then it does
- **THEN** Yuni and Dayana read "Se fue la señal de Papo." within a few seconds, and then "Volvió la señal de Papo."

#### Scenario: Given up
- **GIVEN** Papo held as silent
- **WHEN** his connection is given up
- **THEN** he is held as disconnected, not silent, and no row says that he is back

#### Scenario: Back before the drop was noticed
- **GIVEN** Papo's game crashed and he is held as silent
- **WHEN** he joins again before his old connection is given up
- **THEN** the others read once that his signal is back

#### Scenario: Back after the drop
- **GIVEN** Papo given up as disconnected, his body waiting
- **WHEN** he joins again before his time runs out
- **THEN** the others read once "Volvió la señal de Papo.", and nobody reads that a newcomer came

#### Scenario: The wait ends
- **GIVEN** Yuni hosting, Dayana, and Papo given up as disconnected
- **WHEN** his time runs out
- **THEN** Yuni and Dayana read "Se acabó la espera: Papo no volvió.", and neither read of a wait before

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they play
- **THEN** they are never silent and the line never shows

### Requirement: A client's sign of life
Every client in a run SHALL give the host a sign of life several times a second whatever its player is doing, except while it waits for a silent host. Solo sends none.

#### Scenario: Downed, not silent
- **WHEN** Papo lies downed for longer than 2 seconds with his connection working
- **THEN** nobody holds him as silent

### Requirement: One run length for everybody

The host SHALL send the seconds the run has lasted with the world state a joiner gets and with every sky resync, and a client SHALL count its run from there, so every summary shows the run's length and not the time that player was in it. With one player the length is their own clock's.

#### Scenario: A late joiner's summary

- **GIVEN** a run 100 s old on the host
- **WHEN** a player joins and the run ends
- **THEN** both summaries show the same length, within a second

### Requirement: Speech over names

No name tag SHALL be seen over what somebody else says: while a speech bubble covers any of a teammate's name, or of the health strip under it, that one SHALL not be drawn, and it SHALL come back as soon as the bubble goes or moves off it. The speaker's own name stands under their own bubble. A solo player has no name tags on screen.

#### Scenario: Two shoulder to shoulder on a raft

- **GIVEN** a player who speaks beside a hurt teammate whose name tag shows
- **WHEN** the bubble and the tag overlap on screen
- **THEN** every word of the bubble is read, and the name is back when the bubble goes

#### Scenario: One player offline

- **GIVEN** a run with exactly 1 player
- **WHEN** they speak
- **THEN** no name tag shows, and the bubble is drawn as it always was

### Requirement: Pointing for the party
A living player ashore, downed or not, SHALL be able to point at a spot. The host SHALL pass it to every peer only when that player is alive and on the island, the spot is within 24 tiles of them, and the quick chat's rate limit allows it. Only the spot is sent. Pointing changes nothing in the run. With exactly 1 player nothing is sent or shown.

#### Scenario: A spot reaches everyone
- **GIVEN** a host and a client on one island
- **WHEN** the client points at a coconut in their view
- **THEN** both peers are told who pointed and where

#### Scenario: Too far or too often
- **WHEN** a player points at a spot 100 tiles away, or a fourth time in one second
- **THEN** no peer is told

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** they press the quick-chat button quickly
- **THEN** no mark is shown and nothing is sent

### Requirement: Names aboard are told apart
When a joining player's cleaned name is one somebody aboard already has, capitals and accents aside (the ñ is a letter of its own), the host SHALL give them that name with the first number from 2 up that nobody aboard has, within the 16 characters (the name's end is cut to fit). The player who already had the name keeps it. A player who takes their own body back keeps the name they had. The name in the player's settings does not change. Solo has one player, whose name is never numbered.

#### Scenario: Two who kept the name offered
- **GIVEN** a host named Balsero
- **WHEN** a client named Balsero joins
- **THEN** both peers list Balsero and Balsero 2

#### Scenario: Solo
- **WHEN** one player named Balsero starts a solo run, offline
- **THEN** they are Balsero

#### Scenario: A removed friend joins again
- **GIVEN** a run in which Papo dropped and was removed
- **WHEN** Papo joins it again
- **THEN** every peer lists them as Papo, with no number

#### Scenario: With and without accents
- **GIVEN** a host named José Ángel
- **WHEN** a client named jose angel joins
- **THEN** both peers list José Ángel and jose angel 2

#### Scenario: Ñico and Nico
- **GIVEN** a host named Ñico
- **WHEN** a client named Nico joins
- **THEN** both keep their names

### Requirement: A silent host is given up
A client that has heard nothing from the host for 30 seconds SHALL close the connection itself, and what follows is what follows when the host leaves: the lost-connection screen, with the way back in. The time does not depend on how the line behaved before. Solo has no host to wait for.

#### Scenario: The host's computer goes off
- **GIVEN** Papo's client in a run Yuni hosts, over a line that loses and delays messages
- **WHEN** Yuni's computer goes off
- **THEN** Papo sees the lost-connection screen 30 s after the last thing he heard

#### Scenario: A long gap
- **WHEN** nothing arrives for 20 seconds and then it does
- **THEN** the run goes on as after any gap

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they play for longer than that
- **THEN** no connection is ever given up

### Requirement: The party's run kept by its host
The host's game SHALL keep the co-op run in a file apart from the solo run's, by the rules of the solo one (core-services "Going on undoes nothing"), with each identified player's part under their player id. What the party brought SHALL be counted together: a thing handed to a teammate or laid down is not lost. When the host abandons the run or it ends, the file SHALL go as the solo one does: at once for a run that counts nothing, and else once the end is in the host's profile and the summary is left (core-services "The solo run kept in a file"). Clients keep nothing.

#### Scenario: Handed over
- **GIVEN** Papo brought 3 ropes to the island and gave Yeny one
- **WHEN** the host leaves the run for later and all three go on with it
- **THEN** Papo has 3 ropes and Yeny none

#### Scenario: One player hosting
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they pick "Guardar y salir" and later go on with the run
- **THEN** they stand on the same island's shore and the solo run's file was never touched

#### Scenario: Everybody dies
- **GIVEN** a host and a client in a run
- **WHEN** both die
- **THEN** no run is offered for hosting, and the file goes when the host leaves the summary

### Requirement: Coming back to the party's run
A run gone on with SHALL begin with whoever is in the lobby, the host alone included. A player proven to be one of its players ("Player identity"), who joins at the start or later, SHALL take back that player's part on the shore of the island the party is on. The dead SHALL come back dead, and whether they have already returned once in the run is kept. The part of somebody who has not come SHALL wait in the file, and they are not counted as dead, unless they had died or been taken out of the run before it was left ("A friend who leaves first"). A host dead in the run SHALL not start it until somebody alive has joined.

#### Scenario: One of two comes back
- **GIVEN** a run kept with Papo and Yeny in it
- **WHEN** the host goes on with Papo, and Yeny joins an hour later
- **THEN** each has the health, bag, oficio and skills they left with

#### Scenario: Dead before the pause
- **GIVEN** a run kept in which Papo had died
- **WHEN** Papo joins it
- **THEN** he watches, dead of the same cause, and the summary lists him once

#### Scenario: Someone else's id
- **GIVEN** a run kept with Papo in it
- **WHEN** somebody joins with Papo's id and another key
- **THEN** they are a new player and Papo's part still waits

#### Scenario: Someone else's id, of a dead player who left
- **GIVEN** a run its host keeps, in which Papo died and which he left more than 90 s ago
- **WHEN** somebody joins with Papo's id and another key
- **THEN** they are a new player, and Papo's part still waits for Papo, dead as he was

#### Scenario: A companion who crossed without the host
- **GIVEN** a run kept after Marisol crossed with Papo alone and landed
- **WHEN** the host goes on with it, with or without Papo
- **THEN** Marisol stands alive on the shore with the party

### Requirement: The host leaves a run for later
Before a host who leaves a run for later goes, each client SHALL be told, and its host-lost screen SHALL say that the host saved the run and how to go on with it, instead of a lost connection. The host SHALL wait at most 3 s for the clients to answer.

#### Scenario: The friend's screen
- **GIVEN** a host and a client on an island
- **WHEN** the host confirms "Guardar y salir"
- **THEN** the client reads "Quien hospeda guardó el viaje." with "Volver a entrar"

#### Scenario: Nobody to tell
- **GIVEN** exactly 1 player hosting
- **WHEN** they confirm "Guardar y salir"
- **THEN** the title shows at once

### Requirement: A dead friend comes back once
A player who is dead while others play on SHALL be alive again when the party lands on its next island, by a crossing or by a release after a capture, once a run. They land with the others, with 30 health, thirst, hunger, energy and morale at 50, no status, and nothing in the bag but keepsakes and the pieces of the secret, as after a capture. What they had learned stays theirs. The living put down the death they carried for them. A player who dies again stays dead. Nobody comes back by a restart on the previous island, at the end of the journey, or when the whole party is dead or returned. A player who is disconnected at the landing stays dead and may come back at a later one. The host decides; every peer is told with the landing. With exactly 1 player nobody plays on, so a death ends the run.

#### Scenario: The next island
- **GIVEN** Yuni and Papo in a run, and Papo died on the first island
- **WHEN** Yuni's crossing ends and the party lands on the second
- **THEN** on both screens Papo stands on the shore with 30 health and an empty bag, and controls his own body again

#### Scenario: Only once
- **GIVEN** Papo came back on the second island and died there
- **WHEN** Yuni lands on the third
- **THEN** Papo is still dead

#### Scenario: The secret is the party's
- **GIVEN** Papo died with a rope and the broken compass in his bag
- **WHEN** he comes back
- **THEN** he has the compass and not the rope

#### Scenario: Nothing after the last crossing
- **GIVEN** Papo died on the last island and had never come back
- **WHEN** Yuni lands in Florida
- **THEN** the run ends with Papo dead

#### Scenario: Kept with the run
- **GIVEN** a run left for later in which Papo had come back once and died again
- **WHEN** it is gone on with and the party lands on the next island
- **THEN** Papo is still dead

#### Scenario: One player
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player dies
- **THEN** the run is over and nobody comes back

### Requirement: The yachts on every peer
The keeper of the yachts SHALL stand on every peer at the same path, reading the same yachts from the built island with nothing sent. The host alone counts dives, with the bodies as it has them; when a yacht opens it hands the goods to the diver's inventory and tells every client in the run how the six stand, and each client tells its player which opened and how many are left. A player who joins or comes back SHALL receive how they stand after the world state that loads the island, told as no news. The notes about shut yachts are each peer's own. Solo: nothing is sent.

#### Scenario: A client dives
- **GIVEN** a host and a client on a yacht graveyard
- **WHEN** the client's player dives 3.5 s at the *Segunda Hipoteca* and the host's player at two others
- **THEN** the 8 nails are in the client's bag, and on both peers the same three are open and the other three buried

### Requirement: A part taken back is whole
A player who takes back their part of a kept run SHALL have the downed seconds they had bought. A player who was down when the run was kept SHALL come back down with the seconds they had. With exactly 1 player hosting, the host's own part is kept the same way; a solo run has no downed state.

#### Scenario: Aguante
- **GIVEN** a friend who bought longer downed time, back in the party's kept run
- **WHEN** they go down
- **THEN** they last as long as before

#### Scenario: Down when it closed
- **GIVEN** a teammate down with 2 s left when the host's game closed
- **WHEN** the run is gone on with
- **THEN** they are down with 2 s left

#### Scenario: One player hosting
- **GIVEN** exactly 1 player hosting who is down with 2 s left
- **WHEN** the game closes and they go on with the run
- **THEN** they are down with 2 s left

### Requirement: Back as a crab
A dead player MAY ask to go on as a crab while a teammate lives ashore, and to stop. The host SHALL keep and move every crab and tell all peers where it is and what it carries, ten times a second. It walks on land and in the shallows, at 4.5 tiles a second, or 3 with a load, within 14 tiles of the nearest living player ashore, and turns up beside them when left more than 20 behind.
- Carry: it takes the loose thing an ánima could nudge, and lays it down, on dry ground, as it was.
- Warn: the ánima's warning at the crab's place, on the same cooldown.
- Joke: every 25 s; the living within 6 tiles gain 3 Ánimo, each at most once in 120 s.

It SHALL change nothing else, and nothing in the world reacts to it. It ends, laying its load down, when its player lives again, drops or leaves, or when nobody living is ashore; a load does not travel to another island. Solo: a dead player's run is over, so there is never a crab.

#### Scenario: Bringing a coconut
- **GIVEN** a dead client walking as a crab beside a loose coconut, and the host's player alive
- **WHEN** they carry it, walk to the host's player and lay it down
- **THEN** on every peer the coconut leaves the ground, rides on the crab and lies by the host's player, as fresh as it was

#### Scenario: A joke
- **GIVEN** a living player with 40 Ánimo 1 tile from the crab
- **WHEN** it jokes twice, 25 s apart
- **THEN** both jokes are read by everybody and the player has 43 Ánimo

#### Scenario: The next island
- **GIVEN** a crab whose player has already come back once this run, carrying a coconut
- **WHEN** the party lands on the next island
- **THEN** the crab is beside a living player there, with nothing on it

#### Scenario: The living, and solo
- **WHEN** a living client asks to be a crab, or a lone player dies offline
- **THEN** there is no crab

### Requirement: Looks in the lobby
While the lobby is open the host SHALL send everybody aboard how each one looks, a look slot and a pinta per peer, inside the roster and under a key that is no peer, and send it again when somebody picks another look, at most once every 0.25 s. The slots SHALL be the ones the run's spawns will give ("Each friend keeps their place"), and so SHALL the looks: the one each picked, or where they picked none the one the host dealt ("Nobody is dealt a friend's hair"). A client SHALL check every look it receives (a slot from 0 to 3, a valid pinta, a peer in the roster) and drop the rest. A copy of the game that knows nothing of looks still reads the names. Solo sends nothing.

#### Scenario: Three aboard
- **GIVEN** a host with a look of their own and two clients in the lobby
- **WHEN** one client picks another look
- **THEN** all three know the three looks, and when the run begins each player spawns in the slot the lobby showed

#### Scenario: Somebody runs through the looks
- **WHEN** a client picks forty looks in a second
- **THEN** the others receive a handful of rosters and end with the last look picked

#### Scenario: A look that is not one
- **GIVEN** a roster whose looks name slot 99, a text that is no pinta and a peer who is not aboard
- **WHEN** a client reads it
- **THEN** the slot is brought to 3, the text becomes the slot's own look, and the stranger is dropped

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting
- **WHEN** they pick a look
- **THEN** their own lobby shows it and nothing is sent

### Requirement: Rock, paper, scissors
A player on their feet ashore MAY dare another within 3 tiles; a dare stands for 10 s, and the same player dares again no sooner than 4 s later. When the dared one takes it, both have 5 s to choose a hand. The host SHALL keep each hand to itself until both are chosen or the time is up, give one by chance to whoever did not choose, and show both to every peer at once. A draw is played again, up to three rounds. The loser then says a line; after a third draw, both go. Each of the two gains 4 Ánimo, at most once in 240 s. It ends with nothing said when one of them walks more than 3 tiles off, leaves, goes down or is hurt. It decides nothing else. Solo: there is nobody to dare, and nothing takes its place.

#### Scenario: Paper beats rock
- **GIVEN** a client who dared the host's player beside them, and the dare taken
- **WHEN** the client chooses paper and then the host rock
- **THEN** nobody sees the paper before the rock is chosen, every peer then sees both, and the host's player says a loser's line

#### Scenario: Interrupted
- **GIVEN** two players choosing a hand
- **WHEN** a crab bites one of them
- **THEN** the game is over and the keys do what they did

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** they press the give key with an empty hand
- **THEN** nothing happens

### Requirement: Throwing to a teammate
A player ashore SHALL be able to throw one unit of an item to a teammate farther than arm's reach and up to 6 tiles away. The client names only its own slot and the teammate's peer; the host applies the hand-over's checks over that range, with 1 tile more for the steps taken since, and refuses when a wall stands between or the thing is being worn. The teammate catches it unless they are at a timed job or resting; somebody in deep water always does. One not caught lies at their feet with its uses and freshness.

Every peer SHALL be told who threw what to whom and whether it was caught; of a cup drunk as it lands ("Hand-over") they are told that instead, and nobody calls out. The thrower calls out a line, at most once in 20 s, and a teammate who did not catch it says one. It never hurts. The numbers and the lines are data (`toss_tuning.tres`), in Spanish and English. Solo there is nobody to throw to, and the host refuses it.

#### Scenario: Caught
- **GIVEN** a client's player with 2 coconuts and the host's player 4 tiles away with free hands
- **WHEN** the client throws one
- **THEN** the host's player has it, the client keeps one, and both peers see it fly

#### Scenario: Hands full
- **GIVEN** a teammate climbing a palm 4 tiles away
- **WHEN** a knife with 7 uses left is thrown to them
- **THEN** it lies at their feet with 7 uses, they go on climbing unhurt, and they say something about it

#### Scenario: Out of range
- **GIVEN** a teammate 8 tiles away
- **WHEN** a client asks to throw them something
- **THEN** nothing moves and the host answers why

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** a throw to themself is asked for
- **THEN** it is refused and nothing moves

### Requirement: A newcomer goes where the party is
When a new player joins a run under way and every other living, connected player has left the island by a route, the host SHALL put the newcomer with them on every peer before they play: aboard the first vessel under way that is shared, afloat and has fewer than 4 riders, as a rider like the rest; with none, waiting on the next shore, out of play, as a rider whose crossing has ended. In both cases they count as gone from the island, so nothing waits for them there, and they land with the others. The crossing's plan does not change. With a living, connected player still on the island, the newcomer appears on the island as before. A player who takes back their own body is not a newcomer. Solo: nobody joins.

#### Scenario: Joining at sea
- **GIVEN** a host and a client on their raft at sea, and nobody on the island
- **WHEN** a third player joins
- **THEN** on all three screens there are three riders aboard, and the three land on the next island together

#### Scenario: No place aboard
- **GIVEN** the same two in the water beside a broken raft
- **WHEN** a third player joins
- **THEN** they wait ahead out of play, nobody waits for them, and they land with the others

#### Scenario: Somebody stayed
- **GIVEN** the host at sea and a client still on the island
- **WHEN** a third player joins
- **THEN** they appear on the island

### Requirement: A newcomer is announced and brings their share
When a new player joins a run under way, every other player SHALL read one line with their name, by how they came (on the island, aboard, ahead), and the newcomer one line on where they are, with the friend's name when exactly one other living player is in the run and the newcomer did not turn up aboard ("Llegaste. Papo anda por aquí.", "Papo va por el mar. Te toca esperar en la otra orilla."). From the second island the party has reached they SHALL also carry the units a raft asks for one more player (2 driftwood, 1 rope) and read so; once in a run for each player id, and never a player whose part of a saved run is given back. Solo: no line and nothing given.

#### Scenario: On the third island
- **GIVEN** a party of two on the third island of a run
- **WHEN** a friend joins for the first time
- **THEN** both read who came, and the friend has 2 driftwood and 1 rope and reads it

#### Scenario: One friend to find
- **GIVEN** a host playing alone, on an island or out at sea on a raft with no room
- **WHEN** a friend joins
- **THEN** the friend reads the host's name, and that the host is around here or out at sea

#### Scenario: In and out
- **GIVEN** a friend who brought their share, left and was removed
- **WHEN** they join again
- **THEN** they bring nothing

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** their run begins
- **THEN** no line is read and nothing is given

### Requirement: A phone that leaves says so
A phone whose game is about to be stopped by a call or another app SHALL say so to its party before it falls silent, and SHALL say when it is back. A friend's player SHALL then be treated as a dropped one at once, for 180 s, and every other peer SHALL read that they are on the phone, and that they are back. A player alone SHALL notice nothing of this.

#### Scenario: A friend is called
- **GIVEN** a run with a host and two friends, one of them on a phone
- **WHEN** that phone goes to a call of a minute
- **THEN** the other two read that they are on the phone, creatures leave their body alone, and after the call they are in the same body and it is said that they are back

#### Scenario: One player
- **GIVEN** exactly 1 player on a phone, with no network
- **WHEN** a call of ten minutes comes and goes
- **THEN** the run is where it was, with no window and nobody down

### Requirement: The run waits for the host's phone
When the phone that leaves is the host's, every other peer SHALL see a window that says so, over the run or the lobby, and SHALL wait up to 180 s before giving the host up. The run SHALL go on where it was when the phone is back.

#### Scenario: The host is called
- **GIVEN** a run hosted on a phone
- **WHEN** it is away for 100 s
- **THEN** the friends see the window at once, nobody is thrown out, and with the host back the next thing a friend does is seen without waiting

#### Scenario: Pressing by habit
- **WHEN** the window opens while a friend is pressing the button that works, attacks or cancels
- **THEN** they do not leave the run

#### Scenario: Nobody hangs up
- **WHEN** the 180 s are over
- **THEN** a friend's player leaves the run as a dropped one does, and a host is given up with the way back in sight

### Requirement: Batting
A ball (data: a coconut, a noni, the old baseball) thrown to a teammate on dry land with free hands and a stick (data: driftwood, hardwood, the shovel oar) in hand SHALL be a pitch that takes 0.9 s to arrive. The first press of the attack button by that player before it is settled is a swing at the ball and strikes no creature. The host measures how far the press was from the arrival, less the time that player's connection takes (at most 0.4 s): within 0.07 s it flies 10 tiles, within 0.18 s 6 tiles, pulled up to 40 degrees to one side when early and to the other when late, within 0.28 s it is a foul of 3 tiles, and otherwise a strike that lies behind them. A coconut goes 65% of that and a noni 80%. Without a swing they catch it as they would any throw.

A batted ball comes down on ground a player can reach, never in the water. A teammate within 1.25 tiles of that place, hands free and with room, has it; otherwise it lies there. A hit gives the batter and the pitcher 4 Ánimo, and a catch gives it to who caught it, each at most once in 240 s; the hit is heard 4 tiles around. Every peer SHALL see the pitch, the ball in the air and where it will come down, and read the lines, in Spanish and English. The give key's line says when a throw will be a pitch.

#### Scenario: Not swung at
- **GIVEN** a teammate 5 tiles away with driftwood in hand
- **WHEN** a coconut is thrown to them and they press nothing
- **THEN** they have the coconut

#### Scenario: Right on it
- **GIVEN** the same pitch, and a third player standing where the ball will come down
- **WHEN** the batter presses the attack button as it arrives
- **THEN** it flies past the pitcher, the third player has it and calls the out, and all three gain 4 Ánimo

#### Scenario: Three strikes
- **GIVEN** a batter with two strikes
- **WHEN** they swing far too early
- **THEN** they say that they are struck out, and the ball lies behind them

#### Scenario: Over a connection
- **GIVEN** a client's player with a stick in hand and a pitch from the host's player
- **WHEN** they press the attack button as the ball arrives on their own screen
- **THEN** the host counts it as on time

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline, with a stick in hand and a coconut
- **WHEN** they press the attack button
- **THEN** they swing as before, and nothing is pitched

### Requirement: Everybody from the lobby hears what already stands
When a run begins, the host SHALL tell every player who was in the lobby whatever it tells a player who joins a run that is going: who stands on the island and the state of everything on it. A thing told twice SHALL stand once. With exactly 1 player, offline, there is nobody to tell and nothing is sent.

#### Scenario: Two friends on the first island
- **GIVEN** a host and a friend in the lobby, and a first island with the lady of the cayo and Marisol on it
- **WHEN** the host starts the run
- **THEN** the friend sees both, on the same spots as the host, and may talk to them

#### Scenario: One more joins later
- **GIVEN** that run, going
- **WHEN** a third player joins
- **THEN** they see both too, and each stands once on every screen

#### Scenario: A lone player
- **GIVEN** exactly 1 player, offline
- **WHEN** they start a run whose first island has both
- **THEN** both stand there, once each, and no join state is sent

### Requirement: The raft's name and what flies, for everybody
The host SHALL mark the run with the name its raft carries, and every client and joiner SHALL hear it as they hear the run's other flags, in the lobby too. What a player flies SHALL travel as the last part of their look, checked by the host: a part it does not know SHALL be dropped and the rest of the look kept. It SHALL be sent as it is picked, also from a summary still being read or a Recuerdos page still open when the host starts the run. A client SHALL not be able to name the raft. With exactly 1 player, offline, nothing is sent.

#### Scenario: A made-up thing
- **GIVEN** a client that sends a look whose last part names nothing on the list
- **WHEN** the host checks it
- **THEN** the player keeps their body, skin and hair and flies nothing

#### Scenario: Picked while still reading
- **GIVEN** a friend who reads the summary of the last run after the host called everybody to the next lobby
- **WHEN** they buy something to fly, and the host starts the run
- **THEN** it flies on the raft of that run on every screen

#### Scenario: Solo
- **GIVEN** exactly one player offline with a name and a thing on
- **WHEN** the run begins
- **THEN** both are on their raft, with no session and no port

### Requirement: A friend walks at the pace of their own steps
The figure of a player who joined SHALL be drawn, on the host and on every other client, at the pace their steps were made in their own game: the number of the last intent the host has taken tells its time, and the drawing stays as far behind the newest as that friend's line needs to have four of five in time (from 0.02 s on the host and 0.075 s on a client, at most 0.25 s). On the host their body SHALL take each step when it comes, every rule SHALL read the body's place, and only the figure, what hangs over or under it (name, bubble, marks, floats, swing, a creature on the head), the sound of its steps, the light in its hand, the load it drags and the camera of whoever watches it are drawn off it, together and never over 3 tiles. A friend who is down (one who is dragged lies clear behind whoever drags them: art-pass "What is dragged has weight"), led, dropped or whose steps have not come for 0.4 s SHALL be drawn where the host has them, on every peer, and so SHALL one whose line was cut that long until the host has run through the steps of the cut; the figure SHALL NOT turn round nor walk as it goes there, nor as it comes back to where they stopped. The same goes for a soldier on a client's screen, who while he stands SHALL be drawn looking where the host has him looking, and for an animal's legs. One's own player, and so the solo player, SHALL be drawn in its place.

#### Scenario: Steps that come in clumps
- **GIVEN** a host and a friend walking east whose steps stop coming for 0.1 s and then come seven at once, over and over
- **WHEN** the host's screen is drawn for five seconds
- **THEN** the body stands still and leaps, and the figure goes on in every frame at between half and one and a half times a walk's pace

#### Scenario: Another client sees the same friend
- **GIVEN** the same friend and a second client
- **WHEN** the host's states of the friend come to it every 0.05 s
- **THEN** the friend is drawn walking as evenly there

#### Scenario: The friend's line is cut
- **GIVEN** a friend who walks when their line is cut
- **WHEN** 0.4 s have passed with no step
- **THEN** on the host and on every other client their figure settles where their body stands, still facing the way it went, and goes wherever the host puts the body meanwhile

#### Scenario: Back from a long cut
- **GIVEN** a friend whose line comes back after half a second, one, two or five, with up to 2.5 s of steps not told yet
- **WHEN** the host runs through them, eight a frame
- **THEN** on the host and on the other clients the figure runs with the body, never leaps ahead or goes back, and from then on walks at the friend's own pace

#### Scenario: A lamp at night
- **GIVEN** a friend with a lit torch whose steps come in clumps to the host
- **WHEN** the host's screen is drawn
- **THEN** the flame stays in the figure's hand and its pool of light around it, and what sees or fears the light reads the body's place

#### Scenario: Solo
- **GIVEN** one offline player who walks
- **WHEN** each frame is drawn
- **THEN** the figure is in the body's place

#### Scenario: A friend stops on an uneven line
- **GIVEN** a friend who walks east, on whose line nothing comes for 3 frames as they stop
- **WHEN** the steps come, and the figure had gone on past where they stand
- **THEN** it comes back to their place still facing east, and its legs stand still

#### Scenario: A soldier stops on an uneven line
- **GIVEN** a client on whose line nothing comes for 0.3 s as a soldier who walks east stops to look round
- **WHEN** his drawing, which had gone on past the place, comes back to it
- **THEN** he is drawn standing and looking east all the while

#### Scenario: A friend drags a drum
- **GIVEN** a friend who drags a drum alone, whose steps come to the host in clumps
- **WHEN** the host's screen is drawn
- **THEN** the drum stays as far behind their figure as it is behind them for the rules, and lies in its place once they let go

### Requirement: The bag is sent when it changes
The host SHALL send what each player carries in a message apart from the rest of their state: 20 times a second while it changes and for 0.4 s after, and twice a second while it does not. A change SHALL go out at once. A player who joins SHALL have everybody's bag with their first state. With one player nothing is sent.

#### Scenario: Two friends walk
- **GIVEN** a client and a host whose bags have not changed for a second
- **WHEN** two more seconds pass
- **THEN** the client is told of its bag about four times, and of its place about forty

#### Scenario: A mango is picked up
- **GIVEN** three players whose bags have not changed for a while
- **WHEN** one of them picks up a mango
- **THEN** that player and the others see it in the bag without waiting for the next half second

#### Scenario: The packet with the mango is lost
- **GIVEN** a player who picks up a mango
- **WHEN** the first message that tells of it is lost
- **THEN** the next one, a twentieth of a second later, tells it again

#### Scenario: One player alone
- **GIVEN** a run with exactly one player
- **WHEN** they pick something up
- **THEN** it is in their bag on that same frame and nothing is sent

### Requirement: What the host moves is drawn by the host's clock
Every state of a player, a creature and a companion SHALL say at which of the host's physics steps it was true, and a client SHALL draw them all at one moment of the host's time, on every frame, between the states around it. That moment is behind the quickest state the line has brought lately by no more than the line needs for most states to be in hand: 0.075 s on an even line, never over 0.25 s. Past the newest state a drawn thing SHALL carry on along its way for up to 0.15 s and then hold, and an error SHALL be let go of over several frames. A step no walk explains (over 3 tiles, at over 20 tiles a second) SHALL be a jump, never a glide. What an animal does (its windup, a blow, a bark) SHALL show when it arrives and not wait. With one player nothing is drawn behind.

#### Scenario: A dog runs on a phone's line
- **GIVEN** a client on a line of 30 ms with 60 ms of jitter that loses 2 packets in 100, and a dog running at 5 tiles a second on the host
- **WHEN** the client draws it for 20 s
- **THEN** no frame moves it more than half again an even step, and none less than half of one

#### Scenario: Two states lost in a row
- **GIVEN** a dog running straight on the host and an even line that loses two of its states in a row
- **WHEN** the client draws it
- **THEN** it runs on at the same pace

#### Scenario: A landing
- **GIVEN** a teammate drawn on one beach
- **WHEN** the host sets them down 30 tiles away
- **THEN** the client draws them at the one place and then at the other, never on the way

#### Scenario: The host stood still
- **GIVEN** a host whose game froze for 3 s
- **WHEN** its states come again
- **THEN** what was moving goes on from where the client had it drawn, with no throw forth nor back

#### Scenario: The client's own line stood still
- **GIVEN** a client on an even line that holds everything back for a second and a half and then lets it all through at once
- **WHEN** the next few states come
- **THEN** everything is drawn 0.075 s behind again, not later for seconds

#### Scenario: A solo player's animals
- **GIVEN** a run with exactly one player
- **WHEN** an animal is moved
- **THEN** it is drawn where it is on that same frame

### Requirement: What stands still costs little
The host SHALL send a creature's and a companion's state 20 times a second while anything a client shows of it changes and for 0.4 s after, and twice a second at rest. A change SHALL go out at once. A patrol boat on its loop, which every peer runs from the boat's clock, SHALL count as resting while its heading, its light, its level and its calls stay as they are and the host's time runs at the clients' pace. With one player nothing is sent.

#### Scenario: A crab at rest is struck
- **GIVEN** a crab that has stood still for a minute
- **WHEN** a player strikes it
- **THEN** every client sees the blow without waiting for the next half second

#### Scenario: A patrol on its lap
- **GIVEN** a patrol boat with a clear sea on one side of its loop, by day
- **WHEN** it runs along that side for 10 s
- **THEN** it is sent twice a second, and 20 times a second only round a corner

#### Scenario: Somebody joins beside a crab at rest
- **GIVEN** a crab that walked away from where it was born and rests
- **WHEN** a player joins
- **THEN** their first frame shows the crab where it rests

### Requirement: A refusal is read
A host that refuses a player because the party is full SHALL leave that connection open for `REFUSED_LEAVES_S` (2 seconds) so that the player reads why and hangs up, and SHALL close it afterwards if they have not. Solo: an offline player refuses nobody.

#### Scenario: A fifth friend whose game reads late
- **GIVEN** a lobby with four players, and a fifth whose game reads the network ten times less often than the host's
- **WHEN** the fifth joins
- **THEN** their join fails with FULL, not as a dropped connection, and the four stay

#### Scenario: Somebody who does not hang up
- **GIVEN** a refused player whose game stays connected
- **WHEN** 2 seconds pass
- **THEN** the host closes that connection

### Requirement: A friend who leaves first
In a co-op run its host keeps, a friend who leaves and does not come back SHALL keep their part of the run when, their 90 s over, their body is alive, on its feet and free. What they carry SHALL go with them (the secret's pieces stay). Whenever they come in again with the same identity, that evening or another day, on the same island or a later one, they SHALL have it back, and nobody else SHALL be given theirs. Raft materials among it are the one thing the sea MAY lay again for those who stay (island-generation "What left in a friend's bag"); whoever comes back still has their own, and the spare ones stay. Saving on the island they left SHALL cost them what it costs whoever stayed: what they found on it is found again, and what was lost stays lost but for what "The lost work is given back" gives. While they are away they count as dead in a summary; once back, not. Solo: nobody leaves, and nothing changes.

#### Scenario: Two minutes before the host
- **GIVEN** Yuni hosting and Papo on island 2, where he arrived with 3 ropes and has picked up 4 pieces of wood
- **WHEN** Papo leaves, his 90 s pass, Yuni saves and quits, and another day both go on with the run
- **THEN** Papo is on island 2's shore with his 3 ropes, his oficio and the health he left with, and without the wood

#### Scenario: The same evening
- **GIVEN** Papo removed after 90 s, standing and free, with 4 pieces of wood
- **WHEN** he joins again while Yuni plays on
- **THEN** he has the wood, and no screen lists him among the lost

#### Scenario: No way out of trouble
- **GIVEN** Papo, whom the guard caught while he was disconnected
- **WHEN** his 90 s pass
- **THEN** nothing of his waits

### Requirement: Whoever comes back looks the same
A player who comes back to a run they were in SHALL be drawn with the look slot they had in it, whatever the order the players come in: after they left or dropped and were taken out of it, and on another day in a run the host kept. The lobby's raft shows them so. The slot waits for them while there is another for somebody new ("Each friend keeps their place"); when somebody new holds it all the same, they get a free one. A run kept with no look slots deals them in the order the players come in. With exactly 1 player, offline, the look is the player's own as ever.

#### Scenario: Another day, in another order
- **GIVEN** a host who kept a run in which Papo came in before Yeny
- **WHEN** it is opened again and Yeny comes in before Papo
- **THEN** on the lobby's raft and in the run each one has the look they had

### Requirement: The host calls a run off
Before a host who gives a run up ("Abandonar viaje") goes, each client SHALL be told that the run is over, and the host SHALL wait at most 3 s for them to answer, as when it is left for later ("The host leaves a run for later"). The client's host-lost screen SHALL then read "Se acabó el viaje" and "Quien hospeda lo dio por terminado.", with no "Volver a entrar", and no sound of a fallen line. The client's part of that run SHALL NOT be kept, so their title does not speak of it. A client who never hears it loses the host as in a crash. When the host picks another way out while the word is on its way, the last one is what happens, on every screen, and each way out is told; when they close the window meanwhile, the run is given up all the same, for they have already told somebody so. A run that ends by itself meanwhile ends as any other. A host alone and a lone player have nobody to tell, and nothing waits.

#### Scenario: The friend's screen
- **GIVEN** a host and a client on the second island
- **WHEN** the host confirms "Abandonar"
- **THEN** the client reads "Se acabó el viaje" with "Volver" alone, and their title offers no run to go back to

#### Scenario: Hardly begun
- **GIVEN** a host and a client, both alive on the first island
- **WHEN** the host confirms "Abandonar"
- **THEN** the client reads the same, "Volver" goes to the title, and nothing is counted

#### Scenario: A friend who does not answer
- **GIVEN** a host and a client whose line is dead and has not fallen yet
- **WHEN** the host confirms "Abandonar"
- **THEN** the host's summary shows 3 s later at most

#### Scenario: Saved after all
- **GIVEN** a host who confirmed "Abandonar" and whose word is still on its way
- **WHEN** they confirm "Guardar y salir"
- **THEN** the run is kept, the host is at the title and the client reads "Viaje guardado"

#### Scenario: Given up after all
- **GIVEN** a host on the first island who confirmed "Guardar y salir" and whose word is still on its way
- **WHEN** they confirm "Abandonar"
- **THEN** the client reads "Se acabó el viaje" and the host's title offers no run to go on with

#### Scenario: The window closed while it is told
- **GIVEN** a host on the second island who confirmed "Abandonar" and whose word one client has heard and another has not
- **WHEN** the host closes the window
- **THEN** the run counts as given up for the host, and their next title offers it to nobody

#### Scenario: Nobody to tell
- **GIVEN** exactly 1 player, offline or hosting, on the second island
- **WHEN** they confirm "Abandonar"
- **THEN** their summary shows at once

### Requirement: Each friend keeps their place
In the lobby the host SHALL have look slot 0, or the one it had in the run that ended or in the kept one. Whoever comes in, to the lobby or to a run, SHALL get the slot they had the last time they were with this host, unless somebody aboard has it or somebody had it who has been here since the host opened the lobby, the lobbies of "Otra vez" included, or who belongs to the kept run; otherwise the lowest that nobody aboard has and that nobody who is away had, first of those of this party and then of other evenings; failing that, the lowest nobody aboard has. They SHALL keep it while they stay, whoever else leaves, and it SHALL be theirs again when they come back. The host tells them by the number of their game (`PlayerIdentity`), never by their name. The host's settings SHALL keep the slots of the twelve friends who played last with it, each from the moment they are in a run and however the game is then closed, so that each has the same colour another evening, in any order they come in; whoever was only in the lobby is not kept. A kept run deals the slots its own players had, and nobody else's before theirs. Nothing of this is sent. With exactly 1 player, offline, the slot is 0 and nothing is written.

#### Scenario: One goes out for a moment
- **GIVEN** a host with Papo, Yeny and Dayana in the lobby, in slots 1, 2 and 3
- **WHEN** Papo leaves
- **THEN** Yeny and Dayana keep slots 2 and 3, and Papo has slot 1 when he comes back

#### Scenario: Somebody new meanwhile
- **GIVEN** the same lobby with Papo and Yeny only, after Papo left
- **WHEN** a friend who never played here joins, and then Papo comes back
- **THEN** the new friend has slot 3 and Papo has slot 1

#### Scenario: Another evening
- **GIVEN** a host who closed the game after a trip with Papo in slot 1 and Yeny in slot 2
- **WHEN** they host again and Yeny comes in before Papo
- **THEN** Yeny has slot 2 and Papo slot 1

#### Scenario: Somebody who came in late
- **GIVEN** a run that Yeny joined after it began, in slot 2
- **WHEN** the host closes the window of the game
- **THEN** another evening Yeny has slot 2

#### Scenario: A friend who was not in the trip
- **GIVEN** a kept run of the host and Papo, in slots 0 and 1, and Yeny, who had slot 3 another evening
- **WHEN** the host goes on with it and Yeny comes in before Papo
- **THEN** Yeny has slot 3 and Papo slot 1

#### Scenario: Exactly 1 player
- **GIVEN** exactly 1 player, offline or hosting with nobody joined
- **WHEN** they play a run
- **THEN** they have slot 0 and the settings gain no friend

### Requirement: Nobody is dealt a friend's hair
When a player who picked no look would have the hair somebody else aboard has, the host SHALL deal them their slot's usual look with another hair: the first that nobody aboard has, among those that body usually has and then among the rest that need no winning. Their body, skin, clothes and what they fly stay. A look somebody picked SHALL never be changed, also when two pick the same. The run spawns each player in the look the lobby showed, and whoever joins a run with no look picked is told apart from those in it in the same way. A look already in the run SHALL not change when somebody who picked the same hair joins it. A kept run SHALL keep the look its host picked, not the one they were dealt. It changes only drawing. With exactly 1 player the usual look is the slot's own.

#### Scenario: The hair of the seat beside
- **GIVEN** a host who picked the hair that the second slot's usual look has, and a client who picked no look
- **WHEN** the client comes into the lobby
- **THEN** every peer shows the client with the same body and another hair, and the run spawns them so

#### Scenario: Twins who want to be
- **GIVEN** two friends who picked the same hair
- **WHEN** the run starts
- **THEN** both have it

#### Scenario: A kept run gone on with alone
- **GIVEN** a host who picked no look and was dealt another hair because of Papo's, in a run they left for later
- **WHEN** they go on with it with exactly 1 player aboard
- **THEN** they have their slot's usual look

#### Scenario: Exactly 1 player
- **GIVEN** exactly 1 player, offline, who picked no look
- **WHEN** the run starts
- **THEN** they have the first slot's usual look

### Requirement: A party's run kept before the keys
A party's run kept by a version of the game from before the keys SHALL still open, with every player's part whole. It does not say how to know its players, so each part SHALL belong to the first client that brings its player's id and proves a key for it, and be theirs alone from then on, in the file too once they have been given it. The part of whoever has not come goes on waiting in the same way, for as many evenings as it takes. The host's own part SHALL be the host's, as in any run gone on with. A lone player's run SHALL open as before.

#### Scenario: The first evening after the update
- **GIVEN** a party's run kept by the version before, with Papo in it, and everybody's game updated since
- **WHEN** the host goes on with it and Papo joins
- **THEN** he has his own part, and the lobby lists nobody as missing

#### Scenario: Taken once
- **GIVEN** that same run, which Papo came back to, and the host leaving it for later
- **WHEN** on another day somebody joins with Papo's id and another key
- **THEN** they are a new player, and Papo's part waits for Papo

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting who goes on with a run kept by the version before, with nobody else coming
- **WHEN** they start it, leave it for later and go on with it again
- **THEN** they stand on the shore of the same island with their part, and their friends' parts still wait

### Requirement: What every screen shows holds for each reader
A text that every peer shows of something one player did or met on an island (the outcome of a set piece, the line for water, a plane, a drone or a boat that saw somebody, a favour already done) SHALL be true for whoever did it and for whoever only reads of it, wherever they stand: it names the thing it speaks of, and it says "you" only of what holds for each reader. A line about teammates SHALL hold for one and for several, or be chosen by how many there are. With exactly 1 player, offline, the same texts are shown and hold too.

#### Scenario: Far from the suitcase
- **GIVEN** a host and a client on the same cay, the client's player at the mother-in-law's suitcase and the host's on another beach
- **WHEN** the client picks the food
- **THEN** both read that it was in the mother-in-law's suitcase, and neither is told that they took it

#### Scenario: Solo at the line for water
- **GIVEN** exactly 1 player, offline, who waits in the line
- **WHEN** the turn comes
- **THEN** the line says that the turn came and what it gave

### Requirement: A run read on two screens
The project SHALL hold a scene that plays a whole run of two friends in two processes, the host's and the one that joins, and writes for each screen every text it shows, in order, with the second of the run and who says it, and a tool that starts both and writes the two on one page. It SHALL take the run's seed, each screen's language, the bot's policy, and the island on which the friend joins or leaves. It is for reading by hand and is not part of the game that is shipped. With exactly 1 player there is `screen_diary.tscn`.

#### Scenario: One text, one row
- **GIVEN** a goal on screen whose count goes from 0/3 to 1/3 while it stays
- **WHEN** the diary is written
- **THEN** it holds that goal once

### Requirement: Two crabs beside one friend
A crab that comes up beside a living player, or is brought there when left behind, SHALL stand on a side of them where no other crab stands, while there is one it can walk on, so that each crab is seen. A solo player has no crab.

#### Scenario: Both watch the same friend
- **GIVEN** two dead teammates who watch the same friend, who stands still on a beach
- **WHEN** both press the crab's key
- **THEN** one crab comes up at the friend's right and the other at their left, on every peer
