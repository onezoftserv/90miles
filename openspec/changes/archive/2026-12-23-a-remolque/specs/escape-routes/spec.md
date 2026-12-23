## ADDED Requirements

### Requirement: A boat tows the raft
A route whose vessel is a boat (`RouteData.tows_raft`) SHALL bring the party's finished raft along: when the party lands by a crossing, a boat that tows ended it whole (not broken, not rammed, not carried past the island) and a finished raft still stands on the island left, that raft lands as "Beaching by vessel" says. Swimmers, the board, La Vieja, the dolphins and the almendrón tow nothing. While a finished raft stands on the island, a carrier ready to ride SHALL say in its prompt "Tu balsa va a remolque." ("Your raft comes in tow.") when it tows and "Tu balsa se queda aquí." ("Your raft stays behind.") when it does not, unless a living player ashore would not board. With exactly 1 player the same holds.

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
