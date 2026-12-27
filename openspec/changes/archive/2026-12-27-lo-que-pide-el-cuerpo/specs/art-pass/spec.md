## MODIFIED Requirements

### Requirement: Meter idles
A player drawn in the standing pose with nothing else to do SHALL show their worst need with their body, picked on every peer from the meters it already has: Sed, Hambre, Energía and Ánimo under their lines and Calor over its share of the sunstroke level (all in `body_tell_tuning.tres`), the deepest past its line winning. Each need is a gesture of its own, drawn in the look's own skin and clothes from the front, the side and behind: a hand at the throat, a dry swallow and the tongue out; both arms over the belly; the hands on the knees with a heaving back; the forehead wiped and the sweat shaken off; the shoulders down with a sigh. Its frames change slowly, the feet stay where they are, and nothing is drawn beside or over the figure for it. Anything the hands do comes first, and whoever carries a heavy load shows none. A need on show holds for the tuning's time before another replaces it and goes at once when it is met. A body that moves, crouches, swims, is downed, on a last stand or dead shows none. It is drawing only: no meter, position or message changes. Solo, the one player's own body shows it the same way.

#### Scenario: A solo player is parched
- **GIVEN** a solo run, offline, with exactly 1 player standing still
- **WHEN** their Sed falls under the line
- **THEN** their figure holds its throat, and their position and Sed are unchanged

#### Scenario: The worst need wins
- **GIVEN** a standing player under both the Sed and the Hambre lines
- **WHEN** Hambre is further past its line than Sed
- **THEN** the hungry gesture shows, after the hold if the parched one was on show

#### Scenario: Walking hides it
- **GIVEN** a standing player showing a need
- **WHEN** they walk
- **THEN** they walk as anyone does and no need is drawn

#### Scenario: A hungry player eats
- **GIVEN** a solo player showing hunger
- **WHEN** they take a bite that is not enough
- **THEN** the bite is seen, and then the hunger again

#### Scenario: A teammate's need over the network
- **GIVEN** a host and a client
- **WHEN** the host player's Sed falls under the line on the host
- **THEN** the client draws the host player holding their throat, and no message was added for it

## ADDED Requirements

### Requirement: Sunstroke sees double
While the watched player has sunstroke, the blur over their screen SHALL be the picture seen twice: a second one a few whole pixels off, drifting slowly, with the rows of both swimming a pixel or two, under a light warm wash. No pixel of it is softened. It SHALL come and go in a few steps in about half a second, and be there at once when whoever is watched has it already. With "Reducir destellos" on it is double and nothing in it moves. It goes when the watched player dies, as the haze does. What stays sharp under it, when it begins and when it ends are otherwise unchanged. Drawing only, on that player's screen alone, and the same with exactly 1 player, offline.

#### Scenario: Solo, the sun wins
- **GIVEN** one offline player whose Calor reaches 100
- **WHEN** half a second passes
- **THEN** they see everything twice, the second picture whole pixels off, and once their Calor falls below 60 it is gone in half a second

#### Scenario: Reduced flashes
- **GIVEN** the same with "Reducir destellos" on
- **WHEN** ten seconds pass
- **THEN** the second picture stays where it is
