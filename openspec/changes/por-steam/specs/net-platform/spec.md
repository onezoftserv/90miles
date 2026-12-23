## MODIFIED Requirements

### Requirement: Platform backend
The game SHALL reach other players only through one active platform backend, which hosts, joins, leaves its platform session and reports join requests from outside the game, and hands the game a multiplayer peer without ever setting one itself. ENet is the default, and the only backend of the plain copy and of the phone: it hosts on a UDP port (7777 by default) and others join by IP. The Steam copy has a backend of its own with the whole of ENet's inside it ("The Steam copy's backend"). Solo uses no backend: it runs on the offline peer, asks the backend for nothing, and works even when the backend failed to start.

#### Scenario: ENet by default
- **GIVEN** a build with no platform feature tag
- **WHEN** the player hosts from the title
- **THEN** the session listens on UDP port 7777 over ENet, and a client joins it by IP

#### Scenario: Solo without a platform
- **GIVEN** exactly 1 player, offline, and a backend that failed to start and refuses to host and to join
- **WHEN** the player picks "Jugar a solas"
- **THEN** a run starts with one player on the offline peer, no network port is open, and the backend received no host, join or leave call

#### Scenario: Transport stays in the seam
- **GIVEN** the game's scripts under `res://scripts` and `res://scenes`
- **WHEN** the seam scan runs
- **THEN** no script outside `res://scripts/net/` names `ENetMultiplayerPeer` or a platform peer class, calls `NetPeers.create_server`, `NetPeers.create_client` or `NetPeers.bound_port`, or calls `IP.get_local_addresses`

### Requirement: What the platform hears of the party
While hosting, the game SHALL tell the backend how the party stands each time one of these changes, and only then: seats taken, seats in all, the island they are on (0 in the lobby), the day (0 in the lobby), and the kind, date and `run_id` of the trip (0, 0 and 0 when the game does not tell kinds apart). A friend who dropped, or whose phone took them away, does not take a seat until they are back. ENet does nothing with it.

#### Scenario: From the lobby to the second island
- **GIVEN** Yuni hosting in a copy with a platform
- **WHEN** Papo joins, the trip begins, a day passes and they land on the second island
- **THEN** the backend was told five times, the lobby included, and the last says 2 of 4, island 2, day 2

#### Scenario: A friend's phone rings
- **GIVEN** Yuni and Papo in a run, in a copy with a platform
- **WHEN** Papo's phone stops his game, and lets it go on by the same line
- **THEN** the backend is told 1 of 4, and then 2 of 4

#### Scenario: Exactly 1 player
- **WHEN** one offline player plays a run
- **THEN** the backend is told nothing

