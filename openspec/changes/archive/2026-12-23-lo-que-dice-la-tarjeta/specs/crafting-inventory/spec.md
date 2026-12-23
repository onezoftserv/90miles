## ADDED Requirements

### Requirement: What opens a can
A food that cannot be had without a tool (every use of it on oneself asks for one: the can, for something that opens a can) SHALL ask for the same tool wherever it is opened: in the hand, over the pot and for a companion. The tool wears as it does in the hand and what the food leaves (the empty can) goes to whoever opened it, or to the cook when it went in the pot ("What the pot's food leaves"). Without the tool nothing is taken and nothing changes, and the prompt over the pot or the companion SHALL say what is missing ("Te falta con qué abrir la lata."). Nor does the row of a lit fire ("The fire says what it can take") name one the player cannot open. A food that some use opens with no tool (a coconut, on a rock) is not held to this. The can's words SHALL name what opens it. One offline player is held to the same.

#### Scenario: Solo, by hand or in the pot
- **GIVEN** one offline player with 2 cans and a pair of pliers
- **WHEN** they eat one and put the other in a pot
- **THEN** the pliers have 2 uses less and they have 1 empty can, and the other when the pot is cooked

### Requirement: A drink given is the drink taken
A drink that stands a teammate up SHALL do to them, once up, everything it does to whoever drinks it: the suero quenches, heals and cools. A lone player in a last stand gets the same from their own.

#### Scenario: The suero for a teammate
- **GIVEN** a teammate down at 80 Calor
- **WHEN** a player gives them a suero casero
- **THEN** they stand, at 70 Calor

#### Scenario: Solo, the last stand
- **GIVEN** one offline player in a last stand at 80 Calor with a suero casero
- **WHEN** they drink it
- **THEN** they stand, at 70 Calor

## MODIFIED Requirements

### Requirement: Drain multipliers
An item effect that multiplies a meter's drain SHALL make that player's thirst or hunger drain that many times as fast for its seconds. A second multiplier on the same meter SHALL keep the stronger multiplier and the longer time. A multiplier whose cause is poison is part of a poison (survival-meters "Poison and burns drain health"), kept apart from the others: a cure of poison ends it and leaves the rest, and while both run the stronger one counts.

#### Scenario: A lone player eats manchineel
- **GIVEN** one offline player eating a manchineel
- **WHEN** the use ends
- **THEN** their thirst drains twice as fast for 60 s, then as before

#### Scenario: Solo, a cure leaves what is no poison
- **GIVEN** one offline player whose thirst is doubled by a manchineel and whose hunger is tripled by something else
- **WHEN** they eat a noni
- **THEN** their thirst drains as before and their hunger still three times as fast

### Requirement: An effect's limit
An effect that names a limit SHALL fire at most once a day, once a run, or once per reader, as its limit says, for each player it lands on: the host keeps the claims in the run's record and skips the effect for a player who already claimed it within the limit, while the effects beside it still apply. An effect with no limit always fires. What a player has already had SHALL reach every peer with their meters, so the row and the card of a client leave it out as the host's do, and it is kept with a saved run as the claims are: going on gives back both as they were on arrival, so what is promised is what is given. A lone player's effects are limited the same way.

#### Scenario: Solo, a limited effect waits for the next day
- **GIVEN** one offline player and an item whose use gives 5 morale limited to once a day
- **WHEN** they use two of it on day 1 and one on day 2
- **THEN** they gain 5 morale on day 1 and 5 on day 2

#### Scenario: Solo, going on with a kept run
- **GIVEN** one offline player who had a milordo today after coming ashore, and closed the game
- **WHEN** they go on with the run and look at another
- **THEN** its row says "Ánimo +3", and drinking it gives that

#### Scenario: A client's line after the milordo
- **GIVEN** a host and a client whose player drank a milordo today
- **WHEN** the client reads the line of a second one
- **THEN** it says "Sed +20" and no Ánimo, and the next day it says "Ánimo +3" again

