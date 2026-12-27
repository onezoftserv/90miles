## MODIFIED Requirements

### Requirement: Why a meter moves
Beside the meters window, on the line of each row, one or two words SHALL say why that meter moves out of the ordinary, or why it does not come back: "al sol", "a nado", "obra", "picá", "calor", "siesta", "sal" or "tóxico" for Sed and Hambre falling fast; "sed", "hambre", "ciclón", "ahogo" for Salud falling and "sana" while the body mends, by itself or lying down, beside Hambre too, which pays for it; "corriendo", "nadando", "obra", "bichos", "sin ánimo" for Energía falling, and "cogiendo aire" while a stop gives it back or "música" while a song does; "soledad", "bichos", "cayó alguien", "música" or the place's own word (`AnimoAura.why_es`) for Ánimo; "al sol" or "candela" for Calor. Where several things move a meter the same way the word is that of the one that moves it the most: thirst before the hurricane and the hurricane before hunger, the sun before a sting, the song before the fire or a friend, and for what sinks Ánimo whichever takes most then. A swim says "a nado" before a poison that takes less than it. Where something that has no word here takes most of it (a wound, a poison or a burn, whose own rows say so, or jellyfish, beside hunger; the points that blows cost, beside insects or a sunk Ánimo) the row says nothing rather than name the smaller cause. Work is the reason only when the job itself costs that meter, swimming only while it does (on an island, not while floating still), and insects only for the meter that they bite. What a glass of sea water takes is known to the host alone: every peer says "sal", in the water too, when Sed falls clearly faster than the place, the hour, a sting, a poison (which doubles it at most) and the job in hand account for, once the rate has settled. Of a body that rests or sits at the dominoes a client says neither "sal" nor "tóxico", since only the host knows how fast time goes then. Whoever plays gives music only while alive. A meter that moves at its own pace says nothing. A sudden change, which its floating number told already, says nothing either. Where nothing moves and something should, the word says what to do and keeps its cream: "toma" or "come" beside a hurt body that lacks water or food to mend, "sécate" beside one that lacks neither and stands in the island's water, where nothing mends, "come o duerme" beside a tired one whose stop has given all it gives ("come" alone while neither the hour, nor a hurricane blowing, nor a raft waiting for the dark lets anybody lie down), "barriga vacía" beside one that an empty stomach holds at half its energy. The words are read on the peer that draws them, from the ground, the sky, the work in hand and the company that peer already knows, five times a second; nothing is sent for them. A word comes in its arrow's colour, goes quiet after 5 s and stays while the arrow does; one whose reason has just ended stays with its arrow for 3 s at most, and none does over somebody who is down. The row's window does not change its size for it, a word on the two top rows is short enough to end where the tide's mark begins, and the rest of the HUD keeps clear of it. One offline player reads their own; whoever watches a teammate reads the teammate's.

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
- **THEN** the row said "cogiendo aire" while it rose; from then on it says "come o duerme" at night, at siesta time, while the hurricane blows or with a raft waiting for the dark (but not with a hurricane warned, when nobody may lie down), and "come" at any other hour

#### Scenario: Solo, a glass of the sea
- **GIVEN** one offline player in the shade who drank sea water a while ago, and works at a bench
- **WHEN** Sed falls at 0.37 a second (0.12 for being alone in the shade, 0.25 of salt)
- **THEN** its row says "sal", not "obra", and in the water "sal" too, not "a nado"; whoever has only just left the sun or the water never reads it, nor "tóxico" for bad food, which takes Salud and no Sed

#### Scenario: Solo, a song by the fire
- **GIVEN** one offline Músico with Ánimo 40 beside a lit fire
- **WHEN** they play
- **THEN** the Ánimo row says "música" while the song lasts, and "candela" before and after

#### Scenario: Solo, thirsty in the hurricane
- **GIVEN** one offline player with no Sed left, out in the hurricane
- **WHEN** they look at the Salud row
- **THEN** it says "sed", which takes four times what the wind does; with water drunk it says "ciclón"

