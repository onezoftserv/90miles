## MODIFIED Requirements

### Requirement: What a night's sleep pays is said
The hint to lie down SHALL say how much energy doing it now gives, and how much Salud to whoever is hurt, as every price is written and in whole points rounded down: what is missing, or what the hours left of the night (or of the siesta) have time for, or with no roof overhead what the last fire in reach has left to burn (until it burns low for whoever carries wood for it, who is woken then to feed it; until the rain that falls or is called puts it out), or the ground before the tide comes in over it, or the storm that a siesta waits out, or the Sed, which gets a sleeper up when it is gone and which a siesta takes faster; and nothing when there is none to gain. What it says SHALL be worked out by the rules that the rest itself runs on, all of them at once and in the order they come: the Salud, what the rest and the body's own mending give for as long as the stomach pays, less what a wound or a poison takes in that time; the energy, less what a sunk Ánimo takes while it is sunk, one that sinks in that night's dark or that the fire lifts included; what the background wears away; the songs that play; and the Sed that a sting, a poison, a glass of sea water or a swig of rum still takes. It does not count on being stood up by a medal or a promise. A stomach that is empty, or will be before the rest ends, holds the energy at half and takes Salud: the hint counts both, no further than their Salud lasts, and the energy may then be below 0 ("Salud -20 de hambre"; with a wound that takes more meanwhile, the sum of the two and no "de hambre"). A wound alone is not said: it goes on as it would on their feet, and the bar marks it. Where nobody else is near it SHALL also say the Ánimo that the hours with no fire will take ("Ánimo -25 a oscuras"): under a roof with none, the whole night left; with one that dies before dawn, the hours after it. The host tells every client the tens of seconds of wood each fire has left, rounded down, so a client's number is what the host's own would be or a few points under it, never over; a stomach that may empty in the ten seconds a client does not know counts as empty there; how fast a wound goes a client takes from what it still owes in all, at its worst; a glass of sea water or a swig of rum, which only the host knows, a client does not count, and to a player whom what is already on them will put down it offers no number; with less than ten seconds left it offers none. The wait for the dark promises no number, since nobody knows when the sky will clear; that it gives strength is said only to whoever would have more by nightfall. Insects are not in the numbers, since a cloud drifts on: they are said over closed eyes. Over closed eyes the energy bar shows it filling (ui-shell "Eyes closed"); once the energy of a sleeper or a siesta has nothing left to gain one line says so, and that the Salud still rises when it does. A hurt sleeper too hungry for the rest to heal reads that, and one with an empty stomach that hunger is eating their Salud and to get up and eat; one asleep, or waiting, inside a cloud of mosquitoes or sand flies reads that the insects are feasting on them, and to light a fire or lie down elsewhere. In co-op these lines follow the party's count, in two rows where one is too narrow, and are read the same with an eye open while a friend is still up. In a bed that cares for its sleeper none is said. The line does not send them off: health and the night go on. Dawn says how many hours were slept when it was less than a whole night's sleep, or that it was hardly any when it was less than one. Hours in that line are the game's (30 s each) and round down; each peer SHALL know its own player's: the host tells it when the player lies down, gets up or joins, and the clock adds the rest. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, what lying down gives
- **GIVEN** one offline player with energy 40 by a lit fire at nightfall
- **WHEN** they stand there
- **THEN** the hint reads "[R] Acostarte a dormir (Energía +60)"; with one hour of night left it reads "(Energía +21)", with 70 health "(Energía +60, Salud +30)", and with energy 100 only "[R] Acostarte a dormir"

#### Scenario: Solo, to bed with an empty stomach
- **GIVEN** one offline player with energy 40 and hunger 10 by a fire that lasts the night, at nightfall
- **WHEN** they read the hint and lie down
- **THEN** it reads "[R] Acostarte a dormir (Energía +10, Salud -20 de hambre)", and dawn finds them with 50 energy and 20 Salud less

#### Scenario: Solo, a stomach that the background empties sooner
- **GIVEN** one offline Maestro with energy 40 and hunger 16 by a fire that lasts the night, at nightfall
- **WHEN** they read the hint and lie down
- **THEN** it reads "[R] Acostarte a dormir (Energía +10, Salud -6 de hambre)", and that is what dawn finds; anybody else with hunger 16 reads "(Energía +60)"

#### Scenario: Solo, a dying fire
- **GIVEN** one offline player with energy 0 at midnight, with no roof and a fire that has 30 s left
- **WHEN** they read the hint and lie down
- **THEN** it reads "[R] Acostarte a dormir (Energía +21)", and they wake with 21 as the fire goes out

#### Scenario: Two friends by the same fire
- **GIVEN** a host and a client with energy 0 at night, by a fire with 70 s of wood left
- **WHEN** both read the hint
- **THEN** both read "[R] Acostarte a dormir (Energía +49)"

#### Scenario: Solo, thirsty at nightfall
- **GIVEN** one offline player with 5 energy and 4 Sed by a fire that lasts the night
- **WHEN** they read the hint and lie down
- **THEN** it names the energy of the time that Sed lasts, and they get up with it

#### Scenario: Solo, nothing left to gain
- **GIVEN** one offline player asleep by a fire
- **WHEN** their energy reaches 100
- **THEN** the screen says "Pilas cargadas: energía completa" and they sleep on; with Salud still coming back it says "Pilas cargadas. La Salud sigue subiendo"

#### Scenario: Solo, asleep and hungry
- **GIVEN** one offline player asleep with 60 health and hunger 20
- **WHEN** they read the screen
- **THEN** the Salud bar stands still and the line says "Con esta hambre la Salud no sube"; at hunger 0 it falls and says "El hambre te 'tá comiendo la Salud: levántate y come"

#### Scenario: Solo, a bed in the dark
- **GIVEN** one offline player with energy 40 under the hut's roof at nightfall with no fire
- **WHEN** they stand there
- **THEN** the hint reads "[R] Acostarte a dormir (Energía +60, Ánimo -25 a oscuras)"; with a fire near that lasts until dawn it names no Ánimo

#### Scenario: Solo, asleep among mosquitoes
- **GIVEN** one offline player lying in the shade at dusk to wait for the dark, with the raft built, inside a cloud of mosquitoes and with no fire
- **WHEN** they read the screen
- **THEN** the energy's arrow points the way the number goes, and a line says that the insects are feasting on them

#### Scenario: Short of a full night
- **GIVEN** one offline player who has slept 70 s of the night
- **WHEN** dawn begins
- **THEN** they read "Amaneció. Dormiste 2 h: algo es algo."

#### Scenario: A client's own count
- **GIVEN** a host and one client asleep by a fire
- **WHEN** the client's player gets up
- **THEN** the client knows the same seconds slept as the host counted
