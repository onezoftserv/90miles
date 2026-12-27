# core-services Specification

## Purpose
Defines the fixed set of global services (game state, networking, weather, dialogue, audio) that every scene and headless script can rely on from startup, and makes changes to that set a deliberate spec decision.

## Requirements

### Requirement: Core services are available from startup
The game SHALL provide exactly five global services, available to every scene and to headless scripts from the first frame: game state, networking, weather, dialogue and audio.

#### Scenario: Services present in a normal run
- **WHEN** the game starts its main scene
- **THEN** all five services are reachable before the main scene's first frame

#### Scenario: Services present in a headless script
- **WHEN** a headless script runs against the project
- **THEN** all five services are reachable from it

### Requirement: The service set changes only through a spec change
The set of global services SHALL match this specification. A project configuration that adds, removes or renames a global service without a matching change to this specification SHALL fail verification.

#### Scenario: Unlisted service added
- **GIVEN** the project configuration registers a sixth global service
- **WHEN** the verification checks run
- **THEN** they fail and name the unlisted service

#### Scenario: Listed service missing
- **GIVEN** the project configuration no longer registers the audio service
- **WHEN** the verification checks run
- **THEN** they fail and name the missing service

### Requirement: Services hold no content data
Global services SHALL NOT embed content values (creature stats, item effects, recipe costs, dialogue lines); they SHALL read them from content data.

#### Scenario: Tuning a value
- **WHEN** a designer changes a coconut's thirst restore
- **THEN** only the coconut content file changes and no service script is edited

