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
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst falls at the night's drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** one down arrow shows (a-solas: alone the night takes nothing off)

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
