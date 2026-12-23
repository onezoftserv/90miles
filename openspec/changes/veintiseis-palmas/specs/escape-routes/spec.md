## ADDED Requirements

### Requirement: Number seven
The raft a party lands with at the hotel SHALL lie seventh in the row of pedal boats, with a number on it and its mooring rope on a hook. While it is hooked the host refuses to launch it, by any of the raft's routes, with nothing spent, and its launch point offers instead to unhook it: a hold of 6 s (data) by one player, with nothing in hand needed and no noise. The prompt says that it is number seven and hooked, and "Whom he means" and "The man of the pedal boats" say who may be looking. Everything else about the raft is as ever: it is mended, fitted, and its box and its stove are used. A hold let go of, or stopped by the man of the boats, begins again. When it completes the raft is free for the rest of the run (flag `hotel:balsa`), on this island and on this island begun again, and a press that was held is over: a new one launches it. A raft that is built there, or that comes there after the flag, was never hooked. It is no turn of "Somebody has your raft": it sets none of that requirement's flags, and one run may have both. A raft left hooked when the party goes on by another way stays behind as any raft does ("A raft left behind is for sale on the next island"). With exactly 1 player, offline, the host is that player, and there is always an hour when nobody looks.

#### Scenario: Solo, at night
- **GIVEN** one offline player who lands at the hotel at half past three in the morning with a raft at 70 of 100
- **WHEN** they walk to it while the guard is at the other end of his round, hold for 6 s, and then hold the launch
- **THEN** the raft is free, it sails as any raft does, and nobody spoke to them

#### Scenario: Solo, still hooked
- **GIVEN** the same player before they unhook it
- **WHEN** they mend it, put a sail on it and press where a raft is launched
- **THEN** it is mended and has a sail, and the hold that begins is the hook's

#### Scenario: Solo, a raft of one's own making
- **GIVEN** one offline player who reached the hotel with the dolphins
- **WHEN** they build a raft at number 7's place
- **THEN** it can be launched as soon as it is done

#### Scenario: Solo, put down and taken up
- **GIVEN** one offline player who freed the raft and put the run down
- **WHEN** they go on with it
- **THEN** the raft lies in its place, free, and the hotel's things lie where they were laid

#### Scenario: Two hands on one hook
- **GIVEN** a host and a client who both hold at the raft
- **WHEN** the host's 6 s are up
- **THEN** the raft is free once, the client's hold ends, and neither is sailing

## MODIFIED Requirements

### Requirement: A boat tows the raft
A route whose vessel is a boat (`RouteData.tows_raft`) SHALL bring the party's finished raft along: when the party lands by a crossing, a boat that tows ended it whole (not broken, not rammed, not carried past the island) and a finished raft still stands on the island left, that raft lands as "Beaching by vessel" says. Swimmers, the board, La Vieja, the dolphins and the almendrón tow nothing, and no boat tows a raft that somebody has ("A held raft") or that is still on its hook ("Number seven") when the last of the party leaves. While a finished raft stands on the island, a carrier ready to ride SHALL say in its prompt "Tu balsa va a remolque." ("Your raft comes in tow.") when it tows and "Tu balsa se queda aquí." ("Your raft stays behind.") when it does not, while somebody has the raft or while it is hooked, unless a living player ashore would not board. With exactly 1 player the same holds.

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

#### Scenario: Solo, number seven stays
- **GIVEN** exactly one player, offline, at the hotel with their raft still hooked, beside Ramón's boat, theirs to ride
- **WHEN** they read its prompt, ride and land
- **THEN** it said "Tu balsa se queda aquí.", and no raft is beached
