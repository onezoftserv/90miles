# v2: new content

Plan of 2026-12-22. Nothing here is built. Each part becomes an OpenSpec change, to be built when v2 starts (after v1 on Windows and 1.5 on Android). All of it already has its changes written, ready to build: the base, the six and the hotel after them. Where a change and this plan differ, the change is right. Which they are and in which order they go is in `docs/v2/README.md`. The daily, shared seeds and challenges are in `docs/v2/daily-seeds-challenges.md`; joining through Steam is in `docs/v2/steam.md`.

**In short.** Somebody with 20 runs behind them does not need more places. They need the places they already cross in a hurry to ask them something. So this plan has six things that change what every run asks, a small piece in front of them that deals what exists so the unseen comes first, and one new island, after the six. On paper, of the next 20 runs of somebody who already has 20, about 18 bring nothing they have not met today; with all of this, 3 or 4 would.

![What each one looks like, drawn with the game's own art](new-content.png)

Drawn before the changes were written: the raft stays on the beach, and nothing is dug up.

| | What | Kind | What it adds to a run | How often | Size |
| --- | --- | --- | --- | --- | --- |
| Base | **¿Quién es el último?** | dealing | What comes out is what you have not seen lately | Every ordinary run | 1,600 lines |
| 1 | **Vecinos de mar** | sea events | Somebody going about their day, in the two crossings where nobody is met today | 1 run of 2 | 2,650, in 2 parts |
| 2 | **¿Y la balsa?** | ways off | Somebody has your raft, and the other ways off are worth using at last | 1 run of 2, on island 3 or 4; 2 of 3 once all five cards exist | 7,400, in 3 parts |
| 3 | **Felo y el tareco** | person | A man with a new business each time, and the enormous thing it leaves on your raft | 1 run of 2, on island 1 | 7,850, in 2 parts |
| 4 | **El amarillo** | person, forks | The arrow at the fork has a price, a vote and, later, a passenger | 1 run of 2, at its three forks | 8,900, in 4 parts |
| 5 | **¿Dónde caímos?** | endings | Eight places to land, all of them in the middle of somebody else's morning | Every landing | 5,700, in 2 parts |
| 6 | **Lo guardao** | between runs | You leave one thing in a tin for whoever comes next, which is you | One thing at a time, if you want | 1,500 |
| After | **Todo incluido** | island | A hotel on island 2 where you hide by walking slowly with a towel | 1 run of 4 | 8,500, in 3 parts |

The order is the ranking. It is also the building order, with one rule: **the first part of each comes before the second part of any.** The six and the base are 15 pieces, about 38,750 lines in 34 pull requests. The first seven pieces, 21,050 lines and the daily's first three, are already a v2 that can go out: with them alone the 18 become about 5.

Words used below: a **run** is a whole trip, landed or not. A **seed** is the number a run's islands are dealt from. A **card** is one of the several ways the same thing can come out. The **host** is the player whose game the others joined; alone, it is you. The **last bar** is the sixth and last island, before the last crossing. The **bot** is a program that plays the game by itself; "careful" and "novice" are two ways it plays. **Lines** are lines added, tests and documents included, compared with pull requests already merged.

## What a player with 20 runs has seen

Counted by bots and by dealing thousands of runs from the game's own files. No person's run is in the data.

- **New things stop arriving.** New things of any kind per run, in twelve runs played in order: 76, 22, 3, 6, 11, 9, 1, 0, 1, 4, 0, 0. Dealt on paper, about 8 of the first 20 runs bring no island, person or scene not met before, nearly all of them after run 8.
- **The beginning is the most repeated part.** Islands 1 and 2 are 40% of the time of a careful run alone, and each has two drawings. On island 1 there is nobody in about 40% of the runs. Nobody is ever met on the first two crossings: the first brings a bottle or a bale in 18% of the runs, and the second brings the cutter every time.
- **The middle asks nothing.** Seven of ten careful stays on island 3 and half of those on island 4 last under two minutes. The wood washes up beside the raft, mending it takes 26 seconds, and nothing else is needed. The arrow at the fork turns for free.
- **The raft is always the answer.** Since it is mended with what lies on the beach, a worn one never pushes you to another way off. There are 16 ways off, and only three are the raft. Since 2026-12-23 eight boats tow a finished one behind them; with the other five it stays on the beach with what you fitted on it. (How often people use them is not known: the bot only knows the raft.)
- **At sea there is not enough to do.** With four aboard, each one is free 77 to 79% of the time before the last crossing, so about three of the four at any moment. A lone one is free 72 to 79%.
- **Words wear out first.** From run 5 on, 85% of the lines were heard before. "Keep characters fresh across runs" is fixing the words in v1; what those people do is still the same every time.
- **What has not run out:** endings (about 1 of 6 seen after 5 to 10 landings), ways off, the creature album. And some finished content is met once in 20 runs, if at all: the wedding is in 7 runs of 100, the blackout in 6, the dark lighthouse in 9.

Two things follow. One more rare place would be met by few and would thin out the others. And how slowly something is dealt matters as much as how much of it there is: on paper, ten meetings at sea dealt every second run remove nearly half of the runs with nothing new; the same ten dealt every run remove a quarter.

## Rules for all of them

1. **It asks something, and saying no has a flavour too.** No option means "walk past".
2. **It is told by the people who are already there.** At least one of Ramón, the libreta and the last page has a line about it, or it does not feel part of the trip.
3. **The first run has none of it, and after that one new thing starts per run:** Felo on the second, the neighbours on the third, the man in yellow on the fourth, the tin on the sixth, and nobody touches your raft before the fifth (the one you left behind is for sale from the first). The places to land and the three lights are there from the first run, for whoever gets that far: they explain themselves, and doing nothing is a right answer. Somebody who comes from v1 gets them in the same order, from their first run in v2, except that a neighbour may come on that first one: the neighbours only wait for a new player to learn the raft.
4. **Never two of these on the same beach at once** (the table below).
5. **Alone and offline it is whole.** Each one says how one player does it.
6. **In the daily and with a shared key it is dealt from the seed** and reads nothing from your profile but for words (which of a place's two scenes is told, what a light is called), so everybody gets the same, and rule 3 does not hold there: everything the seed deals may come at once. New content moves what a seed gives, so each release raises the seed's version, as the daily's plan says.
7. **It is built for a thumb too.** 1.5 comes before v2, so every panel fits a phone from the start.
8. **Nobody is laughed at for being poor, hurt or missing.** The joke is the paperwork, the gear and ourselves.
9. **Every number that makes a run easier or harder** (seconds, chances, prices, a crossing's length) goes to the Duet chat, which owns difficulty, before it is built. The ones here are first guesses.

| Where | Who may ask for something there |
| --- | --- |
| Island 1 | Felo |
| Crossings 1 and 2 | A neighbour at sea, in half of the runs. When the man in yellow's passengers exist, never with one of them aboard |
| Islands 2, 3 and 4, at the arrow | The man in yellow, in half of the runs. Where the number sends somebody for your raft he is not there, and the arrow has its prices all the same |
| Island 3 or 4, by the raft | Whoever has your raft |
| The island after one where you left a raft, on the beach | The man who is selling it. He counts as somebody who has your raft |
| Islands 2 to 5, inland | Somebody who wants the thing you are carrying. They speak only when spoken to, so they may share a beach with anybody, but nobody ordered it where somebody has your raft |
| Islands 3 and 4, near the raft | Nobody. The tin asks for nothing, so it may share the beach with any of them |
| The last crossing | Three lights |

## Base: "¿Quién es el último?"

The question every Cuban asks on reaching a queue. Here the cays are the ones waiting.

- **What it does.** Today a new run takes any number as its seed. The host will roll eight, read from each which looks, people and scenes it would bring, and keep one. First, never the same two drawings on islands 1 and 2 as the trip before. Then, the first of the eight that brings something due: never seen, or not in more than ten trips. The first two islands count three times as much as the rest, because everybody sees them. When a tin is waiting for you (part 6), it will only choose among the numbers with a road to it. The same small book gives the six below their turn.
- **It gives no prize to a crowd.** One thing that is due is as good as five, so new things do not come in a heap and full runs do not become the rule. (The first idea, the number with most that did not come out in the run before, took the wedding from 6 to 18% of the runs. And 16 or 32 numbers gave the same as eight.)
- **What it changes, on paper.** The first two islands come out the same two drawings as the run before in 31% of the runs today, and would in none for a careful player and 1.5% for a novice. The twin sandbars go from 33 to 39% of the runs, the fishing village from 33 to 41%, the wedding from 6 to 11%.
- **What it does not do.** It cures the repeats and not the shortage: alone, it spends what exists a little better and the runs with nothing new stay about as they are. That is why it goes first and not alone.
- **It changes a rule once, on purpose.** The game says today that what it remembers of you between runs chooses words, "never a price, a favour or a rule". From here it may also choose what is dealt. Never a price and never a favour.
- **Whose memory.** The host's. A guest may get a repeat.
- **The run says so** only when it brings back one of five things long unseen, and it names it: «Hoy le toca a la boda, que lleva 14 viajes haciendo cola.» / "It's the wedding's turn today. It's been waiting in line for 14 trips."
- **Size.** About 1,600 lines, two thirds of them tests, no art (counted on a draft; 850 was the guess). The change: `openspec/changes/quien-es-el-ultimo`.

## 1. Vecinos de mar (sea events)

**What happens.** On crossing 1 or 2, in every second run, somebody comes up one side of the raft, stays beside it for four seconds and drifts off. They are not doing what you are doing. For you this is the trip of your life; for them it is Tuesday.

| Neighbour | Wants from you | Leaves you |
| --- | --- | --- |
| A man on a slab of foam, only fishing | A little bait | A fish |
| The courier with the week's shows on a disk | Something to tie the bag with | One episode, and nobody will tell you how it ends |
| A man in an inner tube, waiting for the official ferry | To know if you are the ferry | A place in line. He is number four, so you are five |
| Two in a rowboat who cannot agree on north | Your opinion | Nothing. They take your advice and turn up on your next beach to complain about it |
| A beach inspector on a pedal boat | Your signature | A fine, which you may keep as a souvenir |
| A manatee going the other way | That you do not cut across it | A better mood |
| A long-distance swimmer whose support boat got lost | To know if you have seen it | Where the gap in the reef is |
| An ice seller whose stock is melting | That you buy now | Water. By the time you pay, that is what it is |
| An empty raft with a cheerful note from the people a ship picked up | That you leave something for the next one | What they left |
| The bottle that answers (promised in `docs/ISLANDS.md`, set piece 6, and never built) | An answer | An answer to the answer, on a later beach |

**The decision.** Each asks for one small thing. Giving it costs something you packed and the seconds you are not paddling. Keeping it has a line later on, because the run remembers. Four pay only in laughs, and nothing on screen says what you will get: the prompt says what you give.

**Alone** you let go of the paddle and hold the key at the rail, as with the other raft today; none of them can sink you. **With friends** somebody has to be the one who gives up the food.

> **El del corcho:** ¿Irme? Qué va, yo 'toy pescando. ¿Te sobra algo de carnada? / *Leaving? No way, I'm fishing. Got any bait to spare?*
>
> **El de la cámara:** Tengo el cuatro pa'l ferry. Ya 'tá aprobao, na' más falta el barco. ¿Es este? / *I'm number four for the ferry. It's approved, it just needs a ship. Is this it?*
>
> **Los del bote:** «¡El norte es pa'llá!» «¡Eso dijiste ayer, y amanecimos en casa de tu mamá!» / *"North is that way!" "You said that yesterday, and we woke up at your mother's!"*
>
> **El inspector de playas,** if you are alone: Déficit de personas por tabla. Eso se multa. Firme aquí. / *Too few persons per plank. That carries a fine. Sign here.*
>
> **El del hielo:** ¡Hielo, que se acaba! No es pregón, es que se acaba. A coco el pedazo. / *Ice, going fast! That's not a sales pitch, it's melting. One coconut a chunk.*
>
> **La libreta:** Un manatí pa'l sur. Le dije que era pa'l otro lao y no me hizo ni caso. / *A manatee, heading south. I told him it was the other way. He paid me no mind.*

Every line of the ten, in both languages, is in the two changes (`lines.md`).

**At run 20** you have met eight or nine of the ten. Each has another greeting for somebody they met before. The honest limit is ten jokes.

**Two changes.** `vecinos-de-mar` has eight of them, on the water alone: about 1,900 lines and seven small drawings. `vecinos-que-vuelven` has the two who need the next beach, the rowboat and the bottle that answers: about 750 more. Measured for them, in 168,000 crossings made with the game's own code: no stretch of either crossing goes ten seconds without something, so 15 seconds are cleared of rocks and driftwood; there is room for that in 98 crossings of 100 that leave island 1 in good weather, and island 2 is the second chance, before the cutter. The run's number deals them and no deck is kept in the profile, so the daily and a shared key need no exception; the base gives each its turn.

**Where it can go wrong.** The sea has one line of text for warnings, so they talk in a bubble over their own heads: one sentence each. The swimmer is nobody real: no name, age, record or country, and not always a woman.

**Why it is first.** It gives the most on paper for its lines, and it is at the beginning, where everybody is.

## 2. ¿Y la balsa? (ways off)

**What happens.** In two runs of three, once, on island 3 or 4, somebody has your raft. There are five cards:

| Card | What happens | The quick way out |
| --- | --- | --- |
| **Retenida** | While you mend it, a clerk walks up with a chain, a paper seal and three windows. He changes his cap as he goes from one to the next | Three stamps, and he keeps one fitting "as evidence". Or cut the chain |
| **En venta** | While you mend it, a man starts selling it to somebody else, with a guarantee | Buy it. Or prove it is yours: he asks one thing the screen does not say (where you built it, what it last ran into, who was aboard), and a wrong answer raises the price |
| **Prestada** | Two of the other balseros' people have it 12 tiles out, fishing | Shout them in, and it gets scraped. Or swim out and sit with them until something bites |
| **Con inquilino** | A booby has laid an egg on the deck | Finish the nest she began, or have words with the three gulls that laugh at her |
| **En seco** | The swell threw it up to eight tiles inland | Roll it down on driftwood, or push it between several |

The first two come to you, because most people never walk away from the raft. The other three are already so as you land, before anybody has seen it. It was settled when the run began, so standing guard saves nobody.

**The decision.** Three doors, and none is free.

- **Wait.** It always works. After about four minutes the clerk goes home, the buyer does not come, the balseros bring it back, the booby finds somewhere quieter for her egg, and somebody passing by helps you push in exchange for the story. But from island 3 on a raft on the beach builds the norte, as it does today, sooner for one player than for four, and you get thirsty.
- **Pay.** Quick, and it takes something you will miss: a fitting, goods, or noise. The chain and the shout bring the patrol's boat even to an island that had none.
- **Leave by the island's other way,** with what you carry, and the raft stays behind. This door is why this is here: it is the only thing in the plan that makes the other finished ways off worth using. A raft somebody has does not follow a boat. (On about 15 reefs of 100 every way off needs the raft, and there are only two doors.)

And if you left a raft behind, by any way, also in a run where nobody had taken it, on the next island there is a man on the beach with a sign (from the first run on, not the fifth). He is selling your raft, with your sail.

**Alone.** Everything can be done by one person. Three windows and one player is a walk, and has its own line. **With friends**, three people hold three windows, one talks to the seller while another unties, and everybody argues over whether the sail is worth it.

**The story.** The raft made of rubbish is suddenly the most wanted thing on the beach. The State protects it from you, a neighbour borrows it, a stranger sells it to you and a bird has more rights than you.

> **Funcionario:** Su medio flotante se encuentra retenido para su propia protección. / *Your flotation device is being held for its own protection.*
>
> **Funcionario:** La ventanilla dos abre cuando cierre la uno. Y en la uno también estoy yo. / *Window two opens when window one closes. And window one is also me.*
>
> **El que la vende:** ¿Tuya? Mejor, compadre: ya la conoces. Te la dejo barata. / *Yours? Even better, compadre: you already know her. I'll let you have her cheap.*
>
> **Los otros balseros:** ¡No la robamos, la cogimos prestá! ¡Cuando pique algo te la devolvemos! / *We didn't steal it, we borrowed it! You'll get it back when something bites!*
>
> **Cartel, en la isla siguiente:** SE VENDE BALSA CON VELA. Un solo dueño, que salió apurao. / *RAFT FOR SALE, SAIL INCLUDED. One owner, who left in a hurry.*
>
> **Última página:** Allá preguntaron por los papeles de la balsa. Era la única que los tenía. / *Over there they asked for the raft's papers. It was the only one who had any.*

**At run 20** each card has come two or three times, and the answer still moves: whether this island has another boat, what you would lose with the raft, what you carry to pay, who is with you.

**What writing them settled.** `y-la-balsa` has the first two cards and `se-vende-balsa` the raft you left; every line of both, in both languages, is in their `lines.md`. Read against the code and played on paper, several things above came out differently:

- With two cards it comes in one run of two, or the same clerk would be there every other time. The share goes up to two of three with the other three cards, and no further, or a new player's first trips would run out of numbers that leave them alone.
- Nobody comes for a party that landed without a raft. He says that it came in by sea today, and one built on that beach did not.
- Three doors turned out to be free, and a card with a free door is a toll. A bare raft now pays with two planks, the chain breaks the tool that cuts it, and untying it behind the seller's back leaves it loose.
- Waiting does not build the norte. Measured with the bot, it took a third of the landings with it; with the stay's clock stopped the wait still costs about 4 to 7 landings in 40, most of them thirst, and hardly less if it is half as long. That is the price of waiting, and both say so in their first words: the shade is free, the water is not.
- Cutting the chain brings nobody. A patrol called to the beach would have kept the freed raft there until night, so the quick door would have been the slowest.
- The seller asks two things and not three: what it last ran into, and how many times it ran into something. Where you built it is island 1 in nearly every run, and who was aboard has one answer for a lone player.
- He counts his price in coconuts, "the only currency that never drops", and takes it in as many goes as you need.
- Both bring a beach umbrella, because most reefs have no shade to lie down and wait in.
- The raft you left behind is for sale from the first run on, because whoever leaves one early needs it most; only after a crossing and never after a capture, or getting caught would be the cheapest way over. Since v1's boats tow the raft, left behind means by swimming, on a board, on the turtle, with the dolphins or by car, or that the tow failed.

`y-la-balsa-otra-vez` has the other three cards, where nobody means any harm:

- They do not wait for backs to be turned. Measured, a careful player turns theirs in half of the stays, and mostly after mending. But everybody's back *is* turned as they land: the raft is out of sight on nine landings of ten. So it is laid there, or not, before anybody looks.
- There is nobody to explain a bird or a raft in the bushes, so whoever comes near first says it: «¡Me bajé hace un minuto y ya hay un huevo en mi balsa!» / *"I got off my raft a minute ago and there's already an egg on it!"*
- The number deals an order of the five and not one name, and the first that the island has room for comes. A mangrove has hardly any dry place to leave a raft in.
- These three wait two and a half minutes and not four: they keep no office hours. The two who fish pay rent, in fish, unless you robbed them.
- Swimming out was going to be free, so it takes the time of a bite. The nest was going to be the worst door, so it is worth some Ánimo to see her sit down in it.
- What you left with any of them is for sale on the next island too. «¡Balsa con experiencia en huevos!» / *"Raft with egg experience!"*

**Size.** The mechanism with Retenida and En venta: about 3,200 lines, in two pull requests, the clerk and then the seller. Your raft for sale on the next island: about 800. The other three cards: about 3,400, in three pull requests, one a card. That is almost twice what this plan said: each of the three does something to the raft that nothing in the game does today.

**What it reuses.** One check already refuses a raft whose lashings are loose, and only the raft (`IslandRoutes.raft_refused`), so the other ways off stay open; a held raft is one more reason, told where the loose lashings are told, on the raft's own launch prompt (`InteractPrompt.raft_lines`; the sea closed by the hurricane already speaks there and is the pattern). While it is held on the beach you may mend it and open its box, and not sail it. Also the panel with prices and waits (`SetPieceData`, `la_cola.tres`) and giving a raft back with its fittings (`raft.gd`). **New:** who holds the raft, and telling it to whoever joins late; what the seller asks about (where the raft was built and what it last ran into, which nothing keeps today); remembering the raft you left behind until the next island, in the saved run too; and laying it there beside the raft's place and not on it, so that whoever does not buy can still build.

**Where it can go wrong.** If a card has one obvious answer it is a toll, so each price is tested. The panel never promises a third door where there is none. Never on island 5, so nobody reaches the last bar without a raft because of it, and never on an island you restart after a capture. On the last bar the half-built raft that a party without one finds today stays where it is, because it is the only way off for somebody who cannot pay; the seller stands beside it with yours. En venta is not dealt in a run where you left a raft behind: there the man on the next island is the joke. The bot has to learn it, or it will stand there waiting for the clerk for ever.

## 3. Felo y el tareco (a person, and what he leaves you)

A *tareco* is any useless old thing that nobody throws out. Felo's are the big ones.

**What happens.** On island 1, in every second run, there is a man under a palm with a sign. Each time he has a different business, and each time it has just been closed. What is left of it is the one big thing he had bought for it, and he would like you to take it.

| Felo was... | and what is left is | which on the raft... |
| --- | --- | --- |
| A plumber | A toilet, new, with its label | is white, and shows in a searchlight |
| A barber | The barber's chair | is the best seat at sea |
| A fridge repairman | A Russian fridge | cools nothing, fills with rain in a squall, and weighs like Russia |
| A party photographer | The painted backdrop, with a yacht | is, from far away and once, a yacht |
| The owner of a gym | A bicycle with no wheels | bails, if somebody pedals |
| A mattress maker | A mattress | is a bed at sea, until it rains |
| The man who hires out the cake for the photos | The cake for the photos: three floors, plaster | is what every gull goes for first |
| A sculptor | A bust of nobody in particular | is saluted by the first patrol, just in case |

You drag it to the raft, or two of you carry it. It takes the raft's one heavy place, everybody can see it on the deck, and in a swell somebody holds it or it had better be tied. From island 2 on, whoever is there wants it: Ramón and the other balseros nearly always, and El Loco, Mirta, Tito, Caridad or the tourist when they are on your road. Felo tells you which of them ordered it, by name, and when that person is on the next island the page of the fork says down which road. What you land with is on the last page and in the picture.

**The decision.** Take it or not. Keep it or let it go for this rope, now. Carry it inland on an island you would have left in a minute. Or throw it over the side in a bad moment, and live with that. Ramón never pays best: he gives the blessing. So the good deal is always somebody you have to go and find.

**Alone** you drag it at the slow speed the game already has, and tie it, because you cannot hold it and paddle. Refusing costs nothing but the joke. **With friends** two carry it at walking pace and everybody argues about who gets to sit in the barber's chair.

**The story.** Felo has never failed at a business, because none has lasted long enough. The trade is always allowed, and the big thing he bought for it has just been added, by hand, to the list of what is not. (The list is true: since February 2021 there is one of forbidden trades where there used to be one of permitted trades, and a barber, a plumber or a photographer is not on it. The line added by hand is ours.) He does not leave, for the reason he gives everybody.

> **Felo:** Felo, pa' servirte. Barbero, hasta esta mañana. Antes, electricista, hasta que llegó la luz. / *Felo, at your service. Barber, up to this morning. Before that, electrician, until the power came back.*
>
> **Felo:** Barbero no 'tá en la lista de lo prohibío. El sillón sí, que lo pusieron a mano. / *Barber isn't on the list of what's forbidden. The chair is. Somebody wrote it in by hand.*
>
> **Felo:** ¿Que por qué no me voy yo? ¿Y quién atiende el negocio? / *Why don't I go myself? Then who'd mind the store?*
>
> **Ramón:** ¡Mijo! Con eso tú te casas. Te doy soga, sal y la bendición. / *Mijo! With that you could get married. I'll give you rope, salt and my blessing.*
>
> **Tito:** ¿Comprarte eso? Mi hermano, si me quitaron la licencia. Te lo permuto: sin cola y sin papel. / *Buy that off you? Brother, they took my license. I'll swap you for it: no line, no paperwork.*
>
> **Garrido:** ¿Factura? Toda taza sin factura se presume desviada. / *Receipt? Any toilet without a receipt is presumed to be State property.*
>
> **Última página:** Cruzaste noventa millas con una taza de baño. En la primera esquina hay tres, en la acera, gratis. / *You crossed ninety miles with a toilet. On the first corner there are three of them, out on the curb, free.*

**At run 20** you have had each business about once, with other buyers in another order each time. This is also the "second person for the first islands, one who changes" that "Keep characters fresh across runs" asked for, and it gives Ramón and the rest something to ask that is not the same trap.

**What writing it settled.** `felo-y-el-tareco` has Felo, six of the eight businesses, Ramón's offer and the last page; every line, in both languages, is in its `lines.md`. Read against the code and played on paper, several things above came out differently:

- There is nothing to accept. The thing lies beside him from the start, and dragging it off is the yes: you see a toilet under a palm before anybody has explained it.
- The fridge and the cake go with the other buyers, because what makes them different from the rest is who wants them and which animals do.
- A big thing has to work for whoever plays well. The backdrop and the bust used to help only once the searchlight had found you, and a careful player is never found. Now being taken for a captain is worth standing up for: 10 Ánimo for everybody aboard, once a run.
- The toilet takes the edge off a squall and cannot be hidden from the cutter. If they find you, throw it over: they stop for it, because it is new.
- The rope is the price, and it is paid on island 1: the beach has exactly the ropes the raft takes, so whoever wants one more twists it from dry grass before leaving. The raft's prompt says so.
- The chair's share is each rider's, so "next!" means something with friends.
- Not in the first trip of a new player, whose first island teaches the raft.

The second part is two changes. `quien-da-mas` is who wants the thing and `el-frio-y-el-merengue` the two businesses that were left and the picture:

- El Chino and Tomás are not buyers. Nobody can promise that they will be where Felo says, and both already end every talk with a question of their own. They have a word to say about the thing instead. Caridad and the tourist take their place, and only people who are always there can be named.
- One of the five ordered it and pays about double what Ramón does; the other four and the balseros would take it too, for a little more than his. So a blind party always finds somebody and a party that steers finds the good price. Felo says that whoever orders pays best, or the choice would be made blind.
- Dragging it inland does not count as stay: a lone player would have paid the norte's first step for the walk to the farthest buyer and back.
- The man in yellow says nothing of it: he is there in a third of the runs that would need him. The page after the fork's line is there in all of them.
- The fridge keeps no food. Food hardly spoils in a run, and the tourists' cooler already does that. What ends runs is thirst, so it fills with rain in a squall; and it is paid for at every landing. It is a bet: most squalls come late, and so does most of the wear.
- The cake is worth most where nobody expected it: on island 1, where four gulls take two or three of a lone player's first coconuts, as long as they can see it. Each squall at sea takes one of its three tiers.
- What you land with stands in the ending's own picture, at one spot measured in each of the four, and never in the picture of the place behind the beach.

**Size.** Felo, six businesses, their thing on the raft, Ramón's offer and the last page: about 4,200 lines, in three pull requests (the things that need no hands, the three you use by hand, Ramón). It is half as much again as this plan first said, because a thing on the deck touches the swell, the squall, the cutter, the libreta and what every player's copy knows. Who wants it: about 2,000. The other two businesses and the picture: about 1,650, in two pull requests. Together almost twice what this plan said, for the same reason as the first part. Some 18 small drawings. **Reuses** heavy finds, dragged by one and carried by two, one of which already rides to the next island (`HeavyLoads`); people composed from parts; trades as data; the counts of who you met. **New:** the thing on the deck, which every player's copy must know about at sea; what each thing does there; and the deal of who wants what, which picks somebody on this run's road. A saved run already keeps what rides beside the raft (#507).

**Where it can go wrong.** It is the most text of the six. One line for each person and one for each thing, never one for each pair. If one buyer always pays best, the joke becomes a delivery. The planned challenge "El encargo" is a heavy package that cannot be opened or sold: it uses the same carrying, so whoever builds the second reads the first.

## 4. El amarillo (a person, and the forks)

**What happens.** At the arrow of islands 2, 3 and 4 there is now a man in a yellow uniform with a clipboard. In Cuba, inspectors known as *los amarillos*, for the yellow uniform of the nineties, stop State vehicles that have empty seats and fill them with the people waiting at the roadside. A private car may drive on. This one was sent to a sandbar with no road and does his job as if it had one. He is always there before you. «¿Y tú cómo llegaste?» «En botella, mi hermano. ¿En qué va a ser?» / *"And how did you get here?" "I caught a botella, brother. How else?"* (A *botella* is a bottle, and in Cuba it is also a lift.)

He reads you the small print of each heading, and it is always true:

| Heading | You get | It costs |
| --- | --- | --- |
| Por el veril | A shorter crossing | One shark more than the sea had in mind |
| Por el bajo | No sharks | Longer, through the weed |
| Por donde pasa la lancha | Clear water: they clear it | The cutter |
| Detrás del crucero | Twice the flotsam | Twice the rubbish |
| Con la otra balsa | Company | They will need something |
| Sin novedad | Nothing | Nothing. Nobody has ever believed it |
| *Second part:* Con neblina | A calm sea, and no cutter finds you | You see nothing either: rocks show up late |
| Con corriente de lao | A quarter less sea | It pushes you to one side all the way |
| Con turbonada | Water to take along | The squall |
| Y de día pasa la avioneta | The plane that drops water and food on whoever it sees | The American cutter, after it |
| Y viene visita | The patrol's dinghy, on its own on the shore | The patrol |

**A price is always something that crossing would not have had.** The cutter comes off island 2 whichever way you go, and nearly everybody leaves it at night, so those two are never dealt there: «La lancha va incluida.» / *"The cutter's included."* The prices are for the raft and for the boats that carry everybody. Leave swimming or on a board and he crosses the line out in front of you. If the needle is one of the roads he has nothing on it: «Esa ruta no figura en mi listado.» / *"That route does not appear on my list."*

**The decision.** Two headings, each with an island behind it and a price in front, and the island you want may be down the road you do not. With full bottles the dry island is a bargain; with a torn raft the short crossing may be the only one.

**With friends** there is a show of hands, from wherever each one is standing. The majority decides, and a tie goes to whoever lost the last vote of that run, so two friends take turns being right. If nobody has lost one yet, the last hand on the arrow decides, as it does today. After 15 seconds the hands that are up are the ones that count. Then he writes the minutes, which always say the same thing. He reads them aloud once a run, at the first vote somebody loses; the other times he only stamps, and the libreta keeps them. **Alone** you are an assembly of one, with minutes too.

> **El amarillo:** ¿Balsa estatal o particular? ...Particular. Se le nota en los palos. / *State raft or private? ...Private. You can tell by the sticks.*
>
> **El acta:** A favor, tres. En contra, uno. Se aprueba por unanimidad. / *In favor, three. Against, one. Approved unanimously.*
>
> **El acta, solo:** A favor, uno. En contra, el mismo, pero con disciplina. / *In favor, one. Against, the same one, but with discipline.*
>
> **El acta, al que perdió:** Perdió la votación. Queda autorizado a remar en desacuerdo. / *You lost the vote. You are authorized to paddle under protest.*

**The passengers.** In each of his runs, somebody sits by the arrow of one or two of the three forks and is going one of the two ways. They ride one crossing, eat nothing, count for nothing at the end, and on the next beach they pay by how the trip went. This is what the idle hands were waiting for. Six of them:

- the courier (the man you may have met in the inner tube), with the week's television in nine bundles, one stack that leans when you paddle too far to one side;
- a man with a pig that gets nervous two or three times in a crossing, and squeals if nobody scratches him;
- a man who knows the sea and calls every rock, wrong one time in five, and you can tell which: when he is guessing he says «seguro» (*"for sure"*). He speaks in a balloon and never on the line of the real warnings;
- two exes who still share a house and do not speak: you carry what they have to say across the deck;
- a runaway groom who rows like two and is being looked for;
- an inspector on his day off, for whom everything that floats by belongs to somebody, with a briefcase that scratches.

**Alone, no job of theirs falls in the same seconds as a swell, a shark or the cutter:** the bundles wait until it has gone by, and the pig gets nervous before the light and not under it. With Felo's thing on the deck, the passengers offered are the ones whose job has nothing to do with a swell.

> **El del puerco:** Se llama Treinta y Uno de Diciembre. No preguntes por qué, que él entiende. / *His name's New Year's Eve. Don't say the word dinner in front of him, he understands everything.*
>
> **El del paquete:** Internet hay. Lo que no hay es saldo. Mientras tanto, la internet soy yo, y a pie. / *Internet, yes. Money for internet, no. So for now I'm the internet, on foot.*
>
> **El que sabe:** ¡Piedra por babor, seguro! ...No me mires así. Cerca sí pasó. Más o menos. / *Rock to port, for sure! ...Don't look at me like that. It did pass close. More or less.*

**At run 20** you know every line of the small print by heart, and that is when it is best: a choice and no longer a surprise. The second time you carry the pig he has got through another December, and now he sleeps in his owner's bed.

**What writing it settled.** `el-amarillo` has the man and the six prices, and `a-mano-alzada` the vote; every line of both, in both languages, is in their `lines.md`. Read against the code and played by the bot, several things above came out differently:

- He comes in one run of two, by the run's number. In every run he would be furniture, and nothing could hold him back from a new player's first trips. In those runs the three arrows have their prices, and he is beside every one but the island where the number sends somebody for your raft. (The man who sells a raft you left behind can come up on his island: no number knows where you will leave it.)
- The prices are told by the arrow itself, after landing, when it turns and as the raft leaves, so nobody pays one unread. The man is there for the jokes, and to be asked again.
- **The short way is much shorter and has two sharks.** With one, and a little shorter, nobody could have told it from no price at all: the bot arrived the same.
- **The cruise ship's rubbish comes in walls.** Twice the rubbish, one piece on each side, floats past without touching anybody. Now each two close the way but for one side.
- The other raft needs nothing from you yet: the price is its company, with the hail it already has, if you have not robbed them. What they ask for comes with the passengers.
- The water where the cutter goes is empty of everything: no rocks, no rubbish, and nothing to pick up either. With only the rocks gone it was the best road every time.
- On island 2 three prices are dealt and not four: between a cutter and a squall there is no room for two sharks.
- A landed fish calls off one shark and not all of them, or one fish would pay the whole price of the short way.
- On a tie nobody wins by raising the last hand, or everybody would wait for the last second. The first tie leaves the arrow as it was; after that it goes to whoever lost on an island before. On the same island every tie ends the same way, or two players would only have to ask again.
- The vote ends as soon as the hands still down cannot change it, and each player may call one on each island. Who sleeps is not asked, and with the needle among the roads there is no vote.
- Whoever launches in the middle of a vote goes where the arrow pointed. «Eso también se cuenta como voto.» / *"That counts as a vote too."*
- He stamps nothing and asks for no signature: he is the only official in the game who gives something.

`hay-puesto` has the passengers, and the first three of them: the pig, the man who knows and the groom.

- One a run while there are three, and not one heading in three. With three of them, one evening in seven would have used up all the jokes, and the one who pays would have stood on the same sand as the next one who asks.
- He sits by the arrow and gets up when it points his way, so you see what a turn does to him before anybody explains it. If the boat has no seat he says so.
- These three first, because none of them waits for a swell: on most crossings the courier would have sat there with her bundles and nothing to do.
- The pig gets nervous only where the sea calls nothing. Whoever is alone lets go of the paddle for him, and that is the whole job. A squeal costs a little Ánimo and nothing else: no shark hears him and no cutter.
- The man who knows speaks three seconds before the game does, and never sends anybody into a rock: what he guesses about is always there, and always passes by on the left.
- The groom counts as one more at the paddle. Alone you steer like two, and with friends faster than any party can.
- They pay for how it went, and water is what a good trip pays, because water is what ends runs. When somebody was lost on the way he lays what he owes, says that he knows who is missing, and laughs at nobody but himself.

`un-pasito-al-fondo` has the other three.

- With six there are jokes enough for two in a run: in most of his runs one gets off on island 3 and another asks on island 4, and never two on one beach.
- The nine bundles are one stack. There is no swell on half of the crossings and no room on the deck for nine things, so what makes it lean is your own paddle: too far to one side and somebody has to put it straight. The news falls first, and nobody was going to ask for the news.
- *Must not sit on the same side* was no job at all, because the seats already are on opposite sides. The job is what comes of not speaking: she says "tell him he snores", you say something kinder, and he answers that.
- The inspector asks for the opposite of all the others: that you leave alone what the sea brings. Whoever looks in his briefcase finds a live lobster, and from then on neither of them sees anything.

`mas-letra-chiquita` has five more headings, eleven in all.

- Two of the six planned are out. *Only by night* cost nothing to whoever leaves at night anyway, and five minutes of thirst to everybody else. *An island with rope and no water* meant making another island, and the thirsty would have paid for it. The plane came in their place: the game already had it, on one stay in five.
- The last two talk about the island and not about the way there, so they hold however you get there, swimming too. The paper promises what comes and never that you will be quick enough.
- The current was the one that took measuring. The Stream's own push is nothing up to 2 tiles a second and loses the raft at 3, so the price is not the push: it is the side where the waves are breaking. You paddle a little all the time, or you cross over first and have your hands free for a while.
- The fog closes to five tiles, and to four with friends, because more hands dodge better. But each rock is heard before it is seen, and from which side.
- Rain at sea fills no bottle in today's game, so the squall got a rule of its own: whoever is aboard when it blows over has three cups to take along.
- Leaving island 2 the paper only gains the current. The fog there would hide the crossing from the cutter that is included.

**Size.** Four parts. The man and the first six prices: about 3,000 lines in two pull requests, the prices (1,800) and then the man (1,200). The vote: about 1,200. Together more than twice what this plan first said: one small print has to be read in four places and be true in every sea (the forks themselves were #225, 1,403). The first three passengers: about 3,000, in two pull requests, everybody and then the pig; the nearest is Papo with the companions' system (#179, 2,340). Five more prices, each of which touches another system: about 2,750, in four pull requests. The other three passengers: about 2,100, in three pull requests, one each. **Reuses** the arrow post (`RumboKeeper`, `RumboPost`), the numbers a way off already multiplies (`RouteData`), the Gulf tow that changes a crossing's plan once at the start (`lanchero_tow.gd`), companions' seats, the Ruta 90 bus stop. **New:** the price as a row of data, votes on the host (there are none in the game), a rider for one crossing, and the small jobs at sea. The journey's written rule, that anybody turns the arrow and the last turn stands, gives way to the vote where he is, and stays as it is where he is not.

**Where it can go wrong.** If one price is always the best there is no choice; that is measured with the bot. A price is never a trap: the day one lies, nobody reads them again. The lighthouse already shows what lies ahead, and the two must agree. The pig is never eaten and never hurt.

## 5. ¿Dónde caímos? (endings)

**What happens.** The last cutter goes, the coast comes up, and three lights stand on it: true ones this time. Each gives one hint, a smell or a sound. You steer for one, the other two go out, and the gap in the rocks opens in front of yours. You touch land as now. Then comes what is behind the beach, with its own picture and somebody who was not expecting you, and the ending goes on to its last words. It never falls between a loss and what is said of it: when somebody is missing, the pier, the head count and the empty chair come after.

The eight: a golf course at sprinkler time; a hotel pool where the towel man wants a room number and a class of retired ladies wants more knee; a marina that charges for mooring; a line of people camping outside a store, for fun; a movie shoot that finds you too realistic; a beach for dogs, where each one has its own water, its own shade and somebody asking if it is tired; somebody's fifteenth birthday in a garden by the canal; and a coffee window where nobody will let you pay until you give your opinion on the baseball.

**The decision.** Where you would like to have breakfast. No light is better, quicker or safer than another. A place you have landed at is called by its name on your own screen. The places are kept in Recuerdos, so a side light is how you complete them.

**Alone** you steer and read the hints; whoever touches nothing goes straight on, and lands. **With friends** the paddles decide, as they always have, and on two rafts the first to choose chooses for everybody.

> **Narrador:** Tres luces, y no parpadean. Izquierda: mástiles sonando. Al frente: ladridos finos. Derecha: olor a café. / *Three lights, not flickering. Left: masts clinking. Ahead: fancy barking. Right: the smell of coffee.*
>
> **Narrador:** Se apagaron las otras dos. Uno ya viene acostumbrao. / *The other two went out. We know a blackout when we see one.*
>
> **Narrador:** Detrás de la arena, hierba cortá parejita hasta donde da la vista. Y ni una vaca. Qué desperdicio. / *Behind the sand, grass cut perfectly even as far as the eye can see. And not one cow. What a waste.*
>
> **El de las toallas:** «¿Número de habitación?» «La que 'té vacía.» / *"Room number?" "Whichever one's empty."*
>
> **La profe de aeróbicos:** ¡Tarde, mi amor! ¡Ponte atrás y sube las rodillas! / *Late, honey! Get in the back and lift those knees!*
>
> **La directora:** ¡Corten! ¿Y ese personaje de qué agencia es? 'Tá demasiao creíble. / *Cut! What agency did that one come from? Way too believable.*

**At run 20** a careful player has landed about twelve times and, steering for the lights they do not know, just seen the eight. A novice may see none of them: the novice bot landed in 0 of 20 runs. That is why this is fifth.

**What writing it settled** (`donde-caimos`: the first four places, the golf course, the marina, the coffee window and the dog beach; and `tres-luces`):

- **The shore first, then the place.** With the place in front of everything, some thirty lines that say sand, beach or pier turned false: nobody walks up a beach on a golf course. The other way round only one line of the endings changes, in the third telling of *Solo*, which had left the beach already. That is why the first piece can go out alone, before there is anything to choose.
- Every run lands somewhere, by its number: three places are dealt, and without a light it is the one ahead.
- Each place has two scenes, and the second time there it is always the other one.
- **The last crossing is 10 seconds longer for everybody,** and not 15 for whoever goes to one side: that made curiosity a tax, and past 160 seconds a lone raft is swept past the coast. In those ten the Gulf Stream lets go and the sea takes nothing from whoever is swimming. The bot, given only ten more seconds of sea and no lights, landed 37 times out of 47; without them, 39.
- The raft makes for the light you have steered for, so you may let go of the paddle and bail. Today a raft left alone drifts back to the middle, so whoever let go to bail would have lost the light they had chosen.
- One of the three being always a place you know is dropped: the number is the same for everybody and cannot know it. With four places it happens by itself from the second one you know; with eight, later.
- With the Miami fisherman there are no lights: whoever is towed goes where the rope goes.
- The coast is drawn low enough to be seen. The lights the last crossing has today are under the day's panel, and nobody has ever seen them.
- The four of the second part have their change too (`otros-cuatro-sitios`). The pool and the class are the two scenes of one place, and the free place is the line outside the store: the game has been joking about lines since island 1, and this is one that people are in because they like it.

**Size.** Two parts. The first four places: about 3,200 lines in two pull requests, the pages and then the pictures (counted on a draft, most of it dialogues, pictures' files and tests; 2,100 was the guess); and the three lights: about 1,250. Together three times what this plan first said. Four more places: about 1,250. Like the endings' pictures (#239, 2,517 for six). **Reuses** the lights of the last crossing (`FalseShore`), the slots of the endings (`EndingScene`) and pictures composed from the game's own ground (`EndingArtData`). **New:** a place as a row of data with its lines and its picture, a second picture in one ending, three true lights, a reef gap that follows the one you chose.

**Where it can go wrong.** The end of that crossing is its fullest part. On the plain raft it lasts 150 seconds; the last cutter holds the screen until 140 and the rocks come at 146. So the crossing gets the seconds it takes to read three hints, and that length goes to the Duet chat with the bot's measure. And three more pages are 21 to 28 seconds of reading, which nearly doubles the ending of somebody alone: a gift the first times, three presses the tenth, and for a person to judge. The game teaches that a true light does not flicker, so none of the three does.

## 6. Lo guardao (between runs)

*Lo guardao* is what everybody has put away for when things get worse. (Say *el guardao* and a Cuban hears a man in jail.)

**What happens.** On islands 3 and 4 there is an old tin under a sign, near the raft. One press puts in it the thing in your hand, and this run goes on without it. In your next run a tin hangs from the arrow when it points to that kind of island. (The base sees to it that there is one.) You go for it or you do not, and it waits for as long as it takes. If you do, you open it. About one time in three somebody was there first. They left you something else, and a note.

**The decision.** You give up something useful now, in a run you may still win, for a run that does not exist yet. The next one pays too, because the tin pulls you to one of the two headings, and it may not be the one that suits you.

**Alone** this is your own feature: you leaving a present for yourself. **With friends** the tin is the host's: anybody may leave something in it for the host's next trip, and only the host takes it out.

**The story.** Whoever finds your tin does not steal. They exchange, and they explain themselves in writing. And somebody has put up a sign saying that there is nothing buried here.

> **Libreta:** En una lata dejé algo pa'l próximo viaje. Hacía tiempo que nadie me regalaba na'. / *I left something in a tin for the next trip. It'd been a while since anybody gave me a present.*
>
> **Nota:** Te lo cambié por unas chancletas. Lo tuyo 'taba mejor, por eso te lo cambié. / *I swapped it for some sandals. Yours was better, that's why I swapped it.*
>
> **Nota:** Te guardé la lata. El ron no, que se iba a evaporar y me lo tomé. Te dejé una toronja, pa' que no digas. / *I kept the tin for you. Not the rum: it was going to evaporate, so I drank it. I left you a grapefruit, so you can't complain.*
>
> **Cartel:** AQUÍ NO HAY NADA ENTERRADO. No insista. / *THERE IS NOTHING BURIED HERE. Please do not ask.*

**At run 20** what is in the tin is still whatever you chose last time, so it is never the same find twice. And when a run ends you already know a place you want to go in the next.

**What writing it settled** (`la-lata`):

- **No burying and no digging.** That needed a shovel for a thing worth one press. The sign is where the tin is, so there is nothing to look for either: the choice is whether to go to that island.
- **Islands 3 and 4, and not 5.** With one island to go whatever you leave is nearly free, and what you find is worth nearly nothing.
- **One tin, and it waits.** A new one in the place of the old let a friend swap your machete for a broken bottle, and one that is lost after some trips punishes whoever plays badly.
- No water and nothing that rots, because what kills a careful player late is thirst; and one of a thing, not the stack.
- It counts as something you landed with, so putting the run down does not lose it; and closing the game at the wrong moment can lose the thing, and never makes two of what you had brought.
- Twelve swaps with their notes, each of about the same use, or a laugh that still works for something. Nobody is ever told beforehand that there was one.
- A first measure with the bot, careful, alone and with everything bought: 32 runs won of 60 with nothing in the tin, 34 with a rope, 29 with a ration, 28 with a lighter. That is chance. With four cups of clean water, 37: the one thing that may matter is the one the tin refuses.

**Size.** About 1,500 lines and one drawing, in two pull requests: the tin (1,050) and then the road to it (450). The points were 568 (#161), the pit that is dug with the shovel 1,225 (#211). **Reuses** the way the pit takes the thing in hand (`Hueco`), the cells where a find may be buried (`buried_caches.tres`), what a run put down says it landed with (`RunSaveKeeper`), the arrow post. **New:** one more section in the profile, laying the tin, the table of swaps with its notes.

**Where it can go wrong.** It gives nothing you did not put in, and it stays out of the daily and of shared keys, where it would make players unequal. It is still help carried from one run to the next, and the written rule holds all of that together to at most 65% of runs won, so the bot plays with a full tin again before it goes out.

## After the six: Todo incluido (an island)

The first new place, once the six are in. It is what a trailer would ask for.

**What happens.** Island 2 gets a third face, beside the coast cay and its fishing village: a hotel, open and full, at the end of a causeway. There is water, shade, a buffet and music. The one thing you may not be is yourself.

Here hiding works backwards. By day, walk upright and slowly, with a wristband on and a towel over your shoulder, and you are a guest: nobody looks. Run, crouch or carry a machete and it shows. With a cap on you are staff: you may run and carry whatever you like, and everybody asks you for something. Your raft has been filed with the pedal boats, as number seven. To mend it there is what a hotel has: umbrella poles, air mattresses and curtain cord.

- **By night** there is one old man with a lantern who walks the one paved road, and you can see him coming.
- **The wristband** is a day pass and is good from six to six. After that you are staff, or you are yourself.
- **The buffet** feeds you as often as you like, one plate at a time. The third plate gives you away, to a cook who is from your neighborhood.
- **The entertainer** may pull you into the game by the pool. If you leave halfway it shows; if you stay, you may win.
- **At nine there is a show**, and the beach is empty. One of three, from hotel to hotel: a trio with one song, a magician who has never got anybody back, or a conga that goes down to the boats behind the guard.
- **If they catch you** nobody is arrested. The guard walks you to the bus stop at the end of the causeway, very politely, and what you took goes back. The stop is the Ruta 90, which has a road at last. The bus is coming any minute now.

**The decision.** Every trip along the beach is what to carry and as whom. Guest: comfortable, slow, one thing at a time, until six. Staff: free to move, always interrupted. Yourself: fast, by night, between two passes of a lantern.

**Alone** there is one wristband and one cap, and one person can be all three in a day. **With friends** there is one wristband less than there are of you and one cap for every two, so somebody works.

**The story.** For years Cubans were not allowed to stay here. Since 2008 they are, if they can pay. You cannot. The first to notice is the chambermaid, who has a cousin just like you, and the people who work here are on your side.

> **La camarera:** Camina despacio, mi amor. Aquí el único que corre es el que trabaja. / *Walk slow, mi amor. The only ones who run here are the ones who work.*
>
> **El custodio:** Disculpe, ¿usted es huésped? Es que por este caminito nada más paso yo. / *Excuse me, are you a guest? I'm usually the only one on this path.*
>
> **La del bufé:** ¿Tercer plato? ¿De esto? Ay, mi vida: tú eres de mi barrio. / *A third plate? Of this? Oh, sweetheart: you're from my neighborhood.*
>
> **La animadora:** ¿Y tú de dónde nos visitas? ¡Qué bien hablas el español! / *And where are you visiting us from? Your Spanish is so good!*
>
> **Otra huésped, canadiense:** Hola. Tu pulsera es de papel. La mía también. La buena la tiene Gary. Fue a una excursión. / *Hi. Your wristband's paper. So is mine. Gary has the good one. He went on an excursion.*
>
> **El mago:** Desaparecer me sale siempre. La vuelta es la que no he ensayao. / *The disappearing always works. It's the coming back I haven't rehearsed.*

(Gary is the tourist who has been stranded for eleven days on the mangrove, which is usually the very next island in the runs that have it. His towel is here.)

**What writing it settled.** `veintiseis-palmas` has the place and its night, `se-te-nota` the wristband, the towel and the day, and `doblando-turno` the cap, the shows and the game by the pool; every line of the three, in both languages, is in their `lines.md`, and the map, cell by cell, in the first one's `map.md`. Drawn, walked and measured in a copy of the game, several things above came out differently from the first plan:

- **Night comes first.** Nearly everybody lands on island 2 between eleven at night and four in the morning, when a wristband says nothing. So the first change is a hotel at night, whole by itself.
- It comes in one run of four, never in anybody's first four trips, and the fishing village keeps its third.
- No patrol comes near it, and that does not make a run easier: of the same 40 trips the careful bot landed 29 with no patrols on island 2 and 28 with them. What it gives back is some five minutes, and the hotel is there to be played in them.
- The raft is not held by anybody. It hangs on a hook with the pedal boats: six seconds, unseen. By day a man sits there, who has lunch from twelve to two. With a wristband you sign for your own raft; with a cap you count the boats, and there are six.
- Being caught is four seconds of black and one line about the guard's knee. It leaves the hotel with no guard for three quarters of a minute, so with friends somebody will do it on purpose.
- What shows is what you do and what you carry, and never how you look, talk or dress.
- The price of the cap is being asked for things, as far as the guests can shout, which is as far as your raft.
- The guard has had no coffee. Whoever brings him one without spilling it has the hotel until the next morning.

**Size.** Three changes of two pull requests each, about 8,500 lines: the place and its night 3,300, passing for a guest 2,500, passing for staff and the shows 2,700. The first plan said 6,000. The hotel is whole after each of the six. **Reuses** the way a drawn island takes another face (`ChainVariantData.layout`), the crew that swims by the clock (`Chapuzon`), the inspector's six seconds, the bus stop. **New:** a ground that is paved, a guard who is worked out from the clock on every machine, and what you look like to people, read from how you move and what you carry.

**Why it is not among the six.** It is the dearest thing here for how often it is met, and by the count below it hardly moves the runs with nothing new. It is worth building because no other idea turns a rule of the game round, and because it is on island 2, which every run crosses.

## Building order

| # | Part | Lines |
| --- | --- | --- |
| 1 | Base: ¿Quién es el último? (`quien-es-el-ultimo`) | 1,600 |
| 2 | Vecinos de mar, the eight on the water (`vecinos-de-mar`) | 1,900 |
| 3 | ¿Y la balsa?, with Retenida and En venta (`y-la-balsa`, in 2 pull requests) | 3,200 |
| 4 | Felo, six businesses and the thing on the raft (`felo-y-el-tareco`, in 3 pull requests) | 4,200 |
| 5 | El amarillo: the man and six prices (`el-amarillo`, in 2 pull requests), the vote (`a-mano-alzada`) | 4,200 |
| 6 | ¿Dónde caímos?, with four places (`donde-caimos`, in 2 pull requests) and the three lights (`tres-luces`) | 4,450 |
| 7 | Lo guardao (`la-lata`, in 2 pull requests), once the daily's first three are in | 1,500 |
| | **21,050 lines so far. v2 could go out here** | |
| 8 | The two neighbours who come back (`vecinos-que-vuelven`) | 750 |
| 9 | Your raft for sale on the next island (`se-vende-balsa`) | 800 |
| 10 | Who wants Felo's thing (`quien-da-mas`), the fridge, the cake and the thing in the last picture (`el-frio-y-el-merengue`, in 2 pull requests) | 3,650 |
| 11 | The first three passengers (`hay-puesto`, in 2 pull requests) | 3,000 |
| 12 | Four more places to land (`otros-cuatro-sitios`) | 1,250 |
| 13 | The other three raft cards (`y-la-balsa-otra-vez`, in 3 pull requests) | 3,400 |
| 14 | Five more headings (`mas-letra-chiquita`, in 4 pull requests) | 2,750 |
| 15 | The other three passengers (`un-pasito-al-fondo`, in 3 pull requests) | 2,100 |
| | **38,750 lines: the base and the six, whole** | |
| After | Todo incluido: the place by night (`veintiseis-palmas`), passing for a guest (`se-te-nota`), passing for staff and the three shows (`doblando-turno`), in 2 pull requests each | 8,500 |

The seventh piece has to know which runs bring things from home, and that is the daily's third change (`que-viaje-es`). So the daily's first three go in before it: three small pull requests, about 2,500 lines, that no player notices. They are counted with the daily and not here.

**These counts run short.** Three of v2's changes were built once as drafts, never merged, on 2026-12-23: `quien-es-el-ultimo`, `donde-caimos` and the daily's `la-misma-suerte`. They came out at 1.9, 1.5 and 1.8 times what had been counted, nearly all the rest in tests and data, and their rows here have the real number. The others are still guesses made the same way: plan them at half as much again, or twice.

The biggest pull request is Felo's first, about 2,500 lines; the dominoes night had 2,474 (#329).

## What a run looks like with all of it

Run 14, two players. On the first beach Felo has been closed down as a barber, so there is a barber's chair on the raft. On the first crossing a man in an inner tube asks whether you are the ferry. Island 2 is the village, which you had not seen for a while. At the arrow the man in yellow has the short way with two sharks, or the long way with a gentleman and his pig: one hand each. It is the first vote of the run and nobody has lost one yet, so the arrow stays where it was: the pig. The man in yellow writes down that it was unanimous. On the way over somebody scratches the pig. On island 3 his owner pays you, and you mend and go. On island 4 a man is selling your raft, chair included; he asks what it last ran into, and only one of you remembers. Before leaving, one of you puts the spare machete in a tin for next time. On island 5 Tito gives you eight nails, a sip of coffee and a life vest for the chair, in tears, because he ordered it from Felo and had the sales pitch ready. On the last crossing, once the cutter has gone, one light smells of coffee and another is the hotel pool, where you have landed before. You steer for the pool, and this time there is a class, and you are late for it.

## Does it work? On paper

The player this plan is for first. Dealing runs 21 to 40 of 3,000 pretend players with the game's own odds, runs that bring no island, person or scene not met before:

| Built | Careful player | Novice |
| --- | --- | --- |
| Today | 18.2 of 20 | 16.4 of 20 |
| The first seven pieces | 5.1 | 5.3 |
| The base and the six, whole | 3.3 | 4.0 |

And somebody who starts from nothing, their first 20 runs (6,000 players, and 600 for the last two rows):

| Built | Careful player | Novice |
| --- | --- | --- |
| Today | 7.6 of 20 | 7.2 of 20 |
| With the neighbours | 4.1 | 3.9 |
| And the raft | 3.7 | 3.3 |
| And Felo | 2.6 | 2.3 |
| And the passengers | 2.3 | 2.0 |
| And the places to land | 1.8 | 2.0 |
| All of it, dealt by the base, when a new card waits 3 times in 10 | 1.4 | 1.7 |
| The same, 5 times in 10 | 0.9 | 1.3 |

The first seven pieces alone leave 2.8 and 2.5 here. The tin and the hotel are not in the table: the tin brings nothing new by this count, and the hotel leaves the 1.8 and the 2.0 as they are. Waiting has a price: at 3 in 10 a neighbour comes 8 times in 20 runs and not 9, the raft is taken 11 times and not 13, and a passenger rides 8 times and not 10. Each one alone, a careful player's 7.6 goes down to 4.1 with the neighbours, 5.1 with Felo, 5.4 with the places to land, 6.0 with the passengers, 6.6 with the raft and 7.4 with the hotel.

These were counted with the raft taken in four runs of five and a passenger riding in six of ten. With the shares the changes settled on (two of three, and one run of two) no row moves by more than two tenths: the raft is taken about 11 times in 20 runs and a passenger rides 8 or 9.

The last two rows, and the price of waiting, were counted with the first idea for the base, in which a new card sometimes waited for another day. The rule it has now has no wait and was counted apart, for what exists today and with the neighbours (`quien-es-el-ultimo`, `design.md` D8; `vecinos-de-mar`, `design.md` D1).

It is arithmetic and not play, and it only counts first meetings. **It backs the neighbours, Felo and the places to land.** That the raft goes second, and what the man in yellow and the tin are worth, is judgement: their point is that they are different the tenth time, and that has to be played. Read the differences and not the decimals: a second count with other assumptions gave 10 for today where this one gives 8. The scripts are in the project files (`v2-content/careers.py`, `veteran.py`, `base.py`).

## Next in line

Good ideas that lost to the six. Each says what would bring it back.

| Idea | What it is | Why not now |
| --- | --- | --- |
| **La República del Pilote** | On the last bar somebody has read the sign that says the piling is neither land nor sea, and has founded a country. It has a queue before it has a flag. It lasts as long as the tide | About 1,900 lines for an ending, and endings have not run out. First in line once ¿Dónde caímos? is built |
| **Lo que flota** | The opening `docs/GAME_DESIGN.md` promised: your first raft sinks in sight of the beach and you save one of three things bobbing by. Points buy another wave | It asks the same as Felo in the same minute. Points buy names and flags for the raft since v1 (`la-balsa-con-nombre`); it comes back if those are not enough |
| **El cuento** | The cutter asks what you are doing out there. You say you are looking for a cow. By the next island everybody has heard, and there were three | The funniest of all and the most text: 2,400 lines, some 180 short strings a language. It gains most from the lines written by AI, so v3 |
| **La brigada** | The fumigation crew comes ashore with a form for the raft, under "dwelling", and the smoke hides everybody, you included | Depends on how long people wait by day with the raft ready, which v1 has just shortened. Measure first |
| **Algo jala** | Something takes the line behind the raft and pulls: a marlin, a net, a manatee going to Cuba | 2,000 lines on crossings that already have the most to do |
| **Dominó de verdad** | Dominoes you can really play, against the other balseros | 2,800 lines; few runs spend a night ashore |

## Promised in the documents, and what becomes of it

| Promised | Where | Here |
| --- | --- | --- |
| The yacht graveyard | `docs/ISLANDS.md` | Built in v1 (#367) |
| The bottle that answers | `docs/ISLANDS.md`, set piece 6 | One of the ten neighbours, handwritten |
| The shipwreck opening | `docs/GAME_DESIGN.md` §3 | Next in line, as Lo que flota |
| A set piece for the last crossing | la-travesia | ¿Dónde caímos? |
| A second errand for the companions, and companions who talk to each other | los-encargos, tomas | Words and quests: to "Keep characters fresh across runs", when it finishes v1 |
| Vieja the turtle met again; the castaway who stays; a home that gets better | `docs/CHARACTERS.md`, `docs/REFERENCE_DST.md` | Not in v2. Each needs a memory that changes prices or favours, and the base only lets it choose what is dealt |
| Weather you can steer round | `docs/REFERENCE_DST.md` | After the squall's numbers settle |
| Parajes on the later islands | parajes-del-arrecife | Cheap data, one file each. Good filler between the big parts |
| Islands 7 and 8, a second deck on the freighter, a boat chase, the party on two islands | several | Turned down before, with reasons that still hold |

Also turned down here: the festival with fireworks and a taxi that leaves when it is full (one needs a night ashore, the other a reason to pay for a ride), a safari cay, houses on stilts and a salt cay (good places, but the hotel is the only one that changes how you play), an ending in the wrong country (the real thing is a grave one), and betting on the run (it could raise the age rating on a phone).

## What v1 should do first

One thing, and it is on its way (`desde-el-cayo`, #541). The written rule says somebody may be met at sea from the second crossing on, the one that leaves island 2, and in the game it started on the third.

## The owner's choices

Three, each with what happens if nobody answers.

1. **How far down the list v2 goes.** *The base and the six, whole, in the order of the building table: 15 pieces in 34 pull requests, about 38,750 lines.* It may go out any time after the seventh piece, at 21,050 and the 2,500 of the daily's first three.
2. **The new island.** Todo incluido laughs at a hotel that everybody on this coast has worked in and hardly anybody can pay for, which is closer to the bone than the rest. *It waits, as the first addition once v2 is out, with the staff on your side and no hotel or chain named.* If v2 needs a new place for its trailer, it is built before Felo, and everything after it waits for 3,300 more lines, or 8,500 with all three parts.
3. **Loading the dice.** The base makes an ordinary run avoid what you have just seen. *Yes.* Without it the rest still works, and repeats more.

## How this was made

Read: the design documents, the lore, the task list and the 544 archived changes for what was promised or dropped; the profile and the bots' logs for what repeats; what other games do to keep long players (their own notes and wikis). Two threads gave their measurements: "Keep characters fresh across runs" and "Make players want another run". Claude then wrote four proposals apart from each other, each caring about one thing only: variety, the joke, a party of four, and a player with 20 runs alone. Two of them had somebody hold the raft, and a third had a man who swaps you a boat for it. All four turned down a new island as too dear for how often it is met. A first draft went to four critical readers (one to build it, one to play it, one for the voice and the facts about Cuba, one for the numbers), who found 94 things to change, and a second draft to three more, who found 58; this is the third.

Not known: how any person plays. Every number is from bots or from dealing seeds, and the bots do not talk, trade or open panels. Sizes are by comparison with past pull requests and not from a task list. Nobody raised in Cuba has read the lines aloud yet, and somebody should before they ship.

Borrowed from other games, as ideas: the same stage in a second version for everybody (not one more rare stage), a person with several errands rather than several persons, cards dealt from a deck rather than rolled, and new things placed early in a run. Rejected: lists of prizes that multiply, optional areas bigger than the game, and events you pay to see.

## Sources

What is true about Cuba, opened on 2026-12-22. They inspire; nothing here retells a real case or names a real person.

- Los amarillos: [OnCuba, 2022](https://oncubanews.com/canaldigital/galerias/por-el-camino/los-amarillos). Hitching as *botella*: [NPR, 2011](https://www.npr.org/2011/09/02/140047235/in-cuba-women-often-prefer-thumbing-a-ride)
- The list of forbidden trades: [OnCuba, 2021](https://oncubanews.com/cuba/cuba-publica-la-lista-de-actividades-prohibidas-para-el-sector-privado), and what is on it: [Directorio Cubano](https://directoriocubano.info/actualidad/estas-son-las-124-actividades-por-cuenta-propia-limitadas-en-cuba)
- Hotels open to Cubans since 2008: [CBS](https://www.cbsnews.com/news/cuba-allows-citizens-to-stay-in-hotels); Cubans among the guests in 2024: [CiberCuba](https://en.cibercuba.com/node/315308)
- Fishing on slabs of foam: [WLRN, 2025](https://www.wlrn.org/americas/2025-04-11/cuba-corchos-fisherman). The week's shows on a disk: [Pulitzer Center, 2017](https://pulitzercenter.org/stories/cuba-weekly-package). The ferry approved in 2015: [NPR](https://www.npr.org/sections/thetwo-way/2015/05/06/404648523/u-s-approves-ferry-service-from-florida-to-cuba), and still not started in 2024: [Directorio Cubano](https://www.directoriocubano.info/actualidad/ferry-entre-la-habana-y-miami-reiteran-interes-por-abrir-la-ruta/)
- Swapping houses: [Brookings](https://www.brookings.edu/wp-content/uploads/2016/06/Phil-Peters-Cubas-New-Real-Estate-Market.pdf). One cake for the photos: [CubaNet, 2019](https://www.cubanet.org/?p=198854)
