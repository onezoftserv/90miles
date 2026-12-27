## ADDED Requirements

### Requirement: The copy for Steam
`tools/build/build.py --for steam` SHALL write one zip from a commit with the same version, the same game and the same network stamp as the Windows copy of that commit, marked as Steam's, with the add-on's library and Steam's own beside the program. It SHALL hold the program, those two files, our texts and the licences, GodotSteam's among them, and nothing else; the texts SHALL not speak of a zip nor of passing the copy on. The build SHALL stop, and name the fault, when a library is missing, is not the pinned one or is not the one for a release of 64 bits, when a file is there that is not on the list, in the zip or beside the program before it is packed, and when a name that the game calls is not in the add-on or takes another number of arguments. The checkout SHALL stay as it was.

#### Scenario: Both copies at once
- **WHEN** the tool is asked for `windows` and `steam` in one command
- **THEN** two zips are written with the same version, only the second with the libraries, and `git status` says nothing new

#### Scenario: The add-on did not travel
- **GIVEN** an add-on whose own file names no library for Windows of 64 bits
- **WHEN** the copy is built
- **THEN** the build fails and says that the library is missing, though the engine only warned

#### Scenario: A name that changed
- **GIVEN** a new version of the add-on where a call takes one more argument
- **WHEN** the copy is built with it
- **THEN** the build fails and names the call and both counts

### Requirement: The add-on is pinned and never committed
The repository SHALL say which version of the add-on a commit uses, with its size, its sum and those of the two libraries that travel, and SHALL NOT hold the add-on, Steam's library nor any file seen only after signing Valve's agreements. The tool SHALL check the sum each time it uses the file, whether it was just downloaded, kept from before or given by hand, and SHALL refuse one that differs. A build of an older commit SHALL use the add-on that commit names, and be judged by that commit's list of names.

#### Scenario: Another file in its place
- **GIVEN** a kept file with one byte changed
- **WHEN** the copy is built
- **THEN** it is refused before anything of it is unpacked

#### Scenario: Nobody answers
- **GIVEN** a machine that cannot reach any of the addresses
- **WHEN** the copy is asked for
- **THEN** the tool says which file it needs and how to hand it over, and the other copies can still be made

### Requirement: Nothing of a store in the other copies
The copies for Windows, Linux and Android SHALL hold no library, file or class of a store's add-on, also when they are made in one command with the Steam copy, and by hand from a checkout where the add-on lies. Our own scripts that ask for a store are in every copy, and find none there. The import, the smoke run and GUT SHALL go on passing with no add-on present.

#### Scenario: The zip for a friend
- **WHEN** the Windows zip is made
- **THEN** its program is alone beside the texts, the program says that it has no Steam, and the check fails if either stops being so

#### Scenario: What the zip would not show
- **GIVEN** a Windows copy whose export left Steam's library beside the program, in the folder it is packed from
- **WHEN** the tool looks at that folder
- **THEN** the build fails and names the file, though the zip would have been clean

### Requirement: The Steam copy is played with no Steam
The Steam copy SHALL be played on Windows from its zip as the Windows copy is, on a machine with no Steam: opening, a run with exactly 1 player, the next launch, a run cut short and gone on with, the bot's run. It SHALL also play a run together with the Windows copy of its commit, by address, each hosting once. The program SHALL say of itself that it is Steam's copy and that the add-on is there, and the check SHALL say, without judging it, what the program answered about Steam; only when it is given a number to start with SHALL it ask that Steam be there. An older release played beside it is not asked any of this. Pull requests that do not touch how this copy is made SHALL NOT wait for it.

#### Scenario: Alone, with no Steam
- **GIVEN** exactly 1 player and a Steam copy just unzipped on a machine with no Steam
- **WHEN** the check plays it
- **THEN** it opens, plays, keeps and goes on with a run, and writes no error

#### Scenario: A copy that lost its mark
- **GIVEN** a zip named as Steam's whose program does not say it is Steam's copy
- **WHEN** the check plays it
- **THEN** it fails, though everything else works

#### Scenario: Two kinds of copy
- **WHEN** a Steam copy hosts by address and a Windows copy of the same commit joins, and then the other way round
- **THEN** both runs are played and agree on what they see

### Requirement: Sending the copy to Steam
A tool SHALL turn the Steam zip into the folder and the script that Valve's own program sends, with the copy's version as its description and a test branch as its destination. The numbers of the game on Steam SHALL come from outside and be written nowhere in the repository, no login SHALL be asked for, read or kept, and the tool itself SHALL send nothing. Only a person makes a version public.

#### Scenario: Ready to send
- **GIVEN** a Steam zip and the two numbers
- **WHEN** the tool runs
- **THEN** there is a folder with the program at its top and the script beside it, and the tool prints the one line to run

#### Scenario: The wrong zip
- **WHEN** the tool is given the Windows zip
- **THEN** it refuses and says why

## MODIFIED Requirements

### Requirement: A copy to hand to a friend
The repository SHALL be able to make, with one command and with one workflow started by hand, a zip with a Windows program that runs without Godot, the way to play and host, and the third-party licences. The workflow SHALL NOT run on pull requests or pushes, and SHALL keep the zip only as a file of its own run. A workflow of its own, for a pull request that touches how the Steam copy is made ("The Steam copy is played with no Steam"), makes that copy and the plain one to play against it, and keeps neither longer than one day.

#### Scenario: One command
- **GIVEN** a checkout with its whole history and Godot's export templates
- **WHEN** `tools/build/build.py` runs
- **THEN** one zip with one folder is written, and the checkout is as it was

#### Scenario: Only by hand
- **WHEN** a pull request that does not touch how the Steam copy is made is opened, or main is pushed
- **THEN** no Windows zip is made
