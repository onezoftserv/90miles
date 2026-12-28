# build-verification Specification

## Purpose
Guarantees that the game project can be opened, run and tested without a display, and that every push and pull request is checked automatically on the same engine version developers use.

## Requirements

### Requirement: Headless smoke run
The project SHALL open, run its main scene, verify the core services and the content data, and quit with exit code 0 and no script errors, without a display.

#### Scenario: Clean project
- **GIVEN** a fresh checkout whose project has been imported once
- **WHEN** the smoke run starts headless
- **THEN** it exits with code 0 within 60 seconds

#### Scenario: Broken script
- **GIVEN** a script with a parse error in the project
- **WHEN** the smoke run starts headless
- **THEN** it exits with a non-zero code and the error names the script

#### Scenario: Invalid content
- **GIVEN** a content file that fails the content check
- **WHEN** the smoke run starts headless
- **THEN** it exits with a non-zero code and names the file

### Requirement: Headless unit tests
Unit tests SHALL run headless from the command line and exit non-zero when any test fails or errors.

#### Scenario: All tests pass
- **WHEN** the unit test run finishes with every test passing
- **THEN** it exits with code 0 and reports the number of tests run

#### Scenario: A test fails
- **GIVEN** one failing assertion
- **WHEN** the unit test run finishes
- **THEN** it exits with a non-zero code and names the failing test

### Requirement: Continuous integration gate
Every push to `main` and every pull request SHALL run the import, the smoke run and the unit tests on Linux, and the check SHALL fail if any of them fails. A pull request whose every changed file is a document (under `docs/`, `openspec/` or `tasks/`, or a Markdown file at the top of the repository) SHALL run the import, the smoke run and the tool tests and MAY skip the unit tests and the co-op full run; a pull request that changes any other file, and every push to `main`, SHALL skip nothing. No job SHALL wait for another job to end, so that a run joins the queue for runners once.

#### Scenario: Passing change
- **WHEN** a pull request whose smoke run and tests pass is opened
- **THEN** the CI check reports success

#### Scenario: Failing change
- **WHEN** a commit that makes a unit test fail is pushed to `main`
- **THEN** the CI check reports failure and shows the failing test

#### Scenario: Documents only
- **WHEN** a pull request changes only `TASKS.md` and files under `openspec/`
- **THEN** the import, the smoke run and the tool tests run, the jobs of the unit tests and the co-op run end without running them, and the CI check reports the result of what ran

#### Scenario: One script among the documents
- **WHEN** a pull request changes ten files under `docs/` and one script under `game/`, or moves a script from `game/` to `docs/`
- **THEN** the unit tests and the co-op run run too

#### Scenario: Nobody could tell what changed
- **WHEN** the list of changed files cannot be read
- **THEN** the unit tests run, or the CI check reports failure

#### Scenario: A full queue
- **WHEN** a pull request is pushed while every runner is busy
- **THEN** all of its jobs are waiting from that moment, and each shows on the pull request

### Requirement: Pinned engine version
The project SHALL declare the engine version it targets, and CI SHALL run that exact engine release.

#### Scenario: Version match
- **WHEN** CI runs
- **THEN** the engine version it reports equals the version the project declares

### Requirement: No dependency on downloaded assets
The smoke run and the unit tests SHALL pass on a checkout that has none of the git-ignored downloaded asset folders (`game/assets/kenney/`, `game/assets/oga/`, `game/assets/itch/` and `game/assets/audio/ambience/`), and no tracked scene, resource, GDScript or shader under `game/` SHALL refer to a file inside those folders: art the game uses is copied into a tracked folder first. The pipeline tools under `tools/`, which read the packs as data, and the test guards under `game/tests/` that name these folders in order to forbid them, are outside this rule.

#### Scenario: Clean CI checkout
- **GIVEN** a checkout without `game/assets/kenney/`, `game/assets/oga/`, `game/assets/itch/` and `game/assets/audio/ambience/`
- **WHEN** the import, smoke run and unit tests run
- **THEN** all three pass

