# Spec Delta

## ADDED Requirements

### Requirement: The shovel-oar's pit
A player with the shovel-oar in hand SHALL be able to dig a pit (`hueco`) as a ground recipe that needs the BURY_STASH capability, on beach, dune, scrub, hammock or casuarina ground, never rock, shingle or water. Digging takes the recipe's 8 s hold, 5 energy and one use of the shovel, and the prompt reads "Cavar Hueco". The pit's cell SHALL be shade on every peer: heat falls there as in shade, the sun's thirst factor stays off, a siesta may be taken there, and on land a player in it is hidden in any posture (guardacostas-stealth "Hidden states"). It is no roof: rain still soaks a player in a pit, a fire's smoke still rises from its cell, and the terrain view draws no roof shade for it. When the pit goes, its shade goes on every peer. A press with a stack in hand SHALL bury the whole stack ("Enterrar:" and the item's name), up to the tuning's `pit_stacks` (4) stacks; a sealed bundle goes in whole with what is tied in it. Keepsakes and the secret's items, which a bundle refuses, are never buried. A press with nothing in hand SHALL dig out every buried stack that fits in the player's bags ("Sacar del hueco:" with the first buried item's name and how many more), each as it went in; what does not fit stays buried. Buried food keeps spoiling at the carried pace. Nothing steals from a pit, a captive's confiscation never reaches it, and what is buried stays on the island when the party sails. The pit, its shade and the buried item ids are host state that every client and a late joiner see; a client's prompt says what the host will do, and only the host buries or digs out. Solo alternative: none needed; one offline player digs, shelters and buries alone.

#### Scenario: Solo digs a pit and sits out the midday sun in it
- **GIVEN** one offline player on the sandbar's open sand with the shovel-oar in hand, at midday, with heat 50
- **WHEN** they hold interact 8 s, then stand beside the pit 10 s and then in it 10 s
- **THEN** the prompt read "[E] Cavar Hueco"; no pit stood at 7.5 s; at 8 s a pit stands on their cell and the shovel has one use less; beside the pit heat rose to 57.5 and a siesta was refused for want of shade; in the pit heat fell back to 50, a siesta is allowed and they are hidden

#### Scenario: Solo buries coconuts and digs them out
- **GIVEN** one offline player standing in a pit with 2 coconuts in hand
- **WHEN** they press, then press again with an empty hand
- **THEN** the prompt read "[E] Enterrar: Coco" and the coconuts went into the pit; the next prompt read "[E] Sacar del hueco: Coco", and the press brought both back into their bags

#### Scenario: The rain falls into a pit
- **GIVEN** a squall falling on a player standing in a pit
- **WHEN** a second passes
- **THEN** their wetness rises at the rain's rate, while under a hut's roof it would fall

#### Scenario: Smoke still rises from a pit
- **GIVEN** a cell by the sea where a lit fire would alert a patrol boat at night
- **WHEN** a pit shades that cell
- **THEN** a fire there still alerts the boat; only a roof over the cell keeps it from alerting

#### Scenario: Four stacks at most, never a keepsake
- **GIVEN** a pit holding 4 stacks
- **WHEN** a player with a fifth stack in hand, and then with a keepsake in hand in an empty pit, looks at it
- **THEN** the pit offers to bury neither

#### Scenario: What does not fit stays buried
- **GIVEN** a pit holding a stack the digger's bags have no room for
- **WHEN** they dig out
- **THEN** the stack stays in the pit, and comes out once they have room

#### Scenario: A client buries in the host's pit
- **GIVEN** a host and a client standing in the host's pit with 2 coconuts in the client's hand
- **WHEN** the client presses, and later presses with an empty hand
- **THEN** the host buries both, the client and a late joiner see them buried and the pit's shade on their own terrain; the client's second press brings both into its bags; when the pit goes, the shade goes on every peer
