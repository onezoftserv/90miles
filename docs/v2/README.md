# v2: where everything is

v2 comes after v1 on Windows and 1.5 on Android (owner, 2026-12-22). Until then nothing here is built. The plans say what and why; the OpenSpec changes say exactly what to build. Where the two differ, the change is right.

| Plan | What it covers |
| --- | --- |
| `docs/v2/new-content.md` | What each run brings that is new: the base, the six pieces and the hotel |
| `docs/v2/daily-seeds-challenges.md` | The daily run, a run's number shared as four words, and the challenges |
| `docs/v2/steam.md` | Joining a friend through Steam, achievements, score tables |
| `docs/v2/art/README.md` | How the new content looks: finished drawings, sizes and places for each change, to copy as they are |

## Changes already written

One row is one pull request to build it, except `y-la-balsa`, `el-amarillo`, `donde-caimos`, `la-lata`, `el-frio-y-el-merengue`, `hay-puesto`, `veintiseis-palmas`, `se-te-nota`, `doblando-turno`, `dos-casas-una-libreta`, `sacar-del-grupo`, `te-invitan-a-otra` and `tu-gente-en-steam` (two each), `felo-y-el-tareco`, `y-la-balsa-otra-vez`, `un-pasito-al-fondo`, `la-copia-de-steam` and `mas-de-una-entrada` (three each) and `mas-letra-chiquita` and `por-steam` (four each); their task lists say where each one ends. The tables do not wait for each other, but for two things: the daily's first three go in before `la-lata`, because it needs `que-viaje-es`, and the challenges come after the daily's ten. Before starting any of them, check its file names against main: they were written against the code of 2026-12-22.

**Three have been built once as drafts**, on 2026-12-23, to find what their texts got wrong, and were never merged: `la-misma-suerte` (built since, on 2026-12-30), `quien-es-el-ultimo` and `donde-caimos`. Whoever builds one starts from its patch: they are in the project files, `v2-specs/drafts/`, with a page that says what each leaves out and what the next change can use. The three came out at one and a half to twice the length counted; the lengths of the others are guesses made the same way.

### New content

A change with a page in `docs/v2/art/` is drawn already: whoever builds it copies the sheets and decides nothing about how it looks.

| Order | Change | What a player notices | Needs |
| --- | --- | --- | --- |
| 1 | `quien-es-el-ultimo` | A run never opens like the one before, and what has not come out for a long time gets its turn | Nothing |
| 2 | `vecinos-de-mar` | In every second run somebody comes alongside on one of the first two crossings and asks for one small thing | `quien-es-el-ultimo` |
| 3 | `y-la-balsa` | In every second run, on island 3 or 4, a clerk impounds your raft or a man sells it: wait, pay, or leave another way | `quien-es-el-ultimo`, `vecinos-de-mar` |
| 4 | `felo-y-el-tareco` | In every second run, on island 1, a man whose business has just been closed and the enormous thing it left him: drag it to the raft, tie it, and cross with a toilet | `quien-es-el-ultimo`, `vecinos-de-mar`, `y-la-balsa` |
| 5 | `el-amarillo` | In every second run, a man in yellow beside the arrow reads you the small print of each heading: much shorter with two sharks more, or no sharks and longer, or behind a cruise ship | `y-la-balsa`, `felo-y-el-tareco` |
| 5 | `a-mano-alzada` | With friends, where he is, the heading is voted by a show of hands, and always approved unanimously. A tie goes to whoever lost on an island before | `el-amarillo` |
| 6 | `donde-caimos` | Behind the beach where you land there is a golf course, a marina, a coffee window or a beach for dogs, with somebody in the middle of their own morning | Nothing |
| 6 | `tres-luces` | On the last crossing the coast comes up with three steady lights, each with a hint, and you paddle for the place where you want to land | `donde-caimos` |
| 7 | `la-lata` | On islands 3 and 4, one thing left in an old tin waits for your next trip, unless somebody got there first and left a note | `quien-es-el-ultimo`, `que-viaje-es`, `el-amarillo`, `a-mano-alzada` |
| 8 | `vecinos-que-vuelven` | Two more neighbours, whom you find again on the next beach | `vecinos-de-mar` |
| 9 | `se-vende-balsa` | Leave a raft behind and the next island has a man with a sign, selling it | `y-la-balsa` |
| 10 | `quien-da-mas` | Somebody ordered Felo's thing: take it to them, down the right road and on foot, and they pay twice what Ramón does. Others would take it too, for less | `felo-y-el-tareco`, `y-la-balsa`, `el-amarillo` |
| 10 | `el-frio-y-el-merengue` | Two more businesses: a fridge that only a squall fills, and a plaster cake that every gull goes for. And what you land with is in the last picture | `quien-da-mas`, `donde-caimos` |
| 11 | `hay-puesto` | At one arrow a run somebody wants a lift: a man with a nervous pig, one who calls the rocks and is wrong when he is sure, or a groom who rows and is being looked for. On the next beach they pay by how the trip went | `el-amarillo`, `a-mano-alzada`, `vecinos-de-mar`, `felo-y-el-tareco` |
| 12 | `otros-cuatro-sitios` | Four more places to land: a hotel pool, a line of people camping outside a store, a movie shoot and somebody's fifteenth birthday | `tres-luces` |
| 13 | `y-la-balsa-otra-vez` | Three more things that happen to the raft you landed with: two people have it out fishing, a booby is sitting on an egg on it, or the swell left it in the bushes | `y-la-balsa`, `se-vende-balsa` |
| 14 | `mas-letra-chiquita` | Five more headings on the paper: a current that pushes you to one side, a fog where rocks are heard before they are seen, a squall that leaves you water, the plane that drops food, and somebody else's fire with the guard's dinghy left alone | `el-amarillo`, `hay-puesto`, `y-la-balsa` |
| 15 | `un-pasito-al-fondo` | Three more who want a lift, and two of the six in most of the man's runs: one with a week of television in a stack that leans, two exes who do not speak and send each other word through you, and an inspector on his day off who tickets whatever you fish out | `hay-puesto`, `mas-letra-chiquita`, `vecinos-de-mar` |
| 16 | `veintiseis-palmas` | In one run of four island 2 is an open hotel. By night an old guard with a lantern walks its one road, your raft hangs with the pedal boats as number seven, and if he catches you he walks you to the bus stop | The base and the six; it changes words of `y-la-balsa`, `se-vende-balsa` and `la-lata` |
| 17 | `se-te-nota` | By day, with a paper wristband and a towel over your shoulder, you are a guest while you do nothing in a hurry. The third plate gives you away, and you sign for your own raft | `veintiseis-palmas`, `otros-cuatro-sitios` |
| 18 | `doblando-turno` | Put on the cap that says STAFF and nobody looks at you: they only ask you for ice. And at nine a trio, a magician or a conga, whichever this hotel has | `se-te-nota` |