#### Scenario: A reference into a download folder
- **GIVEN** a tracked scene whose sprite points at a PNG under `game/assets/itch/`
- **WHEN** the unit tests run
- **THEN** the downloaded-asset check fails and names the scene and the path

### Requirement: No platform SDK needed
The import, the smoke run and GUT SHALL pass on a machine with no platform SDK, client or GDExtension installed. Every backend script compiles without its SDK: it reaches platform classes only through `Engine.get_singleton()` and `ClassDB`, never by name. Tests run on ENet over localhost or on the offline peer, and solo on the shipped backend runs offline.

#### Scenario: CI without Steam
- **GIVEN** a Linux CI machine with no Steam client and no GodotSteam
- **WHEN** import, smoke and GUT run
- **THEN** all three pass and the active backend is ENet

#### Scenario: Solo offline on the shipped backend
- **GIVEN** the shipped backend (ENet) and exactly 1 player
- **WHEN** the main scene boots to the title and the player picks "Jugar a solas"
- **THEN** the run is on the offline peer, no network port is opened and the backend receives no host, join or leave call

### Requirement: Co-op full run
CI SHALL play a whole four-player run with the host and three clients as separate headless processes connected over the network on one machine, from the lobby to the summary, and SHALL fail when any process logs an error, a check fails, or a client disagrees with the host about the game state at a checkpoint. The run includes a client that joins the run already under way, a client whose program is killed and started again, the raft's locker and stove, the fishing boat, the dolphins and the turtle where the island offers them, and the profiles each player brings. Its players build the raft with presses shorter than the raft's launch hold, it counts a player launched by a route as not ashore until the next island lands them, it fails on the island where building the raft launched anything, each island starts in calm weather, its riders lie flat through a cutter's pass, and a checkpoint whose views differ is taken once more before it fails.

#### Scenario: A whole run agrees
- **WHEN** the co-op full run plays seed 1 with four players through every island and crossing
- **THEN** every process reaches the summary, every checkpoint comparison agrees, every profile counted the landing, and every process exits 0

#### Scenario: A desync fails the run
- **WHEN** a client shows a creature, pick-up, meter, item, fitting, locker stack or sighting different from the host's at a checkpoint
- **THEN** the run prints the difference and exits non-zero

#### Scenario: A crash and a late join
- **WHEN** client 2's program is killed on island 4 and client 3 joins on island 2
- **THEN** client 2's player comes back with everything it carried, client 3's player brings its keepsakes and boost once, and the party plays on to the summary

#### Scenario: Building never launches the raft
- **WHEN** the party holds interact on the raft site until the raft stands, and the raft appears on the host before a client sees it
- **THEN** every press is shorter than the raft's launch hold, so a press that reaches the finished raft lets go before it launches; the island and the count of crossings started are the same after the build as before it, or the run fails there with that reason

#### Scenario: At sea is not ashore
- **WHEN** a player rides a crossing (or waits, launched, for the others)
- **THEN** the run does not count them ashore, so it starts no island's steps until the next island has landed every player

#### Scenario: A squall from the sea
- **WHEN** a crossing's squall beat starts a squall that is still up when the party lands
- **THEN** the run ends it as the island starts (its weather is pinned calm), so the dolphins, Vieja and the boat are asked for in calm weather

#### Scenario: The cutter's last pass
- **WHEN** a crossing the run plays at its rolled sea holds a cutter's pass (the final crossing always does)
- **THEN** every rider aboard lies flat (tied) from the launch until the pass is over, so the beam never spots the raft and the run reaches its landing; then they sit up

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** this check does not apply; the run bot's whole solo runs cover it

### Requirement: The co-op run waits for what players would wait for
The four-player co-op run SHALL take a sighting route only when its weather holds, waiting out a squall that fell on the island as players would, and SHALL count a difference between the host's and a client's view only when it is still there 2 s later.

#### Scenario: A squall at dawn on the dolphins' island
- **GIVEN** a squall falling on the island where the run follows the dolphins
- **WHEN** the run reaches the dolphins
- **THEN** it waits until the sky is clear, sets the dawn and every player follows the dolphins

