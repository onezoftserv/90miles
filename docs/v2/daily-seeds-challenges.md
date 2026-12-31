# v2: the daily run, shared seeds and challenges

Plan of 2026-12-22. Of what is new here only `la-misma-suerte`, `la-serie`, `que-viaje-es` (2026-12-30) and `la-clave` (2026-12-31) are built, on v2's own branch. The daily, the clave and the score list are written as ten OpenSpec changes, in the order of `docs/v2/README.md`, and so are the challenges, as ten more; this plan was brought up to date with them, "What writing them settled" says where they moved from the first idea, and where the two still differ the change is right.  Steam's side, score tables included, is planned in `docs/v2/steam.md` (its own pull request); the two plans agree on where scores live.

**In short.** The daily needs no server and works alone and offline: every copy of the game turns the date into the same islands. The work that mattered most was the sea, which came out different for every player even with the same seed; since `la-misma-mar` (2026-12-22, in v1) the seed deals it too. Nothing has to change in v1.

| | What it is for | Counts for your profile | Score table |
| --- | --- | --- | --- |
| **Lo que toca hoy** (the daily) | A reason to open the game today and something to argue about with friends: everybody got the same islands | The first try, like any run | Two a day: alone, and in a group |
| **La clave** (a shared seed) | Send a friend the run you had, or play it again | No | None |
| **Las medidas** (challenges) | A new joke and a new rule for whoever already knows the way | Yes, and a stamp if you land | None |

Words used below: a **seed** is the number a run's islands are dealt from. The **run bot** is a program that plays the game by itself; "careful" and "novice" are two ways it plays. The **secret cay** is the hidden island few runs hold. The **last bar** is the sandbar at mile 70, the last stop.

## The daily: "Lo que toca hoy"

The name is the ration shop's: today everybody gets the same.

