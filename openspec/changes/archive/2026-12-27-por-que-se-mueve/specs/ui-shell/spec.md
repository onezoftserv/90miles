## ADDED Requirements

### Requirement: Why a meter moves
Beside the meters window, on the line of each row, one or two words SHALL say why that meter moves out of the ordinary, or why it does not come back: "al sol", "a nado", "obra", "picá", "calor", "siesta" for Sed and Hambre falling fast; "sed", "hambre", "ciclón", "ahogo" for Salud falling and "sana" while the body mends, beside Hambre too, which pays for it; "corriendo", "nadando", "obra", "bichos", "sin ánimo" for Energía falling and "cogiendo aire" while a stop gives it back; "soledad", "bichos", "cayó alguien" or the place's own word (`AnimoAura.why_es`) for Ánimo; "al sol" or "candela" for Calor. Work is the reason only when the job itself costs that meter, and insects only for the meter that they bite. A meter that moves at its own pace says nothing. A sudden change, which its floating number told already, says nothing either. Where nothing moves and something should, the word says what to do and keeps its cream: "toma" or "come" beside a hurt body that lacks water or food to mend, "sécate" beside one that lacks neither and stands in the island's water, where nothing mends, "come o duerme" beside a tired one whose stop has given all it gives ("come" alone at the hours when nobody can lie down), "barriga vacía" beside one that an empty stomach holds at half its energy. The words are read on the peer that draws them, from the ground, the sky, the work in hand and the company that peer already knows, five times a second; nothing is sent for them. A word comes in its arrow's colour, goes quiet after 5 s and stays while the arrow does; one whose reason has just ended stays with its arrow for 3 s at most, and none does over somebody who is down. The row's window does not change its size for it, a word on the two top rows is short enough to end where the tide's mark begins, and the rest of the HUD keeps clear of it. One offline player reads their own; whoever watches a teammate reads the teammate's.

#### Scenario: Solo, thirst in the sun
- **GIVEN** one offline player standing in the sun by day
- **WHEN** Sed falls at the sun's pace
- **THEN** its row shows two arrows and "al sol" beside them; in the shade both go

#### Scenario: Solo, hurt and hungry
- **GIVEN** one offline player with 60 health, hunger 40 and thirst 80, ashore and dry
- **WHEN** they look at the Salud row
- **THEN** it stands still and says "come"; with hunger back over 50 the arrow rises and it says "sana"

#### Scenario: Solo, hurt and cooling off
- **GIVEN** one offline player with 60 health, fed and watered, who stands in the sea at noon
- **WHEN** they look at the Salud row
- **THEN** it stands still and says "sécate"

#### Scenario: Solo, a tired player who stops
- **GIVEN** one offline player with 10 energy who stands still
- **WHEN** the breather reaches its cap of 25
- **THEN** the row said "cogiendo aire" while it rose; from then on it says "come o duerme" at night, at siesta time or with a raft waiting for the dark, and "come" at any other hour

#### Scenario: Solo, a meal tells itself
- **GIVEN** one offline player who eats
- **WHEN** Hambre jumps
- **THEN** its number floats and no word stands beside the row for it

### Requirement: The rules of the meters are said
The first time each of these happens to them in a run, a player's balsero SHALL say it in a speech bubble, in one of several ways: that a fed and watered body mends by itself; that catching their breath stops at a quarter; and that the night is worse alone in the dark. The first time on each island they SHALL say which of food and water a hurt body lacks to mend. Out of strength, they SHALL say it each time it happens. Each is said only once the thing has gone on for a few seconds, but for two: the end of the breather, and being out of strength, are said at once, the second only ashore and out of the water. None is said over another line, a danger or closed eyes, and each only on that player's own peer. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first wound
- **GIVEN** one offline player with 60 health, fed and watered, ashore
- **WHEN** 4 s pass
- **THEN** they say that it closes by itself on a full stomach, and do not say it again in that run

