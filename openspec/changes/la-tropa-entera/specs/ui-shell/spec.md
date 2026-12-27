## ADDED Requirements

### Requirement: The clocks of the shore on show
The tide mark, the tide's lines and hint, and the raid's warning SHALL be shown for the island on this peer's screen: for a living player where they are, and for one who died where the friend they watch is, or on the shore they walk as a crab. With that friend away from the island none of them shows, and looking back at the same tide or the same raid is no new one. The king tide SHALL be told with nothing to carry to whoever is dead or down, and a bolt that falls near SHALL say nothing to the dead. Nothing is sent. With exactly 1 player, offline, it is always their own.

#### Scenario: The friend puts to sea
- **GIVEN** Maikel dead and watching Yuni on a cay whose tide is told
- **WHEN** she leaves on the raft
- **THEN** his screen shows no tide and no warning of crabs until she lands

#### Scenario: As a crab
- **GIVEN** Maikel dead and walking that cay as a crab, with Papo still ashore
- **WHEN** Yuni, whom he watched, sails
- **THEN** the tide and the raid go on showing for him

#### Scenario: Solo, on the beach
- **GIVEN** exactly one player, offline and alive, on that cay
- **WHEN** the tide turns
- **THEN** the tide mark and the tide's words show as ever

### Requirement: A friend is back, as the reader is
The notice that a friend came back SHALL be worded for how the reader is at the moment it goes up: on their feet, that a hand is wanted; on the ground, that help is here; dead, that the friend is back and nothing asked. With exactly 1 player, offline, it never shows.

#### Scenario: On their feet by then
- **GIVEN** Yuni on the ground as Papo comes back, with an alert on her row
- **WHEN** she is stood up before it ends
- **THEN** the row says of Papo what it says to whoever is on their feet

#### Scenario: Dead by then
- **GIVEN** the same row, and Yuni dead before it ends
- **WHEN** the notice goes up
- **THEN** it says that Papo is back and asks nothing of her

### Requirement: The cay's line and the tide's hint are alerts
What `VariantWatch` and the tide's keeper write on the notice row, for whoever is down, dead or held and has no bubble, SHALL have the priority of an alert, so no page of a hint takes the row from them. Solo, offline, the same.

#### Scenario: Solo, landed on the ground
- **GIVEN** exactly one player, offline, who lands lying on the ground with a two-page hint on the row
- **WHEN** the cay's line is written there
- **THEN** it stays for its whole reading time

### Requirement: A companion's death is read whole
When another alert takes the notice row from the line of "A companion's death is told" before that line has had half of its reading time, the row SHALL say it once more as soon as that player can read it, in the same words (in those for the dead, if they died meanwhile), and never a third time. With exactly 1 player, offline, the same.

#### Scenario: Solo, a raid in the same second
- **GIVEN** one offline player who reads that Papo is gone
- **WHEN** a second later the crabs' warning takes the row, and then leaves it
- **THEN** the row says the same of Papo again, and stays silent about it after that

#### Scenario: Solo, read in peace
- **GIVEN** the same player with nothing else on the row
- **WHEN** the line has had its time
- **THEN** it is said once

## MODIFIED Requirements