The order is the one of the building table in `docs/v2/new-content.md`.

### The daily

Ten changes, one after another, about 9,200 lines with tests and documents. The first seven leave the game as it is for whoever does not look; the clave (4) can go out alone. The order is fixed: each stands on the ones before.

| Order | Change | What a player notices |
| --- | --- | --- |
| 1 | `la-misma-suerte` | Nothing. Two people on one number get the same fish for the same cast |
| 2 | `la-serie` | Nothing. A number says which islands a copy of the game deals |
| 3 | `que-viaje-es` | Nothing yet. A run knows whether it counts and whether it brings anything |
| 4 | `la-clave` | Every trip has four words, to give a friend or to go again |
| 5 | `soltar-no-es-llevar` | On the last island, and in a daily, being let go leaves you where you were |
| 6 | `el-oficio-que-te-toque` | Nothing yet. The date deals the oficio |
| 7 | `la-cuenta-del-viaje` | A kept trip no longer forgets how far it had sailed |
| 8 | `lo-que-toca-hoy` | The day's trip, alone: one try that counts, and a text to share |
| 9 | `lo-que-toca-al-grupo` | The day's trip with friends, on other islands |
| 10 | `la-cola-de-hoy` | The month's page and one's own line; a store's table plugs in here |

### The challenges ("las medidas")

Ten changes, after the ten of the daily. The first builds the window, the rubber stamp and everything under it, and shows nothing until the second gives it a medida to list. Then the order may change, except where the last column says so.

| Order | Change | What a player notices | Needs |
| --- | --- | --- | --- |
| 1 | `las-medidas` | Whoever has landed, or has tried five times, may tick up to two rules that make the next trip another thing, and lands with a rubber stamp | The daily's ten |
| 2 | `operativo-nacional` | A patrol on nearly every island. Once a day the boats run out of fuel for a minute: the loudhailer says at what time, and the day's strip has it marked | `las-medidas` |
| 3 | `la-venganza-del-cangrejo` | The crabs raid from the first night on, and there are more of them. Leave them their ration at the nest by day and they stay in | `las-medidas` |
| 4 | `temporada-ciclonica` | A squall every seven or eight minutes. A raft that is not tied takes the blow, and leaving with one on its way means meeting it at sea | `las-medidas` |
| 5 | `equipaje-de-mano` | Six slots and not twelve. What you wear takes none and brings a pocket, and a bundle makes one slot of four things | `las-medidas` |
| 6 | `ni-un-fosforo` | No lighter, flint or lamp lights. A neighbor's fire burns through the first night of most islands: hold a stick to it, and bring the flame home before it goes out | `las-medidas` |
| 7 | `balsa-de-segunda-mano` | The raft leaves with a hole, always the same one. Every blow at sea knocks the plug out; a rag put in on the beach takes the first | `las-medidas` |
| 8 | `ya-tienes-expediente` | The plane and the drone come for photos. Each photo is a cutter on the next crossing with a log before it, and two come one from each side. They have the one on your ID card already | `las-medidas` |
| 9 | `el-encargo` | Your aunt gives you a box for your cousin. It weighs like a stove, it clucks, and you may not open it. Lose it and it gets to the next island before you do. What was in it is told when you land | `las-medidas`, `felo-y-el-tareco` |
| 10 | `el-sabado-con-medida` | On Saturdays the day's trip brings one, the same for everybody | At least four of the eight |