#### Scenario: Solo, out of strength twice
- **GIVEN** one offline player whose energy runs out, comes back over 8 and runs out again
- **WHEN** each happens ashore
- **THEN** they say so both times

## MODIFIED Requirements

### Requirement: Trend marks on the meters
Each meter row SHALL show, in the value column's hundreds place (the 8 px left of a value under 100), a mark for the meter's recent rate: nothing while it is steady or moves slower than its resting drain, one small down arrow while it falls at about its resting drain or faster, two while it falls fast, and one up arrow while it rises. The rate is the mean over the last 3 seconds of the values the HUD already holds, worked out on the peer that draws it, so nothing is sent for it; under half a second of history shows nothing, and a rebind, a spectate switch and a death start over. The thresholds come from the survival tuning: Sed one arrow at its resting drain and two from halfway to its sun or swim drain; Hambre one at rest and two from halfway to working; Salud one at a bleed's drain and two from half the drain of dying of thirst; Ánimo one at a night alone's drain and two at twice it, and up from what a friend's company gives; Energía one at a slow drain and two at the raft's work or a hard swim; Calor one up arrow while it rises at half its rise or more and one down arrow while it cools, never two. A fall is cream, a fast fall the warning orange, a rise the health green; Calor's colours are the other way round (a rise orange, a fall green). A value that reads 100 fills its column and shows no mark. The marks never move, blink or fade, with "Reducir destellos" on or off. An arrow on show SHALL stay until the rate falls under 0.9 of what it takes to show it, so a drain that sits on a threshold (the raft's work, a body that mends) shows one mark and not a blinking one. With exactly 1 player, offline, the marks read the local simulation.

#### Scenario: Resting thirst
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 70 and falls at the resting drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** one cream down arrow shows left of the value

#### Scenario: Thirst in the sun
- **GIVEN** the same player, whose thirst then falls at the sun's drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** two orange down arrows show

#### Scenario: Thirst at night
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst falls at the night's drain
- **WHEN** the HUD draws the Sed row
- **THEN** no mark shows

#### Scenario: Solo, a rate on the edge
- **GIVEN** a solo player, offline, with exactly 1 player, whose hunger falls at exactly the rate of two arrows, drawn in frames of uneven length
- **WHEN** the HUD draws the Hambre row for 10 seconds
- **THEN** two arrows show all the while

#### Scenario: A drink
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 40 and falling, who drinks 30
- **WHEN** the HUD draws the Sed row
- **THEN** one green up arrow shows at once, and the down arrow returns about 3 seconds later

#### Scenario: Heat rising
- **GIVEN** a solo player, offline, with exactly 1 player, standing in the midday sun
- **WHEN** the HUD draws the Calor row
- **THEN** one orange up arrow shows

#### Scenario: A full meter
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst reads 100 while it drains
- **WHEN** the HUD draws the Sed row
- **THEN** no mark shows, and one shows once the value reads 99

#### Scenario: A client's own marks
- **GIVEN** a client whose synced thirst falls in steps at the sun's drain
- **WHEN** the client's HUD draws the Sed row
- **THEN** two down arrows show, and no message was sent for them

