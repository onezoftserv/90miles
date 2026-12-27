## MODIFIED Requirements

### Requirement: What was left promised
When a run ends with this peer's player dead, or is given up (by them, or by their host and they were told), the libreta on the summary SHALL open with a page headed "Pendiente" ("Still owed"), before every page written on the trip: how things stand on the shore with the promise that run opened on. The lines are the `promise_owed` pool of `libreta_lines.tres`, one for each promise in the promises' order, in Spanish and English, of at most 125 characters. Each SHALL laugh at the thing promised, never at the wait or the death. A player who landed, was taken home or stayed with the family has no such page, and neither has a run cut short that may go on; whoever died has it, whatever became of the others. It is not kept as the libreta's last line, so the next run's sandbar never shows it. Each peer reads its own.

#### Scenario: Solo, lost on the second island
- **GIVEN** a 1-player offline run that opened on the brother's roof and reached the coast cay
- **WHEN** its player dies
- **THEN** the summary's libreta opens with "Pendiente" and the line about the roof, and the cay's page comes after

#### Scenario: Solo, given up
- **GIVEN** a 1-player offline run on the second island
- **WHEN** its player gives it up
- **THEN** the summary's libreta opens with "Pendiente"

#### Scenario: Solo, a landing
- **GIVEN** a 1-player offline run
- **WHEN** its player lands
- **THEN** no page is headed "Pendiente", and the last page, headed "Lo prometido" ("The promise"), answers it, with whoever it is about by name or by what they are to the player

#### Scenario: One friend lands, the other died
- **GIVEN** a 2-player run in which the client's player died and the host's landed
- **WHEN** the summaries show
- **THEN** the client's libreta opens with what they left promised, and the host's does not
