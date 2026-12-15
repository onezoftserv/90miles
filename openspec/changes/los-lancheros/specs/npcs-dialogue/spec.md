## ADDED Requirements

### Requirement: The smugglers
A standing NPC with a smugglers file SHALL be the crew of a go-fast boat. Whether they turn up SHALL be one roll from the run seed and their id at the file's chance; on a run where they do not, they are never stood. They stand on a beach of a far island and SHALL be shown, with their talk point, only in the file's ashore phases (night); in other phases every peer hides them. The first time they see a visible player within the file's sight (never a hidden player or one under water), or when a player talks to them first, the island's roll SHALL decide the deal or the robbery at the file's deal chance, except that a party with a living player of one of the file's deal backgrounds, or one of its deal companions joined, always gets the deal. They leave on every peer, with a notice, once they have been paid, have robbed or lost everyone they saw, or at dawn after being seen, and are not stood on that island again that run. One offline player meets them exactly as four do.

#### Scenario: By day nobody stands there
- **GIVEN** one offline player on the island where the smugglers were stood, at midday
- **WHEN** the host steps them
- **THEN** their figure is hidden, their talk point is off and they have seen nobody

#### Scenario: A hidden player is never seen
- **GIVEN** the same player hidden 3 tiles from them at night
- **WHEN** the host steps them for 12 s
- **THEN** they are ashore and have still seen nobody, and at dawn nothing has been taken

#### Scenario: A Músico always gets the deal
- **GIVEN** a solo Músico seen by them on an island whose roll says robbery
- **WHEN** the host steps them
- **THEN** tonight is the deal

### Requirement: The smugglers' deal
On the deal they SHALL call it. A player carrying something who talks to them hears the offer and is then offered "Pagar el viaje"; their next talk pays: the host SHALL take every unit the player carries except keepsakes and secret things, set the run's tow flag and the dealt flag, and they shove off. The next crossing SHALL be towed by the boatman's tow rule with the smugglers file's cut, once. A player carrying nothing hears that they have nothing to pay with and is offered no payment.

#### Scenario: Solo pays for the ride
- **GIVEN** one offline player carrying 3 coconuts, 2 ropes and a keepsake, who has heard the offer
- **WHEN** they hold interact on them again
- **THEN** the coconuts and ropes are gone, the keepsake stays, the tow flag is set and the smugglers leave

#### Scenario: The ride cuts the next crossing
- **GIVEN** the tow flag set by the smugglers
- **WHEN** the next crossing's plan is made
- **THEN** its length is cut by the smugglers' share and the flag is spent

### Requirement: The smugglers' robbery
On the robbery they SHALL call it and mark every player they saw for the file's robbery time. When a mark runs out and that player is still within the file's run reach, the host SHALL take every unit the player carries except keepsakes and secret things. A player beyond the run reach before then keeps everything and the mark ends. Once no mark is left they shove off. Nobody is hurt; talking to them does not stop it.

#### Scenario: Solo is robbed
- **GIVEN** one offline player 3 tiles from them carrying 3 coconuts, 2 ropes and a keepsake, on a robbery night
- **WHEN** the robbery time passes with the player still there
- **THEN** 5 units are gone, the keepsake stays, the player is alive and the smugglers leave

#### Scenario: Solo runs and keeps it all
- **GIVEN** the same player, marked
- **WHEN** they get beyond 8 tiles before the robbery falls
- **THEN** they keep everything, nothing is robbed and the smugglers leave
