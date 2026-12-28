## MODIFIED Requirements

### Requirement: Spoken water lines
A player SHALL say, in the meter lines' bubble, a "swimming tires" line the first time in a run that they swim off an island with nothing to stand on, land or shallows, within three tiles, one of its own the first time they are in the water of each crossing (where no float gives the breath back: state `swim_first_at_sea`), and a "winded" line when they become winded in the water, again only after they had their breath back. The lines are handwritten data in the meter voices' dialogue (states `swim_first` and `winded`) and are said like the meter lines: not while down, hidden or already speaking. Whoever goes over the side of a vessel SHALL say no line of the meters, these or any other, for the first 1.5 s in the sea: the fall, the splash and the float of what it cost are seen first, with no words on them. With exactly 1 player, offline, the player says them over themself.

#### Scenario: Solo, the first swim
- **GIVEN** a solo run, offline, with exactly 1 player who has not swum yet
- **WHEN** they swim more than three tiles from the land and its shallows
- **THEN** a "swimming tires" line shows over them, and swimming again later on that shore says nothing more

#### Scenario: Solo, beside the beach
- **GIVEN** one offline player who has not said the line yet
- **WHEN** they swim two tiles from the sand, or from water they can stand in
- **THEN** nothing is said until they swim farther out

#### Scenario: Solo, overboard
- **GIVEN** the same player, who has said that line, on their first crossing
- **WHEN** they fall in
- **THEN** a line about the open sea shows over them, and falling in again on that crossing says nothing more

#### Scenario: Solo, the fall is seen
- **GIVEN** one offline player on their first crossing whom the swell throws in, tired enough to say so
- **WHEN** they fly over the side, go under and come up
- **THEN** no bubble is over them until they are up, and "-10 Energía" is read alone where it is born; then the line about the open sea shows

### Requirement: Apuntes
While this peer's own player is in play, on their feet, and either standing still or moving crouched or crawling, a creature within sight (9 tiles; 18 for the patrol boat) that is not on to anyone SHALL count as watched: its synced brain state is none of its note's aware or away states, a kind that stirs is calm, and for the patrol boat and its soldiers the player's own open eye is shut. Notes are taken of an animal in peace only: none while its warning runs (`windup` above 0), while it bites, holds somebody, goes back into hiding or flees, of a reef shark while this player is out at sea, where it only comes for the vessel or for whoever swims, and none while this player is held or for 3 s after they lost 3 health or more at once or swung at something. A scrap of the libreta SHALL stand over a watched creature with a pencil that writes a line across it as the seconds pass, under any speech bubble, so it is not taken for the creature's health; it SHALL never lie over the head of the player who writes, but beside it, on the side the creature is on. After 10 unbroken seconds of watching a kind, its handwritten entry (one per creature kind, Spanish and English) SHALL be written in this peer's libreta as one more line, shown as any line is, once per kind a run; a frame in which the kind is not watched starts its count again. Notes last the run and are never sent to another peer. A note SHALL be "in use" when written while fewer than 3 are; the libreta page SHALL list every note under the lines with what it gives and a mark while in use. What a note says and what it marks SHALL be the creature's own states: the border guard is marked while he walks straight to a point and while he searches it, never on his round; the night crab is marked while it is about to pinch someone and while it chases, never while it only goes for food on the ground. A mark that would lie on the drawn figure of a player SHALL be drawn under it, so that none covers a player's body or face; any other is drawn over what stands there, a palm too. A press on the page SHALL put it in use or take it out, a fourth taking the place of the one longest in use. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, ten seconds of watching a crab
- **GIVEN** exactly one offline player standing still 3 tiles from a crab that wanders
- **WHEN** 10 s pass
- **THEN** the libreta holds the crab's entry ("El cangrejo de noche va pa' la comida que dejaste tirá…"), the note is in use, and further watching writes nothing more

#### Scenario: A break starts the count again
- **GIVEN** a player who has watched a crab for 6 s
- **WHEN** they walk upright for a moment, then stand still again for 6 s
- **THEN** nothing is written yet; 4 s later it is

#### Scenario: The patrol with the eye open
- **GIVEN** a player standing still 3 tiles from a border guard, with their open eye showing
- **WHEN** 10 s pass
- **THEN** nothing is written; with the eye shut for 10 s the guard's entry is

#### Scenario: The page chooses which three
- **GIVEN** a player with four notes, the first three in use
- **WHEN** they press the fourth on the libreta page
- **THEN** it is in use and the first is not, and the heading reads "Apuntes · 3 de 3 en uso"

#### Scenario: Solo, the guard walks to the fire
- **GIVEN** one offline player with the guard's note in use, and a guard who has lost them 10 tiles off
- **WHEN** he walks to that place, searches it and goes back to his round
- **THEN** he is marked from his first step to the end of the search, and not after

#### Scenario: Solo, the crab and the bag
- **GIVEN** one offline player at night with raw fish in the bag, 6 tiles from a crab
- **WHEN** they stay there, then lay food on the ground, then stand beside the crab
- **THEN** the crab wanders, then goes for the food, and is marked only once it raises its claws at them

#### Scenario: Solo, in the boa's coils
- **GIVEN** one offline player who has no note on the boa, beside one that rises, holds them, lets go and goes back under
- **WHEN** they stand still all that time and 3 s more
- **THEN** no scrap is drawn and nothing is counted, and after that, with the boa hidden again, the scrap comes and the count starts from nothing

#### Scenario: Solo, struck by a ray
- **GIVEN** one offline player who takes notes on a stingray that lies still
- **WHEN** they step on it and are hurt
- **THEN** the scrap goes on that frame, does not come back for 3 s, and the count starts again

#### Scenario: Solo, on top of the animal
- **GIVEN** one offline player who stands still on the hole of a morena that sleeps
- **WHEN** the scrap is drawn
- **THEN** it stands beside their head and covers no pixel of it

#### Scenario: Solo, a noted ray at your feet
- **GIVEN** one offline player with the ray's note in use who stands just north of one
- **WHEN** its mark is drawn
- **THEN** their figure is drawn over the mark

#### Scenario: Solo, a shark comes for the raft
- **GIVEN** exactly one offline player on a crossing, still, whose shark has shown no fin yet, comes, strikes and goes round
- **WHEN** ten seconds of it go by
- **THEN** no scrap of the libreta stands over it or over the water it is under, and no line is written
