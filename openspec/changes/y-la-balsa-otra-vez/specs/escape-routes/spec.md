## ADDED Requirements

### Requirement: The raft lent out to fish
When the card is the loan (`prestada`), the party's raft SHALL not be on the beach as they land: it floats 11 to 13 tiles from its site and at least 4 from any land, over deep water with nothing but water between it and the beach its site is on, on a cell from which its whole picture is on the screen of somebody who stands at the site (17 tiles or less to a side, 9 or less up or down), or 9 to 11 tiles off by the same rules where there is no such cell. Two of the other balseros' people are fishing on it, and it is drawn there as worn and as fitted as it is. Their umbrella stands by the empty site and shades as the clerk's does. The arrow that points at the raft SHALL point at the empty site until they have called out, and at them from then on. When the first living player comes within 10 tiles of the site, or 20 s after the landing, they SHALL call out who they are and what they left (`lines.md`), and once more half way through their time; what they say of a thing of Felo's or of a patrol boat comes 8 s after those first words at the earliest.

While it is lent the raft cannot be mended, fitted or launched, and its locker and its stove cannot be used; nothing on the beach answers for them, and the empty site keeps nobody safe. A heavy find that came with it lies on the sand by the site. The patrols take no notice of the two, nor do animals. The loan SHALL end by the first of these:

- **their time**: 150 s after the landing, or as a squall is warned (with one warned or blowing as the party lands, as soon as they have called out): they bring it in and leave 2 salted fish beside it (3 if the party helped the other balseros in this run, none if it robbed them, whatever else it did);
- **a shout**: a player standing at the empty site holds interact for 1 s; it is a noise of 12 tiles for whatever hears noises, and they come at once and run it up the sand, which takes 12 of its integrity but never leaves it under 30; the conch horn blown on that island is the same shout;
- **a swimmer**: a player who swims to it and holds interact within 1.5 tiles for 1 s climbs onto it, sits with them until something bites (20 s, data) and is brought in with it, and gets a raw fish, a salted one while there is a red tide, or nothing if the party robbed them; nothing is scraped.

Until the raft is on its site that player, and any other who climbs on meanwhile, SHALL sit on it: they do not swim, tire or move, nothing strikes them and no patrol sees them, and they are then set down beside it, as is whoever drops off the network meanwhile. The fish is one, for the first. A shout or a squall while they sit brings all of them in at once, by its own rule.
They row it in at 2.5 tiles/s in a straight line, and the raft is on its site, whole in every other way, as it was landed. Then they pick up the umbrella and walk off. With exactly 1 player, offline, the same.

#### Scenario: Solo, it is not there
- **GIVEN** one offline player on a run whose number deals the loan to island 3, who lands there with a raft at 58 that has an awning
- **WHEN** they walk towards the arrow
- **THEN** it leads to an umbrella on the sand and no raft, one with an awning floats 12 tiles off with two people on it, and at 10 tiles from the site they call "¡Oye! ¡La balsa 'tá aquí, no te asustes! ¡Es un momentico!"

#### Scenario: Solo, one shout
- **GIVEN** the same player at the empty site
- **WHEN** they hold interact for 1 s
- **THEN** within 6 s the raft is on its site at 46, no fish lies there, and it can be mended and launched

#### Scenario: Solo swims out
- **GIVEN** the same player with an empty bag and energy 100
- **WHEN** they swim to the raft and hold interact for 1 s
- **THEN** they sit on it, 20 s later it is rowed in, and they stand on the beach with a raw fish and the raft at 58

#### Scenario: Solo waits
- **GIVEN** the same player, who lies down under the umbrella
- **WHEN** 156 s have passed since the landing
- **THEN** the raft is on its site at 58, 2 salted fish lie beside it, and the run is marked `balsa:prestada:hora`

#### Scenario: Solo, the locker is out there too
- **GIVEN** the same player with nails in the locker of the lent raft
- **WHEN** they press at the empty site
- **THEN** no locker, stove or mend is offered, and once the raft is back the nails are where they were

