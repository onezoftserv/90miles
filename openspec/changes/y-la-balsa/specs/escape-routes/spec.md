## ADDED Requirements

### Requirement: Somebody has your raft
In a run whose number deals it, somebody SHALL come once for the raft the party landed with, on island 3 or on island 4, each as likely, whichever heading they took: the clerk ("The clerk and his three windows") or the seller ("The man who sells your raft"). The number alone deals whether (one run in two, data), which island and who, with dice of its own, and deals nothing at run number 0; who comes is the highest of one roll for each card there is, so a card added later takes its share of the runs and every other run keeps the one it had. He SHALL call out 20 s (data) after the party lands, or at once when a player before that opens a mend or a fitting on the raft or presses to launch it. The run is marked `balsa:vino` at that call, and with that mark set nobody comes again. The raft is held from the call ("A held raft"). He walks up from a free cell 10 to 16 steps away, the farthest from any player, and what he does begins when he stands at the raft, under the beach umbrella he plants beside it: the free cells next to its pole are shade until he goes. A raft that came in tow ("A boat tows the raft") was landed with like any other. Nobody comes to a party that landed there without a raft (left behind, broken or carried past, a capture or its release), nor on the secret cay. On an island with no room for the card that was dealt the other SHALL come, and with room for neither, nobody. He cannot be hurt, robbed or pushed, and creatures and patrols take no notice of him. With exactly 1 player, offline, it is the same.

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

### Requirement: A held raft
While somebody has the raft, the host SHALL refuse to launch it, by any of the raft's routes, before the patrol's sight is asked and with nothing spent. Until he stands at it the presser only hears his call again; from then on they read why on the notice row (`lines.md`), and every peer's prompt at the raft says who has it, what is done so far and in how many hours he leaves, in place of what it says of launching. Everything else about the raft stays as it is: it is mended, fitted, and its box and its stove are used, and a mend under way when he comes goes on. Every other way off the island is open as if nobody had come. The hold SHALL end at the first of its doors to be used, for the rest of the run: his hours are up, he is paid, or the party takes the raft from him. Then the run is marked `balsa:<card>:<door>`, his things go, and he walks off the way he came. A press being held at the raft SHALL end with nothing done whenever who has the raft, or whether he is asking somebody, changes: a new press is needed. With exactly 1 player, offline, the host is that player.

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