#### Scenario: Two friends, one of them down
- **GIVEN** two players by day, more than five tiles apart, one of them down
- **WHEN** the other looks at their own Ánimo row
- **THEN** it shows one arrow down and "cayó alguien"; standing among mosquitoes, which take more, it says "bichos"; within five tiles the fallen friend's own company gives half of it back, a fall too slow for an arrow, and the row says nothing

#### Scenario: Solo, a meal tells itself
- **GIVEN** one offline player who eats
- **WHEN** Hambre jumps
- **THEN** its number floats and no word stands beside the row for it

### Requirement: Trend marks on the meters
Each meter row SHALL show, in the value column's hundreds place (the 8 px left of a value under 100), a mark for the meter's recent rate: nothing while it is steady or moves slower than its resting drain, one small down arrow while it falls at about its resting drain or faster, two while it falls fast, and one up arrow while it rises. The rate is the mean over the last 3 seconds of the values the HUD already holds, worked out on the peer that draws it, so nothing is sent for it; under half a second of history shows nothing, and a rebind, a spectate switch and a death start over. The thresholds come from the survival tuning: Sed one arrow at its resting drain and two from halfway to its sun or swim drain (the resting drain of a party's player, or that of whoever is alone in the run, a fifth faster); Hambre one at rest and two from halfway to working; Salud one at a bleed's drain and two from half the drain of dying of thirst; Ánimo one at the drain of a friend down or of a night alone, whichever is less, and two at twice a night alone's, and up from what a friend's company gives; Energía one at a slow drain and two at the raft's work or a hard swim; Calor one up arrow while it rises at a third of its rise in the sun or more (which one fire at midday gives in the shade) and one down arrow while it cools, never two. A fall is cream, a fast fall the warning orange, a rise the health green; Calor's colours are the other way round (a rise orange, a fall green). A value that reads 100 fills its column and shows no mark. The marks never move, blink or fade, with "Reducir destellos" on or off. An arrow on show SHALL stay until the rate falls under 0.9 of what it takes to show it, so a drain that sits on a threshold (the raft's work, a body that mends) shows one mark and not a blinking one. With exactly 1 player, offline, the marks read the local simulation.

#### Scenario: Resting thirst
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 70 and falls at the resting drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** one cream down arrow shows left of the value

#### Scenario: Thirst in the sun
- **GIVEN** the same player, whose thirst then falls at the sun's drain for 4 seconds
- **WHEN** the HUD draws the Sed row
- **THEN** two orange down arrows show

#### Scenario: Solo, out of the sun again
- **GIVEN** one offline Mecánico, whose background takes 0.01 of Sed a second more, in the sun long enough for two arrows
- **WHEN** they rest in the shade for 8 seconds
- **THEN** one arrow shows and no word, by day, at night and asleep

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

### Requirement: Spoken meter lines
When a living player's thirst, hunger, energy, Ánimo or Salud falls below 50 or below 25, or their Calor rises above 50 or above 75, their character SHALL say one short handwritten line in the speech bubble over their head. When their thirst or hunger reaches 0 they SHALL say a line that names it as what is killing them (at least two lines each), and while either is at 0 that line is said in place of any Salud line. Ashore the heat lines name a roof or the water, and never a palm as shade; on a crossing they follow "Heat at sea". There, where there is no roof, no fire, no bed and nothing in the bag can be used, a set that has a twin for it (its state and `_at_sea`: energy, Salud, Ánimo, a sting, bleeding, poison, and the heat sets of "Heat at sea") SHALL be said in its place; its lines name no cure to take, no meal, no bed and no fire, hold in the water as aboard, and there are at least three to a set. A swimmer's own set (`_in_water`) goes before it, in its own twin for a crossing where it has one (bleeding). The lines are content (`game/resources/dialogue/meter_voices.tres`): at least eight per meter and step, and for a sunstroke and a sun burn, and at least three for each other wound, cure and swim, in Spanish with the spoken contractions and in English, some of them hints about what to do. Each set of lines SHALL start a run where a run's worth of them in a row (four) is what the host's player has not read, in the order they are written, or read the longest ago when all were, by the host's profile; every joiner gets those places, and how many times each player has spoken from each set, with the state of the run. The nth time a player speaks from a set, the variant is (the set's start + the slot's distance + n) modulo the number of variants, a wound's set too, so the same line is never said twice running. The slot's distance is 0, a half, a quarter and three quarters of the number of variants, rounded down, for the look slots 0 to 3, so in a set of four variants or more friends who speak of the same thing at the same time, as many times each, do not say the same words; in a set of eight or more neither do they when one of them has spoken of it once more, which in a set of four to seven holds between the look slots 0 and 1 and between 2 and 3. In a set of fewer than four variants the distance is the look slot, and lines may meet. In a run with no such places the start is the run seed. Every peer works this out from the meters the host replicates and shows the line over the speaker, so teammates see it; nothing is sent for a line and it never changes the simulation. Each peer keeps the lines its screen showed, its own player's and the others', in its profile when the run ends, is given up or is replaced by a new one. A solo player, offline, sees their own lines the same way, by their own profile.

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

### Requirement: Rest button and hint
The input map SHALL have a `rest` action (R on the keyboard, the right stick's button on a gamepad), listed on the Controles card as "Descansar, dormir" with its current bindings. While this peer's own player is on their feet and a rest would be accepted where they stand (by the rules a peer can read: the hour, the ground, the shade, a lit fire or a roof), the screen shows the standing hint "[R] Echar una siesta", "[R] Esperar la noche" or "[R] Acostarte a dormir" (the siesta and the sleep followed by what they give and take now, "(Energía +60)", when there is any: survival-meters "What a night's sleep pays is said"; the wait, for whoever would have more energy by nightfall, by "(y coges fuerza)") with the button's label for the device in use; within `wait_hint_tiles` (6) of what they leave on (the raft, or another way off that is ready: "The goal follows another way off") while it waits for the dark, a player in the sun reads "Pa' esperar la noche, [R] bajo techo" (a palm's shadow is no shade by the rules); at siesta time one with less than 25 energy who stands in the sun reads "Pa' una siesta, [R] bajo techo"; a player awake at night with nowhere to sleep reads "Fogatica y [R] al lado: descansas y la noche vuela" once a night, for `night_tip_s` (10) after `night_tip_after_s` (8) of it, while at least `night_tip_left_s` (90) of night is left, there is nothing ready to leave on (no raft built and no other way off ready), no threat is known and no friend is out on a crossing; with more than one living player on the island it reads "Fogatica y [R] to's: la noche vuela" ("Small fire, everyone [R]: the night flies by"), since the night flies only when all of them lie down; otherwise no hint. A line too wide for the room beside the meters window goes under it. A solo player sees the same hint.

#### Scenario: The hint follows the place
- **GIVEN** one offline player at 12:40 with energy 40
- **WHEN** they stand in shade, then in the sun, then at night by a lit fire, then the fire goes out
- **THEN** the hint reads "[R] Echar una siesta (Energía +28)", nothing, "[R] Acostarte a dormir (Energía +60)", nothing

#### Scenario: Solo, told how the night goes by
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass, then 10 more
- **THEN** the strip reads "Fogatica y [R] al lado: descansas y la noche vuela", then nothing for the rest of that night

#### Scenario: Two friends, told how the night goes by
- **GIVEN** a host and a client on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass
- **THEN** both read "Fogatica y [R] to's: la noche vuela"; with the friend out at sea instead, the one ashore reads nothing

#### Scenario: Solo, the skiff is ready and no raft is built
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near, no raft and the skiff mended
- **WHEN** 9 s pass
- **THEN** no night tip shows

#### Scenario: Solo, worn out at noon
- **GIVEN** one offline player with 20 energy in the sun at siesta time
- **WHEN** they stand there
- **THEN** the hint reads "Pa' una siesta, [R] bajo techo"; with 40 energy there is none
