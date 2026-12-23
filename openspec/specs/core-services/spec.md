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
`AudioManager.play_sfx_at(id, db_offset, pan, pitch)` SHALL play a one-shot under the rules of `play_sfx` (the bank's level plus the offset, its repeat guard, silence and one warning for an unknown id) at `pitch` times its own pitch and heard from one side: `pan` from -1 (left) through 0 (centre) to 1 (right). A sound off centre plays on a side bus that sends to the effects bus, so the volume setting still governs it; a centred one stays on the effects bus. The service reports each placed play (`sfx_placed`) with what was asked for, so checks need no audio device.

#### Scenario: A sound from the left
- **GIVEN** the standard sound bank
- **WHEN** `play_sfx_at(&"oar_stroke", -6.0, -0.5, 1.0)` is called
- **THEN** it is reported once with those values, its voice is on the side bus at the bank level minus 6 dB, and the side bus's panner is at -0.5

#### Scenario: Unknown or guarded
- **GIVEN** the same bank
- **WHEN** an id the bank does not list is placed, or the same id twice inside its repeat interval
- **THEN** the first reports nothing and the second reports once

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
The game SHALL keep the solo run being played in one file beside the profile, at least every 3 seconds of play and at once when health is lost, a last stand begins, the player is caught or an island is reached. The file SHALL go when the run ends or is abandoned. A co-op run has its own file (coop-networking "The party's run kept by its host"). A run that another copy of the game is playing SHALL be neither offered nor written over.

#### Scenario: The program dies
- **GIVEN** a solo run, offline, with exactly 1 player, on its third island
- **WHEN** the program is killed and opened again
- **THEN** the title offers the run, on its third island

#### Scenario: A death
- **GIVEN** a solo run with exactly 1 player
- **WHEN** the player dies
- **THEN** no run is offered on the title

### Requirement: Going on undoes nothing
A run gone on with SHALL begin its island again from the shore. Of what the player brought to the island, only what they still have SHALL come back; health, thirst, hunger, energy and Ánimo SHALL be the lower of the arrival's and the last ones. Wounds, deaths of companions, a capture, the day and the hour SHALL stay as they were. What was gained on the island SHALL not be kept.

#### Scenario: A bad stay
- **GIVEN** a solo player who landed with 80 health, 2 coconuts and 3 ropes
- **WHEN** they eat a coconut, fall to 30 health, find a rope, close the game and go on
- **THEN** they stand on the same island's shore with 30 health, 1 coconut and 3 ropes, no earlier than when they closed it

#### Scenario: Put down, not lost
- **GIVEN** a solo player who brought 3 ropes and laid them on the ground
- **WHEN** they close the game and go on
- **THEN** the 3 ropes are in the bag

#### Scenario: Caught
- **GIVEN** a solo player whom a patrol has just caught
- **WHEN** they close the game and go on
- **THEN** the capture goes on

### Requirement: What was read stays read
A run left for later SHALL keep the lines its player has read or said until then, those of the stay on the island it begins again included, so what is said after going on is what they have not read. This changes words only: what was gained on the island is still not kept ("Going on undoes nothing"). A run kept by an older version goes on with the lines it had on arrival. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, thirsty before and after
- **GIVEN** a solo player, offline, who said the first two `thirst_50` lines on an island
- **WHEN** they leave the run for later, go on with it, and get thirsty again
- **THEN** they say the third