#### Scenario: Solo, it rains as they land
- **GIVEN** one offline player who lands with the loan on that island and a squall blowing
- **WHEN** the two have called out
- **THEN** they say "¡Recoge, que viene agua, y la balsa es ajena!", bring it in and leave 2 salted fish

#### Scenario: Solo, a swimmer who robbed them
- **GIVEN** one offline player who robbed the other balseros on island 2 and swims out to the raft
- **WHEN** they are set down on the beach with it
- **THEN** the raft is whole, there is no fish, and they hear why

#### Scenario: Solo, no water for it
- **GIVEN** an island 4 with no deep water 9 to 13 tiles from its site
- **WHEN** the loan is the first card of the run's order
- **THEN** the second card comes in its place

#### Scenario: A client swims, the host waits
- **GIVEN** a host asleep under the umbrella and a client who reaches the raft swimming
- **WHEN** the client holds for 1 s
- **THEN** the client sits on it, 20 s later the raft comes in with them, the host gets up, and both can launch it

### Requirement: The raft with a tenant
When the card is the bird (`inquilino`), a booby SHALL be sitting on an egg in the middle of the raft's deck as the party lands, a nest she began SHALL lie on the nearest free dry cell that is at least 2 tiles from the water and 14 steps or more from the raft (or the farthest there is), and three gulls SHALL sit on free dry cells 10 to 20 tiles from the raft, apart from one another ("The booby and the three gulls" of `creatures-ai`). When the first living player comes within 6 tiles of the raft, that player SHALL say aloud, in turn, what it is, why and what can be done (`lines.md`). The raft is mended, fitted and used as always; only the launch is refused. She leaves by the first of these:

- **the nest**: three things put in it, each a hold of 1 s, by anybody, of driftwood, dry grass, feathers or an old newspaper, in any mix; what is put in is spent, and as she sits down in it every living player within 8 tiles of it gets 10 of Ánimo (data);
- **the gulls**: each of the three told off once, by the press that shoos a gull;
- **her time**: 150 s after the landing, and never under 45 s after those first words.

By the first two she SHALL fly to the nest with the egg and stay there until the party leaves the island; by the third she flies off over the nearest deep water. While both are unfinished the raft's prompt SHALL say how the nest and the gulls stand, how far and to which side the nest lies, and to which side the next gull laughs. The egg can be neither taken nor eaten, which a second press on the raft is told, and nothing the players have can hurt her. With exactly 1 player, offline, the same.

#### Scenario: Solo finishes the nest
- **GIVEN** one offline player with 2 driftwood and a bunch of dry grass, and the tenant on their raft
- **WHEN** they hold three times at the nest
- **THEN** the three things are gone, she flies to it with the egg, they have 10 more of Ánimo, the raft can be launched and the run is marked `balsa:inquilino:nido`

#### Scenario: Solo has a word with the gulls
- **GIVEN** the same player with an empty bag
- **WHEN** they tell off the three gulls, one after another
- **THEN** none of the three comes back, she moves to the nest as it is, and the run is marked `balsa:inquilino:gaviotas`

#### Scenario: Solo, half of each
- **GIVEN** a player who put one thing in the nest and told off two gulls
- **WHEN** they read the raft's prompt
- **THEN** it says 1 of 3 and 2 of 3, with the steps to the nest and the side of each, and neither counts for the other

#### Scenario: Solo gathers first
- **GIVEN** one offline player who comes within 6 tiles of the raft for the first time 140 s after the landing
- **WHEN** 30 s more have passed
- **THEN** she is still there, and at 185 s after the landing she flies off

#### Scenario: Solo mends under her
- **GIVEN** the raft at 40 with the tenant on it
- **WHEN** the player mends it once
- **THEN** it is at 75, and she has not moved

#### Scenario: Solo, a squall
- **GIVEN** the tenant on the raft
- **WHEN** a squall passes over the island
- **THEN** she is still there