### Requirement: A use that changes nothing is refused
The host SHALL refuse a use, changing and spending nothing, when none of its effects would change anything for its subject. That means each meter it adds to is already at its cap, or less than 1 point from it (energy's starving cap included), each status it cures is absent, each effect whose limit is used up counts for nothing, an effect for the players nearby is weighed on each of them who can still have it, there is no other effect of another kind (a revive, an item given or taken, a route, a flag, a delay, a change over time or a loss), and the item leaves no remainder. Solo the same, offline.

#### Scenario: Solo sábila with nothing to cure
- **GIVEN** a solo player, offline, at full health who is neither bleeding nor sunburnt and holds sábila
- **WHEN** the use reaches the host
- **THEN** nothing changes and the sábila stays

#### Scenario: A coconut that still feeds
- **GIVEN** a player with full thirst, hunger 80 and full energy, holding a knife and a coconut
- **WHEN** they drink it
- **THEN** hunger is 85, the coconut is gone and the knife has one use less

#### Scenario: Nearly full is full
- **GIVEN** a solo player whose thirst has drained to 99.9, with full hunger and energy, holding a knife and a coconut
- **WHEN** the use reaches the host
- **THEN** nothing changes and the coconut stays

#### Scenario: A remainder still counts
- **GIVEN** a solo player with full hunger and energy, holding a conch and no horn
- **WHEN** they eat it
- **THEN** the conch is gone and its horn is in the inventory

#### Scenario: A forged wasted use
- **GIVEN** a client whose player is at full thirst, hunger and energy and holds a coconut
- **WHEN** it sends that coconut's use anyway
- **THEN** the host changes nothing and the coconut stays

#### Scenario: Solo, a second milordo with no thirst
- **GIVEN** a solo player, offline, at full thirst and 40 Ánimo who had a milordo today
- **WHEN** they drink another
- **THEN** it is refused and stays in the bag

#### Scenario: A song for the friend beside
- **GIVEN** a player at full Ánimo with a solar charger in the sun, and a teammate at 40 Ánimo beside them
- **WHEN** they play it
- **THEN** it is not refused and the teammate's Ánimo rises

### Requirement: The pot
A pot (`caldero`, the remainder of an eaten can) SHALL be set on any lit fire whose roasting sticks hold nothing, a ground fire included, by a player who has it in their hand, with one press and no workbench. While it stands there, a press with an ingredient in hand SHALL put one unit of it in (one use of an item with uses), up to the table's most (3); one that is opened with a tool goes in only as "What opens a can" says. With at least the table's least (2) in it and either nothing in hand or a full pot, holding interact for the table's cook time (4 s) SHALL cook: the host reads the dish and its units from the cook tags of what went in (`game/resources/caldero.tres`), gives them to the cook (what they cannot carry lies by the fire) and empties the pot, which stays on the fire. With nothing in hand and less than a cook in it, or once the fire is out, a press SHALL give back what is raw in the pot as it went in and then the pot. Over a raft's tin stove that has gone out, a player with something in hand who can light it SHALL be offered that instead (escape-routes "El fogón de lata"). A fire that leaves nothing SHALL leave the pot and what was in it on the ground when it goes out. With any other item in hand the pot SHALL offer nothing, so the fire's own prompts answer. The pot and what is in it are host state every client sees; a client never cooks. One offline player does all of it alone.

#### Scenario: Solo cooks on a reef
- **GIVEN** one offline player on a generated reef with no workbench, standing at a fogatica they lit, carrying the pot, 1 raw crab, 1 raw fish and 1 salt
- **WHEN** they press with the pot in hand, then with the crab, the fish and the salt in hand, and then hold interact 4 s with nothing in hand
- **THEN** nothing is cooked at 3.5 s; at 4 s they carry 2 sancocho salao, the crab, the fish and the salt are gone, and the pot still stands on the fire

#### Scenario: A tool in hand leaves the fire alone
- **GIVEN** a pot with 2 fish in it on a lit fire and a player with a knife in hand
- **WHEN** they look at the fire
- **THEN** the pot offers nothing and the fire's put-out prompt answers

#### Scenario: A fogatica dies under the pot
- **GIVEN** a pot with 1 fish and 1 salt in it on a fogatica
- **WHEN** the fogatica goes out
- **THEN** the pot, the fish and the salt lie on the ground where it stood

#### Scenario: The pot waits for bare sticks
- **GIVEN** one offline player at a lit fire with a raw fish roasting on its sticks, holding the pot
- **WHEN** they look at the fire
- **THEN** the pot offers nothing; once they take the fish off, the pot can be set

#### Scenario: Solo, a can for the pot
- **GIVEN** one offline player at a pot on a lit fire, a can of meat in hand and nothing that opens it
- **WHEN** they look at the pot and press
- **THEN** a row says "Te falta con qué abrir la lata." and the can stays in hand; with pliers in the bag the row is gone, the can goes in, the pliers wear by one use and the empty can comes with the dish