### Through Steam

What the owner has to do first, and what it costs, is in `docs/v2/steam.md`. All of it can be written and tested with a pretend Steam before there is an account, but for `la-cola-en-steam`, which wants one evening with the account first.

**The copy and what it remembers.** The logros go in every copy and do not wait for the store. The rest is the copy that Steam sells, and stands on `la-copia-de-steam`.

| Order | Change | What a player notices | Needs |
| --- | --- | --- | --- |
| 1 | `los-logros` | 27 feats with a name and a laugh, on a side of their own in Recuerdos. Whoever comes from v1 has some won already | `que-viaje-es`; three of the 27 read `vecinos-de-mar`, `las-medidas` and `lo-que-toca-hoy` |
| 2 | `la-copia-de-steam` | The game from Steam, which plays the same with Steam closed. How the copy is made, checked and sent | Nothing |
| 3 | `logros-en-steam` | What they have won shows on Steam too, the past included. Another account on the computer is asked once whose it is | `los-logros`, `la-copia-de-steam` |
| 4 | `la-cola-en-steam` | The day's line has friends in it | `la-cola-de-hoy`, `la-copia-de-steam`, `logros-en-steam` |
| 5 | `dos-casas-una-libreta` | One libreta on every computer: runs, points, keepsakes and album, with nothing lost and nothing twice. Its first part, inside the profile, is worth having in the first v2 that goes out | `la-copia-de-steam`, `logros-en-steam`, `lo-que-toca-hoy`. It joins what `lo-que-toca-al-grupo`, `la-cola-de-hoy`, `quien-es-el-ultimo` and `la-lata` keep too: whichever is built last adds its rule |

**Getting in with a friend.** The first four need nothing of Steam's: they serve every copy, and they do not wait for the table above. What they stand on, `la-firma` (whoever has hosted you once can no longer pass for you at somebody else's), was built for v1, before anybody had a kept trip to bring along.

| Order | Change | What a player notices | Needs |
| --- | --- | --- | --- |
| 1 | `sacar-del-grupo` | Whoever hosts can put somebody out, in the lobby and in the run menu, and they cannot come back that evening | Nothing |
| 2 | `mas-de-una-entrada` | Nothing in the copies without Steam. Inside, one party can have several ways in at once | `sacar-del-grupo` |
| 3 | `te-invitan-a-otra` | An invitation in the middle of a trip asks, instead of being kept without a word | `mas-de-una-entrada` |
| 4 | `lo-dicho-tarde` | Nothing by address. Through Steam, one lost message does not hold up the ones behind it | Nothing |
| 5 | `por-steam` | "Invitar amigos": somebody in any house comes in with one press. No release goes out with it and without the next one, which takes Steam's numbers out of a fault report | 1 to 4, `la-copia-de-steam`, an account |
| 6 | `tu-gente-en-steam` | "Unirse" lists the friends who are playing; your Steam name; what you are doing in the friends list; the game waits under Steam's window | `por-steam` |

## Things every change of v2 keeps

- **Numbers that make a run easier or harder** go to the project's Duet chat, which owns difficulty, in the pull request that brings them. The merge does not wait for the answer.
- **What a number deals.** A change that moves what a run's number brings (a new neighbour, a new scene) says so in its proposal, because two copies that share a daily or a number must deal the same.
- **The raft may have a name** (`la-balsa-con-nombre`, in v1). A line that speaks of the raft may use it (`LaBalsa.name_in`, 18 letters at most, "" for most players) and must read as well without it. The corner of the deck around (14, −10) stays clear for what each player flies.
- **The words.** Spanish first, one player at a time (tú), and people who laugh at their own troubles (`docs/LORE.md`, `CLAUDE.md`). Every line of a change is in its `lines.md`, or in the requirement that shows it, in both languages.