### Requirement: Failure reasons
Every failed host or join SHALL carry one reason (unreachable, timed out, full, not found, platform unavailable, not signed in, no privilege, port unavailable, host left, invalid target, unsupported, version differs, build differs, name unknown, join dropped, a house's address, no answer from outside, nobody called back, put out, no answer from whoever sent the invitation, or one of the six below). A way in that failed carries one too, and one that stopped by itself is lost. Screens show the reason's line from `net_backends.tres`, Spanish first with English beside it; one with no reason shows "No se pudo conectar.". Solo cannot fail this way. The lines of the last two changes:

| Reason | Español | English |
| --- | --- | --- |
| `NO_ANSWER_INVITED`: nobody answered a join that is not by address | Quien hospeda no contesta. Mira si la partida sigue abierta y pide otra invitación. | The host is not answering. Check that the game is still open and ask for another invitation. |
| `WAY_LOST`: a way in stopped by itself | Una de las entradas se cerró sola. | One of the ways in closed by itself. |
| `PLATFORM_CLOSED`: Steam is closed, is not there, or did not answer | Steam no responde. | Steam isn't responding. |
| `PLATFORM_NOT_OURS`: Steam is there and does not let the game in, most likely because this account does not own it | Steam no le da paso al juego. Ábrelo desde tu biblioteca, con la cuenta que lo tiene. | Steam isn't letting the game in. Start it from your library, with the account that owns it. |
| `PLATFORM_OLD`: Steam itself is out of date | Steam tiene que actualizarse. Ciérralo, ábrelo y abre el juego otra vez. | Steam needs to update. Close it, open it, and start the game again. |
| `PLATFORM_STUCK`: Steam is there and could not make the connection | Steam no pudo hacer la conexión. Cierra el juego, ábrelo y prueba otra vez. | Steam couldn't make the connection. Close the game, open it and try again. |
| `HOST_NOT_LISTED`: the host has to be found through the friends list, and is not on it | Quien hospeda no está en tu lista de Steam: pídele una invitación a alguien que esté dentro. | The host isn't on your Steam friends list: ask somebody who's already in for an invitation. |
| `TOO_MANY_TRIES`: Steam wants a pause between tries | Demasiados intentos seguidos. Espera un momento y prueba otra vez. | Too many tries in a row. Wait a moment and try again. |

#### Scenario: ENet wording kept
- **GIVEN** UDP port 7777 already taken on the machine
- **WHEN** the player picks "Hospedar partida"
- **THEN** the title stays and its panel says port 7777 could not be opened and to close the other game

#### Scenario: Full session
- **GIVEN** a backend that refuses a join because the session is full
- **WHEN** the player joins
- **THEN** the join screen says "La partida está llena: ya van cuatro. Cuando alguien se baje, prueba otra vez." and the game is offline

#### Scenario: Every reason has a line
- **GIVEN** the shipped table
- **WHEN** each reason other than none and cancelled is looked up
- **THEN** it has a non-empty Spanish line and an English line

#### Scenario: Lost before getting in
- **GIVEN** a client still on "Conectando…"
- **WHEN** the host goes away
- **THEN** the join screen says the connection was cut and "Conectar" tries again

#### Scenario: The house's address from another house
- **GIVEN** a host's address such as 192.168.0.20 and a player whose computer is on no network like it
- **WHEN** the join times out
- **THEN** the join screen says that address only works inside the host's house and which invitation to ask for

#### Scenario: A public address with the router closed
- **WHEN** a join to a public address on port 7780 times out
- **THEN** the join screen says that, with the game open and today's invitation, it is the router or the Windows of the host's house, and that there is "Toc, toc", or UDP port 7780 for the host to open by hand

#### Scenario: Nobody called back
- **GIVEN** a friend waiting with "Toc, toc"
- **WHEN** the wait ends and the host's game never called
- **THEN** the line says that ten minutes went by and the message is no good now, to ask the router before the next one if the host had pasted it and both addresses are today's, and that between some houses it cannot be done

#### Scenario: Put out of the group
- **GIVEN** somebody whom this host put out earlier in the evening
- **WHEN** they join again
- **THEN** the join screen says that whoever hosts put them out and that they cannot come back into this game, and the game is offline

#### Scenario: Exactly 1 player, offline
- **GIVEN** exactly 1 player who plays alone
- **WHEN** their run starts
- **THEN** no reason is set and no line of the table shows

#### Scenario: An invitation nobody answers
- **GIVEN** a copy with a platform and a target of the platform's
- **WHEN** the join times out
- **THEN** the join screen says that whoever hosts does not answer, and nothing about an address, Windows or a router

## ADDED Requirements

### Requirement: An installed peer is let go by its request
A host or join request SHALL keep no reference to its peer once the peer is installed. After the party is left or lost nothing of the game SHALL hold the old peer, though the request itself is kept for the way back. The same peer offered twice SHALL neither be closed nor installed again. It is so on every backend. Solo makes no request.

#### Scenario: Nothing holds the old peer
- **GIVEN** a party joined through the shell on ENet, and a weak reference to its peer
- **WHEN** the host is lost and the join screen offers the way back
- **THEN** the old peer is gone from memory, and "Volver a entrar" still knows where to go

#### Scenario: Exactly 1 player hosting, twice
- **GIVEN** exactly 1 player who hosts, goes back to the title and hosts again
- **WHEN** the second peer is made
- **THEN** the first one is no longer in memory

### Requirement: The Steam copy's backend
In a copy built with the feature `steam` the backend SHALL ask the game's one link with Steam (`SteamLink`, of `la-copia-de-steam`) whether Steam is there, why not, and whose account it is. It never starts Steam nor runs its callbacks. It also needs the class `SteamMultiplayerPeer`: with none, or with one that cannot say the account behind a number (another add-on has a class of that name), its way is failed as if Steam were closed.

Once the link says yes, and before it hosts or joins, it SHALL set how long Steam's lines last, 15 s while calling and 30 s once connected, and ask for Steam's relay to be made ready. Whatever Steam answers, hosting and joining by address work, and the game never waits for Steam to open, to play or to save.

| The link's `state` | The way is |
| --- | --- |
| `READY` | ready |
| `CLOSED`, or `NONE` (no add-on) | failed, `PLATFORM_CLOSED` |
| `OLD` | failed, `PLATFORM_OLD` |
| `REFUSED` | failed, `PLATFORM_NOT_OURS` |

A player alone SHALL be told nothing of this, and for them this backend asks Steam for nothing else.

#### Scenario: Exactly 1 player, Steam closed
- **GIVEN** the Steam copy, offline, with Steam closed
- **WHEN** exactly 1 player picks "Jugar a solas", plays and leaves for later
- **THEN** the run starts, is kept and is gone on with as in every copy, and no screen names Steam

#### Scenario: Exactly 1 player, Steam open
- **GIVEN** the Steam copy with Steam open
- **WHEN** exactly 1 player plays a run alone
- **THEN** no lobby is asked for, no peer of Steam's is made, and the peer is the offline one

#### Scenario: The limits come first
- **WHEN** the backend starts with Steam open
- **THEN** both limits are set before any lobby is asked for and before any peer is made, and a "no" to either is written in the log and stops nothing

#### Scenario: Another add-on's class
- **GIVEN** a class `SteamMultiplayerPeer` without `get_steam_id_for_peer_id`
- **WHEN** the backend starts
- **THEN** its way is failed with `PLATFORM_CLOSED` and the address works

### Requirement: A lobby for the party
Hosting in the Steam copy SHALL open Steam's way and no other. It leaves any lobby this computer is still in, asks for one that friends and whoever is invited can enter, with room for 5, and only when it has it begins to listen for callers; then it writes in the lobby what the table says, and the way is open. The fifth place is for an account Steam still counts after its game crashed. The session seats 4.

- With Steam not started, or with no line to its servers (`NOT_SIGNED_IN`), nothing is asked and the address SHALL open by itself, in the same press.
- No answer in 10 s, or a no, SHALL fail the way, and the party goes on. 15 (this account may not play the game) is `PLATFORM_NOT_OURS` and opens the address by itself too. With the others whoever hosts opens it with its button: 25 is `TOO_MANY_TRIES`, the rest and silence are `PLATFORM_CLOSED`. A peer that cannot listen is `PLATFORM_STUCK`, and its lobby is left.
- While the party lasts, a lobby that failed SHALL be asked for again every 30 s and when Steam says that its line is back. So SHALL one that Steam lost in the middle of a party: whoever is already in plays on.
- If Steam is closed in the middle of a party, its way SHALL be lost (`WAY_LOST`) and nothing more is asked of it. Whoever came by address plays on, whoever came by Steam is gone as with any line that drops, and the address's button is there.
- A lobby that arrives when nobody hosts any more, or when the party has one, SHALL be left at once.
- However the party ends for this computer, it SHALL leave the lobby. Closing the peer does not do it.

| In the lobby | What it holds, always as text |
| --- | --- |
| `host` | the Steam id of whoever hosts |
| `hello` | the same hello that two copies say when they meet ("Versions meet before the session") |
| `taken`, `seats`, `island`, `day`, `kind`, `date`, `run_id` | what the game last told the backend |
| `answers` | for each account that has asked to come in, its number and the answer ("Coming in by the lobby") |

No name of a player and no player id goes in it. Solo makes no lobby.

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player in the Steam copy with Steam open
- **WHEN** they pick "Hospedar partida"
- **THEN** the lobby screen shows at once, Steam was asked for one lobby, for friends and with room for 5, its data names them as host with 1 of 4, nothing listens on UDP port 7777, and going back to the title leaves it

#### Scenario: Steam says nothing
- **GIVEN** a Steam that never answers when asked for a lobby
- **WHEN** 10 s pass
- **THEN** the way is failed with `PLATFORM_CLOSED`, the lobby screen says so and offers the address, and "Empezar viaje" starts the trip

#### Scenario: The answer comes late
- **GIVEN** a player who hosted and went back to the title before Steam answered
- **WHEN** the lobby arrives
- **THEN** it is left at once and no friend can enter it

#### Scenario: Steam's line comes back
- **GIVEN** a run with Papo in by Steam, and a lobby that Steam no longer counts the host in
- **WHEN** Steam says that its line is back
- **THEN** a new lobby is made with the same data, Papo's line was never touched, and somebody else can come in by it

#### Scenario: Steam is closed in the middle of a run
- **GIVEN** Yuni hosting a run, with Papo in by Steam and Dayana by address
- **WHEN** Yuni closes Steam and leaves the game open
- **THEN** the run goes on, Dayana plays on, Papo's body waits as after any drop, and Steam is asked for no other lobby

### Requirement: Coming in by the lobby
A join through Steam SHALL go in this order, and any step that fails leaves the lobby it had entered:

1. Leave the lobby this computer is still in, and enter the party's.
2. See that the party is there: the lobby names a host, and that host is its owner. When a host leaves, Steam gives the lobby to somebody else and its data stays. Data that is not there yet is waited for up to 3 s.
3. Compare the two hellos, before any line is opened. A copy of another version never knocks, so whoever hosts hears nothing of it; the friend reads which of the two has to update.
4. Write beside its own name in the lobby a new number, never one it used before.
5. Wait for the host's answer to that number: come in, or a reason.
6. Call the host, once, and hand over the peer. It never calls everybody in the lobby.

The host SHALL answer each new number: `PUT_OUT` for somebody put out, `FULL` with no place left, unless somebody's body waits or that account is of somebody still aboard, and otherwise to come in. If the host still holds an old line of that account, it SHALL hang up on it first and answer at its next frame, when the session has heard that the old line is gone. So a game that crashed is back at once, and a body that waits is never behind a full party.

Steam's 15 s cover all six steps; from the moment the host's computer answers, "Join timeout" goes on. An answer of Steam's for a join given up SHALL do nothing but leave that lobby.

| What came | Reason |
| --- | --- |
| No line to Steam's servers | `NOT_SIGNED_IN` |
| Steam's answer 2, or step 2 fails | looks for the host ("The host lost, and the way back"); with no host known, `NOT_FOUND` |
| 3: neither a friend nor invited | `HOST_NOT_LISTED`, or `NO_ANSWER_INVITED` when the host is known and on the list |
| 4 | `FULL` |
| 6, 7, 8 or 9 | `NO_PRIVILEGE` |
| 15 | `TOO_MANY_TRIES` |
| 5, 10, 11 or any other | `UNREACHABLE`. With 10 and 11 somebody inside has blocked this account, or the other way round, and the game does not tell on anybody |
| Step 3 fails | `VERSION_DIFFERS` or `BUILD_DIFFERS`, as by address |
| The host's no | the reason the host wrote; one this copy does not know is `JOIN_DROPPED` |
| The peer cannot call | `PLATFORM_STUCK` |
| 15 s | `NO_ANSWER_INVITED` |

Solo joins nothing.

#### Scenario: Papo comes in
- **GIVEN** Yuni hosting by Steam, alone, and Papo's game with an invitation
- **WHEN** he joins
- **THEN** his game made one call, to the account the lobby names, and he is in Yuni's lobby with a number of 2 or more

#### Scenario: Another version
- **GIVEN** a host on 0.1.900 and a friend on 0.1.863, and neither names the other
- **WHEN** the friend joins
- **THEN** the join screen names both versions, no call was made, and the friend's game is out of the lobby

#### Scenario: Back before the host noticed, in a full party
- **GIVEN** a party of four with Papo in by Steam, whose game closes suddenly
- **WHEN** it comes back 5 s later, with the host still holding the old line
- **THEN** the host hangs up on the old one, answers, and Papo has his body again

#### Scenario: Nobody moves in the host's game
- **GIVEN** a host whose game is stopped
- **WHEN** a friend joins and 15 s pass
- **THEN** the join ends with `NO_ANSWER_INVITED` and the friend's game is out of the lobby

#### Scenario: The host left, others stayed
- **GIVEN** a lobby that Yuni hosted and left, whose owner is now Dayana, and Yuni with no party open
- **WHEN** a friend of Yuni's enters it by an old invitation
- **THEN** nobody is called, the lobby is left and the join screen says that the game no longer exists

#### Scenario: Given up
- **GIVEN** a join that waits for Steam
- **WHEN** the player picks "Volver" and Steam answers afterwards
- **THEN** that lobby is left at once and the title stays as it is

#### Scenario: Exactly 1 player hosting, and nobody comes
- **GIVEN** exactly 1 player hosting by Steam
- **WHEN** somebody enters the lobby and goes away without calling
- **THEN** nothing changes for the host, and the next friend comes in

### Requirement: Who may call the host
Being hidden is all a lobby does: whoever owns the game and knows an account can call it. Before the versions meet, and before the session hears of anybody, the host SHALL see which account is behind each new line of Steam's and hang up on one that is not in the lobby, that was not told to come in, or that already has a line. The host's party never sees them and nothing they sent is read. The way by address is not asked this.

A friend's game listens too, though it hosts nothing. It SHALL refuse callers from the moment it calls. A number other than the host's that shows up all the same SHALL never be told a version. Before the friend is in, it ends the join as `JOIN_DROPPED`; afterwards only that line is hung up on. Solo has no line to call.

#### Scenario: Not in the lobby
- **GIVEN** Yuni hosting by Steam and an account that is not in her lobby
- **WHEN** it calls her game directly
- **THEN** it is hung up on, her lobby shows nobody new and no line about it, and Papo, who was told to come in, comes in

#### Scenario: Put out, with a copy that calls anyway
- **GIVEN** somebody put out who is still in the lobby
- **WHEN** their game calls without waiting for an answer
- **THEN** it is hung up on before the versions meet

#### Scenario: Somebody calls a guest
- **GIVEN** Papo in Yuni's party
- **WHEN** a line with the number 7 shows up in his game
- **THEN** that line is hung up on, he plays on, and his game still takes only Yuni's as the host's

#### Scenario: Exactly 1 player hosting, called by a stranger
- **GIVEN** exactly 1 player hosting by Steam, in a run
- **WHEN** an account that is not in the lobby calls twenty times
- **THEN** their run goes on, no body appears and no place is taken

### Requirement: The host lost, and the way back
A friend's game SHALL take the host for lost by any of these: the peer says so; the host's own line is gone or closed while the peer still says it is connected, and then the game closes the peer itself; or, in a run, the 30 s of silence after which every friend hangs up. That the host is no longer in the lobby is not one of them, because Steam's servers can lose somebody who is still playing. Then it SHALL leave the lobby.

The way back SHALL try the same lobby and, when that party is gone, look for the host among the account's friends: the lobby they are in now, in this same game, if it names them as host. It SHALL look once for each press. A host who is not on the friends list is `HOST_NOT_LISTED`; one who is and has no party open is `NOT_FOUND`, and whoever lost that host reads then what they read by address ("A host who has not opened yet"), that whoever hosts does not answer, to press "Conectar" again if the game is still open and to wait if it closed. Solo has no host to lose.

#### Scenario: The host opens again
- **GIVEN** Papo, whose host Yuni closed the game and hosts again
- **WHEN** he presses "Volver a entrar"
- **THEN** he is in her new lobby, with no new invitation

#### Scenario: A friend of a friend
- **GIVEN** Dayana, whom Papo brought, and who does not have Yuni on her list
- **WHEN** Yuni opens again and Dayana presses "Volver a entrar"
- **THEN** she reads that whoever hosts is not on her Steam list and to ask for another invitation, and with one she comes in

#### Scenario: Not open yet
- **GIVEN** Papo, who lost his host Yuni; she is on his list and is not hosting
- **WHEN** he presses "Conectar"
- **THEN** he reads "Quien hospeda no contesta. Si la partida sigue abierta, dale a «Conectar» otra vez ya. Si se cerró, espera a que la abra."

#### Scenario: The peer keeps quiet
- **GIVEN** a peer of Steam's that goes on saying that it is connected after the host's line is gone
- **WHEN** the next frame comes
- **THEN** the lost-host screen shows once, and the lobby was left

#### Scenario: Exactly 1 player left hosting
- **GIVEN** a host whose friends have all left
- **WHEN** they go on alone
- **THEN** their lobby stays open with 1 of 4, and a friend can come back

### Requirement: Invitations from Steam
An accepted invitation and "Join game" on Steam's friends list SHALL reach the game as any join from outside ("Join requests from outside the game"): with the game open, from what Steam tells it; with the game closed, from the words Steam opens it with, `+connect_lobby` and a whole number above 0, whether they come on the command line or are asked of Steam. The same lobby read in both places is one invitation. A lone word, or one that is not such a number, SHALL be ignored. `--connect=` goes on working, and gives way to an invitation of Steam's.

An invitation SHALL carry who sent it, by the name Steam has, and who hosts when this copy knows it: Steam does not say, but the game is in that lobby, was in it, or has looked at it. So one to the party the player is in or hosts is known as such. Looking at a party ("A look before asking") SHALL read its lobby without entering it: no such lobby, or one with no host, is gone; with no answer from Steam it cannot tell.

#### Scenario: The game was closed
- **GIVEN** the Steam copy started with `+connect_lobby 109775241234567890`
- **WHEN** the title shows
- **THEN** the join screen is already connecting to that lobby

#### Scenario: Exactly 1 player, in a run of their own
- **GIVEN** exactly 1 player in a solo run
- **WHEN** they accept Yuni's invitation in Steam's window
- **THEN** the game asks «¿Dejar este viaje y unirte a Yuni?», and nothing was entered or opened yet

#### Scenario: Invited to their own party
- **GIVEN** a host in their own lobby
- **WHEN** an invitation to that lobby comes
- **THEN** nothing happens

#### Scenario: A damaged word
- **GIVEN** the game started with `+connect_lobby hola`
- **WHEN** the title shows
- **THEN** it is the title, with no join and no message
