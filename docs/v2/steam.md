# v2: playing through Steam

Plan of 2026-12-22, read again against the code on 2026-12-23, when the changes for joining were written ("Through Steam" in `docs/v2/README.md`). Nothing here is built, no account was opened and nothing was paid. Each part, except change 0, is an OpenSpec change to build when v2 starts (after v1 on Windows and 1.5 on Android). Where this page and a change differ, the change is right. It replaces "Deferred to the Steam change (v2)" in the design of `net-platform-seam` and answers its questions Q3 to Q7. Score tables are planned with the daily in `docs/v2/daily-seeds-challenges.md`; the two plans agree.

**In short.** Steam solves the worst part of playing together: today the friend in another house needs an address, and an open port in one of the two routers or a "Toc, toc" sent back to the host, and some pairs of houses have no way in. On Steam the host presses "Invitar amigos" and the friend accepts. No router, no address, no server of ours. It costs $100 once and nothing a month, and Valve keeps about 30% of each sale. Phones cannot be Steam players, so the host can also open a second way in, by address, beside the first. One small thing should change before v1 goes out, because the copies already handed out can never learn it: which versions of the game may play together ("What v1 has to change"). It goes in v1 unless the owner says no.

| | What it brings | Verdict |
| --- | --- | --- |
| **Invitations and Steam's own network** | A friend in any house joins with one press | The reason to do it |
| **Two ways into the same party** | Steam friends by invitation, a phone or a copy from elsewhere by address | Yes. Tried with two addresses in a throwaway copy; Steam's own way in is still to try, and if it fails the host picks one way at a time |
| **Achievements** | 27, all possible alone, most of them granted from what v1 already keeps | Yes |
| **Score tables for the daily** | Friends first | Yes, one small piece |
| **"Isla 3, día 4" in the friends list, the player's name, a pause when Steam's window opens** | Small and cheap | Yes |
| **The profile on two computers (Steam Cloud)** | Keepsakes follow you | Yes, last, because two copies must be merged and not one thrown away |
| **Steam Deck's "Verified"** | The game already meets most of it | Ask for the review, fix what it says |
| Trading cards, Steam's copy protection, voice, public list of games, Steam's own control layouts, Remote Play | | No |

![Sketch of the new screens, drawn outside the game](steam.png)

## What the owner has to do, and what it costs

| When | Step | Cost |
| --- | --- | --- |
| At least a month before the first test with friends | Open the Steamworks account as a person ("Sole Proprietorship") with the **legal name**, and read and sign its two agreements | Free |
| Same day | Pay for the app and get its number | **$100** (sales tax may be added in some countries), not refundable. Valve gives it back once this game has earned $1,000 in Steam's shop |
| Right after | Give a bank account in that same name, the tax form and the identity check. The tax check takes 2 to 7 working days; new partners were waiting longer in November | Free |
| Next | Make the free test app (Steam Playtest). It has its own number, a small page of its own and a build review. Keys for testers can be asked for only 3 weeks after the app number exists; until then a tester can be added as a user of the account. The real page does not have to be public | Free |
| When testing | A second computer and a second person whose Steam account has spent $5 in Steam's shop. For one evening near the end, three more people with their computers, a phone, and one new account that has spent nothing | $5 for each account that is new and has to invite |
| A month or more before release | Publish the "coming soon" page: covers, five pictures of 1920×1080, a trailer of the game being played, and the text in English as well as Spanish. Send it at least 7 working days before it should be up (the review takes 3 to 5) and before the build. It must be up at least 2 weeks, and 30 days must pass from the payment | Free. The tool being made for v1's release page makes the pictures and the trailer |
| Same time | Answer the content form: AI was used for art, sound, texts and translation; swearing, cartoon violence, death, alcohol and drugs appear, with a note on where to find them. After approval it can only be changed by asking Valve | Free |
| Release | Send the build with a note telling Valve's testers how two of them play together (one invites the other from the lobby). Reviews took up to 12 working days in November. Then press the button | Free |
| Every update | Press "make public" and confirm on the phone | Free |
| After release | Valve pays in US dollars by the 30th of the next month, and may wait until $100 is owed. The tax form decides whether US tax is kept back | Whatever the bank charges to receive it |

**Every month: nothing.** Of each sale Valve keeps a part, 30% by every report we found; the exact figure is in the agreement the owner signs.

**Steam's fair.** Next Fest is June 14 to 21, 2027 (February's was cancelled; the next is in October). A game gets one in its life, before it is out on Steam. **Our advice is not to plan around it.** June would put Steam ahead of Android: account by mid-March, page and registration by April 25, a demo by May 17 and joining that works by early May. And the demo may not be of "existing content available to customers", which v1 will be if it is already out elsewhere. If the fair matters, ask Valve about that **before v1 goes out**, by the ticket link on its help page (the page does not say whether an account is needed, and finishing the account costs the $100). Afterwards the answer cannot change anything.

## The owner's choices

Each has a default, which is what the plan assumes if nothing is said.

1. **When to open the account and pay the $100.** Default: when 1.5 is out. Earlier only makes sense for the fair, or to gather people who want the game while v1 is out.
2. **Free or paid on Steam.** Default: paid and cheap on Steam (about $6), and free without Steam: the same complete game, the same version on the same day. So Steam's buyers pay for the invitations, the score tables and automatic updates. At $6 the $100 comes back after about 170 copies. The other two ways are free on both (the $100 never comes back, and Valve gives no keys by default) or paid on both (nobody in Cuba could pay). We found no rule of Valve's against a cheaper or free copy elsewhere, only against cheaper *Steam keys*; read the agreement for this before signing.
3. **A small server so phones always get in with a code**, about $5 a month and somebody who looks after it. Default: no, until 1.5's testers say how often a phone stays out ("Playing with somebody on a phone").
4. **The name the public sees.** Valve deals with the owner's legal name. Default: a studio name on the page. **Which one is for the owner to say**, any time before the "coming soon" page. We did not find it confirmed that Valve allows it, so nothing is published until the owner has seen the page and said yes.
5. **Who answers players** once it is on sale. Default: an address made for the game, never the owner's own, with messages and reviews read once a week. We draft, the owner sends.
6. **The names of the 27 achievements**, in the table under "Achievements". Default: as written there. Any of them can be swapped.

**The work** is nine parts. Most of it can be built before the account exists. The shortest version worth having is invitations, tested by real people in two houses (changes 1 to 5, then 8).

**Everything below is for whoever builds it.**