### Requirement: Rows that rest hide
The Calor row SHALL be hidden while heat is 0 and not rising, and shown the moment heat is above 0. The Ánimo row SHALL be shown while morale is under 80 and while it falls fast enough for an arrow, and once shown it SHALL stay while morale climbs; it hides once morale is 80 or more and 6 s have passed since it last moved. A wear too slow for an arrow (an oficio's manía) does not bring it back at 80 or more. Salud, Sed, Hambre and Energía always show, as do the status rows while they apply. The meters window is as tall as the rows on show and never wider than 132. With exactly 1 player, offline, the rows follow the local player's meters.

#### Scenario: A rested player
- **GIVEN** a solo player, offline, with exactly 1 player, at the run's start in the shade
- **WHEN** the HUD is drawn
- **THEN** the meters window shows Salud, Sed, Hambre and Energía and is 132 by 46

#### Scenario: Heat returns the row
- **GIVEN** the same player, who steps into the sun
- **WHEN** heat rises above 0
- **THEN** the Calor row shows at once as the last meter row, and hides again once heat is back at 0 and has stopped falling

#### Scenario: Morale falling above 80
- **GIVEN** a solo player, offline, with exactly 1 player, alone at night with morale 90
- **WHEN** morale falls
- **THEN** the Ánimo row shows, stays while morale is under 80, and hides again 6 s after its last move once morale is 80 or more

#### Scenario: Status rows under four bars
- **GIVEN** a solo player, offline, with exactly 1 player, who bleeds with heat 0 and morale 100
- **WHEN** the HUD is drawn
- **THEN** "Sangrando" shows under Energía

### Requirement: Spoken meter lines
When a living player's thirst, hunger, energy, Ánimo or Salud falls below 50 or below 25, or their Calor rises above 50 or above 75, their character SHALL say one short handwritten line in the speech bubble over their head. When their thirst or hunger reaches 0 they SHALL say a line that names it as what is killing them (at least two lines each), and while either is at 0 that line is said in place of any Salud line. Ashore the heat lines name a roof or the water, and never a palm as shade. On a crossing, where there is no roof, no fire, no bed and nothing in the bag can be used, a set that has a twin for it (its state and `_at_sea`: energy, Salud, Ánimo, heat, a burn, a sunstroke, a sting, bleeding, poison) SHALL be said in its place; its lines name no cure, no meal, no bed and no fire, hold aboard any vessel and in the water alike, and there are at least three to a set; those for heat, a burn and a sunstroke follow "Heat at sea". A swimmer's own set (`_in_water`) goes before it, in its own twin for a crossing where it has one (bleeding). The lines are content (`game/resources/dialogue/meter_voices.tres`): at least eight per meter and step, and for a sunstroke and a sun burn, and at least three for each other wound, cure and swim, in Spanish with the spoken contractions and in English, some of them hints about what to do. Each set of lines SHALL start a run where a run's worth of them in a row (four) is what the host's player has not read, in the order they are written, or read the longest ago when all were, by the host's profile; every joiner gets those places, and how many times each player has spoken from each set, with the state of the run. The nth time a player speaks from a set, the variant is (the set's start + the slot's distance + n) modulo the number of variants, a wound's set too, so the same line is never said twice running. The slot's distance is 0, a half, a quarter and three quarters of the number of variants, rounded down, for the look slots 0 to 3, so in a set of four variants or more friends who speak of the same thing at the same time, as many times each, do not say the same words; in a set of eight or more neither do they when one of them has spoken of it once more, which in a set of four to seven holds between the look slots 0 and 1 and between 2 and 3. In a set of fewer than four variants the distance is the look slot, and lines may meet. In a run with no such places the start is the run seed. Every peer works this out from the meters the host replicates and shows the line over the speaker, so teammates see it; nothing is sent for a line and it never changes the simulation. Each peer keeps the lines its screen showed, its own player's and the others', in its profile when the run ends, is given up or is replaced by a new one. A solo player, offline, sees their own lines the same way, by their own profile.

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
- **THEN** they say it in different words, and both screens show the same words over the same friend

### Requirement: Spoken water lines
A player SHALL say, in the meter lines' bubble, a "swimming tires" line the first time in a run that they swim off an island with nothing to stand on, land or shallows, within three tiles, one of its own the first time they are in the water of each crossing (where no float gives the breath back: state `swim_first_at_sea`), and a "winded" line when they become winded in the water, again only after they had their breath back. The lines are handwritten data in the meter voices' dialogue (states `swim_first` and `winded`) and are said like the meter lines: not while down, hidden or already speaking. With exactly 1 player, offline, the player says them over themself.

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
