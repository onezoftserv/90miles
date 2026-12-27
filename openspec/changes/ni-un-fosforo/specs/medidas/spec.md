## ADDED Requirements

### Requirement: Ni un fósforo
With Ni un fósforo nobody SHALL be able to light anything but from something that burns ("Fire comes from fire"): no lighter, flint, tool, friction or oficio lights it, and none of them loses a use for trying. It is the exception to "Fire", "Flint and steel light a fire", "Carried lights and their fuel", "Setting a light down" and "Light recipes and the raft's lamp" (`crafting-inventory`), and to the raft's stove. The recipes SHALL stay in the list and stay buildable, a lamp and a torch come out of the bench unlit, and what a fire, a lamp or a torch does once lit is what it always did. The flare lights and burns as ever, and is a flame like another.

What lights by itself in the world (dry scrub that the midday sun set smoking, the flares and lamps of others, the lighthouse, the hotel's generator) and the candle of a promise SHALL be as they are; the candle is no flame to take from. While the medida is in force the refusals and warnings that tell a player to light a fire (a rest with no fire, a robbed trap, the fishing boat by night, the raid) SHALL have words that say whose, and the job of a fire far from the raft ("Free hands ashore are told a job", of `ui-shell`) is named only while something burns on the island. What people, animals' pages and the character say of fires stays: a wish for a fire is still a wish.

It does not go with Temporada ciclónica, whose rain puts out the only fire there is. With exactly 1 player, offline, the same.

#### Scenario: Solo, a lighter
- **GIVEN** one offline player with Ni un fósforo, a lighter and a chismosa in hand, by night, and no flame near
- **WHEN** they try to light the small fire on the ground
- **THEN** it is refused with "La fosforera hace chispa y promesas. Prender, no prende.", the lighter has the uses it had and the wood is in the bag, and the next refusal says to find somebody else's fire

#### Scenario: Solo, a lamp by night
- **GIVEN** the same player with a full chismosa in hand at night
- **WHEN** they walk, and set it down
- **THEN** it does not burn in the hand nor on the ground, spends nothing and holds off no crab

#### Scenario: Solo, on land without a neighbor
- **GIVEN** one offline player who lands on the lighthouse key with nothing that burns
- **WHEN** they look for water, food and the raft's mend
- **THEN** all three can be had with no fire

#### Scenario: Solo, afterwards
- **GIVEN** the same player back at the title who starts a run with no medida
- **WHEN** they build a fire with a lighter
- **THEN** it lights in a second

### Requirement: Fire comes from fire
A flame SHALL be a fire that is lit, a lit stove, the raft's lamp, a flare that burns, scrub that has flared, or a lamp, a torch or a stick that burns in a hand or on the ground. Within 2 tiles (data) of one:

- a fire's site SHALL catch at once when its wood and its tinder are laid, with no work. It can be laid and fed with no flame near, and waits: the press that would light it is refused, and it catches as a flame comes within reach. The small fire on the ground is refused with nothing spent;
- the raft's stove SHALL light, and the raft's lamp can be hung, lit. The lamp's job is refused as it is opened with no flame near, and again at its end if the flame has gone, with its things left in the job;
- a lamp, a torch or a piece of driftwood in a player's hand SHALL catch by itself in half a second, and so does a lamp or a torch that lies on the ground. From a stick in somebody else's hand driftwood SHALL catch only while that stick is on its last piece, so that two who walk together go farther, one after the other.

What burns in a hand SHALL burn by day as by night, whatever "Carried lights" says of the lit phases, and go out 3 s after it leaves the hand (into the bag, given, because both hands take hold of a heavy find, or, a stick of driftwood only, dropped), and at once in water too deep to stand in; shallows do nothing to it. Work that takes both hands (a stroke, an oar, a fishing line) and sleep SHALL not put it out: it stands beside its holder, burning, and is in the hand again afterwards. Whoever goes down lets go of it, and it lies on the ground beside them with its flame for those 3 s. A lamp or a torch set down on the ground SHALL keep what the hand had, lit or out, at any hour, and so when it is picked up. Beside a fire it spends nothing. Driftwood in the hand SHALL burn 10 s a piece (data; three times as fast in the rain), one after another of the same stack; it lights 3 tiles, holds a crab at 2.5 and is seen from the sea at 14. Its holder SHALL read when it catches, when the last piece is half gone and when it goes out, and why. The host decides what burns, keeps it with the run and sends it; every peer sees it.

What burns in a hand SHALL go on burning aboard, for as long as it has left, and as its holder lands. The raft's lamp, once hung, SHALL be what it is without the medida, and a flame at any hour, seen burning on the raft by day too, ashore and at sea, though its light stands only at night. A run gone on with keeps the lamp, the stove and what lies lit on the ground, and nothing that burned in a hand. With exactly 1 player, offline, the same.

#### Scenario: Solo, the errand
- **GIVEN** one offline player with six pieces of driftwood and dry grass, whose raft lies sixty tiles from the neighbor's fire
- **WHEN** they hold a stick to it and walk home
- **THEN** the stick catches, one piece is spent on the way and a second is burning, and the fire they lay at home with three of the others catches at once

#### Scenario: Solo, the wood first
- **GIVEN** one offline player who has laid a fire at home with all it takes and no flame
- **WHEN** they come back with a burning stick
- **THEN** it catches as they step within two tiles

#### Scenario: Solo, through the water
- **GIVEN** the same player who swims a channel on the way back
- **WHEN** they leave the shallows
- **THEN** the stick goes out, the row says "Se mojó el palo. La candela no sabe nadar.", and they still have the pieces that had not burned

#### Scenario: Solo, into the bag and out
- **GIVEN** one offline player with a burning stick who takes the knife in hand for 2 s
- **WHEN** they take the stick again
- **THEN** it still burns; after 4 s it would not

#### Scenario: Solo, a flame that travels
- **GIVEN** one offline player who hangs the lamp on the raft beside a lit fire and crosses
- **WHEN** they land on an island with no neighbor
- **THEN** the lamp burns, and a fire laid beside the raft catches from it

#### Scenario: Solo, a torch aboard
- **GIVEN** one offline player with a torch that has 100 s left, lit from a fire of theirs, on a crossing of 80 s
- **WHEN** they hold it to the other side and step ashore
- **THEN** it still burns, with 20 s left, and a fire laid at once beside the raft catches from it

#### Scenario: Solo, an oar and a torch
- **GIVEN** one offline player aboard with a burning torch in hand
- **WHEN** they row for ten seconds and let go of the oar
- **THEN** the torch burned beside them all the while, spent its ten seconds and no more, and is in their hand again

#### Scenario: Solo, through the shallows
- **GIVEN** one offline player on a first island whose every way home crosses four tiles of shallows
- **WHEN** they wade them with a burning stick
- **THEN** it burns on

#### Scenario: Two hands
- **GIVEN** a host with a burning torch and a guest with an unlit one
- **WHEN** they stand side by side
- **THEN** both burn on both screens

#### Scenario: One goes down
- **GIVEN** a host with a burning stick and a guest beside them
- **WHEN** the host goes down
- **THEN** both see the stick burn on the ground beside them for 3 s, where wood in the guest's hand catches from it, and then it is out

#### Scenario: A relay
- **GIVEN** two friends with three pieces of driftwood each, one who holds a stick to the fire and one who takes theirs in hand only when they are away from it, and who walk home side by side
- **WHEN** the first one's last piece is burning
- **THEN** the second's catches only then, its holder reads that it is their turn, and the flame has gone fifty seconds of walking and not thirty

### Requirement: The neighbor's fire
With this medida "Someone else's signal fire" (`island-generation`) SHALL stand on every island its families fit, the first island included, once in each stay, and lighting it on one SHALL not keep it from the next, nor SHALL a heading that sells it: it is the exception to "What a heading says of the island" (`journey`), whose dinghy alone stays only where it was sold, and which reads as spent only once the party has been on the island it leads to. It SHALL burn for a whole day (720 s; data), rain apart, so that it lasts the night after it was lit. One that the rain puts out SHALL be lit again once in that stay, 30 to 90 s after the rain ends, for what it had left, and the row says so; its cups are not laid again. It SHALL be lit on a cell a player can walk to from the raft's site without swimming whenever the island has one. Beside it, as it is lit, SHALL stand one cup of boiled water for each living player (data): it is whoever's gets there first.

Nobody SHALL put it out by hand: its prompt offers wood when it burns low, and else only the hint of the stick. One's own fire can be put out, and its prompt SHALL say so while no other flame burns on the island. Its smoke brings the guard as today: at once where a boat already sails, after 45 s where none does. On an island whose patrol roll left it no boat, the one that comes for the smoke SHALL go for good once its squad is aboard again, and from then on nobody there sees a launch.

Its line SHALL go by the island's number, which every peer has: on island 1 one that says what it is for, and from island 2 on the four others by turns. When it enters its last 60 s and nobody has taken a flame from it, the row SHALL say so, once an island. Everything else of it is as it is: when and where it is lit, that it can be fed, slept by and cooked on, that it says when it went out unseen. On the lighthouse, the storm key, the shipwreck, the last bar, the hotel and the secret cay nobody lights one. With exactly 1 player, offline, the same, with one cup.

#### Scenario: Solo, the first island
- **GIVEN** one offline player with Ni un fósforo on island 1
- **WHEN** a minute and a half has passed with no rain
- **THEN** a fire has been lit on the far point with a cup of boiled water beside it, and the row has said which way and to bring a stick

#### Scenario: Solo, the first night
- **GIVEN** the same player, who built the raft first
- **WHEN** night falls
- **THEN** the neighbor's fire still burns

#### Scenario: Solo, rained out
- **GIVEN** one offline player on a reef whose neighbor's fire a squall put out two minutes after it was lit
- **WHEN** a minute and a half has passed since the rain ended
- **THEN** it burns again on the same cell with ten minutes left, the row has said which way, and if it rains again it stays out

#### Scenario: Solo, three islands running
- **GIVEN** the same player who goes on to the coast cay and a reef
- **WHEN** they have been a minute and a half on each
- **THEN** each has had its fire, told in another way, and nothing else of either island moved

#### Scenario: Solo, home and asleep
- **GIVEN** one offline player at night asleep by a fire lit from the neighbor's, thirty steps away from it
- **WHEN** the guard lands to search the other one
- **THEN** they wake as it lands; it searches the neighbor's and then theirs, for it goes to every fire that burns, and they can lie down again once the squad has left

#### Scenario: Solo, the guard goes home
- **GIVEN** one offline player on a mangrove with no patrol of its own, where the smoke brought one
- **WHEN** its squad is back aboard
- **THEN** the boat leaves, the row says that it only came for the smoke, and a launch by day is seen by nobody

#### Scenario: A friend with a heavy hand
- **GIVEN** two players beside the neighbor's fire
- **WHEN** one of them holds the key that puts a fire out
- **THEN** nothing happens to it