### Requirement: Placed one-shots
`AudioManager.play_sfx_at(id, db_offset, pan, pitch)` SHALL play a one-shot under the rules of `play_sfx` (the bank's level plus the offset, its repeat guard, the key of a tune written in C, silence and one warning for an unknown id) at `pitch` times the pitch `play_sfx` gives it and heard from one side: `pan` from -1 (left) through 0 (centre) to 1 (right). A sound off centre plays on a side bus that sends to the effects bus, so the volume setting still governs it; a centred one stays on the effects bus. The service reports each placed play (`sfx_placed`) with what was asked for, so checks need no audio device: its pitch is the one asked for, and not where the key took it.

#### Scenario: A sound from the left
- **GIVEN** the standard sound bank
- **WHEN** `play_sfx_at(&"oar_stroke", -6.0, -0.5, 1.0)` is called
- **THEN** it is reported once with those values, its voice is on the side bus at the bank level minus 6 dB, and the side bus's panner is at -0.5

#### Scenario: Unknown or guarded
- **GIVEN** the same bank
- **WHEN** an id the bank does not list is placed, or the same id twice inside its repeat interval
- **THEN** the first reports nothing and the second reports once

#### Scenario: Solo, a tune in C over the danger music
- **GIVEN** one offline player with `music_danger` playing, whose step is 3
- **WHEN** `play_sfx_at(&"prize", 0.0, 0.0, 1.5)` is called
- **THEN** it is reported with 1.5, and its voice plays three semitones over that

### Requirement: A loop can be heard from one side
The audio service SHALL let a caller set the side (-1 left, 0 centre, 1 right) a loop of the sound bank is heard from, before or while it plays. A loop given a side SHALL play through a bus of its own that carries one panner and sends to the loop's bank bus, so the volume setting and the mix still apply and no other sound's side moves it. Each change SHALL be reported. An id that is not a loop of the bank SHALL do nothing and warn once. Stopping every loop SHALL forget the sides.

#### Scenario: A side while playing
- **GIVEN** a loop playing in the centre
- **WHEN** it is asked to the right
- **THEN** its player is on the loop's own side bus, whose panner is to the right, and the change is reported

#### Scenario: A side before it plays
- **GIVEN** a loop that is not playing and was asked to the left
- **WHEN** it is then asked for a level
- **THEN** it starts on its own side bus

#### Scenario: Not a loop
- **GIVEN** a one-shot's id
- **WHEN** it is asked to one side
- **THEN** nothing changes and the id warns once

### Requirement: Kept files outlive a crash
The profile and the settings SHALL be saved so that a save cut short at any moment leaves either the file before it or the new one readable. A file that is there and can't be read SHALL give way to the newest copy that can. A file that can't be read, or that a newer build wrote, SHALL be set aside whole before a save takes its place. A missing file is a fresh start.

#### Scenario: One player's game dies while saving
- **GIVEN** one offline player with points banked
- **WHEN** the game dies while the profile is being written, and is started again
- **THEN** the points are there, from that save or the one before it

#### Scenario: An older build opens a newer profile
- **GIVEN** a profile written by a newer build
- **WHEN** an older build saves its own
- **THEN** the newer profile is kept whole beside it

### Requirement: A kept file is whole or known as broken
A saved file SHALL be marked at its start and its end, and one that lost its end is not read; a file from before the marks reads as it is. A save SHALL be read back before it takes the file's place, and one that can't be written leaves the file as it was. The file the launch found SHALL be kept apart from the later saves' backup. What this build does not know in a file SHALL be saved back.

#### Scenario: A solo player's profile is cut short
- **GIVEN** one offline player whose profile was saved with 3 points and then with 5
- **WHEN** the file is cut at any byte before its closing mark, or its end reads as zeros
- **THEN** the game opens with the 3 points and everything else of that save

#### Scenario: The disk is full
- **GIVEN** one offline player with 3 points saved and no room on the disk
- **WHEN** a run ends and its profile can't be written
- **THEN** the summary says it was not saved, and the next launch has the 3 points

#### Scenario: A power cut loses the last seconds
- **GIVEN** a profile from an earlier session, saved twice in this one
- **WHEN** the file and its backup are both unreadable at the next launch
- **THEN** the earlier session's profile is read

#### Scenario: A newer build's section
- **GIVEN** a profile of this version with a section a newer build added
- **WHEN** this build saves it
- **THEN** the section is still there

### Requirement: Two copies of the game share the kept files
Copies of the game open on one computer SHALL not undo each other's saves of the profile and the settings. A save SHALL keep what another copy saved since, with this copy's own changes added: ids joined (the lines read, in the order they were last read), counts summed, an option to the copy that changed it. A run that two copies played together SHALL count once. A purchase SHALL be checked against the file as it is. A copy that died while saving SHALL not stop another for more than 300 ms.

#### Scenario: Two solo runs at once
- **GIVEN** one player with 4 runs and 5 points, and a solo run going in each of two windows
- **WHEN** one ends on island 2 and the other on island 3
- **THEN** the profile has 6 runs and 10 points, both runs in the log and every creature either saw

#### Scenario: Host and client on one computer
- **GIVEN** the same profile and one co-op run played by two windows
- **WHEN** it ends on island 3 and both save at the same moment
- **THEN** the profile has 5 runs and 8 points, and the log has the run once

#### Scenario: Options changed in two windows
- **GIVEN** two windows open
- **WHEN** one lowers the volume and the other then changes the player's name
- **THEN** the next launch has both

#### Scenario: A line read again in one window
- **GIVEN** a profile that has read lines A and B, open in two windows
- **WHEN** one window reads C and saves, and the other reads A again and saves
- **THEN** the profile has them in the order B, C, A

### Requirement: The solo run kept in a file
The game SHALL keep the solo run being played in one file beside the profile, at least every 3 seconds of play and at once when more than 5 health is lost, a last stand begins, the player is caught or an island is reached. A run that is abandoned SHALL take its file with it at once; one that counts all the same (endings-progression "A run that goes on without its player") goes by the rule of a run that ends. A run that ends SHALL be in the profile before its file goes: the file goes when the summary is left, and stays if the profile can't be saved, until a new run begins here. A profile that could not be saved SHALL be saved once more when the summary is left, for every player, whether or not the run has a file. Nothing is written to it after the end. A kept run whose end the profile's log already has SHALL be neither offered nor gone on with, and its file goes. A co-op run has its own file, by the same rules (coop-networking "The party's run kept by its host"). A run that another copy of the game is playing SHALL be neither offered nor written over.

#### Scenario: The program dies
- **GIVEN** a solo run, offline, with exactly 1 player, on its third island
- **WHEN** the program is killed and opened again
- **THEN** the title offers the run, on its third island

#### Scenario: A death
- **GIVEN** a solo run with exactly 1 player
- **WHEN** the player dies
- **THEN** no run is offered on the title

#### Scenario: The power goes at the summary
- **GIVEN** a solo player, offline, who has just died, with the summary up
- **WHEN** the computer loses power before the profile is on the disk
- **THEN** the title offers the run as it was last kept
- **WHEN** it loses power after the profile is on the disk
- **THEN** no run is offered, and the run is counted once

#### Scenario: No room on the disk
- **GIVEN** a solo player, offline, who dies with a disk so full that the profile can't be saved
- **WHEN** they leave the summary
- **THEN** the title offers the run as it was last kept
- **WHEN** they make room first and then leave it
- **THEN** the run is in the profile, once, also if the disk was full before the run began and it was never kept

### Requirement: Going on undoes nothing
A run gone on with SHALL begin its island again from the shore. Of what the player brought to the island, only what they still have SHALL come back; health, thirst, hunger and Ánimo SHALL be the lower of the arrival's and the last ones, but for what "The lost work is given back" gives. Energy SHALL be, with the same exception, the lower of the last one and the arrival's plus what lying down has given since: a rest is paid in hours, thirst and hunger, and the hours stay spent, and the thirst and hunger too but for that same exception, while what a meal gave goes as the meal comes back. Wounds, deaths of companions, a capture, the day and the hour SHALL stay as they were. A companion that asked to stay and was talked round SHALL stay talked round, for the Ánimo that it cost stays spent; one that nobody insisted with asks again. Nothing else gained on the island SHALL be kept. A heavy find that came beside the raft is something the player brought: while it is not used up it SHALL lie beside the raft site again, and one of the island's own SHALL not stand in for one that was.

#### Scenario: A bad stay
- **GIVEN** a solo player who landed with 80 health, 2 coconuts and 3 ropes
- **WHEN** they eat a coconut, fall to 30 health, find a rope, close the game and go on
- **THEN** they stand on the same island's shore with 30 health, 1 coconut and 3 ropes, no earlier than when they closed it

#### Scenario: Solo, closed after a night's sleep
- **GIVEN** a solo player who landed with 20 energy and slept it back to 85
- **WHEN** they close the game and go on
- **THEN** they stand on the shore the same morning with 85 energy

#### Scenario: Solo, closed after a meal
- **GIVEN** a solo player who landed with 20 energy and ate on the island up to 50
- **WHEN** they close the game and go on
- **THEN** they stand on the shore with 20 energy, and the food is on the island again

#### Scenario: Put down, not lost
- **GIVEN** a solo player who brought 3 ropes and laid them on the ground
- **WHEN** they close the game and go on
- **THEN** the 3 ropes are in the bag

#### Scenario: Caught
- **GIVEN** a solo player whom a patrol has just caught
- **WHEN** they close the game and go on
- **THEN** the capture goes on

#### Scenario: A heavy find that sailed
- **GIVEN** a solo player whose outboard motor rode with the raft to this island
- **WHEN** they close the game and go on
- **THEN** the motor lies beside the raft site, once

#### Scenario: A heavy find used up
- **GIVEN** a solo player who used up the motor they brought
- **WHEN** they close the game and go on
- **THEN** no motor comes back

#### Scenario: Solo, a yes paid for
- **GIVEN** a solo player on the last island who has insisted with Tomás and lost 20 Ánimo for it
- **WHEN** they close the game and go on
- **THEN** the Ánimo stays lost, he does not ask to stay again, and the raft's launch prompt names nobody

### Requirement: What was read stays read
A run left for later SHALL keep the lines its player has read or said until then, those of the stay on the island it begins again included, so what is said after going on is what they have not read. This changes words only: what was gained on the island is still not kept ("Going on undoes nothing"). A run kept by an older version goes on with the lines it had on arrival. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, thirsty before and after
- **GIVEN** a solo player, offline, who said the first two `thirst_50` lines on an island
- **WHEN** they leave the run for later, go on with it, and get thirsty again
- **THEN** they say the third

### Requirement: Going on puts things back where they were
Going on with a run SHALL count as still the player's: what a landing laid round a raft that came apart, the heavy finds and cajón load of a raft lost since the landing, raw food on a drying rack or a fire's sticks, and a set pot with what is in it. A stack that finds no room in the bag SHALL be laid at the player's feet and stay theirs. A run kept before SHALL still load. The same holds with exactly 1 player, offline.

#### Scenario: The cajón round a broken raft
- **GIVEN** a solo player whose raft came apart on landing, its cajón's machete lying by the site
- **WHEN** they close the game before picking it up and go on
- **THEN** there is one machete, lying or in the bag

#### Scenario: No room
- **GIVEN** a solo player with more stacks still theirs than the bag has slots
- **WHEN** they go on with the run
- **THEN** the rest lie at their feet, and are still theirs the next time

#### Scenario: Fish on the line
- **GIVEN** a solo player who brought 2 raw fish and hung them on a rack
- **WHEN** they close the game and go on
- **THEN** the 2 fish are in the bag

#### Scenario: A raft since lost
- **GIVEN** a solo player whose raft brought a motor and its cajón's machete, and was smashed by the hurricane after the landing
- **WHEN** they close the game and go on, once or twice
- **THEN** there is one motor by the raft site and one machete, lying or in the bag

### Requirement: Going on gives back nothing gone
Of the stew that crossed on the raft's stove, only what is still about SHALL come back, and a carrier that brought the party and has left the shore SHALL not be there again. The same holds with exactly 1 player, offline.

#### Scenario: A stew eaten
- **GIVEN** a solo player who cooked and ate the 2 fish that crossed in the stove's pot
- **WHEN** they close the game and go on
- **THEN** the pot is on the stove and empty

#### Scenario: The car that left
- **GIVEN** a solo player who left in the almendrón that brought them
- **WHEN** they close the game at sea and go on
- **THEN** no car floats off that shore

### Requirement: Going on keeps what came with a raft
Going on with a run SHALL count as still the player's the cloth or the empty cooler left by a bundle of a raft's cajón that has been opened, as long as one is still about. What a raft smashed by the hurricane left, and nobody has picked up, SHALL lie by the raft site again and SHALL NOT count as the player's. A run kept before SHALL still load. The same holds with exactly 1 player, offline.

#### Scenario: A jaba of a broken raft
- **GIVEN** a solo player whose raft came apart on landing, or was smashed by the hurricane later, with a jaba and a cooler in its cajón
- **WHEN** they close the game and go on, once or twice
- **THEN** what was tied up in them, the cloth and the empty cooler are there, each once

#### Scenario: What the storm left
- **GIVEN** a solo player whose raft the hurricane smashed, its driftwood and rope lying by the site
- **WHEN** they close the game and go on
- **THEN** as much driftwood and rope lie there again

#### Scenario: A rope already used
- **GIVEN** a solo player who landed with 1 rope, used it, and lost the raft to the hurricane, which left 1 rope
- **WHEN** they close the game without picking it up and go on
- **THEN** there is no rope in the bag and the storm's rope lies by the site

### Requirement: Going on keeps what a bundle of the bag left
Going on with a run SHALL count as still the player's the cloth or the empty cooler left by a bundle brought in the bag and opened by hand, as long as one is still about, and SHALL NOT give any of them twice. In a party it SHALL go to the player whose bag held the bundle. The same holds with exactly 1 player, offline.

#### Scenario: A jaba and a cooler opened by hand
- **GIVEN** a solo player who landed with a full jaba and a cooler in the bag and opened both
- **WHEN** they close the game and go on, once or twice
- **THEN** what was tied up in them, the cloth and the empty cooler are there, each once

#### Scenario: A cloth already used
- **GIVEN** a solo player who opened the jaba and used up its cloth
- **WHEN** they close the game and go on
- **THEN** there is no cloth from it

#### Scenario: A cloth set down
- **GIVEN** a solo player who opened the jaba and set its cloth on the ground
- **WHEN** they close the game and go on
- **THEN** they have that cloth once

#### Scenario: One in the bag and one in the cajón
- **GIVEN** a solo player or a host alone with a jaba opened out of the bag and another out of the cajón
- **WHEN** they close the game and go on
- **THEN** there are two cloths

#### Scenario: A guest who came back
- **GIVEN** a guest aboard again with a jaba opened and a host with a jaba still sealed
- **WHEN** the host goes on with the party
- **THEN** the guest gets the one cloth and the host gets none

### Requirement: No kept run is lost unasked
A new run, solo or hosted, SHALL ask "¿Empezar otro viaje?" before it takes the place of a kept one: also while it is not clear yet whether another window plays that one, as in the seconds after a crash, and when the run turns up while the oficio is being picked. A yes SHALL count only for that run as it was last saved. A new run that asked nothing ("Otra vez", a rematch) SHALL never be written over a run that another window or an earlier launch kept; it takes the place of the one that has just ended here, also if that one's end could not be saved.

#### Scenario: Right after a crash, solo
- **GIVEN** a solo player, offline, whose game died 3 s ago in the middle of a run
- **WHEN** they open it again and pick "Jugar a solas"
- **THEN** the game asks "¿Empezar otro viaje?", and after "Cancelar" the title offers the run within seconds

#### Scenario: Another window left it
- **GIVEN** two windows on the title, and a run played in one of them and left for later
- **WHEN** the player picks "Jugar a solas" in the other
- **THEN** the game asks "¿Empezar otro viaje?"

#### Scenario: Played on after the yes
- **GIVEN** a player who answered "Empezar" and is picking an oficio
- **WHEN** the run asked about is played on in another window and left for later
- **THEN** the game asks again before the new run begins

#### Scenario: Again from the summary
- **GIVEN** a solo summary on the screen, and a run that another window began and left for later meanwhile
- **WHEN** the player picks "Otra vez"
- **THEN** a new run begins, and the other window's run stays in the file

#### Scenario: Hosting right after a crash
- **GIVEN** a host whose game died 3 s ago in the middle of a co-op run
- **WHEN** they open it again and pick "Hospedar partida"
- **THEN** the game asks "¿Empezar otro viaje?"

### Requirement: A new run waits for its file
A new run whose file another run still has SHALL be kept from the moment the file is free, as if it had been from its start, and "Guardar y salir" SHALL not be offered before that. The title SHALL take back its offer of a run that is over or is being played in another window.

#### Scenario: Yes at once
- **GIVEN** a solo player, offline, whose game died 3 s ago in the middle of a run
- **WHEN** they pick "Jugar a solas", answer "Empezar" and play for 15 s
- **THEN** the new run is in the file

#### Scenario: Another window plays it
- **GIVEN** a solo run being played in another window
- **WHEN** the player picks "Jugar a solas" here and an oficio
- **THEN** the run begins here, and the other window's run stays in the file
- **WHEN** that run ends and its summary is left
- **THEN** the run played here is in the file, on the island it is on

#### Scenario: The run on offer is gone
- **GIVEN** a title that offers a run, and the same run gone on with and ended in another window
- **WHEN** the player picks "Jugar a solas"
- **THEN** nothing is asked, and the offer is no longer there

### Requirement: The lost work is given back
Whoever goes on with a run SHALL have at least the tuning's share (`work_back_share`, 0.85) of the thirst, hunger and energy with which the island last began for them, as they landed or as they last went on, and each companion of its thirst and hunger, because what they built is lost. Health, Ánimo, wounds and hours SHALL give nothing back, and whoever lay dying SHALL get nothing. The same alone, offline, and for each player of a party.

#### Scenario: Solo, left with the raft half built
- **GIVEN** a solo player, offline, who landed with 100 thirst, hunger and energy and worked down to 36, 60 and 11
- **WHEN** they save, leave and go on
- **THEN** they stand on the shore with 85 of each, the raft unbuilt and the clock where it was

#### Scenario: Solo, left again and again
- **GIVEN** the same player, who has gone on once with 85 thirst
- **WHEN** they leave the same island once more, dry
- **THEN** they go on with 72, less each time

#### Scenario: Solo, closed in a last stand
- **GIVEN** a solo player in a last stand with no thirst left
- **WHEN** they close the game and go on
- **THEN** they are in the same last stand, as dry as they were