### Requirement: The raft up in the bushes
When the card is the high ground (`seco`), the party's raft SHALL lie as they land in a straight line inland from its site, 8 tiles from it or as many as fit down to 4, on open ground with nothing growing, standing or lying under it nor on its way down, and never where that is nearer to other water. The site is empty, and its arrow points at the raft. When the first living player comes within 6 tiles, that player SHALL say aloud, in turn, what happened and what can be done (`lines.md`). It is mended, fitted and used as always where it lies; the launch is refused. It moves a tile at a time towards its site, along that line, for as long as somebody holds interact at it:

- **on rollers**: 2 driftwood put under it once, by a hold of 1 s of whoever has driftwood in hand and two pieces in all, are spent; then a tile takes 2 s for one pair of hands and 1 s for two or more;
- **by hand**: with no rollers, two or more who hold at the same time move it a tile every 2 s; for each tile made so it loses 1.5 of its integrity as it arrives (data; 12 for the eight), whoever finishes, but is never left under 30;
- **its time**: 150 s after the landing, and never under 45 s after those first words, a man who is looking for his dog comes by, says so, and pushes: it goes the rest of the way by itself, a tile a second, with no harm, he takes nothing, and he walks off. While somebody is pushing it, or a mend or a fitting is being worked on it, he waits.

Whoever pushes SHALL be taken along with it, a tile with each tile, without walking or letting go. What was moved stays moved when the hands let go. It does not move while a mend or a fitting is being worked on it, what came with it lies beside its site as always, and nothing laid or built on its way since the landing stops it. The mark is that of how its last tile was made. One player with no rollers SHALL read that it takes two, or two pieces of wood. It is free when it lies exactly on its site. With exactly 1 player, offline, the same.

#### Scenario: Solo, two logs
- **GIVEN** one offline player with 2 driftwood on a reef whose raft lies 8 tiles inland at 70
- **WHEN** they put them under it and push without letting go
- **THEN** 16 s later it lies on its site at 70 with them beside it, the wood is gone, and the run is marked `balsa:seco:rolos`

#### Scenario: Solo, with no wood
- **GIVEN** the same player with no driftwood
- **WHEN** they hold at the raft
- **THEN** it does not move and they read "A pulso hacen falta dos. Con dos palos, resuelves."

#### Scenario: Two by hand
- **GIVEN** a host and a client with no driftwood and the raft 6 tiles inland at 70
- **WHEN** both hold at it for 12 s
- **THEN** it lies on its site at 61, and the run is marked `balsa:seco:empuje`

#### Scenario: Two with wood who would rather keep it
- **GIVEN** the same two with 2 driftwood in the host's bag and nothing in hand
- **WHEN** both hold at it
- **THEN** it moves by hand and the wood stays in the bag

#### Scenario: Solo, half way
- **GIVEN** one offline player who moved it 3 tiles of 8 and went off to drink
- **WHEN** they come back
- **THEN** it is 5 tiles from its site, on its rollers

#### Scenario: Solo, a man comes by
- **GIVEN** one offline player who mends the raft in the bushes and does nothing else
- **WHEN** 150 s have passed since the landing and the last mend is done
- **THEN** a man calls "¿Eso es una balsa en el monte? Espérate, que te doy una mano.", it goes down to its site a tile a second, and he leaves with nothing

#### Scenario: Solo, it lies nowhere odd
- **GIVEN** 60 generated islands of each kind and stop where this card may come
- **WHEN** the place is worked out twice
- **THEN** it is the same both times, 4 to 8 tiles from the site, the raft's ground is open there and all the way down, and where there is none the next card of the order comes

## MODIFIED Requirements

### Requirement: Somebody has your raft
In a run whose number deals it, something SHALL happen once to the raft the party landed with, on island 3 or on island 4, each as likely, whichever heading they took. It is one of five: the clerk ("The clerk and his three windows"), the seller ("The man who sells your raft"), two who have it out fishing ("The raft lent out to fish"), a bird on its deck ("The raft with a tenant") or the sea, which left it inland ("The raft up in the bushes"). The number alone deals whether (two runs in three, data), which island and an order of the five, by the highest of one roll for each, with dice of its own, and deals nothing at run number 0; so a card added later takes its share of the runs and every other run keeps the one it had. The first of that order that the island has room for SHALL be the one, worked out alike by every peer from the number and the island.