![Mock-up of the daily's screen, drawn outside the game](lo-que-toca-hoy.png)

1. **Two trips a day**, dealt from the date: one alone, one for a group of 2 to 4. They are different islands, so whoever played alone at noon can play with friends at night knowing nothing. Seed: the first 32 bits of SHA-256 over `diario|<date>|solo` or `diario|<date>|grupo` (0 becomes 1).
2. **The day turns at 07:00 UTC**, worked out from UTC seconds and never from the local calendar. That is 2 or 3 in the morning in Miami and Havana and 8 or 9 in Madrid. Midnight UTC, which the spec says today, is 7 or 8 in the evening in Miami and Havana, the hour people play. The screen counts down the hours left.
3. **The date is the one the trip starts on**, alone and in a group: a lobby that waited past the turn gets the new day's trip before anybody leaves. On Steam the date comes from Steam's clock. Elsewhere it comes from the machine, which refuses only a date older than the islands themselves ("Tu reloj dice que hoy es 1 de enero de 2019. Ponlo en hora"). A clock whose hour was corrected by hand can still be a day off near the turn, so the screen and the shared text always show the date. A guest whose date is not the host's is told in the lobby, and their try is spent on the host's date, since those are the islands they will see.
4. **Everybody starts the same.** Five things a player brings today stay home: the host's Experiencia (level 0 for all), what `RecuerdosKeeper.bring` brings (keepsakes, practice, recipes, boosts, known plants), the cross where you last died, the album's faster notes, and the oficio you chose. The date deals the oficio ("Hoy te tocó Músico") from a shuffled deck of the six, so alone it never repeats two days running, with a different one for each seat, never El Recomendado (the hard one you have to win). The host refuses what a client asks to bring (`CoopSession.request_carried`). Your look, your name and the comfort settings are yours.
5. **One try counts.** It is spent when the trip starts, because a run given up on its first island is not counted anywhere (from the second on it is, `irse-tambien-cuenta`). Giving up ends it where it stands: that mile is the day's result, and for the profile it counts no more than giving up any run. Once it has ended you can play the same trip again "por amor al arte": no score and no profile.
6. **It can be put down and gone on with**, because a phone rings and the power goes. It has a file of its own (`viaje-diario.cfg`, and one for a group), so it never pushes out your other trip. Going on begins the island again from its shore, and by then you know it, so:
   - the result says in how many sittings it was done ("en 3 tandas"), however it was closed: the menu, the window, the phone or the light going out;
   - playing it again "por amor al arte" stays shut until the counted try has ended;
   - one gone on with after its day has turned, or after an update that dealt other islands, goes on your month's page and not on the score table. An evening that runs past the hour in one sitting still counts.
7. **The whole trip, six islands.** The aim is 60 to 90 minutes for a person. Nobody has timed a person yet; the careful bot lands in about 37.
8. **Plain from Sunday to Friday; Saturday brings one medida** (a challenge), the same for all, also for whoever has not opened them yet. Only those with which the careful run bot lands at least half of what it lands without them. No medida changes how the score is counted.
9. **The daily can hold the secret cay**, the same for everybody. The score table, the shared text and the island count never tell.
10. **It opens after your first finished run**, whatever its end, so nobody's first sight of the game is a race.
11. **Being let go does not carry you.** Today a Médico or a Maestro with good Ánimo talks the coast guard into setting the party down on the next island with everything they hold. As the day may deal just that oficio, in a daily (and with Operativo nacional) they are set down on the island where they were caught, or at sea on the one they had left, as the last island already does.

**What counts for the profile.** The first try earns what any run earns (Experiencia, points, practice, keepsakes); it brought nothing in, so it is as honest as a normal one. One thing needs care: `Herencia.keep` measures practice from what the profile would have brought, so in a daily it has to measure from nothing, or a veteran's practice is thrown away.

**The month's page ("El mes").** Your results drawn as a stamped card, a square a day (seven a row from the 1st, not by weekdays) with its date at the left and the mile stamped at its right. A missed day is an empty square, not a punishment, and there are no streaks.

**The text to share**, copied with one button; no server, no link, no island named:

```
90 MILLAS · Lo que toca hoy, 13 de marzo · solo · serie 3
Milla 52, día 4 · Músico · en 3 tandas
Papo: Murió (Tiburón de arrecife). «El tiburón tampoco tenía qué comer. En este mar nadie come completo.»
¿Quién es el último?
```

The death line is the one the game already shows, and it follows "Sin malas palabras". Words and not a row of symbols, because a screen reader reads symbols one by one. "Serie" is the seed version (below): two people with different ones did not have the same islands.

## Who is ahead: "La cola"

The score table is a queue, so the order is the queue's: who got furthest, and among those, who got there first.

1. **The furthest mile** (0 to 90, the `mile` that `hasta-donde-llegaste`, PR #499, adds to the summary; at sea it grows with the crossing). A real landing goes before any mile.
2. **Among those who landed, the people**: companions brought ashore, less players dead at the end (a friend who died and came back is not one). Bringing somebody slows you down, so it has to be worth more than hurry. A friend whose connection dropped while standing is not a loss, or groups would leave out whoever has the bad line.
3. **The world's clock when the last mile was gained**, at sea too. World time and not real time: a pause costs nothing, a sleep does, and a slow computer loses nothing.

Miles alone are not enough: the careful bot landed 12 of 20 runs, all of them tied at 90 (`docs/reviews/2026-12-22-play-again-review.md`). Time first would reward skipping islands.

One whole number carries that order to a table (at most 91,999,999, so it fits a signed 32-bit number):

```
reach * 1_000_000 + people * 10_000 + earliness
reach      the furthest mile, 0 to 90; 91 for a landing
people     10 + companions ashore - players dead at the end, kept in 0..99; 10 for whoever did not land
earliness  9_999 - world clock in 5-minute steps, never below 0 (34 days of world time)
```

The player never sees that number. The row says "Milla 52, día 4" or "Llegó, día 6, con 2 más", and names an end that is neither: "Se quedaron en el cayo, milla 52", "Devuelto, milla 88", "Abandonó en la milla 20".

**The score record** (whole numbers, in this order): record layout, seed version, party size, landed, ending, world minutes, days, companions ashore, players dead, oficio, medida (0 for none), sittings. The profile keeps it with the date; a table takes it as the entry's extras.

**Alone and in a group are two lists**, with the size beside the group's rows. The careful bot landed 12 of 20 alone and 10 of 20 with four, and took nearly twice as long with four, so miles can be compared between sizes and time cannot. One list for each size would leave four nearly empty ones.

### Where scores live (agreed with the Steam plan)

- The game keeps its own scores in the profile. The daily depends on nothing else.
- A small "score table" seam (the one place in the code where a store's table plugs in) stands beside the one for joining. It opens today's table, reads my own entry, sends, reads friends and reads around me. **Steam** is built in v2, friends first; **Google Play** is left empty; **none** is every other copy.
- Table name: `diario-<seed version>-<date>-solo` or `-grupo`. Two a day last about 13 years of Steam's 10,000.
- On Steam an entry with the number 0 goes up when the trip starts and the result replaces it at the end ("keep the best" does it, because any result is above 100,000, even one that ended at mile 0). So a second computer sees that the try is spent, and friends see who is out: "Papo, en camino". A result made without a connection waits in the profile and goes up the next time Steam is there, if the table holds no result of yours.
- Each member of a group sends their own row; Steam has no entry for a party.
- Nobody checks the numbers: the player's own game sends them. That is why friends come first, and the screen says so: "Aquí nadie revisa: se confía en tu palabra."

## Shared seeds: "La clave"

- **Every run has a name of four words**, shown in the run menu and on the summary: `guagua mango chancleta bolero`. A list of 256 harmless words makes 4 words exactly 32 bits, so every seed has a name. Easy to say over the phone, and the same in both languages.
- **"Tengo una clave"**, in the oficio window alone and in the host's lobby with friends, takes the four words, a whole pasted message, or any phrase at all (`PAN CON TIMBA` is a trip too). Capitals, accents and double spaces do not matter. Four words with one off the list are a slip and not a phrase: the game names the word it does not know, offers the one it may be, and opens nothing. The name for 0, which is no trip, opens 1.
- **It starts like the daily** (level 0, nothing brought), and you choose the oficio.
- **It counts for nothing**: no Experiencia, points, keepsakes, looks, log or stamp. Keepsakes open from lifetime totals, so the run must leave the totals alone, and with them the album's kills and the cross. What you saw in the album and the notes you read stay.
- **It never holds the secret cay**, or its words would go round in a day. The game does not say so.
- **The daily cannot be practised.** The words of today's trips and of the next 90 days are refused ("esa todavía no toca"), and the day's own are shown once it has turned. A phrase is hashed with a prefix of its own, so no phrase is a daily.
- **The host's clave is the group's.** The pasted message carries the medidas and the seed version, and the game says so when the version differs. Four words said aloud carry neither.

## The same for everybody: what comes out the same with one seed

Read in the code at `f48d70dc`, checked by a second reader, and run (logs and the probe in the project files, `daily-seeds-2026-12-22/`).

| | Today |
| --- | --- |
| Which islands, their land, places, loot, routes, set pieces, companions, the secret cay, weather, patrols | Same for the same seed, whoever plays. Party size and Experiencia change amounts. The unknown plants, which dodged what was left lying on the last island, stay put since `la-misma-mar` |
| On a PC and on a phone processor | Same: 45 islands, 5 journeys and 5 weather rolls of seeds 1 to 5, x86-64 against ARM64 on Linux, no difference. Not yet run on Windows |
| **The sea**: length, squall, sharks, rocks, flotsam, whoever you meet | Same for the same seed, island left, route and try since `la-misma-mar` (`SeaDice`). It was different every time (`game_shell.gd`, `_crossing_rng`, never seeded in the real game) |
| Creatures at landing | Same, but from a constant (90) shared with how they walk, so they drift apart |
| Fishing (2 rolls), the snare, the fish trap, food poisoning, the pelican's theft, breaking a grab | Different every time |
| After an update | Not the same: of 27 islands, 6 kept their layout between `6a229d24` and `f48d70dc`, both of 2026-12-22 |

**How much the sea matters.** The careful bot played seeds 1 to 8 alone, each with four different seas. Seven of the eight both landed and lost, depending only on the sea; 19 of the 32 runs landed. The control, two of the four sets played again with the same sea, gave the same 16 runs to the second. A daily without a seeded sea would be a raffle.

**What can be promised:** the same islands, people, weather and seas, with the same odds in the same places. Not the same luck: two people move differently, and the weather follows the party's pace.

What v2 adds:

1. **Built in v1 (`la-misma-mar`): seed each crossing** from the run seed, the island left and the vessel (not from the count of crossings, which restarts when a kept run goes on), with separate dice for length, squall, sharks and pacing. `TASKS.md` ticked "Seed crossings and islands", and crossings were not.
2. **Built in v2 (`la-misma-suerte`), in part: give island spawns their own dice** (`own_dice` already did it for four creatures) and leave the shared ones to movement. What comes out with an hour has the hour's dice, and in a group the first island waits for the trip. What stands on an island at landing still rolls from the shared ones, which nothing has spent by then.
3. **Built in v2 (`la-misma-suerte`): deal the loose rolls** by run seed, island, seat, action and count, so your third cast on this island answers the same for everybody. All of them, not fishing and food poisoning alone, and a test refuses a new one that nobody seeded.
4. **Built in v2 (`la-misma-suerte`): use the seat, never the network id**, wherever players are put in order before a roll (lightning, the plane, the drone, a scattered landing and the bird that picks a rider): the ids are new on every connection.
5. **Built in v2 (`la-serie`): a seed version** ("serie"), one whole number in one file (`Serie.NUMBER`, `tools/build/serie.py`; the first card is written by the release that brings the clave), raised when an island, a crossing, a number that changes the difficulty or the version of Godot changes. A card keeps the hashes of a fixed list of seeds. It is compared when a release is made and not in every pull request, because islands change every week and ten open pull requests must not fight over one file. Linux, Windows and Android each make theirs, and it covers the set pieces and the other places (about 45) that seed their dice with Godot's own `hash()`, not only the land. Neither half of `NetVersion` can do this: the stamp ignores number changes on purpose, and the version number changes with every build even when no island moved.
6. **A run knows its kind** (normal, counted daily, "por amor al arte", clave), its date, its medidas and an id of its own. The host decides them, they travel in `world_state` and stay in the kept run, and every write to the profile asks the kind first. Today the seed is the run's identity (`Perfil.run_key`), so two windows playing the same daily would count as one run.
7. **The kept daily holds** the furthest mile, the clock when it was gained and the number of sittings.
8. **A look ahead.** Each release generates the next 90 days and the bot plays them, so a day that cannot be left is found before the players find it.

**An update in the middle of a day.** The try belongs to the date and not to the version, so nobody gets a second one. A daily put down before the update goes on your page and not on the table. Two builds meet only when they are the same release (`NetVersion.same_version`) or when the newer one names the older (`docs/v2/steam.md`, "What v1 has to change"), and a release that raises the series names nobody before it, so a group always has one series. A release that raises the series goes out just after 07:00 UTC.

## Challenges: "Las medidas"

Each one is an official notice in formal Spanish, a plain line that says what changes, and what the player thinks of it.

![Mock-up of the challenges' list, drawn outside the game](las-medidas.png)

The first eight, in building order. The first idea was one rule each that takes something away; each was tried with the run bot in a copy of the game, and all eight came back with something to do about it ("What writing them settled").

| Medida | The notice, and the answer | What changes |
| --- | --- | --- |
| **Operativo nacional** | «Se refuerza la vigilancia en todo el archipiélago, según disponibilidad de combustible.» O sea, hasta el mediodía. | A patrol on nearly every island (not on the shipwreck, the last island, the all-inclusive hotel of island 2 nor the secret cay). Once a day, at an hour that is announced, the fuel runs out for a minute |
| **La venganza del cangrejo** | «El compañero cangrejo ha presentado una queja formal.» Y trajo testigos. | Raids from the first night, with more crabs. Food left at the nest by day, two pieces a head (sea grapes go three for one), and that night nobody comes out |
| **Temporada ciclónica** | «La temporada ciclónica se extiende hasta nuevo aviso.» El aviso se lo llevó el viento. | A squall every seven or eight minutes. The raft is tied with a rope or loses 30, as at sea; a squall felt at the launch is met there |
| **Equipaje de mano** | «Se autorizan hasta seis (6) artículos por viajero.» ¿Y la balsa cuenta como artículo? | 6 slots instead of 12. What is worn takes none and adds a pocket; a rag and a rope make a bundle |
| **Ni un fósforo** | «Queda suspendida toda candela por cuenta propia.» La del vecino va por cuenta del vecino. | Fire only comes from fire. A neighbor's burns through the first night of most islands, and a stick or a torch carries the flame |
| **Balsa de segunda mano** | «Medio de transporte entregado en buen estado, salvo el hueco.» El hueco sí 'tá en perfecto estado. | One hole, always in the same place; each blow at sea opens it. A rag put in ashore takes the first |
| **Ya tienes expediente** | «Se le informa que su expediente ya cruzó. Usted, todavía no.» ¿Y llegó seco? Porque yo no prometo na'. | The plane by day and the drone by night take pictures. Each photo is a cutter on the next crossing, two at the most, and each pushes a log down your lane. The ID card's is on file already |
| **El encargo** | «Mi vida, es una cajita de na' pa' tu primo. No la abras.» Pesa como una cocina, y a veces cacarea. | You carry a heavy box to land. It gets there by itself if you lose it, but without it there is no stamp. What was in it is told at the end |

- **How it is chosen:** up to two on a new trip or a clave; the ones that clash are closed (Temporada with Operativo, Ni un fósforo, Balsa and Expediente; Operativo with Expediente).
- **What it gives:** a rubber stamp on the summary and in Recuerdos for landing with it, also on Saturday's counted daily; not on a clave. No power and no points: points would push people to the hard ones only.
- **When it opens:** after a landing or five finished runs, because a novice may never land (the novice bot landed 0 of 20).
- **How it is built:** one `MedidaData` resource each (values to change, recipes closed, clashes, and a few named rules for what is not a number) and one static helper that puts them on before the first island is made and takes everything off at the end. The run-wide Experiencia level is the model: it is on the host, reaches clients in `world_state` and is saved with the run. None of the eight is only numbers.
- **How hard they are.** Alone, the careful bot lands 10 to 15 of 20 with one of them where it lands 16 with none, and the middling one 5 to 9 where it lands 7. The one that costs a careful player most is Equipaje de mano, and the one that costs somebody new most is Ya tienes expediente. Two together take away as much as both. The window grades each from 1 to 3 and says that two multiply. The bot's numbers are in each change's `design.md`.
- **Second set, after v2:** Cuota reducida (thin islands from the first), El norte se adelantó, Cita a las ocho (you have an appointment at the embassy), Apagón general.
- **No:** no raft (it is the way out one player always has), half health (harder, not funnier), endless squall.

## Alone, with friends, on a phone

- **Alone and offline** everything works except the shared table, which waits.
- **In a group** of 2 or more the host picks the daily on the day's page, or in the lobby with everybody already in it. Everybody's try is spent when the trip starts. If somebody in the lobby already played today's group trip, it says so and the trip is "por amor al arte" for all, because they know the way; whoever had not been spends the day too, because after it they know it as well.
  - The row is the group's result, the same for all who started, dead or alive at the end. The size is the most who were aboard at once.
  - Whoever joins halfway plays without a row, and their try is spent, because they have seen the islands. Whoever already played today's cannot join one that counts. Whoever dropped and comes back is still one of those who started. A guest who leaves by the menu ends nothing: if they are not back before it ends, their day has no result.
- **On a phone** the daily is the same trip with the same seed, and it can be put down and picked up. No Steam there: its own scores and the text to share. Google Play's own table is left out of v2: it is one more sign-in, it shows only Android players, and we found nothing that says whether it works in Cuba. Its day turns at 07:00 UTC like ours, so it can be added later.
- **A price on Android would leave Cuba out**, and that is wider than the daily: [Google's list](https://support.google.com/googleplay/android-developer/answer/138294) (version of October 2023) lets people there download free apps and not buy any, nor pay inside one.
- **PC and phone get the same islands only on the same series**, so a v2 update should reach both stores together.

## Is a server needed?

No. The date gives the seed, the profile keeps the scores, Steam lends its tables and the text travels by chat.

One thing would need a server of ours: **one table for PC and phones together**. The bill is small and the work is not.

| Players a day | 100 | 1,000 | 10,000 |
| --- | --- | --- | --- |
| AWS, a month | $0.04 | $0.38 | $3.78 |

- **How it is worked out** (list prices, US East, 5 calls a player a day). At 10,000 players: 1.5 million calls at $1.00 a million, plus $0.20 a million and $0.63 of computing to answer them, plus 1.5 million writes at $0.625 a million and 3.3 million reads at $0.125 a million.
- **Under attack**, with a cap of 20 calls a second, a whole month at the cap is 52 million calls: about $84, or $116 to $246 if each one also writes (one to five units a write). Without a cap, at Amazon's own limit of 10,000 calls a second, it would be over a thousand dollars a day.
- **The rest is not on the bill:** false scores (the run lives on the player's machine, so a server gets a number and not a proof), rude names, a privacy page and a way to delete your data, somebody to answer when it breaks, and a check of the rules for running an online service where the players live.
- `CLAUDE.md` keeps the backend out of the game until v3. This waits for it; the seam leaves the place ready.
- **Ready-made services:** Talo is free to 10,000 players and then $24.99 a month; LootLocker goes from free to $500; Epic lists Cuba among the places where its services are not available.

## What v1 has to change

**Nothing.** v2 can keep the daily in a section of its own in `perfil.cfg`, which a v1 build carries through untouched. Two rules for v2: never raise the profile's `VERSION` for this (a v1 build would set the file aside and start empty), and put nothing new inside sections v1 already knows (it drops the keys).

Four things were worth doing in v1 because they were cheap, and all four are in it since 2026-12-22:

1. **Date, version, oficio, party size, level, length and mile in each log entry** (`la-bitacora-larga`). The only thing that could not be recovered later.
2. **The crossings from the seed** (point 1 above, `la-misma-mar`). It also makes the seed in a bug report repeat the bad crossing.
3. **The game's version in the kept run** (#514), so an update can tell that the island under a kept run was drawn by another build.
4. **Two small faults found on the way**: a shark killed this run opened Grandpa's knife one run late (mended in `el-premio-en-la-mano`), and unknown plants avoided what was still lying from the island before, so their cells depended on what was picked up (mended in `la-misma-mar`).

## Scope of v2, in building order

| # | Change | Size |
| --- | --- | --- |
| 1 | The rest of the same seed: `la-misma-suerte`, built 2026-12-30 (the crossings are in v1, `la-misma-mar`) | S |
| 2 | La clave: `la-serie` (built 2026-12-30), `que-viaje-es` (built 2026-12-30), `la-clave` (built 2026-12-31) | M |
| 3 | Lo que toca hoy: `soltar-no-es-llevar`, `el-oficio-que-te-toque`, `la-cuenta-del-viaje`, `lo-que-toca-hoy`, `lo-que-toca-al-grupo` | L |
| 4 | La cola and the month's page: `la-cola-de-hoy`; Steam's row goes with the Steam change | M |
| 5 | Las medidas: the mechanism, `las-medidas`, and with it `operativo-nacional` | L |
| 6 | The other seven, a change each: `la-venganza-del-cangrejo`, `temporada-ciclonica`, `equipaje-de-mano`, `ni-un-fosforo`, `balsa-de-segunda-mano`, `ya-tienes-expediente`, `el-encargo` | S or M each |
| 7 | Saturday's medida in the daily: `el-sabado-con-medida` | S |

All of it is written: 1 to 4 about 9,200 lines with tests and documents, 5 to 7 about 9,100. (The first one, built once as a draft, came to 1.8 times what had been counted, nearly all the rest in tests; the others are still guesses made the same way.) If it must be shorter, stop after 5. 1 to 3 are the heart of it and need neither Steam nor a server.

**Not in v2:** a server of ours, Google Play's table, a weekly trip, a short daily, points for challenges, replays or ghosts.

Texts that change when it is built are in the twenty changes.

## What writing them settled

The first idea, what the changes say, and why. All of it is in the text above already.

| The first idea | Now | Why |
| --- | --- | --- |
| A test in CI fails when the deal moves and the series does not | The card is compared when a release is made | Every change of an island would edit one file that every other open pull request edits, to keep a promise nobody has made between two releases |
| The oficio comes from the trip's seed | It comes from the date: a deck of six, shuffled again each round | With the seed, one day in six repeats the day before |
| The clock is refused when it is older than the last daily played | Only when it is older than the islands | A machine that once woke up in 2035 would be locked out for years, and it protects nothing |
| The date is fixed when the lobby opens | When the trip starts | A lobby can wait for hours |
| A guest on another date spends no try | Theirs is spent on the host's date | Moving one clock, the same friends could play tomorrow's twice |
| Giving up counts like any other end | It is a result, and counts for the profile no more than giving up any run | Or the first minute of a daily would be worth something, and of no other run |
| Friends of somebody who already went play for the love of it | They do, and it spends their day | They could walk the six islands with a guide and then make them count |
| One player can host the group's trip | It takes two to start | Alone it is a second try under a friendlier name |
| A challenge is a normal game with one number changed | It is a rule with an answer: a minute with no fuel, a ration for the crabs, a rope, a bundle, a stick that burns, a rag, a roof to stand under | Tried with the bot, the numbers alone made the same trip longer (nine minutes more of waiting for the patrol) or changed nothing (the plane's report cleared the sea of rocks and was a present) |
| Saturday's medida must not end trips more than an island earlier | With it the bot lands at least half of what it lands without it | The first rule let through a hurricane season that landed two of ten: what a hard one kills, it kills late |
| Half the weight in Equipaje de mano, a clash between it and El encargo | Neither | Half the weight changed nothing in ten runs; the box takes the cargo spot and no slot |

**One number for the owner's Duet chat:** with the dice of `la-misma-suerte` the sand flies come on the sandbar's first evening 6 times in 10, as their file says, and not nearly always, as today.

## The owner's choices

Each has a default, which is what gets built if nothing is said.

1. **One table for PC and phones before v3?** Default: no. Yes means running a service: a few dollars a month, a privacy page and somebody to look after it.
2. **How long is the daily?** Default: the whole trip (aim 60 to 90 minutes), which can be put down. The other way is to end it at island 3, mile 20: easier to do every day, and nobody ever reaches land. PEAK, the nearest game with a daily map for friends, kept its long climb and in March 2026 added short runs and saving halfway.
3. **The names and the jokes.** Default: as written here ("Lo que toca hoy", "La cola", "Las medidas" and the eight notices). They are a first draft for a Cuban ear, and any challenge can be swapped for a better one.

## Borrowed and rejected

| From | Taken | Left out |
| --- | --- | --- |
| Shattered Pixel Dungeon (`HeroSelectScene`, `Dungeon.initSeed`, `DungeonSeed`, `Rankings`) | A daily from the UTC day that cannot be typed (theirs is outside the typed range; ours is refused); the ranked try spent at the start; replays that count for nothing; any text is a seed; typed seeds unlock nothing | One mixed score with a multiplier for challenges; the daily only after a win; choosing the hero; days locked for a clock that was ahead |
| Brogue CE (`SeedCatalog.c`, the "dungeon version" string) | A seed version apart from the game's, and a catalogue compared by a machine when a release is made | Seeded and normal runs in one table; proving a run by replaying its keys (ours is real time and online) |
| DCSS (`hiscores.cc`, separate score files for seeded games) | Seeded games kept apart; time counts only after how far you got | Points for everything |
| Don't Starve Together (wiki: Lights Out, server presets) | A challenge is the normal game plus one rule, as data | No daily or seed found there to compare |
| Other games' dailies | One counted try (Spelunky, Slay the Spire, Isaac); the same setup for all (Shovel Knight Pocket Dungeon); friends first (Slay the Spire 2, after its tables filled with impossible scores; it says a table for everybody will come back later); a result without spoilers (Wordle); the coming maps checked ahead (PEAK nearly shipped one with a campfire nobody could reach) | Unlimited tries (Dead Cells): here knowing where the water is wins the day |

## Sources

Read on 2026-12-22, some from stored copies of an earlier date. Most were read twice, by different readers; Epic's list, LootLocker's prices and PEAK's campfire once.

- Steam: [leaderboards](https://partner.steamgames.com/doc/features/leaderboards), [who may write a score](https://partner.steamgames.com/doc/webapi/ISteamLeaderboards), [its clock](https://partner.steamgames.com/doc/api/ISteamUtils)
- Google Play: [leaderboards, their daily reset and the limit of 70](https://developer.android.com/games/pgs/leaderboards), [what each country can download and buy](https://support.google.com/googleplay/android-developer/answer/138294)
- AWS prices: [API Gateway](https://aws.amazon.com/api-gateway/pricing/), [Lambda](https://aws.amazon.com/lambda/pricing/), [DynamoDB](https://aws.amazon.com/dynamodb/pricing/on-demand/)
- Services: [Talo](https://trytalo.com/pricing), [LootLocker](https://lootlocker.com/pricing), [Epic's list of places](https://www.epicgames.com/help/billing-and-payment-c-202300000001642/a202300000012931)
- Other games: [Slay the Spire 2's friends-only tables](https://sts2.untapped.gg/es/patch-notes/v0.103.0?tab=notes), [Dead Cells on many tries](https://gamedeveloper.com/design/the-24-hour-ticket-examining-daily-runs-), [Spelunky on one](https://gamedeveloper.com/design/the-understated-genius-of-the-i-spelunky-i-daily-challenge), [Shovel Knight's equal start](https://www.yachtclubgames.com/blog/daily-mode), [Wordle's grid](https://www.gamedeveloper.com/marketing/josh-wardle-reflects-on-the-the-unconventional-road-to-wordle-s-success), [PEAK's short runs](https://www.gematsu.com/2026/03/peak-play-it-your-way-update-now-available), [PEAK's unreachable campfire](https://www.pcgamer.com/games/survival-crafting/chat-do-i-go-to-the-office-on-saturday-to-fix-this-the-clock-is-ticking-on-peak-accidentally-hitting-players-with-a-map-thats-impossible-to-beat)
- Bot numbers: `docs/reviews/2026-12-22-play-again-review.md`, and the project files `daily-seeds-2026-12-22/`
