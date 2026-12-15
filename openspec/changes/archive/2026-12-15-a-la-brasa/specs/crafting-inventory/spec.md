# Spec Delta

## ADDED Requirements

### Requirement: Roasting at a fire
Every fire, a ground fire included, SHALL have roasting sticks. At a lit fire, a player with an item that roasts in hand (one whose `cooks_into` names an item) SHALL put as many of that stack on the sticks as fit with one press, up to the tuning's `roast_slots` (3), all of one kind; the prompt reads "Asar:" and the item's name. While the fire burns they roast for the item's `cook_time_s` into its `cooks_into` item; a fire that is out roasts nothing and a relit one goes on; putting more on starts the roast over for all of it. A press with nothing in hand, or with another item that roasts in hand, SHALL take what is on the sticks ("Quitar del fuego:"): the roasted item once done, else the item as it went on; what the player cannot carry stays on the sticks. With any other item in hand the sticks offer nothing, so the fire's own prompts answer. A raw piece keeps spoiling on the sticks until it is roasted; a roasted piece comes off with the cooked item's keeping time times (1 + the share of freshness the raw piece had left) / 2, and a rotten piece comes off rotten. While the pot stands on the fire the sticks offer nothing. A fire that leaves nothing SHALL leave what was on its sticks on the ground where it stood when it goes out. What is on the sticks, how many and whether it is roasted are host state that every client and a late joiner see; a client never roasts. Solo alternative: none needed; one offline player roasts alone.

#### Scenario: Solo roasts a fish
- **GIVEN** one offline player standing by a lit fire with 1 raw fish in hand and hunger 40
- **WHEN** they press, 20 s pass, they press with an empty hand and eat what they took
- **THEN** after 19 s the fish is not roasted; after 20 s the press gives 1 roasted fish, and eating it raises hunger with no poison

#### Scenario: Only a burning fire roasts
- **GIVEN** 2 raw fish that have roasted 5 s on a fire
- **WHEN** the fire is put out, 60 s pass, and it is lit again
- **THEN** the fish are not roasted while it is out, and are roasted 15 s after it is lit again; one press takes both

#### Scenario: More on the sticks starts over
- **GIVEN** 2 raw fish that have roasted 10 s
- **WHEN** a third fish is put on
- **THEN** the roast needs 20 s more for all three, and a fourth fish or a crab does not go on

#### Scenario: Roasting undoes half the spoilage
- **GIVEN** a raw fish with 450 of its 900 s left
- **WHEN** it roasts 20 s and is taken off
- **THEN** the roasted fish has 1800 × (1 + 430/900) / 2 ≈ 1330 s left; a raw fish with no freshness left comes off rotten

#### Scenario: A tool in hand reaches the fire
- **GIVEN** a fish roasting on a fire burning low, and a player carrying driftwood
- **WHEN** they look at the fire with a knife in hand, then with driftwood in hand, then with nothing in hand
- **THEN** a press would put the fire out, then feed it, then take the fish off

#### Scenario: A client roasts on the host's fire
- **GIVEN** a host and a client standing by the host's fire with a raw fish in hand
- **WHEN** the client presses
- **THEN** the host puts it on the sticks, the client sees it there and then roasted, a late joiner sees it too, and the client's next press with an empty hand takes the roasted fish into its bags

#### Scenario: A fogatica drops what roasts on it
- **GIVEN** a raw crab on the sticks of a fogatica
- **WHEN** the fogatica goes out
- **THEN** the crab lies where it stood, still raw

## MODIFIED Requirements

### Requirement: The pot
A pot (`caldero`, the remainder of an eaten can) SHALL be set on any lit fire whose roasting sticks hold nothing, a ground fire included, by a player who has it in their hand, with one press and no workbench. While it stands there, a press with an ingredient in hand SHALL put one unit of it in (one use of an item with uses), up to the table's most (3). With at least the table's least (2) in it and either nothing in hand or a full pot, holding interact for the table's cook time (4 s) SHALL cook: the host reads the dish and its units from the cook tags of what went in (`game/resources/caldero.tres`), gives them to the cook (what they cannot carry lies by the fire) and empties the pot, which stays on the fire. With nothing in hand and less than a cook in it, or once the fire is out, a press SHALL give back what is raw in the pot as it went in and then the pot. A fire that leaves nothing SHALL leave the pot and what was in it on the ground when it goes out. With any other item in hand the pot SHALL offer nothing, so the fire's own prompts answer. The pot and what is in it are host state every client sees; a client never cooks. One offline player does all of it alone.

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