Words: a **lobby** is Steam's meeting room, where invitations point to. The **backend** is the script that knows one way of connecting (`NetBackend`); a **way in** (`way` in the code) is one way into the host's game. The code already uses "door" for something else, the port a friend knocks from (`FriendDoor`). The **stamp** is a short sum of the network messages and the names of the content; two copies compare it, after their version, to know they are the same (`NetVersion`). The **serie** is the daily's number that says two copies deal the same islands, and **la cola** is the daily's score table. The **app number** is what Valve gives a game when the $100 is paid.

## Scope of v2, in building order

| # | Change | Size | Needs Steam |
| --- | --- | --- | --- |
| 0 | *Before v1 goes out:* a newer copy can say which older releases it may meet, and v1 believes it ("What v1 has to change"). Built: `nos-entendemos` | S | No |
| 0b | *With the first release that wants to name an older one:* `check.py new.zip --with old.zip` already plays a whole run between the two, each hosting once, and compares the journey, the set pieces and the stamp each one works out by itself. Left: the rest of the list below, which somebody reads in the changes between the two commits | S | No |
| 0c | *Before v1 goes out:* a proof of who you are that no host can use elsewhere. Built: `la-firma` | M | No |
| 1 | The seam learns to invite, in two changes: `sacar-del-grupo` ("Sacar del grupo") and `mas-de-una-entrada` (several ways into one party, lines for each way, the last friend or address remembered) | M and L | No |
| 2 | `te-invitan-a-otra`: an invitation in the middle of something (Q3). And `lo-dicho-tarde`: the four leftover messages of Q5 | M and S | No |
| 3 | `la-copia-de-steam`: the Steam copy, how it is made, checked and sent, and the one place in the game that starts Steam | L | Only to send it |
| 4 | `por-steam`: `SteamBackend`, with lobby, host, join, invitations, Steam closed | L | Not to build it. To try it, two accounts on two computers |
| 5 | `tu-gente-en-steam`: "Unirse" with friends playing, name, friends list text, pause | M | Not to build it. To try it, two accounts |
| 6 | `los-logros`, in every copy, and `logros-en-steam`, their copy there | L and M | Only to see the second work |
| 7 | `la-cola-en-steam`: the daily's table on Steam (after the ten changes of the daily) | M | One evening before writing it, and to see it work |
| 8 | Two houses, the list by hand, with real people; a Deck | M | Yes, and people |
| 9 | `dos-casas-una-libreta`: one profile on two computers | L | Yes, and two computers |

S, M and L are small, medium and large. 1 to 6 and 9 can be built and tested without an account, with a pretend Steam. So v2 can start before the owner has one.

## Playing together

### What the player sees

The picture is a first sketch of what is new. The screens are described in the changes, and they differ from it: the lobby stays the raft with the names under it, putting somebody out is one button below it and not one on each row, "Me quedo" is on the left, and the word is "quien hospeda".

1. **Host.** "Hospedar partida" opens the lobby as today, with one new button: **"Invitar amigos"**. It opens Steam's own list of friends. If Steam's window cannot open, the game shows its own list of friends, those who are playing something first, and sends the invitation itself. A friend can come in halfway too: in the run menu today's "Invitar" opens, in the Steam copy, on a first page with the ways in, "Invitar amigos" and "Abrir también por dirección", and today's page comes after it.
2. **Join.** Accepting the invitation is all, when you are not in the middle of something (Q3). If the game is closed, Steam opens it and it goes straight in. **"Unirse"** also lists the friends who are playing now ("Robertico · Por salir, 2/4"), so nobody needs an invitation, nor Steam's window, nor a keyboard. A party that is full, or one whose copy cannot meet yours, shows greyed out and says why before connecting.
3. **By address, as today.** The host presses "Abrir también por dirección" and the lobby shows the address, "Copiar invitación" and "Desde otra casa". Once open the button reads "Cerrar la entrada por dirección", here and in the run menu. It is not open by default, because opening it makes Windows ask about the network. The join screen keeps its field for an address or a pasted invitation.
4. **Alone.** Nothing changes. The game starts, plays and saves with Steam closed, offline or absent, and it never waits for Steam.

### The questions that were left open

| | Answer | Why |
| --- | --- | --- |
| **Q3.** An invitation arrives in a run | **Ask.** Alone: "¿Dejar este viaje y unirte? Se guarda, pero al volver empiezas en la orilla de esta isla, sin lo que hiciste ni encontraste en ella." A host is told the same and that the others go out. A guest reads the same lines as when they leave by the menu: who leaves standing and free keeps their part in the host's trip, with what they carried, that evening or another day; only the caught, the fallen and those in their last stand lose it (`el-que-se-va-primero`). Alone, the game stops while it asks. In a group nothing is put over the game: one line says who invites you, and the question is the first thing in the run menu. The focus is on "Me quedo" | Runs can be kept since `la-pausa-larga` and `seguir-juntos`, so accepting costs what was done on this island and no longer the run. Today the invitation is kept without a word (`GameShell._can_take_outside_join`), which looks broken |
| The same, where the run cannot be put down | Say why, keep it, and ask when it can. The lines are in `te-invitan-a-otra`, one for each refusal, because in a group it may be somebody else who is at sea, caught or on the ground. Being chased is not one of them. A guest is always asked, because the run is not theirs to keep. If the disk refuses the save, say so and stay | The same refusals as "Guardar y salir" (`RunSaveKeeper`; in a group `PartySaveKeeper`, for anybody in it) |
| The same, in a lobby | "¿Salir de este grupo y unirte al otro?" | There is no trip to keep yet |
| The same, on Recuerdos, Controles or the summary of a trip alone | Go straight in | Today those screens keep it in silence too, and there is nothing to lose there |
| The same, on a group's summary | The lobby's question | The group is still together, waiting for the host's "Otra vez". Once the host has left, it is like the summary of a trip alone |
| The same, after losing the host in a run | If the invitation is to that same party, go straight in. If it is to another, say that your balsero may still be waiting (not when the host put the trip away), and ask | The way back is on that screen, for 90 seconds |
| **Q4.** Steam is closed, or its account does not own the game | **Open by address and say it**: "Steam no responde. Por ahora, tu gente entra con la dirección." Joining by address works too. Never in silence, and alone nothing is said | The Steam copy carries today's way whole. Today a backend that fails to start refuses every join, an address included (`NetManager.request_join`). Starting Steam tells the cases apart: 2, it is closed; 1, most likely an account without the game (reported, #926); 3, Steam itself is out of date |
| **Q5.** Player intents sent "unreliable, in order", which Steam turns into reliable | **Solved for walking and swimming** by `intent-delivery` (2026-11-15). **Four** messages still use that mode, two of them since `de-cangrejo` (2026-12-22): `receive_steer` (`crossing.gd`), `receive_spots` (`heavy_loads.gd`), and `show_crabs` and `request_walk` (`cangrejos.gd`), the last one from a player. `lo-dicho-tarde` makes them loose, gives each a number and drops the late ones | On Steam a lost one would hold up the ones behind it |
| **Q6.** Test app number or our own | **Our own**, from the first test with a friend. Valve's public test number (480) is only for the first hour on one desk | With 480 the friend sees "Spacewar" and the invitation cannot open our game |
| **Q7.** Who can find a party | **Friends only**, plus whoever is invited. No public list | Four people who know each other. A public list needs passwords, names to police and somebody to answer. Don't Starve Together has a friends-only setting too (`docs/REFERENCE_DST.md`) |

