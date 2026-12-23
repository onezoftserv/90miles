## ADDED Requirements

### Requirement: The paddles go by left and right
A paddle's prompt SHALL say which way it takes the vessel in the words the calls use: "Remar a la izquierda" ("Paddle left") at the west edge and "Remar a la derecha" ("Paddle right") at the east one, never west and east. Solo the same.

#### Scenario: Solo at the left edge
- **GIVEN** exactly one rider at the raft's west edge
- **WHEN** the prompt offers the paddle
- **THEN** it reads "[E] Remar a la izquierda"

## MODIFIED Requirements

### Requirement: Crossing HUD and telegraphs
Each peer in a crossing SHALL draw, top-centre below the day phase and clear of the sign note's place, a progress strip from the departure island to the next (the vessel at the elapsed share) and the vessel's integrity out of its maximum. Short lines show: 30 s and 10 s before a squall hit, when a fin appears (naming its side, and to go there and hold the key to shoo it), and when a leak opens; which of them has the row is "A danger's call comes first". Hazards, flotsam, leaks and fins are drawn where the host's state puts them. While a note is up on the rider's HUD (secret-cay "Note on the HUD until the reading panel") the strip and its line SHALL stand under it, however many rows it takes, and go back when it leaves. Drawing never changes the crossing. A solo player sees the same.

#### Scenario: Solo reads the strip
- **GIVEN** a 1-player 60 s raft crossing whose raft took a squall while the player was tied
- **WHEN** the crossing reaches 30 s
- **THEN** the strip shows the raft halfway and the integrity reads 70 of 100

#### Scenario: The squall counts down
- **GIVEN** a 1-player raft crossing whose squall hits at 70 s
- **WHEN** the crossing reaches 40 s and then 60 s
- **THEN** "La raya negra viene pa'cá." shows at 40 s and "¡Amárrate, que ahí viene!" at 60 s

#### Scenario: A fin and a leak are called out
- **GIVEN** a 1-player raft crossing whose shark pass strikes on the west side at 30 s and whose raft takes debris at 40 s
- **WHEN** the crossing reaches 25 s and then 40 s
- **THEN** "¡Aleta por la izquierda! ¡Ve pa'llá y mantén pa' espantarla!" shows at 25 s and "¡Un hueco! Tápalo." at 40 s

#### Scenario: Solo, a note from ashore
- **GIVEN** a solo rider, offline, whose HUD shows a note of two rows about the island they left
- **WHEN** the crossing's line calls a squall
- **THEN** the note, the strip and the line are all read whole, one under the other

### Requirement: What lies on the course is called
A rock or debris (not a waterspout nor a sargassum mat, which have their own lines) that would hit the vessel if nobody paddled from now on SHALL be called on the row of every rider with a vessel afloat, from when it shows on the sea (2 s sooner when a lookout has seen it, 1.5 s when the raft's lamp has) until it lands or it would no longer hit: "¡Piedra al frente! ¡Vete pa' la derecha y rema!" ("Rock ahead! Go to the right side and paddle!"), and "¡Palos al frente!" for debris, naming the side to go to for the shorter way that clears it and whatever comes within 1.5 s of it inside the vessel's limits. It is a danger's call like the rest ("A danger's call comes first"). One that passes wide is not called. When a rock hits, the row SHALL say "¡Nos dio una piedra! La próxima se esquiva remando." for a line's time. Each peer reads its own row from what it has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rock a tile west
- **GIVEN** one offline rider on a raft with a rock one tile west of its course at 20 s
- **WHEN** the crossing reaches 15 s
- **THEN** the row reads "¡Piedra al frente! ¡Vete pa' la derecha y rema!", and it leaves once the raft is far enough east that the current will not bring it back in time

#### Scenario: Solo, it goes by
- **GIVEN** one offline rider and a rock that passes a tile clear of the raft
- **WHEN** it crosses the sea
- **THEN** the row says nothing of it

#### Scenario: The reef line
- **GIVEN** two rocks at the same time, one just east of the course and one farther west
- **WHEN** they are called
- **THEN** the way named clears both

#### Scenario: Solo, it hit
- **GIVEN** one offline rider who did not paddle
- **WHEN** the rock lands
- **THEN** the row says a rock hit and that the next one is dodged by paddling
