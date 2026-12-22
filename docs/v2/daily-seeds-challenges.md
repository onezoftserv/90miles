# v2: the daily run, shared seeds and challenges

Plan of 2026-12-22. Nothing here is built. Each part becomes an OpenSpec change when v2 starts (after v1 on Windows and 1.5 on Android). Steam's side, boards included, is in [steam.md](steam.md); the two plans agree on where scores live ("Where scores live").

**In short.** The daily needs no server and works alone and offline: every copy of the game turns the date into the same islands. The work that matters most is the sea, which no seed fixes today. Nothing has to change in v1; five small things are worth doing there because they are cheap ("What v1 has to change").

| | What it is for | Counts for your profile | Board |
| --- | --- | --- | --- |
| **Lo que toca hoy** (the daily) | A reason to open the game today and something to argue about with friends: everybody got the same islands | The first try, like any run | Two a day: alone, and in a group |
| **La clave** (a shared seed) | Send a friend the run you had, or play it again | No | None |
| **Las medidas** (challenges) | A new joke and a new rule for whoever already knows the way | Yes, and a stamp if you land | None |

## The daily: "Lo que toca hoy"

The name is the ration shop's: today everybody gets the same.

![Mock-up of the daily's screen, drawn outside the game](lo-que-toca-hoy.png)

1. **Two trips a day**, dealt from the date: one alone, one for a group of 2 to 4. They are different islands, so whoever played alone at noon can play with friends at night knowing nothing. Seed: the first 32 bits of SHA-256 over `diario|<date>|solo` or `diario|<date>|grupo` (0 becomes 1), never the date itself.
2. **The day turns at 07:00 UTC**, worked out from UTC seconds and never from the local calendar. That is 2 or 3 in the morning in Miami and Havana and 8 or 9 in Madrid. UTC midnight, which the spec says today, is 7 or 8 in the evening in Miami and Havana, the hour people play. The title counts down the hours left.
3. **The date is the one the run started on**, also when it ends the next day. The host's clock decides it. A clock moved ahead only spoils its owner's own surprise: the daily then stays shut until that date has passed.
4. **Everybody starts the same.** The five things a player brings today stay home: the host's Experiencia (level 0 for all), what `RecuerdosKeeper.bring` brings (keepsakes, practice, recipes, boosts, known plants), the cross, the album's faster notes and the chosen oficio. The day deals the oficio ("Hoy te tocó Músico"), a different one to each seat, never El Recomendado. The host refuses what a client asks to bring (`CoopSession.request_carried`). Your look, your name and the accessibility settings are yours.
5. **One try counts.** It is spent when the run starts, not when it ends, because an abandoned run writes nothing. Later that day you can play it again "por gusto": no board and no profile.
6. **It can be put down.** A run is 60 to 90 minutes, so "Guardar y salir" works in it, with a file of its own (`viaje-diario.cfg`, and one for a group) so it never pushes out your other trip. The result says how many times it was put down, because the island begins again from its shore and you already know it. An unfinished one can be ended later and still counts for its own date, until you start another daily.
7. **The whole trip, six islands.** Most first runs end on island 2 or 3, so for many it is short already.
8. **Plain from Sunday to Friday; Saturday brings one medida** (a challenge, the same for all). Only those the run bot shows do not cut the trip by more than one island. No medida multiplies anything.
9. **The secret stays secret.** The daily can hold it, the same for everybody. The board, the shared text and the island count never tell.
10. **It opens after your first finished run**, whatever its end, so nobody's first sight of the game is a race.

**What counts for the profile.** The first try earns what any run earns (Experiencia, points, practice, keepsakes); it brought nothing in, so it is as honest as a normal one. This settles two texts that read differently today: the design doc says dailies "earn Experiencia but do not spend it" (kept), and the spec says "seeded runs do not unlock keepsakes" (kept for a typed seed only).

**A page of the month.** Results are kept in the profile and drawn as the ration book's page, a square a day, stamped with the mile. No streaks: a missed day is an empty square, not a punishment.

**The text to share** (copied with one button; no server, no link, no island named):

```
90 MILLAS · Lo que toca hoy, 14 mar · solo
Milla 52 de 90 · día 4 · Músico
Papo, tiburón: «El tiburón tampoco tenía qué comer. En este mar nadie come completo.»
¿Quién es el último en la cola?
```

The death line is the one the game already shows, and it follows "Sin malas palabras". Words, not a row of symbols: a screen reader reads symbols one by one.

## Who is ahead: "La cola"

The board is a queue, so the order is the queue's: who got furthest, and among those, who got there first.

1. **The furthest mile** (0 to 90, the `mile` that `hasta-donde-llegaste`, PR #499, adds to the summary). A real landing goes before any mile.
2. **Among those who landed, the people**: companions brought ashore, less players lost. Bringing somebody slows you down, so it has to be worth more than hurry.
3. **The world's clock when the furthest mile was reached.** World time and not real time: a pause costs nothing, a sleep does, and a slow computer loses nothing. Stamped on arrival, so hanging on or dying fast changes nothing.

Miles alone are not enough: a careful bot landed 12 of 20 runs, all of them tied at 90. Time first would reward skipping islands.

One whole number carries that order to a board (at most 91,999,999, so it fits a signed 32-bit number):

```
reach * 1_000_000 + people * 10_000 + earliness
reach      the furthest mile, 0 to 90; 91 for a landing
people     10 + companions ashore - players lost, kept in 0..99; 10 for whoever did not land
earliness  9_999 - world clock in 5-minute steps, never below 0
```

The player never sees that number: the row says "Milla 52, día 4" or "Llegó, día 6, con 2 más".

**The score record** (whole numbers, in this order): record layout, seed version, party size, landed, ending, world minutes, days, companions ashore, players lost, oficio, medida (0 for none), times put down. The profile keeps it with the date; a board takes it as the entry's extras.

**Alone and in a group are two lists**, and the size is shown beside the group's. Four players are not simply better off (the careful bot landed 12 of 20 alone and 10 of 20 with four, and takes nearly twice as long), but time cannot be compared between sizes. One list a size would leave four nearly empty ones.

### Where scores live (agreed with the Steam plan)

- The game keeps its own scores in the profile. The daily depends on nothing else.
- A small "score board" seam stands beside the net platform seam: open today's board, read my own entry, send once, read friends, read around me. Its rows: **Steam** (built in v2, friends first), **Google Play** (left empty in v2), **none**.
- Board name: `diario-<seed version>-<date>-solo` or `-grupo`. Two a day last about 13 years of Steam's 10,000.
- Before a daily starts on Steam the game asks whether the player already has an entry, which covers a second computer. When that read fails, the result waits in the profile and nothing is sent until it answers.
- Every member of a group sends their own row; Steam has no entry for a party.
- Nobody checks the numbers: the player's own game sends them. That is why friends come first, and the screen says it is "de confianza".

## Shared seeds: "La clave"

- **Every run has a name of four words**, shown in the run menu and on the summary: `guagua mango chancleta bolero`. A list of 256 harmless words makes 4 words exactly 32 bits, so every seed has a name and every name is a seed. Easy to say over the phone. The words are the same in both languages.
- **"Tengo una clave"** on the new trip screen takes those four words, a whole pasted message, or any phrase at all, which is turned into a seed (`PAN CON TIMBA` is a trip too). Capitals, accents and double spaces do not matter.
- **It counts for nothing**: no Experiencia, points, keepsakes, looks or log. Those open from lifetime totals, so the run must leave the totals alone, not only skip the unlock. The album and the notes you read stay.
- **It never holds the secret cay**, or its words would go round in a day. The game does not say so.
- **The host's clave is the group's**, with the medidas that came with it.
- **Same version only.** The message carries the seed version, and the game says so when they differ.
- **The daily's words** are shown only once the day has turned, and then anybody can play yesterday's.

## The same for everybody: what a seed fixes

Checked in the code at `f48d70dc` and by running it (logs and the probe in the project files, `daily-seeds-2026-12-22/`).

| | Today |
| --- | --- |
| Forks, land, places, loot, routes, set pieces, companions, the secret, weather rolls, patrols, squall goals | Same for the same seed, whoever plays. Party size and Experiencia change amounts, not places |
| The same on a PC and a phone processor | Yes: 45 islands, 5 journeys and 5 weather rolls of seeds 1 to 5, x86-64 against ARM64 on Linux, no difference. Not yet run on Windows |
| **The sea**: length, squall, sharks, rocks, flotsam, whoever you meet | **Different every time** (`game_shell.gd`, `_crossing_rng`, never seeded in the real game) |
| Creatures at landing | Same, but from a constant (90) shared with how they walk, so they drift |
| Fishing (2 rolls), the snare, the fish trap, food poisoning, the pelican's theft, breaking a grab | Different every time |
| After an update | Not the same: of 27 islands, 6 kept their layout between `6a229d24` and `f48d70dc`, both of 2026-12-22 |

**How much the sea matters.** The careful bot played seeds 1 to 8 alone, each with four different seas. Seven of the eight both landed and lost, depending only on the sea; 19 of the 32 runs landed. Playing two of the four sets again with the same sea gave the same 16 runs to the second. So a daily without a seeded sea would be a raffle.

**What can be promised:** the same islands, people, weather and seas, with the same odds in the same places. Not the same luck: two people move differently, and the weather follows the party's pace.

What v2 adds:

1. **Seed each crossing** from the run seed, the island left and the route, with its own dice for length, squall, sharks and pacing. This closes a gap in v1 too: `TASKS.md` ticks "Seed crossings and islands", and crossings are not.
2. **Give island spawns their own dice** (`own_dice` already does it for four creatures) and leave the shared generator to movement.
3. **Key the loose rolls** by run seed, player seat, action and count: your third cast on this island answers the same for everybody. Fishing and food poisoning first.
4. **A seed version**, one whole number in one file, raised when an island, a crossing or a number that changes the difficulty changes. A test keeps the hashes of a fixed list of seeds and fails when they move and the number does not; it runs on Linux and on Windows. `NetVersion`'s stamp cannot do this: it ignores number changes on purpose.
5. **A run id apart from the seed.** `Perfil.run_key` is the seed today, so two windows playing the same daily count as one run.
6. **A look ahead.** Each release generates the next 90 days and the bot plays them; a day that cannot be left is found before the players find it.

## Challenges: "Las medidas"

Each is an official notice in formal Spanish, and under it what the player thinks of it.

![Mock-up of the challenges' list, drawn outside the game](las-medidas.png)

The first eight, in building order:

| Medida | The notice, and the answer | What changes |
| --- | --- | --- |
| **Operativo nacional** | «Se refuerza la vigilancia en todo el archipiélago, según disponibilidad de combustible.» O sea, hasta las tres de la tarde. | A patrol boat on every island, but not on the last bar (a boat by day stops every raft and the bar drowns in 6 minutes) nor on the secret cay |
| **La venganza del cangrejo** | «El compañero cangrejo ha presentado una queja formal.» Y trajo testigos. | Raids from the first night, in bigger waves |
| **Temporada ciclónica** | «La temporada ciclónica se extiende hasta nuevo aviso.» El aviso se lo llevó el viento. | A squall every 6 or 7 minutes and more at sea. Never without a gap: a sky that does not clear closes routes |
| **Equipaje de mano** | «Se autoriza un (1) bulto por viajero.» ¿Y la balsa cuenta como bulto? | 6 slots and half the weight |
| **Ni un fósforo** | «Queda suspendida toda candela de producción propia.» La del vecino no es propia. | You light nothing; other people's fires still burn. The raft needs no fire, so one player can win |
| **Balsa de segunda mano** | «Medio de transporte entregado en buen estado, salvo el hueco.» El dueño anterior la quería mucho: le puso un chicle. | The raft leaves with a leak, one at a time |
| **Nos 'tán velando** | «El compañero del radar estrena prismáticos.» Saluda, que salimos en la foto. | The plane and the drone are certain |
| **El encargo** | «Mijo, es una cajita de na' pa' tu primo. No la abras.» Pesa como un muerto y a veces tose. | You carry a heavy package to land. What was in it is told at the end |

- **How it is chosen:** up to two on a new trip or a clave; the ones that clash are greyed out (Temporada with Operativo, Balsa or Ni un fósforo; Equipaje with El encargo).
- **What it gives:** a stamp on the summary and in Recuerdos for landing with it. No power and no points: a trip with a joke in it is its own prize, and points would push people to the hard ones only.
- **When it opens:** after a landing or five finished runs, because a novice may never land (the novice bot landed 0 of 20).
- **How it is built:** one `ChallengeData` resource each (values to change, recipes closed, clashes, and a few named rules for what is not a number) and one static helper that applies them before the first island is made and puts everything back at the end. The run-wide Experiencia level is the model: it is on the host, reaches clients in `world_state` and is saved with the run. After that, most are one `.tres` and one test.
- **Traps:** generated islands are cached by seed and not by numbers; applying twice must do nothing; every value must be back after the run.
- **Second set, after v2:** Por la libreta (thin islands from the first), El norte se adelantó, Cita a las ocho (you have an appointment at the embassy), Apagón general.
- **No:** no raft (it is the way out one player always has), half health (harder, not funnier), endless squall.

None of the difficulty is measured yet. The bot can measure the first four with `--set` before anything is built.

## Alone, with friends, on a phone

- **Alone and offline** everything works except the board, which waits.
- **In a group** the host picks the daily on the title, before the lobby opens (the seed is dealt then). Everybody's try is spent when the trip starts, and each keeps the result in their own profile. If somebody aboard already played today's group trip, the lobby says so and the run is "por gusto" for all, because they know the way. The size of the group is the most who were aboard at once.
- **On a phone** the daily is the same trip with the same seed. It can be put down and picked up, which is how a phone is played. No Steam there: its own scores and the text to share. Google Play's own board is left out of v2: it is one more sign-in, it shows only Android players, and we found nothing that says whether it works in Cuba.
- **PC and phone get the same islands only on the same seed version**, so a v2 update should reach both stores together.

## Is a server needed?

No. The date gives the seed, the profile keeps the scores, Steam lends its boards and the text travels by chat.

One thing would need a server of ours: **one board for PC and phones together**. The bill is small and the work is not.

| Players a day | 100 | 1,000 | 10,000 |
| --- | --- | --- | --- |
| AWS, a month (list prices, 5 calls a player) | $0.04 | $0.38 | $3.78 |

- An attack on a table with a cap of 20 calls a second would cost at most about $250 a month; without a cap, hundreds of dollars a day.
- The rest is not on the bill: fake scores (the run lives on the player's machine, so a server gets a number and not a proof), rude names, a privacy page and a way to delete your data, and somebody to answer when it breaks.
- `CLAUDE.md` keeps the backend out of the game until v3. This waits for it; the seam leaves the place ready.
- Ready-made services: Talo is free to 10,000 players and then $24.99 a month; LootLocker jumps from free to $500; Epic says its services are not available in Cuba.

## What v1 has to change

**Nothing.** v2 can keep the daily in a section of its own in `perfil.cfg`, which a v1 build carries through untouched. Two rules for v2: never raise the profile's `VERSION` for this (a v1 build would set the file aside and start empty), and put nothing new inside sections v1 already knows (it drops the keys).

Worth doing in v1 because it is cheap, in this order:

1. **Date, version, oficio, party size, level, length and mile in each log entry.** The only thing that cannot be recovered later: v1's runs will have none of it.
2. **Seed the crossings** (point 1 above). It also makes a bug report's seed worth something.
3. **The game's version in the kept run**, so an update can tell that the island under a kept run was drawn by another build.
4. Two small faults found on the way: a shark killed this run opens Grandpa's knife one run late (`LibretaKeeper.close_run` checks keepsakes before the album adds its kills), and unknown plants avoid what is still lying from the island before (`Matas.furnish` runs before it is cleared), so their cells can depend on what was picked up. Both are from reading the code, not from playing.

## Scope of v2, in building order

| # | Change | Size |
| --- | --- | --- |
| 1 | The same sea: crossings, spawns and loose rolls from the seed (the crossings can go in v1) | M |
| 2 | La clave: four words, a field to type them, copy and paste, the seed version and its test | M |
| 3 | Lo que toca hoy: date, equal start, one try, its own kept run, run id, the month's page, the text; alone first, then the group | L |
| 4 | La cola: the score record, the seam, your own list; Steam's row goes with the Steam change | S |
| 5 | Las medidas: the mechanism with Operativo nacional and La venganza del cangrejo | M |
| 6 | The other six, one small change each | S each |
| 7 | Saturday's medida in the daily | S |

If it must be shorter, stop after 5. 1 to 3 are the heart of it and need neither Steam nor a server.

**Not in v2:** a server of ours, Google Play's board, a weekly run, a short daily, points for challenges, replays or ghosts.

Specs that change when it is built: `endings-progression` "Seeds and dailies" (07:00 UTC, what earns and what does not) and "Challenges" (the list, the last bar), `secret-cay` (daily yes, typed seed no), and `docs/GAME_DESIGN.md` §14.

## The owner's choices

Each has a default, which is what gets built if nothing is said.

1. **One board for PC and phones before v3?** Default: no. Yes means running a service: a few dollars a month, a privacy page and somebody to look after it.
2. **How long is the daily?** Default: the whole trip, 60 to 90 minutes, which can be put down. The other way is to end it at island 3, about half an hour, easier to do every day and never reaching land.
3. **The names and the jokes.** Default: as written here ("Lo que toca hoy", "La cola", "Las medidas" and the eight notices). They are a first draft for a Cuban ear, and any challenge can be swapped for a better one.

## Borrowed and rejected

| From | Taken | Left out |
| --- | --- | --- |
| Shattered Pixel Dungeon (`HeroSelectScene`, `Dungeon.initSeed`, `DungeonSeed`, `Rankings`) | A UTC day hashed out of the range people type; the ranked try spent at the start; replays that count for nothing; a daily dated in the future locks the next one; any text is a seed; badges off for typed seeds | One mixed score with a multiplier for challenges; the daily only after a win |
| Brogue CE (`SeedCatalog.c`, the "dungeon version" string) | A seed version apart from the game's, and a catalogue checked in CI | Seeded and normal runs in one table; proving a run by replaying its keys (ours is real time and online) |
| DCSS (`hiscores.cc`, separate score files for seeded games) | Seeded games kept apart; time counts only after how far you got | Points for everything |
| Don't Starve Together (wiki: Lights Out, server presets) | A challenge is the normal game plus one rule, as data | No daily or seed found there to compare |
| Other games' dailies | One counted try (Spelunky, Slay the Spire, Isaac); the same setup for all (Shovel Knight Pocket Dungeon); friends' board first (Slay the Spire 2, after its boards filled with impossible scores); a result without spoilers (Wordle); the coming maps checked ahead (PEAK shipped one with a campfire nobody could reach) | Unlimited tries (Dead Cells): here knowing where the water is wins the day |