Rules around Q3:

- **Look before asking.** The game reads the friend's lobby without entering it (`requestLobbyData`). Full, gone or a copy that cannot meet yours: it says that and asks nothing, so nobody leaves a trip for a shut door. A full party you were already in is not shut to you ("Refusing", below). If Steam does not answer in a few seconds, it asks anyway and says it could not check.
- **The daily** (`lo-que-toca-al-grupo` has the exact rules and is right where this differs). If the friend's trip is today's daily, the game always asks first, from the title and from "Unirse" too. Already begun: joining spends your try and gives you no row; if you already played today's, the game says so and does not go in. Still in the lobby: your try is spent when the trip starts, and if you already played today's, the trip counts for nobody. If your copy deals other islands (another serie), it says so and does not go in. If yours is the daily, it says that going back counts as another sitting, and that after today it is not on the table.
- **Several invitations.** One to the party you are in, or to your own, does nothing. The question keeps the target it was asked about (today the newest silently replaces it). A second one waits and is asked after "Me quedo"; a third takes the second's place.

### Who may come in, and who may not

- **The lobby hides the party; it does not guard it.** Anybody who owns the game and knows the host's Steam id can call the host directly, and the add-on, in the source we read, lets them in without looking at the lobby. The published fault of 4.23.2 confirms it. So the host asks who is calling (`get_steam_id_for_peer_id`) and hangs up on whoever is not in the lobby, before the version hello. It takes 4 connections at most, as by address. A friend's copy listens too, so it refuses every caller of its own.
- **Friends of friends.** Valve's notes say that whoever is in a friends-only lobby can invite their own friends. Whether those friends also get in without an invitation is by-hand case 14.
- **"Sacar del grupo"**, for whoever hosts, in the lobby and the run menu. It asks first ("¿Sacar a Yuni del grupo?") and there is no vote. Hanging up is not enough: today whoever is cut off is offered "Volver a entrar" and can take their body back, even with the party full, and Steam has no way to put somebody out of a lobby without a server of ours. So the game does it. Their body leaves at once and what they carried stays, on the ground or, at sea, with whoever is aboard; their id, their key and their Steam account are refused by every way in until whoever hosts goes back to the title, and they are not in the kept trip; their screen reads "Quien hospeda te sacó del grupo." with no "Volver a entrar", and their copy leaves the lobby by itself. By address, a reinstalled copy looks like somebody new; the remedy there is to shut that way in.
- **Going back in after a crash.** The add-on, in its source of August 2025, allows one line per Steam account, and while the old one lives a new one is ignored in silence. What 4.24 does is still to be seen. Waiting for Steam to say that somebody came into the lobby again is not enough, because it may still count them as inside. So each time a friend's game comes in, it writes a new number beside its name in the lobby. When that number changes, the host closes the old line first and then writes its answer in the lobby, and only then does the friend's game call, once.
- **Going back in when the host opens again.** Today the way back repeats the address. On Steam the lobby is a new one each time, so the game remembers the **host** and asks Steam where that friend is now. Steam only answers for friends: a guest who came through somebody else reads "Quien hospeda no está en tu lista de Steam: pídele una invitación a alguien que esté dentro." The kept trip remembers whether the address was open and opens it again, or a phone friend would call in vain. Closing it asks first when somebody who came that way is playing, or inside their 90 seconds.
- **Who you are** in the party stays the id each installation has, so somebody who played by address finds their place when they come by Steam. The proof of that id was one secret, sent whole and in clear to every host you ever played with, so a host you played with once could pass for you at another friend's, and even cut you off while you play. Among four people passing an address by hand it mattered little. `la-firma`, built for v1, replaced the secret with a signature: the host sends a fresh number, the friend's game signs it with a key that it sends to nobody, and the host keeps only a sum of the public half. (Mixing the secret with the host's id would not do: the host says its own id, and could say somebody else's.) A host who passes the question on to the other party at that very moment could still cheat; between friends that is enough, and by Steam the account settles it: the host also notes the Steam account of whoever comes by Steam, and another account cannot take that place. The same account can, from another computer: a Deck and a PC are one person.
- **A group trip kept before that change** still opens, and nobody loses their part: the first friend who brings a remembered id with a good signature takes it, and from then on it answers only to that key. That is as safe as today, and no safer, for that one time. The file's format number stays as it was: nothing else in it changed.

### Several ways into one party

A party had one way in until now: one backend, one peer. With Steam that would force a choice on the host, Steam friends or phone friends. The plan is a small **peer with several ways in** on the host (`PartyPeer`, a `MultiplayerPeerExtension`): each one is a normal server peer (Steam's, ENet's) and the game sees one party. Friends use a normal peer of the way they came by. A way in can open or close in the middle, and closing it only drops who came by it.