### Requirement: Waiting him out
Whoever holds the raft SHALL leave by himself 240 s (data; eight hours of the game's clock) after he stood at it, taking nothing. The time SHALL run on the island's own clock: it stops when the game does, and goes by faster while the party rests. Nobody has to be near, but his hours let nothing go when no living player is left on the island. While he has the raft the party's stay on the island SHALL not grow, so neither the norte ("El norte" of `weather-daynight`) nor the patrols' vigilance ("Vigilance rises with the stay" of `guardacostas-stealth`) counts those hours; thirst, hunger, the weather, the night and the patrols run on. Each SHALL say it once before anybody chooses to wait: that there is shade, and that the water is one's own business (the clerk after his terms; the seller the first time his panel is closed with the raft still his). With exactly 1 player, offline, the same 240 s and the same words.

#### Scenario: Solo waits
- **GIVEN** one offline player whose raft the seller has, who goes off to fish
- **WHEN** 240 s pass from when he stood at the raft
- **THEN** he says that nobody is buying, the run is marked `balsa:venta:hora`, the raft can be launched, and nothing was taken

#### Scenario: Solo, what it costs
- **GIVEN** one offline player who had been 60 s on the island when the clerk called out, and waits for his eight hours
- **WHEN** he leaves
- **THEN** the norte and the vigilance stand as 60 s after the landing, and thirst fell as on any beach

### Requirement: Leaving the raft to them
When the party travels on by another way while the raft is held, the run SHALL be marked `balsa:<card>:dejada`; the raft, its fittings and whatever is in its box and on its stove stay behind, as with any raft left on a beach, also when the way off is a boat that tows ("A boat tows the raft"), whose prompt says so before it is boarded. A capture or its release marks nothing: nobody chose to leave it. The raft's prompt SHALL say that the other ways off are in the libreta only while the island offers a route that is not the raft's. A part of a party that leaves another way changes nothing for whoever stays. With exactly 1 player, offline, the same.

#### Scenario: Solo takes the skiff
- **GIVEN** one offline player on the mangrove whose raft the clerk holds, with the skiff mended
- **WHEN** they read its prompt, leave in it with 40 s of his hours to go, and land on the next island
- **THEN** the prompt said "Tu balsa se queda aquí.", nothing was drawn astern, the run is marked `balsa:retenida:dejada`, and they landed without a raft

#### Scenario: Solo, let go and towed
- **GIVEN** the same player, who cuts the chain and then leaves in the skiff
- **WHEN** they land
- **THEN** the raft came in tow, and the run is marked `balsa:retenida:cadena` and nothing else

#### Scenario: Solo, no other way
- **GIVEN** one offline player on a reef that offers no route but the raft's
- **WHEN** they read the held raft's prompt
- **THEN** it says nothing of other ways off

### Requirement: A held raft and a run put down
Going on with a run that was put down on that island begins the island again from its landing, as always, and SHALL never be better than having gone on. If the raft had been let go it is free there and nobody comes: the doors' marks but `dejada` are among the flags a stay keeps; what was given stays given, a tool that broke on the chain stays broken, and what the clerk kept is not on the raft. If it was still held, `balsa:vino` is not among those flags and he comes again as at a landing, for a whole wait: the stamps are lost, what the seller was answered stays answered, right or wrong, with its price, and what he was given in part counts for nothing. The same holds for a party's run. With exactly 1 player, offline, the same.

#### Scenario: Solo, evidence is evidence
- **GIVEN** one offline player whose sail the clerk kept, who then puts the run down
- **WHEN** they go on with it
- **THEN** the raft lies free on the beach, without the sail

#### Scenario: Solo, a wrong answer stays wrong
- **GIVEN** one offline player who gave the seller one wrong answer and put the run down
- **WHEN** they go on and he comes again
- **THEN** he asks for six coconuts and not four, and has one question left

## MODIFIED Requirements

### Requirement: A boat tows the raft
A route whose vessel is a boat (`RouteData.tows_raft`) SHALL bring the party's finished raft along: when the party lands by a crossing, a boat that tows ended it whole (not broken, not rammed, not carried past the island) and a finished raft still stands on the island left, that raft lands as "Beaching by vessel" says. Swimmers, the board, La Vieja, the dolphins and the almendrón tow nothing, and no boat tows a raft that somebody has ("A held raft") when the last of the party leaves. While a finished raft stands on the island, a carrier ready to ride SHALL say in its prompt "Tu balsa va a remolque." ("Your raft comes in tow.") when it tows and "Tu balsa se queda aquí." ("Your raft stays behind.") when it does not or while somebody has the raft, unless a living player ashore would not board. With exactly 1 player the same holds.

#### Scenario: Solo, the mended launch
- **GIVEN** exactly one player, offline, with a finished raft at 90 with a cajón holding 3 nails, beside the mended launch
- **WHEN** they read its prompt, sail and land
- **THEN** the prompt said "Tu balsa va a remolque." and the raft lies on the next island at 60 with its cajón and the 3 nails

#### Scenario: Solo, the boat breaks
- **GIVEN** exactly one player, offline, towing a finished raft
- **WHEN** the boat breaks and they swim ashore
- **THEN** no raft is beached

#### Scenario: Solo, on La Vieja
- **GIVEN** exactly one player, offline, with a finished raft on the island, beside La Vieja, fed
- **WHEN** they read her prompt
- **THEN** it says "Tu balsa se queda aquí."

#### Scenario: Somebody stays
- **GIVEN** three players, a finished raft, and Ramón's boat with two of them beside it
- **WHEN** one of the two reads its prompt
- **THEN** it says neither line, and if the third later sails the raft it lands as any raft does

#### Scenario: Solo, a raft on a chain
- **GIVEN** exactly one player, offline, with a finished raft that the clerk holds, beside Ramón's boat, theirs to ride
- **WHEN** they read its prompt, ride and land
- **THEN** it said "Tu balsa se queda aquí.", and no raft is beached