### Requirement: The run bot reads the norte
The run bot's careful policy SHALL, by default (`norte_read`), once the sky's norte level is 1 or more, not set a solar still whose first cup (`still_sun_s` of sun) would come after the grey sky (`NorteTuning.seconds_to_clouds` for the spawner's stay, stage and party), and wait for a still's next cup only when it comes before the grey sky as well as before nightfall. `--norte-read=0` on `run_bot_table` turns this off. Other policies never read the norte. With exactly 1 player, offline, the same holds.

#### Scenario: A still the clouds would stop
- **GIVEN** a careful solo bot on island 3 after the norte's first level, 120 s before the grey sky, with a nailon and a jug
- **WHEN** it would set its still
- **THEN** it does not, and does not try again on that island

#### Scenario: The rusher does not read it
- **GIVEN** a rusher bot with `norte_read` on and the norte at level 1
- **WHEN** it weighs a still's cup
- **THEN** the seconds to the clouds read INF

### Requirement: The co-op run may outpace the clock
The co-op full run MAY play several game seconds in a real second (`--speed`), and SHALL then simulate the same physics steps of 1/60 of a game second, hold the clients to the host's rate limits in game time, count its own pauses in simulated game time, and end a wait as too long only when its limit has passed both in game time and in real time. Its programs SHALL draw no more than 60 frames a game second. The deadline of the whole run stays in real time.

#### Scenario: Double speed
- **WHEN** the co-op full run plays seed 1 with four players at `--speed=2`
- **THEN** each physics step still simulates 1/60 s, every check and comparison of the run is made, and the run ends in about half the time

#### Scenario: A machine that cannot keep up
- **WHEN** a program's machine is too slow for the speed asked
- **THEN** its game runs slower than asked, and no pause or time limit of the run ends before its game time has been simulated

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** this does not apply; the run bot's whole solo runs cover it

### Requirement: Frame-time probe
The project SHALL have a headless probe that plays the real shell solo on named islands and reports, for each, the wall time of a frame (mean, median, 99th percentile and worst) and the scripts that take the most of it, so a slow build is compared with another on the same machine. CI does not run it.

#### Scenario: One offline player on the biggest reef
- **GIVEN** the probe asked for the reef as island 6 with one offline player
- **WHEN** it runs headless
- **THEN** it prints that island's frame times and its dearest scripts with their time a frame, and exits with code 0

### Requirement: A landing reads its island once
An island whose preparation has finished SHALL be landed on with the reading made then, given to one island only and only for the layout it was read from; any other island SHALL be read once, when first asked for. Creature rules SHALL pick their cells from one reading of the grid, with the same cells in the same order as a scan of the whole grid, so a seed plays out the same.

#### Scenario: One offline player lands on a prepared island
- **GIVEN** one offline player and the next island prepared while they were on this one
- **WHEN** they land
- **THEN** the island is not read from its rows again, and its creatures and finds are those the seed gives

#### Scenario: The same island made twice
- **GIVEN** a prepared reading already handed to one island
- **WHEN** another island is made from the same layout
- **THEN** it gets a reading of its own, equal to the first

### Requirement: A copy to hand to a friend
The repository SHALL be able to make, with one command and with one workflow started by hand, a zip with a Windows program that runs without Godot, the way to play and host, and the third-party licences. The workflow SHALL NOT run on pull requests or pushes, and SHALL keep the zip only as a file of its own run.

#### Scenario: One command
- **GIVEN** a checkout with its whole history and Godot's export templates
- **WHEN** `tools/build/build.py` runs
- **THEN** one zip with one folder is written, and the checkout is as it was

#### Scenario: Only by hand
- **WHEN** a pull request is opened or main is pushed
- **THEN** no build is made

### Requirement: A build names its commit
A build's version SHALL be the project's number followed by the count of commits that led to it, with the commit's short hash when it is neither on main nor on `v1`, the branch where the released v1 is mended. Nobody writes it by hand, and the title shows it. A commit that is on only one of the two SHALL be refused while both say the same number, and a version SHALL lead back to its commit, on `v1` before main.

#### Scenario: The same commit twice
- **WHEN** two machines build the same commit
- **THEN** both copies show the same version

#### Scenario: Part of the history
- **GIVEN** a shallow checkout
- **WHEN** a build is asked for
- **THEN** it is refused and says how to get the rest

#### Scenario: A fix to v1
- **GIVEN** main at 1.5 and a branch `v1` with one commit more than the release 1.0.1650
- **WHEN** that commit is built
- **THEN** its version is 1.0.1651, with no hash

#### Scenario: Two lines with one number
- **GIVEN** a branch `v1` with a fix and a main that went on, both at 1.0
- **WHEN** the last commit of either is built
- **THEN** it is refused and says to raise main's number

#### Scenario: A player's report
- **GIVEN** a report that begins with 1.0.1650
- **WHEN** `build.py --which 1.0.1650` runs
- **THEN** it says the commit that copy was made of

### Requirement: The exported program is played
Every build made by the workflow SHALL be played on Windows from its zip: opening, a solo run started and walked with the keyboard, settings found again at the next launch, a solo run cut by killing the program and gone on with, a whole run by the bot, and a co-op run between two programs. Any engine or script error fails it, except the ones the release engine is known to log as a run is taken down.

#### Scenario: Alone
- **GIVEN** exactly 1 player and a program just unzipped
- **WHEN** they give their name and pick "Jugar a solas"
- **THEN** the run starts and the keys walk the player, with no port opened

#### Scenario: The next launch
- **WHEN** the program is closed and opened again
- **THEN** the name and the settings are the ones left

#### Scenario: Two programs
- **WHEN** one program hosts and another joins it
- **THEN** both play the islands and agree on what they see

#### Scenario: A run cut short
- **GIVEN** exactly 1 player in a run that is being saved
- **WHEN** the program is killed, five times over, and opened again each time
- **THEN** the title offers the run, and it goes on with the same seed and no more health than the file had

#### Scenario: Left for later and given up
- **WHEN** the run is left with "Guardar y salir", gone on with and then abandoned
- **THEN** the title offers it after the first and not after the second

### Requirement: An export plays as the source does
An exported copy SHALL hold the data files as the source has them, so a seed gives the same run in both.

#### Scenario: The blue hole
- **GIVEN** a run whose reef is the blue hole variant
- **WHEN** it is played in an exported copy
- **THEN** its places of interest are the ones the source gives it

### Requirement: The run bot fishes and roasts
The run bot's careful policy and its rusher SHALL, by default (`RunBot.fish` -1), fish and roast; `--fish=0` on `run_bot_table` turns both off for every policy and `--fish=1` turns them on for every policy. With exactly 1 player, offline, the same holds.

- **Fishing for a need:** with hunger under its eat threshold, nothing carried or known on the island that feeds it, a line or a spear in its bags (`LINE_FISH`, `SPEAR_FISH`) and room in them for a fish, the bot walks to the nearest cell it can fish from (for the line, dry ground with deep water within the food tuning's `line_reach_tiles`; for the spear, one of `spear_terrain`, and only with the energy a strike wants), clear of any creature that stings or pinches, holds the work for the hand's own time (`HandWork.hold_time_for`) and has the hand do it (`HandWork.work`). The need ends at the first fish.
- **Fishing for spares (careful only):** with a raft, no norte heard (`WorldSky.norte` 0), fewer spare food items than it carries for a crossing, a launch held by a squall felt coming, warned or falling, and standing within 4 tiles of its raft (`RunBot.SPARES_NEAR_RAFT_TILES`), the careful bot fishes from a cell as close to the raft until it has its spares or the squall's wait ends. It does not fish for spares while a lookout holds the launch (that wait ends in seconds), nor away from the raft.
- **Limits:** thirst with a drink in reach ends any fishing; a raid, a patrol's light or a hunting soldier end it as they end every task; an island gives 150 s of fishing at most and none after 60 s without a fish.
- **The tool (careful only):** the careful bot without one picks up a line or a spear lying where it knows, else makes a spear at the island's workbench with its blade and one driftwood beyond what the raft wants; never once the norte has been heard.
- **Roasting:** before eating raw food that roasts (`cooks_into`), the bot puts it on the sticks of a burning fire within 20 tiles (an empty pot on the fire comes off first), waits out the roast, takes it off and eats it roasted. The careful bot lights a fogatica just for it only for a need (hunger under its eat threshold or energy under its own), when the island has two driftwood beyond what the raft wants (carried or lying where it knows), tinder at hand and no patrol's light near; spares are roasted only on a fire already burning, and a top-up never eats raw food a fire could roast later. A player who roasts eats raw food after any other food.
- **Counted:** each run's report has `food` (spears made, fish on the line and with the spear, seconds fished, pieces roasted, fires lit to roast, pieces eaten raw and roasted), printed on a `RUNBOT food` line.

#### Scenario: A hungry bot with a line
- **GIVEN** a careful solo bot on the sandbar with a fishing line, hunger 30, nothing on the island to eat, and the hand's dice pinned to a bite
- **WHEN** it is driven
- **THEN** it walks to dry ground with deep water within the line's reach, brings up one fish, ends the task and eats the fish

#### Scenario: A raw fish and a burning fire
- **GIVEN** a careful solo bot, hungry, with one raw fish and a lit fire near
- **WHEN** it is driven
- **THEN** the fish goes on the sticks, comes off roasted after its cook time and is eaten roasted; nothing is eaten raw

#### Scenario: Fishing off
- **GIVEN** the same bot with `fish` 0
- **WHEN** it is driven
- **THEN** it eats the raw fish raw and the sticks stay bare

#### Scenario: Spares are fished only by the raft
- **GIVEN** a careful solo bot, fed but short of spare food, with a fishing line and a built raft 16 tiles away
- **WHEN** it looks for somewhere to fish for spares
- **THEN** it does not go fishing; standing on the raft, it counts as by the raft

### Requirement: One press between two programs
The project SHALL have a check, run by hand, that plays a host and a client as two programs with one press instead of a hold and gamepad events: each drags the other's downed player, each carries a heavy find, each fishes from the raft, and the client's line stops in the middle of a hold for a few seconds and for good. It can be played over a line that delays and loses messages. With 1 player the same holds are covered by the unit tests.

#### Scenario: On a bad line
- **GIVEN** a line with 80 ms, 30 ms of jitter and 2 % loss
- **WHEN** the check is played
- **THEN** every press holds as long as its work, on both peers, and what the dropped client dragged is free

### Requirement: A run by gamepad alone
The project SHALL have a check, run by hand, that plays a whole run with exactly 1 player, offline, from a first launch to the title again, with gamepad events and nothing else and with the comfort options turned on in their own window. It opens and closes the windows of a run, and it says each time a button did not do what the prompt or the window promised.

#### Scenario: From the first launch
- **GIVEN** an install with no settings
- **WHEN** the check is played
- **THEN** it writes a name, turns the options on, crosses the islands and comes back to the title, and its report lists what got in the way

### Requirement: A copy for an Android phone
The build tool SHALL make an Android program from a commit, with the same version as the Windows copy of that commit, a code that grows with each commit of main and is never higher in a copy made off main, and a signature made with a key given from outside. No key SHALL be in the repository. A copy made to be tried SHALL say on screen how fast it goes and the last error, if there was one.

#### Scenario: No key
- **WHEN** the copy is asked for and no key is given
- **THEN** it is refused and says what is missing

#### Scenario: From a branch to main
- **GIVEN** a phone with a copy made from a branch, whose commits reach main as one
- **WHEN** the next copy of main is opened on it
- **THEN** the phone takes it over the old one and the run is still there

### Requirement: The Android program is played
A pull request that touches what only a phone uses SHALL have the program built, installed on an emulated phone and played by fingers: the title, a name written with the phone's keyboard, a run, the back gesture, leaving the app and returning, and going on with the run after the phone ended it. A name not written, a stick that walks nobody, a run that is lost, and any script or engine error SHALL fail it. Other pull requests SHALL NOT wait for it.

#### Scenario: Another kind of change
- **WHEN** a pull request changes an island
- **THEN** no Android program is built

### Requirement: What the copy says of itself
The zip SHALL hold, beside the program, LEAME.txt (how to play) and LICENCIA.txt (what a player may do with the copy), and a LICENCIAS folder with the credits as a text in both languages, written from the data the credits screen shows, each font's licence and the engine's. It SHALL hold no working note of the repository.

#### Scenario: What the folder holds
- **WHEN** the zip is opened
- **THEN** beside the program there are LEAME.txt and LICENCIA.txt, and in LICENCIAS the credits, one file for each font and Godot's

#### Scenario: A licence and its address
- **WHEN** the credits text is read
- **THEN** each entry has its author, its licence with its address, its page and whether 90 Millas changed it

### Requirement: What a failed run leaves behind
The exported game SHALL write to its log, line by line and at once, the version, the language and the computer as it opens; each screen, island and crossing; how the run stands once a minute; and a last line as it closes. An error of the engine SHALL name the line of ours that caused it. The log SHALL hold no name and no address that the game wrote.

#### Scenario: Killed in the middle of a run
- **GIVEN** the program out of the zip, in a solo run
- **WHEN** it is killed
- **THEN** its log ends with a line that names the run's seed and its island, and the next launch's report holds it

#### Scenario: The copy says how to tell
- **WHEN** LEAME.txt is read
- **THEN** it names "Contar un fallo" and, for a game that does not open, the folder of the log

### Requirement: Hosting is played on the emulated phone
The check that plays the Android program SHALL also host a game there. A lobby that does not open, a phone that does not say its networks, an invitation that opens no menu for sending, and a lobby that is not there after it SHALL fail it.

#### Scenario: The menu for sending does not open
- **WHEN** the check presses "Mandar invitación" and the window on top is still the game
- **THEN** the check fails and says so

### Requirement: A release is opened as a stranger would
The Build workflow SHALL open the Windows zip on a clean Windows machine with Explorer, the keyboard and the mouse alone: marked as downloaded, extracted, opened for the first time on each usual size of screen, played alone, gone on with the day after, saved from the menu, hosted from, and thrown away. It SHALL keep a picture of each step to be looked at, and SHALL fail when a step that can be measured goes wrong.

#### Scenario: A person alone
- **GIVEN** the zip, extracted into a folder whose name has a space and accents, and exactly 1 player with no other computer
- **WHEN** they choose English, write a name with an accent, start a run and close it with the X
- **THEN** the name and the language are kept, the game opened no connection and no port, and the next launch offers to go on

#### Scenario: The run of the evening before
- **GIVEN** a run alone closed with the X
- **WHEN** the next launch's first button is pressed, and then Esc and "Guardar y salir"
- **THEN** the run that opens has the seed of the one that was closed, and leaving it goes back to the title, which offers it again

#### Scenario: Thrown away
- **WHEN** the game is closed and its folder deleted
- **THEN** nothing holds the folder, and what stays is only the game's folder of saves, which LEAME.txt names

#### Scenario: A menu that changed
- **GIVEN** a pull request that adds a button to the title, the run's menu or the lobby
- **WHEN** its tests run
- **THEN** they press the rehearsal's own keys in the game with 1 player and fail if those lead somewhere else, so the rehearsal is not found broken on the day of a release

#### Scenario: The copy says what Windows may do
- **WHEN** LEAME.txt is read
- **THEN** it names the warning and the buttons to press, Smart App Control, F11, and how to remove the game

### Requirement: The copy for Google Play
`tools/build/build.py --for android-store` SHALL write one signed App Bundle of the last commit, with the version and code an APK of that commit has, for phones of 64 and of 32 bits. It SHALL refuse a bundle that lacks a library, does not fit memory pages of 16 KB, asks for a permission that the export settings do not, is a debug copy or is signed by nobody. The owner's key SHALL be read only by a run started by hand, and no key SHALL be in the repository.

#### Scenario: A pull request changes the export settings
- **WHEN** the workflow makes the bundle with a key thrown away afterwards
- **THEN** the bundle passes the same reading as one for the store, and the owner's key was not read

#### Scenario: A library brings a permission
- **GIVEN** a library whose manifest asks to read the phone's state
- **WHEN** the bundle is made
- **THEN** the build stops and names that permission

### Requirement: A copy for old phones
`tools/build/build.py --for android-32` SHALL write the APK for a phone whose Android is of 32 bits, with the same package, version and key as the one of 64 bits, so that the two are one game to a player.

#### Scenario: A cheap phone
- **GIVEN** exactly 1 player with a phone that refuses the copy of 64 bits
- **WHEN** they install the one of 32 bits
- **THEN** it is the same version, and plays alone with no network

### Requirement: The player's guide travels with the copy
The zip SHALL carry the player's guide in Spanish (`GUIA.txt`) and in English (`GUIDE.txt`), as plain text made from `docs/release/guide.es.md` and `guide.en.md` when the copy is built. Both SHALL say the same things in the same order, tell no surprise of the run, and quote the menus with the words each language shows. One player offline SHALL find what they need without reading the part about friends.

#### Scenario: The zip opens on a computer with only Notepad
- **WHEN** a copy is built and its zip is opened
- **THEN** `GUIA.txt` and `GUIDE.txt` lie beside `LEAME.txt`, with Windows line ends, no Markdown marks and no line over 92 letters

#### Scenario: A button is renamed
- **WHEN** a menu's text that the guide quotes changes in either language
- **THEN** the build tools' tests fail and name the words that no menu says any more

### Requirement: Only a green pull request is called ready
The check a developer runs just before merging a pull request SHALL read the pull request's own checks and SHALL call it ready only when every job of the CI workflow is there and has passed, the unit tests and the co-op run really ran in theirs, and no other check of it has failed or is still running. A pull request of documents alone needs the job that runs for every change, and none of its other checks failed or running.

#### Scenario: Every job green
- **WHEN** the check is run on a pull request that works with main and whose jobs have all passed
- **THEN** it says that the pull request can be merged now

#### Scenario: One job missing
- **WHEN** one of the unit test jobs was cancelled, failed, is still waiting or never started
- **THEN** the check names it, does not call the pull request ready and ends with a failure

#### Scenario: Green, and nothing ran
- **WHEN** a pull request changes code and the newest unit test jobs of its commit are green because that run saw documents alone (it was run against the branch below it)
- **THEN** the check says that they are green without running their tests, does not call the pull request ready and ends with a failure

#### Scenario: GitHub does not answer
- **WHEN** the pull request's checks cannot be read
- **THEN** the check says so and ends with a failure

### Requirement: A fix is tried against the copies players have
When the Build is asked for a copy that names older versions, it SHALL make each of them again from its commit and fail unless the new copy, opened over the older one's saves, reads the same profile and goes on with its kept run, and the two copies play a whole co-op run together, each hosting once.

#### Scenario: The player's own computer
- **GIVEN** exactly 1 player, offline, with an older copy that landed a run, spent points in Recuerdos and was closed in the middle of another
- **WHEN** they open the new copy
- **THEN** everything the older one read in the profile is read the same, and the title offers the run and goes on with it

#### Scenario: A friend who did not update
- **GIVEN** a new copy that names the older version
- **WHEN** one of them hosts and the other joins
- **THEN** they play every island to the shore, whichever hosts

#### Scenario: A first copy
- **WHEN** the Build runs with its box empty
- **THEN** no older copy is made, and the new one names nobody

### Requirement: A cloud session sees the rehearsal's pictures
The Build workflow SHALL print the rehearsal's pictures, small, in the log of a job of their own, because a cloud session can read a log and cannot fetch what is kept with a run.

#### Scenario: The pictures are read
- **WHEN** `log_pictures.py read` is given that job's log
- **THEN** it writes one picture for each step of the rehearsal

#### Scenario: The pictures cannot be printed
- **WHEN** the job that prints them fails
- **THEN** the Build is as green as the copy is good

### Requirement: The run bot makes room for a raft part
When the raft lacks a part, or is too loose to set out and lacks what mends it, and every pick-up of that that the run bot knows of was left because its bag was full, the bot SHALL put something down, never its knife, a line or a jug, and fetch the nearest. The idle policy SHALL NOT. With exactly 1 player, offline, the same holds.

#### Scenario: Rope left with a full bag
- **GIVEN** a careful bot alone, offline, whose raft lacks rope, with a full bag
- **WHEN** the only rope on the island could not be taken for want of room
- **THEN** the bot puts something down and takes the rope

#### Scenario: A raft too loose to set out
- **GIVEN** a careful bot alone, offline, with a full bag, whose raft the game refuses to launch
- **WHEN** the only rope on the island could not be taken for want of room
- **THEN** the bot puts something down and takes the rope

### Requirement: Prey at bay never keeps the run bot ashore
Every policy of the run bot but the idle one SHALL step away from prey at bay only within the reach of its bite and 0.2 tiles more, for it comes after nobody. With its raft ready, no squall about and no boat that sees it, the bot SHALL put to sea all the same, though the animal can bite it. With exactly 1 player, offline, the same holds.

#### Scenario: An iguana two tiles from the raft
- **GIVEN** a careful bot alone, offline, beside its finished raft, with nothing at sea to wait for
- **WHEN** an iguana with no way out stands at bay 2.1 tiles from the raft
- **THEN** the raft puts to sea within a minute

#### Scenario: One in reach of the raft
- **GIVEN** the same bot, with the iguana 0.8 tiles from the raft
- **WHEN** the raft can go
- **THEN** it goes

#### Scenario: Nowhere to go yet
- **GIVEN** the same iguana and a bot that is waiting
- **WHEN** the bot is in reach of its bite
- **THEN** it steps back, and no farther than the bite and its margin

### Requirement: The run bot goes round what never leaves its place
Once a creature that keeps to its hole (a boa, a crocodile) has shown itself, the ways every policy of the run bot but the idle one walks SHALL go round it where there is another way. After 10 s of stepping back in one task from a creature that never leaves its place, the bot SHALL leave what it went for and not go for it again on that island, unless that is the raft, its site, or somebody who needs its help. An errand to a spot, and not to a thing, is not left for this. With exactly 1 player, offline, the same holds.

#### Scenario: A boa on the way
- **GIVEN** a careful bot alone, offline, eight tiles from a rope over open sand
- **WHEN** a boa rises half way there
- **THEN** the bot goes round it and has the rope within 20 s

#### Scenario: A boa beside the find
- **GIVEN** the same bot, with the rope on the boa's hole
- **WHEN** it has stepped back from it for 10 s
- **THEN** it leaves that rope and goes on with something else

### Requirement: The run bot stands a friend up with what it can open
The run bot SHALL use on a fallen friend only an item whose conditions it meets. When the only thing it carries that revives needs a tool that a standing teammate holds, it SHALL first take that tool by the game's hand-over. With exactly 1 player, offline, there is nobody to stand up and the bot's own work SHALL go on.

#### Scenario: A closed coconut and a teammate's knife
- **GIVEN** three bots, one on the ground, one with a coconut and one with a knife
- **WHEN** the one with the coconut goes to help
- **THEN** it takes the knife first and the friend stands up

#### Scenario: No blade in the party
- **GIVEN** two bots, one on the ground, the other with a coconut and a bag of water
- **WHEN** it helps
- **THEN** it uses the water and keeps the coconut

#### Scenario: One player
- **GIVEN** one bot alone, offline, with a coconut
- **WHEN** it chooses what to do
- **THEN** it helps nobody and goes on with its own work