- **Tried on 2026-12-22, outside the game**, on Godot 4.7.2 with a second ENet peer in place of Steam's: a trial of 19 checks (coming in both ways, late joins, messages to one and to all, order, bodies that move, leaving, being put out, coming back the other way, closing one), and then the game's own network tests in a throwaway copy where every host opened two ways in and the friends alternated between them. All 19 checks pass. Of the 952 tests in the game's 260 network test files, 943 pass; the other 9 fail only because they ask for the ordinary ENet peer by name. The game itself asks for it by name in three places too, which that run did not cover; `mas-de-una-entrada` answers them. Both were run again after the correction in the next point. The trial is kept in the project files, `steam-plan/two-doors-trial/`.
- **A crash found that way.** When Godot gives up on callers who never say the version hello, it hangs up on them while walking its own list of them. ENet tells of the departure a moment later; Steam's peer, in the source we read, tells at once, and that changes the list under Godot's feet. With a pretend peer that behaves like Steam's and freed memory overwritten, the host crashes, with or without our peer. **So `PartyPeer` holds every departure and tells it at its next poll.** With that the same trial does not crash. It is also the reason to use our peer on Steam even with one way in.
- **The same crash waits on the friend's side**, with one name on the list, the host: a host that accepts the line and never says the hello (a frozen one, or fault #894) crashes the friend's game too, tried the same way. By address nobody sees it, because the join's own limit ends first. So on a friend's side Godot's limit is switched off (`auth_timeout = 0`) and the join's own limit ends it. Tried: no crash. After "Toc, toc" that limit is ten minutes, so it starts again, short, the moment the host is met.
- **Numbers.** Each friend's game makes up its own number and each peer only knows its own people, so `PartyPeer` turns away whoever brings a number already in use by another way. Tried too.
- **Not tried:** Steam's peer as one of the ways in. It needs an account and two computers. If it fails, the way back is a choice on the host's lobby, "Entra: gente de Steam" or "Entra: gente por dirección", one at a time.

### How the parts fit