The clerk and the seller come up to the raft. Either SHALL call out 20 s (data) after the party lands, or at once when a player before that opens a mend or a fitting on the raft or presses to launch it. The run is marked `balsa:vino` at that call, and with that mark set nothing happens to a raft again. The raft is held from the call ("A held raft"). He walks up from a free cell 10 to 16 steps away, the farthest from any player, and what he does begins when he stands at the raft, under the beach umbrella he plants beside it: the free cells next to its pole are shade until he goes. A raft that came in tow ("A boat tows the raft") was landed with like any other. Nobody comes to a party that landed there without a raft (left behind, broken or carried past, a capture or its release), nor on the secret cay. With room for none of the five, nothing happens. He cannot be hurt, robbed or pushed, and creatures and patrols take no notice of him.

The other three SHALL be so already as the party lands, before anybody has seen the raft, and nothing waits for a player to look away: the raft is held from the landing and the run is marked `balsa:vino` there and then. What somebody can already see from the first step stays seen. While the first words of one of the three are said, the landing's pages of the notice row that were not read yet SHALL wait and go on after. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, the shout
- **GIVEN** one offline player on a run whose number deals the clerk to island 3, who landed there with a raft at 58 of 100
- **WHEN** 20 s pass and nobody has touched the raft
- **THEN** a man calls "¡Un momento! ¡Ese medio flotante no puede salir!", walks up to the raft, and the raft is held

#### Scenario: Solo, straight off again
- **GIVEN** the same run with a raft that landed at 90, 4 s after the landing
- **WHEN** the player holds the launch
- **THEN** nobody leaves, nothing is spent, the same shout is heard, and the raft is held

#### Scenario: Solo, no raft, nobody
- **GIVEN** the same run, whose player reaches island 3 with the dolphins
- **WHEN** they build a raft there and launch it
- **THEN** nobody came and it sails

#### Scenario: Solo, once a run
- **GIVEN** one offline player who was caught on island 3 while the clerk held the raft, and was sent back to island 2
- **WHEN** they land on island 3 again with another raft
- **THEN** the run is still marked `balsa:vino`, and nobody comes for it

#### Scenario: The same number, the same man
- **GIVEN** two games started on one run number, one alone and one with four
- **WHEN** both land on the island the number deals, by different headings
- **THEN** the same man comes in both

#### Scenario: Solo, already so
- **GIVEN** one offline player on a run whose number deals the bird to island 4, who lands there with a raft and walks straight to it
- **WHEN** it first shows on the screen, 4 s after the landing
- **THEN** she is already on it, and nobody else comes for the raft in that run

#### Scenario: Solo, no room for the first
- **GIVEN** a run whose order for island 3 is the bushes, the clerk, the loan, the bird and the seller, and a mangrove with no dry place for the raft
- **WHEN** its one player lands there
- **THEN** the clerk comes, and he comes too in any other game with that number and that heading

#### Scenario: Solo, two runs of three
- **GIVEN** 20,000 run numbers
- **WHEN** each is asked
- **THEN** 65 to 68 of 100 deal something for the raft, half on each island, and each of the five is first in 19 to 21 of 100 of those

### Requirement: A held raft
While somebody has the raft, the host SHALL refuse to launch it, by any of the raft's routes, before the patrol's sight is asked and with nothing spent. Until the clerk or the seller stands at it the presser only hears the call again; from then on, and in the other three from the landing, they read why on the notice row (`lines.md`), and every peer's prompt at the raft says who has it, what is done so far and in how many hours he leaves, in place of what it says of launching. Everything else about the raft stays as it is: it is mended, fitted, and its box and its stove are used, and a mend under way when he comes goes on; only the one lent out to fish is out of reach for all of that. Every other way off the island is open as if nobody had come. The hold SHALL end at the first of its doors to be used, for the rest of the run: the time is up, whoever has it is given what they ask, or the party gets it back some other way. Then the run is marked `balsa:<card>:<door>`, their things go, and whoever is a person walks off the way they came. A press being held at the raft SHALL end with nothing done whenever who has the raft, or whether he is asking somebody, changes: a new press is needed. Pushing it and putting something in the nest are not presses of the launch, and go on. With exactly 1 player, offline, the host is that player.

