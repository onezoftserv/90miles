## ADDED Requirements

### Requirement: The cooler
A cooler SHALL be a second kind of sealed bundle, with its own numbers. It works the way the jaba amarrá does ("Sealed bundle"); only the numbers, the words and what is left differ.

- **Setting it down.** An empty cooler (`nevera`) in a player's hand is set down open on the ground by the ground recipe `nevera_abierta`. The prompt reads "Abrir Nevera", it takes a 1 s hold, and the empty cooler is spent. It needs no bench and no other material.
- **Filling it.** A press on the open cooler with a stack in hand puts that whole stack inside, up to 4 stacks. The prompt reads "Meter en la nevera:" and the item's name. A keepsake, a secret item and a bundle never go in.
- **Closing it.** A 1 s hold closes it, with the prompt "Cerrar la nevera". It is offered once something is inside and nothing in hand can go in, or once it holds 4.
  - The closed cooler (`nevera_cerrada`) goes to that player's inventory as one slot.
  - It is refused, changing nothing, when there is no free slot or it would pass the weight limit.
- **Picking it up empty.** An empty open cooler is picked up again for the empty cooler, with the prompt "Recoger Nevera".
- **Weight.** The empty cooler and the closed one each weigh 2; the closed one also weighs what it holds.
- **Sealed.** While closed it is sealed as a bundle is:
  - nothing counts, takes or uses what is inside;
  - no gull, raid crab or night thief finds food in it;
  - it changes hands whole;
  - only a capture's confiscation reaches inside.
- **Spoiling.** Food inside turns at half the carried pace ("Freshness inside a bundle").
- **Floating.** A fall overboard never takes the empty cooler or the closed one.
- **Opening it.** Opening the closed cooler is its use: "Abrir", a 1 s hold on the use button.
  - Each stack that fits comes out as it went in (count, uses left, freshness). What does not fit stays inside.
  - When the last stack is out, the empty cooler is left in the slot. No cloth and no rope come out or are spent.
  - A use that would bring nothing out is refused with the line "No te cabe na' de lo que hay en la nevera.".
- **Host.** The host owns the contents and sends them with the inventory to the player who carries it.
- **Solo.** One offline player sets the cooler down, fills it, closes it, carries it and opens it alone.

#### Scenario: Solo fills and closes the tour boat's cooler
- **GIVEN** one offline player on the mangrove key with the tour boat's empty cooler, 2 raw fish and 1 coconut, and no bench
- **WHEN** they:
  - hold interact 1 s with the cooler in hand;
  - press with the fish in hand;
  - press with the coconut in hand;
  - hold interact 1 s with nothing in hand
- **THEN** nothing is closed at 0.7 s of the last hold
- **AND** at 1 s they carry one closed cooler holding the 2 fish and the coconut
- **AND** the empty cooler is gone from their bag and the open one has left the ground

#### Scenario: Opening leaves the cooler
- **GIVEN** a player carrying a closed cooler that holds 2 raw fish
- **WHEN** they hold the use button 1 s on it
- **THEN** the 2 fish are in their bag with the freshness they had
- **AND** the empty cooler is in the slot the closed one held, and no cloth came out

#### Scenario: Nothing robs the cooler
- **GIVEN** a player whose only food is 2 raw fish in a closed cooler
- **WHEN** a gull looks for food in their hand, or a thief takes up to 5 food
- **THEN** neither finds any, and the fish are still in the cooler

#### Scenario: The cooler floats
- **GIVEN** a rider on a crossing with a closed cooler in hand
- **WHEN** they fall into the sea
- **THEN** the closed cooler and what is in it are still theirs

#### Scenario: An empty open cooler is picked up again
- **GIVEN** an open cooler on the ground with nothing in it
- **WHEN** a player with nothing in hand holds its take-down point
- **THEN** the open cooler leaves the ground and the empty cooler is back in their bag

### Requirement: Food on an open bundle
Stacks lying in an open bundle or an open cooler on the ground SHALL turn on the host's clock at the carried pace, the same as food carried loose. Once the bundle is tied or the cooler closed, they turn at the kind's pace instead. What lies in an open bundle still stays behind when the party sails. Solo: the same with one player.

#### Scenario: Fish turns on the open bundle
- **GIVEN** one offline player who puts 1 fresh raw fish (900 s) on an open bundle
- **WHEN** 100 s pass before they tie it
- **THEN** the fish has 100 s less freshness

#### Scenario: Fish turns in the open cooler
- **GIVEN** one offline player who puts 1 fresh raw fish (900 s) in an open cooler
- **WHEN** 100 s pass before they close it
- **THEN** the fish has 100 s less freshness, the carried pace and not the cooler's

### Requirement: A structure names its take-down verb
A recipe MAY name the prompt verb that takes its finished structure down. The take-down point SHALL then show that verb with the structure's name; a recipe that names none shows "Desarmar" as before. The take-down works the same either way: its hold, what it returns, and when it is offered. The open cooler is picked up with "Recoger". Solo: the same with one player.

#### Scenario: Picked up, not taken apart
- **GIVEN** an empty open cooler and an empty open bundle on the ground
- **WHEN** a player with nothing in hand stands at each
- **THEN** the cooler's point reads "Recoger Nevera" and the bundle's reads "Desarmar Jaba abierta"

## MODIFIED Requirements

### Requirement: Freshness inside a bundle
Food tied up in a sealed bundle SHALL keep spoiling per stack, on the host's clock, at its kind's pace: the kind's spoil factor times the pace of food carried loose.

- The jaba's factor is 1: a bundle keeps thieves out, not time.
- The cooler's factor is 0.5: food keeps twice as long in it ("The cooler").
- A bundle keeps its kind's pace wherever it is: carried, in a raft's cajón, buried in a pit.
- A bundle whose item names no kind turns at the jaba's pace.

Solo: the same with one player.

#### Scenario: Fish rots in the bundle
- **GIVEN** a solo player with 1 fresh raw fish tied in a bundle
- **WHEN** 100 s pass
- **THEN** the fish has 100 s less freshness; after its whole `spoil_s` more it comes out podrío

#### Scenario: Fish keeps in the cooler
- **GIVEN** a solo player with 1 fresh raw fish (900 s) in a closed cooler
- **WHEN** 100 s pass
- **THEN** the fish has 50 s less freshness
- **AND** it comes out podrío only after 1,800 s in the cooler

#### Scenario: The cooler keeps its pace in the cajón
- **GIVEN** a closed cooler holding 1 fresh raw fish, stowed in the raft's cajón
- **WHEN** 100 s pass
- **THEN** the fish has 50 s less freshness