- **`SteamBackend`** (`game/scripts/net/steam_backend.gd`) holds an `EnetBackend` and hands it every address, and with it `poll`, `leave`, `quit`, `silence_reason`, `join_wait_s`, `router_port` (the button of `abrir-por-internet`, PR #512), `own_six` and `host_calls` (`toc-toc`). Closing the address also closes the port in the router. It reaches Steam only through the game's one link (`SteamLink`, of `la-copia-de-steam`) and `ClassDB`, never by class name, so the game still opens, plays and passes its tests with no add-on present (`build-verification`, "No platform SDK needed"). It adds no network messages, so the stamp of a Steam copy and of any other copy of the same source is the same.
- **One link with Steam** (`SteamLink`, `game/scripts/store/`), not an autoload and safe with nothing behind it: whether Steam is there, the account, the name, the clock, Steam's window. Each thing that is wanted of it is a small class of its own beside it: the achievements' mirror, the score table, the libreta's box, the friends-list text. `NetBackend` stays for connecting only, as `net-platform-seam` decided, because these are wanted when playing alone too.
- **Hosting:** make a friends-only lobby with room for **5** and not 4, in case Steam still counts the friend who crashed (no page says). The session still seats 4. An account can be in one ordinary lobby at a time, so an old one is left first. Steam may never answer, so making a lobby has a time limit too. Write in the lobby: the host's Steam id, its version, its stamp and the older releases it can meet, players, island and day, and what kind of trip it is, with its date if it is the daily's. Then `create_host(0)`.
- **Joining:** enter the lobby, read the host's id **from the lobby's data** (when an owner leaves, Steam gives the lobby to somebody else, and our host never moves), then `create_client(host id, 0)`. Not `host_with_lobby` / `connect_to_lobby`: those connect everybody with everybody. The tutorial's line `peer.server_relay = true` is not copied either (it is the add-on's own switch and not Godot's, which the game keeps off for every way in): friends only talk to the host.
- **Arriving from Steam:** `+connect_lobby <id>` when Steam opens the game (read both from the command line and with `getLaunchCommandLine`, which needs a box ticked on Valve's site, "Use launch command line"), and `join_requested` when it is already open.
- **Refusing:** the friend's game reads the places in the lobby and says today's line for a full party without connecting, unless it was already in that party: then it calls anyway and the host decides, or a friend who crashed out of a full party could not take their own place back. The same exception holds when looking before asking and in "Unirse". If it does connect, the host sends the reason and lets the friend hang up, closing the line itself only after 2 seconds, because Steam may throw away what has not gone out when a line is closed at once.
- **Leaving:** leave the lobby when the host is lost, close the peer by hand and drop every reference to it. Today `NetRequest.peer` keeps one for the whole party, for the way back, and a Steam peer that is still referenced goes on answering (#844, #894): it has to be let go once the peer is installed.

What the seam needs before any Steam code (all of it testable without Steam; the names in the changes are the ones that count):

| Where | Change |
| --- | --- |
| `NetBackend` | `can_invite()`, `invite()`, `party_changed(taken, seats, where)` for the lobby's data, `friends_playing()`, `look(target)` (places, version, daily; or no answer), `find_host(host)` for the way back, `way_of(peer)` and `account_of(peer)`, and `open_way(way)` / `close_way(way)` with their own yes or no (a taken port says today's line and the party goes on). `party_changed` also carries the kind of trip and its date. All do nothing by default |
| `NetHostInfo` | Several ways in, each with its state and its addresses. Today a backend with no port leaves the host with no way to invite at all (`lobby_screen.gd`, `pause_menu.gd` hide the button when the port is 0) |
| `NetBackendProfile` | Lines for each *way*, chosen by what is being joined and not by the copy of the game (the time limit already is, since `toc-toc`). Today the title says "por IP en el puerto UDP 7777" and a join that times out talks about "esa dirección", Windows and "Desde otra casa", whatever the way |
| Join screen | Remember the last `NetJoinTarget`. Today "Conectar" after a failed invitation reads the friend's name as an address |
| Tests | A fake backend with no port, and one with two ways in |

**Requirements that change when it is built:** net-platform ("Platform backend", "Join requests from outside the game", "What a request changes", "Versions meet before the session", "A copy from the source meets its builds", "Join timeout"), ui-shell ("Title screen", "Lobby", "Join screen", "The last address", "Inviting from the lobby", "Run menu", "The way back into a run", "First-launch name") and coop-networking ("Player identity", "Disconnect handling", "Reclaiming a player", "Coming back to the party's run"). It is a first list: each change has its own, and they are longer.

### Playing with somebody on a phone

**A phone cannot be a Steam player.** Valve counts copies from other stores as players without Steam. Its network opens to them only by arrangement: a service of ours that gives out credentials, and no promise that it will always be there. So:

| The host is on | A friend on Steam | A friend on a PC without Steam | A friend on Android or iPhone |
| --- | --- | --- | --- |
| **Steam** | Invitation, any house | Address | Address |
| **A PC without Steam** | Address | Address | Address |
| **A phone** | Address | Address | Address |

By address means:

- **In the same house**, as long as the phone may use the house's network: from Android 17 the player is asked, and the iPhone asks too. The game says why before they are asked, and how to turn it on if they said no.
- **From another house**, when the host's router lets it in (by hand, or with the button of `abrir-por-internet`), or with "Toc, toc" (`toc-toc`), which is the friend's answer to an invitation that was not enough. A phone on mobile data can join but hardly ever host, because the phone company shares one address among many. So **when somebody is in another house, a computer hosts**, and the phone's "Hospedar partida" says so: "Desde el teléfono casi nunca se puede con gente de otra casa. Mejor que hospede una computadora."

**If the router gets in the way too often**, there is a third way in: a short code to type ("mango-balsa-7") and a small server of ours that introduces the two and, when they cannot see each other, passes the traffic. The ways of doing it are compared in `docs/reviews/2026-12-22-playing-from-another-house.md`. The one we would take is **noray** (free, MIT, made for Godot, on top of the ENet we already use). The bill is about **$5 a month** (the smallest AWS Lightsail server, 1 TB of traffic included; we estimate 7 to 200 GB for 50 to 500 evenings a month) and somebody who keeps it running. Because it would be one more way in, leaving it out now costs nothing later.

- **How to decide:** 1.5's first testers say how many phones in another house got in by address.
- **Why not Epic's free service (EOS)?** It is good, it works on phones, and its Godot add-on (EOSG) is reported to split large packets since December 2026, which was the objection in the earlier design. But Epic lists Cuba among the places where its services are not available, which rules it out for this game. NodeTunnel is free but its own page says not to rely on it yet. A network of WebRTC with Cloudflare's relay ($0.05 a GB after 1,000 free) would mean leaving ENet.

### Cuba

A game about Cubans has players there and family on both sides, so nothing may depend on Steam. Buying on Steam from Cuba "sigue siendo un obstáculo", for lack of a way to pay, says a Cuban newspaper in October 2026 ([14ymedio](https://www.14ymedio.com/blogs/consejos/videojuegos-competitivos-crecen-cuba-pesar_132_1131448.html)); people get games through others abroad and by hand. We found no statement by Valve, and players' posts contradict each other on whether it connects at all. So **the copy without Steam stays**, complete, with the same version on the same day, and it plays with the Steam copies by address.

## What else Steam brings

### Achievements ("Logros")

- **They are the game's own**, kept as data (one `LogroData` each: id, name, line, what it reads from the profile) and shown in Recuerdos in **every** copy. Steam only gets a mirror.
- **Checked from the profile**, not at the moment of the feat: at the start, and at the end of each run after everything is written (`Finales.close_run` is the last to write, or a shark and an ending would count one run late). That makes them work offline, survive a crash, and give a v1 player their past on the first day.
- **They get a section of their own in the profile, and not `[logros]`**, which v1 already uses: a v1 copy drops any new key inside a section it knows.
- **The profile belongs to the computer's user and not to the Steam account.** It remembers which account it is mirrored to, and asks before giving everything to another one.
- **Every one can be earned alone** and none asks for a second player. In a group a landing counts for whoever died on the way too: that is what v1 keeps.
- A typed seed (clave) adds nothing to the counts, so it earns none, except that a creature first seen in one stays in the album. The daily's first try earns like any run. The secret cay stays a secret: no achievement names it.
- Steam allows 100 at first. Each needs a name and a line in every language (Spanish twice, for Spain and Latin America, which are separate on Steam and get the same Cuban text) and two pictures of 256×256, won and not won, made from the game's own drawings (`docs/v2/art/los-logros.md`).

The list, 27 of them, is written whole in `openspec/changes/los-logros/`: what each reads, both languages, and what the player says of each. A profile from v1 gets on the first day whatever it already answers.

| Logro | In English | Asks |
| --- | --- | --- |
| Por algo se empieza * | You Gotta Start Somewhere | Finish a run, any way at all. Abandoning it on the first island doesn't count. |
| El invento camina * | The Contraption Works | Cross by raft three times. |
| Allá sí hay luz | The Lights Are On Over There | Reach the last island of the run. |
| Tocar tierra * | Landfall | Reach the other side. |
| Donde cabe uno caben dos | Always Room for One More | Land with somebody from the cays. |
| Favor con favor se paga | One Good Turn Deserves Another | Do five different favors. |
| Se viró la tortilla * | The Tables Turned | Kill a shark, you or your crew. |
| Que lo resuelva otro | Somebody Else's Problem | Drive off El Tigre or El Viejo without killing it. |
| Botella con aletas | Stuck Out a Thumb, Got a Fin | Cross behind the dolphins. |
| Me trajo la Vieja | La Vieja Drove Me | Cross with La Vieja, the turtle. |
| El almendrón flota | The Almendrón Floats | Cross in the almendrón, the fifties car. |
| No maté ni una mosca | Didn't Hurt a Fly | Reach the other side alive, with nobody in your crew killing or trapping an animal. Fishing is fine. |
| Con cuño y to' (v2) | Stamped and Everything | Reach the other side on a run with a measure in force, and get the rubber stamp. |
| No me pierdo una | Wouldn't Miss It | Get mixed up in two of the goings-on out on the cays. |
| De cabo a rabo | Cay to Shining Cay | Set foot on all nine kinds of cay, whichever face they show. |
| De to' menos avión | Everything but a Plane | Leave the cays eight different ways. |
| Ni el polvo me vieron | A Clean Getaway | Reach the other side alive three times with nobody in your crew caught, not even for a while. |
| Más finales que la novela | More Endings than a Telenovela | Read four different endings. |
| Vecinos hasta en el agua (v2) | Neighbors, Even Out Here | Meet five of the neighbors out at sea. |
| Diez en la cola (v2) | Tenth in Line | Finish "Today's ration" on ten different dates. Losing counts, giving up doesn't. |
| Ya nos presentaron | We've Met | Have forty creatures in your album. |
| Los quince | Sweet Fifteen | Finish fifteen runs. The ones you abandon on the first island don't count. |
| Pluriempleo | Moonlighting | Land once with each of the seven oficios. |
| Voy y vengo | I Commute | Land ten times. |
| Completo Camagüey | The Whole Nine | Take nine of the ten people of the cays across, in as many runs as it takes. |
| Se me cayó algo * | I Dropped Something | Get up after going down. |
| Paseo en lancha * | Compliments of the Coast Guard | Get caught by the coast guard. |

\* These six are feats that open a keepsake too. The summary puts the logro's name on the keepsake's prize, so nothing is told twice. In Recuerdos each has its row on both sides, because two of those keepsakes can be opened by another road, without the feat. "(v2)" marks the three that read something v1 did not have.

What changed since the first draft of 25, and why, is in the change's `design.md` (D12 and D13): most of the names were jokes the game already tells; "every creature", "all six endings", "all ten companions" and "25 runs" were a wait and no feat, or sent the player to lose on purpose. Seven are a "¿?" with a hint until they are won, so that no surprise is spoiled and nobody goes looking to be caught. El entierro and El ahogado never count for a logro: nobody gets a prize for a death.

### Score tables

Written as a change: `la-cola-en-steam`, the Steam row of the seam that `la-cola-de-hoy` makes. The game keeps its own scores; a store's table is a copy, and the seam has a class that answers nothing for every copy with no store.

- **Two tables a day,** `diario-<serie>-<date>-solo` and `-grupo`, made by the first who sends to them. Steam allows 10,000 for a game, which is more than 13 years. One whole number and up to 64 more for each entry; we use one and twelve.
- **A 0 at the start and the result at the end.** The table keeps the best, but only if each sending says so: the add-on's own default lets a worse result take the place of a better one.
- **One result a day, the first that gets there.** A result goes only after the table has said that this player has none in it. If it cannot say, nothing goes, and the result waits in the profile for another start, for 7 days at most. Two computers with no internet can each play the day; the one whose result arrives first stands, in the table and in the profile.
- **In a group each one sends their own row;** Steam has no entry for a party.
- **Whose it is.** A result goes only to the account that was in when its trip began, so a brother's never goes up under his sister's name; one begun with nobody in, only to an account that the profile knows as its owner's.
- **Anybody can send a false one,** because the player's own game writes it. Tables that only Valve's servers' keys can write need a server of ours. So friends come first, the page says that nobody checks, and the owner can delete an entry from outside the game.
- **Looking makes nothing and waits for nothing:** the page shows one's own line first, and Steam's when it comes.
- **Phones do without.** Every write from outside Steam needs that secret key, and Valve tells games not to count on the old public page for reading.

### The profile on two computers (Steam Cloud)

Written as a change: `dos-casas-una-libreta`. Steam can carry a file from one computer to the other, and that is the danger: it puts it over the one that is there and joins nothing.

- **Steam never touches `perfil.cfg`.** The game puts a copy in a box that Steam carries (its Remote Storage), one for each account, reads it once as it opens and joins the two. Whatever Steam does with the box, and whichever answer the player gives to its window, the profile here is whole. Letting Steam copy the file by itself was the first idea and was dropped.
- **Each computer writes down what it has added to each count.** It knows which one it is from a name made by chance and kept outside the game's folder, because players copy that folder from one computer to another, and no number of the machine is safe: under Proton it is the same for everybody. To join, take the newest page of each computer and add them up. The first rule of this plan (the last profile written and the one it started from) loses or doubles something as soon as somebody plays two evenings offline: we tried both in a model.
- **What is no count** goes by its own rule: things kept for good are all of both, and a choice (the raft's name, the last line, the thing in the tin) is the last one made.
- **Two profiles that never met** (v1 played on both computers) are asked about once, and so is a profile that was deleted here and is still on Steam. The careful answer has the focus. On the screen it is the *bitácora*: in the game's menus the *libreta* is the notebook of one run.
- **Points spent twice** on the same boost come back; on two different ones, they are forgiven.
- **What never travels:** `settings.cfg` (the player's id and key, the last address joined, this computer's screen), a run left halfway (a dead run would come back, and a group's holds other people's data), and the part of a friend's run, which has their name in it.
- **The day's trip** says on which computer it began. Without that the other computer would close an honest one for want of its file. Of two of one date, the one in Steam's table stands; with none there, the one that began first.
- **On Steam's site** the room for each player has to be set and *published*, in the game and in its test app, or nothing is ever written and nobody is told.
- It goes last. The part inside the profile is small and is worth having in the first v2 that goes out.

### Small things

- **Friends list:** "Isla 3, día 4", and friends in the same party grouped. The text is uploaded in three files: English, Spanish of Spain and Spanish of Latin America.
- **Name:** until the player has chosen one, the game uses Steam's, cut to 16 letters, and the first question proposes it. A friend who arrives by invitation on the first launch never sees that question and would play as "Balsero".
- **Pause:** when Steam's window opens the game calls `PauseMenu.pause_alone()`, which already does nothing in a group (nor for a host alone).
- **Steam Deck:** the game already has its own keyboard for a gamepad, button pictures and gamepad-only play. Its small font comes out at 14 px for capitals and 10 px for small letters; Valve asks for 9 at least and recommends 12. A real Deck still has to be tried, and "Verified" there counts for the Steam Machine too.

### Left out, and why

Trading cards (offered only after a sales threshold Valve does not publish, and a lot of art). Copy protection (it changes the program, can wake up antivirus software, and a copy without Steam exists anyway). Voice (friends already have a call). Remote Play Together (it shares one player's screen; we have no split screen). Replays on score tables. Workshop. Steam's own control layouts (the gamepad already works). A Linux build (the Deck plays the Windows one; only if tests ask for it).

## Building and testing it

- **Add-on:** GodotSteam GDExtension, **4.24 or later** (2026-11-07, MIT, for the stock Godot 4.4 and up). Versions 4.17 to 4.23.2 let any friend in the party pass for the host (CVE-2026-123017). It includes the network peer. Look for new advisories before each release.
- **The add-on is not committed.** The repository is public, and Valve's agreement allows its library to be handed out with the game and says nothing of source code on its own. One small script downloads the exact version and checks its sum, for `build.yml` and for the owner's computer.
- **What is only visible after signing stays out of this repository.** One of the two agreements is a promise of secrecy: only facts from Valve's open pages go in documents, tasks and pull requests.
- **`build.py`:** a "steam" target (`la-copia-de-steam`): the Windows preset with the tag `steam`, exported from a folder of its own, because the add-on is unpacked there and nowhere else. The other copies must not contain it, and each zip is looked at for that.
- **`check.py`** hosts by address, so the Steam copy is checked that way with Steam absent.
- **Uploading:** by hand from the owner's computer the first times. Later from GitHub, with a separate Steam account that can only upload; its login is typed by the owner in GitHub's secrets, never sent to a chat. Making a version public is always the owner's press: Valve asks for the phone.
- **Never shipped:** `steam_appid.txt`.

**In CI, without Steam:** a pretend Steam that a test hands to the game's one link with Steam. A script cannot add a class to `ClassDB`, so `SteamBackend` makes its peer in one small function that a test replaces, and asks `ClassDB.class_exists()` first; ENet peers go in there. It covers the lobby's data, invitations in every state, several invitations, Q3's questions, Steam closed, two ways in, a peer that tells of departures at once (on the host's side and on the friend's), a number already in use by the other way, somebody who is not in the lobby, somebody put out who tries to come back, the proof of who you are (a wrong one, a trip kept before it, a host with a new id), closing the address while a friend's 90 seconds run, the kept trip that opens it again, "Conectar" after a failed invitation, the router's port closed on quitting, and one player alone with and without Steam. A pretend Steam cannot catch a misspelt name, so `build.py`, which has the add-on, checks that every function and signal the backend uses exists in it, with the number of arguments the backend expects (they have changed between versions).

**By hand, in two houses.** Most cases need two Steam accounts on two computers (Steam runs one account at a time on a computer). Cases 3, 6, 11, 12, 13 and 14 need more people: do them in one evening, with four friends, a phone, and one new account that has spent nothing.

1. Invite with the game closed (and never opened before), open, in the lobby, mid-run, at sea; and with Steam's window turned off.
2. The friend's game crashes and comes back at once, with the lobby full: the host closes the old line, the place is kept, and the friend is in before the time limit.
3. The host quits, crashes, and opens again: everybody is told within 30 seconds, and "Volver a entrar" works for a friend and for a phone. A friend of a friend reads that they need another invitation, and gets in with one.
4. Host, leave, join, host again without closing the game. In the add-on's #894 the old host kept answering; 4.23.2 mended it, though its page still says open, and nobody was found who confirms it.
5. A computer that freezes for 10 seconds is not dropped. Valve's open library gives up at 10 s and ours waits 15 to 30, so the time is set on both ends, right after Steam starts: `setGlobalConfigValueInt32` with 24 (connecting, 15 s) and 25 (connected, 30 s). Found on the add-on's page and in Valve's open library; not tried.
6. A fifth player reads "La partida está llena: ya van cuatro. Cuando alguien se baje, prueba otra vez." and not "se cortó".
7. A join that never answers ends by itself: the add-on, in the source we read, says nothing, so the time limit of Steam's own way decides (`join_timeout_s`, 15 s; by address it is 10 today, and 600 for "Toc, toc").
8. Steam's window over the game, with the normal picture and with the one for old graphics cards.
9. A phone by address and a friend by invitation in the same party.
10. Steam offline, Steam closed, and an account that does not own the game.
11. A third account that is not in the lobby calls the host directly and is not let in.
12. Somebody put out, in the lobby and mid-run, cannot come back by invitation, by "Unirse" or by address, and somebody else can take the place.
13. A new account that never spent $5: can it be invited, and can it come in?
14. A friend of a friend who is not the host's: do they see the party, and can they come in without an invitation?

**What worries us most**

| Risk | What we do |
| --- | --- |
| The add-on's peer has had faults in the last months (#894, "poisoned client", hosting twice; mended in 4.23.2) | Pin the version (4.24 today), read its changes before each update, and keep "by address" whole beside it. Its authors do not take reports written by an AI: a fault we find has to be reported by a person |
| We read the peer's behaviour in its source of August 2025 and in today's documentation, not in the 4.24 source | The list above is the test, and the 4.24 source is read before change 4, by a person or on a computer that may download it: its site refuses automatic readers |
| **GodotSteam 5** is announced for early 2027 and changes every call | Stay on 4.x for all of v2 |
| **Different versions.** Steam updates by itself; a phone waits for its store and a downloaded copy for its owner | The list of older releases, below: each release names the ones it was tried with. When it can name none, it goes out everywhere on the same day, and the join screen says who has to update |
| A new Steam account that has spent less than $5 cannot send friend requests, by the reports we found, and a key or a gift does not count. One of Valve's error codes is for such an account entering a lobby | Testers need an account that has spent $5, or to be added by one that has; and case 13 |

## What v1 has to change

**One small thing, before it goes out: which versions may play together.** Until now two built copies met only if they came from the same commit (`NetVersion.compare`), and a copy already handed out can never be taught otherwise. So every fix to v1 would have split its players, however small. The change has to be in v1 itself: if it waits for 1.5, the copies of v1 stay alone for good.

- **The newer copy says which older releases it can meet, and the older one believes it.** The hello carries one more thing, a short list of releases, empty in v1. Two copies meet when they are the same release, as today, or when one of them names the other. A release that is named is believed, and its stamp is not compared. Both sides read the same two lists, so both answer the same. Built on 2026-12-22 (`nos-entendemos`, in `net_version.gd`), with room for a longer hello.
- **The name goes in one build, never in the source:** `build.py --meets 0.1.863`. If the source carried it, every later release would go on naming a copy nobody had tried it with.
- **A release that names nobody meets only itself, as today.** So forgetting is safe, and a wrong name is taken off in the next release.
- **Why not compare only a stamp, even a wider one.** Each friend's game works out a lot by itself from the seed and its own files, and says nothing when it comes out different: the islands each fork offers and which one is the last, what appears by chance (the plane, the drone, the cooler), which use, offer or floating thing a number stands for. Only the ground of an island is checked and asked for again (`IslandTravel._ask_for`). A stamp that covered all of it would change with nearly every fix, and the one inside v1 could never be corrected.
- **When a release may name an older one** (change 0b): the messages, the synced properties and the names of the content are the same; nothing a guest works out by itself has changed (the journey, the islands and their variants, what appears by chance, lists sent by position, how fast they walk and swim, the version of Godot); and the two have played a whole run together, each hosting once. The wording of a text, a sound, a screen or a number only the host uses (a crab's health) can change freely. So small fixes keep everybody together, and a big release like 1.5 will probably still ask everybody to download it.
- **A group always has one serie**, because a release with another serie names nobody before it (built, `la-serie`: `Serie.NUMBER`, and `build.py --meets` refuses a release whose commit has another number or none).

The rest is already right. Five rules keep it so:

1. **The game's name in `project.godot` (`90 Millas`) and its save folder never change.** The folder is named after it; changing it would leave every profile behind. It also lets the Steam copy find a v1 profile on the same computer by itself.
2. **Names of content files never change, and lists saved as numbers only grow at the end**: kinds of island and skills in the profile; the filter, the shake, the size of the letters and the names of the buttons in the settings; what became of each companion in the kept run.
3. **The profile's `VERSION` stays at 1.** A copy of v1 would put a newer one aside and go on from an older copy beside it, or from nothing. New sections pass through it untouched, and so do new whole-number counts in `cuentas` with a name of up to 48 characters. A new key inside any other section it knows is dropped.
4. **The kept run is the opposite:** its `FORMAT` rises whenever an older copy would read it wrong. `la-bitacora-larga` (PR #514, merged) writes the version in it; v2 reads it and says so when the island has changed since.
5. **All copies of a release come from one commit**, always: the version they compare is its commit count.

**Also done before people play, because it was cheap** (`lo-vivido-cuenta`): the lifetime counts the new logros need, which no later version could have counted for a run already played. Each run adds, by name: a landing the player lived through (`landed_alive`), one with nobody of the party caught (`landed_free`), one with no animal killed or caught for its meat (`landed_clean`; fishing is allowed), every favour finished (`favour_...`), every feat (`feat_drive_off_el_tigre` only when nobody killed it later), and every scene lived, with its choice (`scene_la_cola_colarse`). For "No me pierdo una" (`scenes`), the wedding is `quedarse` or `brindar`, not `felicitarlos`. The names never change. The rest of a run's history (date, version, oficio, party, level, length, mile) is already kept since `la-bitacora-larga`.

## Borrowed and rejected

| From | Taken | Left out |
| --- | --- | --- |
| Don't Starve Together (`docs/REFERENCE_DST.md`, under coop-networking: "Client-hosted and dedicated servers", "Server browser, visibility and passwords", "Server settings, admin and votes", "Crossplay and platform accounts") | Friends-only parties; direct connection first and a relay only when it fails; the host alone can put somebody out; no account service of our own | Public list, passwords, votes, servers without a host |
| Shattered Pixel Dungeon (`Badges.loadGlobal` / `saveGlobal`, `services/updates/UpdateService`) | Achievements that are the game's own, in the player's own file; what each store can do behind one class that answers "supported or not" | Its second set of badges, kept for one run only |
| Brogue CE (`platform.h`, `brogueConsole`, whose functions marked "Optional" a platform may leave out, `notifyEvent` among them) | Ways of connecting that only fill in what they have | |
| DCSS (`hiscores.cc`, `hiscores_new_entry`) | The score goes in the game's own file first; anything online comes after | A server that plays the game for you |
| Valve's own advice | Two copies of a save are the game's problem to solve | One folder for everything |
| Google's guide to Android's old cloud save (2013) | What each device added, kept apart, so that two copies can be added up | Folding away a device that has been still for months |

## Sources

Read on 2026-12-22, several from stored copies of October 2026, and most of them checked by a second reader. Where the text says "by the reports we found", "we found no..." or "we did not find it", it was not on any page we could open. Read the live page again before acting on a date or a price.

- **Money and rules:** [the $100](https://partner.steamgames.com/doc/gettingstarted/appfee), [signing up](https://partner.steamgames.com/doc/gettingstarted/onboarding), [payments](https://partner.steamgames.com/doc/finance/payments_salesreporting/faq), [releasing](https://partner.steamgames.com/doc/store/releasing), [reviews](https://partner.steamgames.com/doc/store/review_process), [content and AI form](https://partner.steamgames.com/doc/gettingstarted/contentsurvey), [prices](https://partner.steamgames.com/doc/store/pricing), [keys](https://partner.steamgames.com/doc/features/keys), [test app](https://partner.steamgames.com/doc/features/playtest), [June's Next Fest](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027), [Valve's share, press](https://fortune.com/2018/12/01/steam-valve-developer-revenue-agreement/). The release thread's notes are in the project files, `release-page/research/steam-store-side.json`
- **Joining:** [lobbies and invitations](https://partner.steamgames.com/doc/features/multiplayer/matchmaking), [lobby types](https://partner.steamgames.com/doc/api/ISteamMatchmaking), [where a friend is playing](https://partner.steamgames.com/doc/api/ISteamFriends), [putting somebody out needs a server](https://partner.steamgames.com/doc/webapi/ILobbyMatchmakingService), [Valve's network, and who may use it](https://partner.steamgames.com/doc/features/multiplayer/steamdatagramrelay), [its limits](https://partner.steamgames.com/doc/api/steamnetworkingtypes), [its time limits, in the open library](https://github.com/ValveSoftware/GameNetworkingSockets/blob/master/src/steamnetworkingsockets/clientlib/csteamnetworkingsockets.cpp)
- **Services:** [achievements](https://partner.steamgames.com/doc/features/achievements), [score tables](https://partner.steamgames.com/doc/features/leaderboards), [who may write a score](https://partner.steamgames.com/doc/webapi/ISteamLeaderboards), [Cloud](https://partner.steamgames.com/doc/features/cloud), [friends list text](https://partner.steamgames.com/doc/features/enhancedrichpresence), [Deck](https://partner.steamgames.com/doc/steamhardware/compat), [Steam's window](https://partner.steamgames.com/doc/features/overlay), [uploading](https://partner.steamgames.com/doc/sdk/uploading), [what may be handed out](https://partner.steamgames.com/documentation/sdk_access_agreement)
- **Godot:** [GodotSteam's versions](https://codeberg.org/godotsteam/godotsteam/releases), [what 4.24 fixes](https://godotsteam.com/blog/2026/11/08/godotsteam-424-and-multiplayerpeer/), [CVE-2026-123017](https://app.opencve.io/cve/CVE-2026-123017), [its peer](https://godotsteam.com/classes/multiplayer_peer/), [#894](https://codeberg.org/godotsteam/godotsteam/issues/894), [what 4.23.2 mends](https://godotsteam.com/blog/2026/10/19/godotsteam-4232/), [an account without the game, #926](https://codeberg.org/godotsteam/godotsteam/issues/926), [setting the time limits](https://godotsteam.com/classes/networking_utils/), [GodotSteam 5](https://godotsteam.com/blog/2026/12/13/godot-48-and-godotsteam-5/), [the list Godot walks](https://github.com/godotengine/godot/blob/4.7.2-stable/modules/multiplayer/scene_multiplayer.cpp)
- **Phones and other ways:** [noray](https://github.com/foxssake/noray), [NodeTunnel](https://nodetunnel.github.io/docs), [EOSG](https://github.com/3ddelano/epic-online-services-godot), [Epic's list of places](https://www.epicgames.com/help/billing-and-payment-c-202300000001642/a202300000012931), [Cloudflare's relay](https://developers.cloudflare.com/realtime/turn/faq/), [AWS Lightsail prices](https://aws.amazon.com/lightsail/pricing/), [Android's permission for the house's network](https://developer.android.com/privacy-and-security/local-network-permission)
- **Cuba:** [14ymedio, 2026-10-02](https://www.14ymedio.com/blogs/consejos/videojuegos-competitivos-crecen-cuba-pesar_132_1131448.html)