#### Scenario: Solo, mending meanwhile
- **GIVEN** one offline player whose raft the clerk holds, at 40 of 100
- **WHEN** they mend it once
- **THEN** it is at 75, and still held

#### Scenario: Solo, with the patrol in sight
- **GIVEN** one offline player by day with a patrol boat in sight and the raft held
- **WHEN** they press to launch twice within 6 s
- **THEN** they read why the raft is held both times, and the patrol is not alerted

#### Scenario: Solo, free again
- **GIVEN** one offline player who got the third stamp
- **WHEN** they hold the launch
- **THEN** the raft sails as any raft does, and nobody comes for it again in that run

#### Scenario: A cut that is no longer needed
- **GIVEN** a client who has held the cut of the chain for 5 s and a host at the last window
- **WHEN** the host gets the third stamp
- **THEN** the client's hold ends, the raft does not sail, and a new press launches it

#### Scenario: Solo, a bird does not sail
- **GIVEN** one offline player whose raft has the tenant on it
- **WHEN** they press to launch it
- **THEN** nothing sails, nothing is spent, they say "No se baja. Me miró como si yo viviera aquí de gratis.", and the row says how to have it back

### Requirement: Waiting him out
The clerk or the seller SHALL leave by himself 240 s (data; eight hours of the game's clock) after he stood at the raft, taking nothing; in the other three cards the end SHALL begin 150 s (data; five hours) after the landing, and with the bird and the bushes never under 45 s (data) after the first words said at the raft: they row in, she flies off, he comes to push, and the raft is free as soon as that is done. The hours shown are never under 1. The time SHALL run on the island's own clock: it stops when the game does, and goes by faster while the party rests. Nobody has to be near, but those hours let nothing go when no living player is left on the island. While the raft is held the party's stay on the island SHALL not grow, so neither the norte ("El norte" of `weather-daynight`) nor the patrols' vigilance ("Vigilance rises with the stay" of `guardacostas-stealth`) counts those hours; thirst, hunger, the weather, the night and the patrols run on. Whoever brings an umbrella SHALL say it once before anybody chooses to wait: that there is shade, and that the water is one's own business (the clerk after his terms; the seller the first time his panel is closed with the raft still his; the two who fish as they call out what they left). The bird and the bushes bring none: there the free cells along the raft's landward side SHALL be shade while the card is on, day and night, as the umbrella's are, and the prompt says how long it will be. With exactly 1 player, offline, the same times and the same words.

#### Scenario: Solo waits
- **GIVEN** one offline player whose raft the seller has, who goes off to fish
- **WHEN** 240 s pass from when he stood at the raft
- **THEN** he says that nobody is buying, the run is marked `balsa:venta:hora`, the raft can be launched, and nothing was taken

#### Scenario: Solo, what it costs
- **GIVEN** one offline player who had been 60 s on the island when the clerk called out, and waits for his eight hours
- **WHEN** he leaves
- **THEN** the norte and the vigilance stand as 60 s after the landing, and thirst fell as on any beach

#### Scenario: Solo, on a reef with no shade
- **GIVEN** one offline player on a reef with no cave and no trees, with the raft in the bushes
- **WHEN** they press rest beside it, on its landward side
- **THEN** they lie down in its shade, time goes by six times faster, and they get up as the raft is on its site

#### Scenario: Solo, she gets tired of it
- **GIVEN** one offline player who mends the raft with the tenant on it and touches neither the nest nor the gulls
- **WHEN** 150 s have passed since the landing
- **THEN** she flies off over the nearest deep water with the egg, the raft can be launched and the run is marked `balsa:inquilino:hora`