### Requirement: Spoken meter lines
When a living player's thirst, hunger, energy, Ánimo or Salud falls below 50 or below 25, or their Calor rises above 50 or above 75, their character SHALL say one short handwritten line in the speech bubble over their head. When their thirst or hunger reaches 0 they SHALL say a line that names it as what is killing them (at least two lines each), and while either is at 0 that line is said in place of any Salud line. Ashore the heat lines name a roof or the water, and never a palm as shade; in the guard's hands they follow "Heat in the guard's hands", and on a crossing "Heat at sea". There, where there is no roof, no fire, no bed and nothing in the bag can be used, a set that has a twin for it (its state and `_at_sea`: energy, Salud, Ánimo, a sting, bleeding, poison, and the heat sets of "Heat at sea") SHALL be said in its place; its lines name no cure to take, no meal, no bed and no fire, hold in the water as aboard, and there are at least three to a set. A swimmer's own set (`_in_water`) goes before it, in its own twin for a crossing where it has one (bleeding); a burn's serves in an island's water alone ("The body knows where the water is"). The lines are content (`game/resources/dialogue/meter_voices.tres`): at least eight per meter and step, and for a sunstroke and a sun burn, and at least three for each other wound, cure and swim, in Spanish with the spoken contractions and in English, some of them hints about what to do. Each set of lines SHALL start a run where a run's worth of them in a row (four) is what the host's player has not read, in the order they are written, or read the longest ago when all were, by the host's profile; every joiner gets those places, and how many times each player has spoken from each set, with the state of the run. Each time a player speaks from a set, the variant is (the set's start + the slot's distance + the times counted for them) modulo the number of variants, a wound's set too, so the same line is never said twice running. A time whose variant is the last one said by another player of the run SHALL be counted and passed over, up to the first that is nobody's last; when every variant is somebody's last, the next one is said. The place a joiner is given is no line said. A set said a given number of times a run passes nothing over. The slot's distance is 0, a half, a quarter and three quarters of the number of variants, rounded down, for the look slots 0 to 3, and in a set of fewer than four variants the look slot. So in a set with more variants than players nobody says what a friend has just said, however often each has spoken. In a run with no such places the start is the run seed. Every peer works this out from the meters the host replicates and shows the line over the speaker, so teammates see it (of two who fall due at the same moment each screen lets its own player speak first, and the words over them may differ that once, until the host's counts come with its sky); nothing is sent for a line and it never changes the simulation. Each peer keeps the lines its screen showed, its own player's and the others', in its profile when the run ends, is given up or is replaced by a new one. A solo player, offline, sees their own lines the same way, by their own profile.

#### Scenario: A solo player gets thirsty
- **GIVEN** a solo run, offline, with exactly 1 player whose meters are full
- **WHEN** their thirst falls to 45
- **THEN** a bubble over their own head shows one of the `thirst_50` lines in Spanish, the one the set starts at, for the show time in the tuning

#### Scenario: Calor counts the other way
- **GIVEN** a host and a client, both on their feet
- **WHEN** the host raises the client's Calor to 60
- **THEN** the host and the client each show the same `heat_50` line over the client's player, and nothing over the host's

#### Scenario: Solo, tired at sea
- **GIVEN** one offline player on a crossing, aboard or in the water
- **WHEN** their energy falls below 50
- **THEN** they say an `energy_50_at_sea` line, which sends them to no fire and no bed

#### Scenario: Both steps at once
- **GIVEN** a player at full Salud
- **WHEN** one hit leaves them at 20
- **THEN** they say a `health_25` line and no `health_50` line

#### Scenario: Solo, thirst is what kills
- **GIVEN** one offline player whose thirst has just reached 0
- **WHEN** their Salud falls past 50 and past 25
- **THEN** they say `thirst_0` lines and no `health_50` or `health_25` line

#### Scenario: Solo, many ways to be thirsty
- **GIVEN** a solo player, offline
- **WHEN** their thirst falls below 50 eight times in one run
- **THEN** they say eight different lines, and each step of the other meters has as many

#### Scenario: Solo, the next run goes on
- **GIVEN** a solo player, offline, who said the first four `thirst_50` lines in their first run
- **WHEN** their thirst falls below 50 in the next run
- **THEN** they say the fifth, and the first four come back only once all the others were said

#### Scenario: Solo, a run given up
- **GIVEN** a solo player, offline, who said the first two `thirst_50` lines
- **WHEN** they give the run up on its first island, start another and get thirsty
- **THEN** they say the third, and the run given up is not counted

#### Scenario: A guest, alone the next day
- **GIVEN** a player whose profile holds the second to the fifth `heat_50` lines, read as a guest
- **WHEN** they start a run of their own and the sun gets to them
- **THEN** the set starts at the sixth line

#### Scenario: A late joiner
- **GIVEN** a host whose player was burnt twice before a client joined
- **WHEN** the sun burns them again
- **THEN** both screens show the third line of the set

#### Scenario: Solo, burnt twice
- **GIVEN** one offline player
- **WHEN** the sun burns them, aloe cures it, and it burns them again
- **THEN** the second `burnt` line is not the first one

#### Scenario: One friend has it for the second time
- **GIVEN** two friends, one of whom has had a sunstroke before in this run
- **WHEN** both get one now
- **THEN** they say it in different words, on each screen

#### Scenario: Four friends in the sun
- **GIVEN** four players who have spoken of the heat a different number of times each
- **WHEN** any of them speaks of it again
- **THEN** it is neither their own last line nor the last one of any friend, on every screen

#### Scenario: Solo, one after the other
- **GIVEN** exactly one player, offline
- **WHEN** they are thirsty time after time
- **THEN** the lines come in the order they are written, and none is passed over

### Requirement: Who comes back and who does not
Five seconds after a teammate dies who comes back no more this run, the living SHALL read that they do not and that they are still watching; nothing of it is said of a friend whose game is disconnected, nor on the last island of a first death. Whoever is back, and the others, on their feet or dead, SHALL read that it happens once a run. Whoever lies on the ground as a friend comes back SHALL read that help is here, and not to lend a hand; on the journey's last island, where there is no water, that there are arms to row for them. On the ground, the notice of a low Ánimo SHALL name the state and not what would lift it. With exactly 1 player, offline, only that last sentence applies.

#### Scenario: The second death
- **GIVEN** Papo, who has come back once
- **WHEN** he dies again
- **THEN** Yuni reads "Papo ya no vuelve en este viaje, pero sigue mirando y opinando. Dale, que falta menos."

#### Scenario: Back just in time
- **GIVEN** Yuni on the ground as Maikel lands, back from the dead
- **THEN** she reads "Volvió Maikel, y justo a tiempo: sin na' en la bolsa, pero con piernas pa' buscarte agua."

#### Scenario: Back just in time, on the last cay
- **GIVEN** the same two on the journey's last island
- **THEN** she reads "Volvió Maikel, y justo a tiempo: sin na' en la bolsa, pero con brazos pa' remar por ti."

#### Scenario: Alone on the ground
- **GIVEN** exactly 1 player, offline, in a last stand as their Ánimo falls
- **THEN** no notice tells them to light a fire
