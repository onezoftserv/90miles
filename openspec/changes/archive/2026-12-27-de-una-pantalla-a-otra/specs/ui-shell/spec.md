## ADDED Requirements

### Requirement: A run begins and ends on a page turned
In the game itself, every change between a menu and a run SHALL go through the screen fade in the travel colour: into a run (solo, "Otra vez", a run gone on with, a lobby's start, a join under way), and out of a run or its summary (to the title, to a new lobby, to the host-lost screen). The screen as it was darkens, the next one already stands and works under it, and that one comes up: 0.95 s, 0.2 s after a press. From one menu to another there SHALL be no fade, and the host-lost screen stands over it, in plain sight and taking presses from its first frame. What a player reads first in a run, the libreta's first page and a line somebody says, SHALL wait with all its time until the first picture is clear. The page is each peer's own: nothing waits for it, nothing is sent, and no peer waits for another's. A shell that is not the game itself (a test's, a bot's, a recording's) SHALL turn no page unless it is told to. Exactly 1 player, offline, gets all of it.

#### Scenario: A solo run begins
- **GIVEN** the title and exactly 1 player, offline
- **WHEN** they start a run alone
- **THEN** in that frame the run is on with its balsero on the beach, the menu darkens as it was, and the island is clear 0.95 s later

#### Scenario: The first page of the libreta
- **GIVEN** a solo run that has just begun, with a page written on the libreta's card and a line said by the balsero
- **WHEN** the screen is still dark
- **THEN** neither is on show and neither has lost any of its reading time; both come with the clear screen

#### Scenario: Home from a run
- **GIVEN** a solo player in a run, or on its summary
- **WHEN** they go back to the title
- **THEN** the title is there in that frame under a page that clears by itself, and opening Ajustes from it has none

#### Scenario: Nobody waits for a teammate's page
- **GIVEN** a host and a client, the host's fade standing still over a dark screen
- **WHEN** the run starts, ends, and the host picks "Otra vez"
- **THEN** the client's run, summary and new lobby come when they always did, each on a page of its own that clears; one still reading their summary has no page turned under them, and goes on a page of their own at "Al bote"

#### Scenario: The same run under it
- **GIVEN** the same solo run started twice from one seed, with and without a page
- **WHEN** half a second passes
- **THEN** the island, the pick-ups, the player's place and meters are the same

### Requirement: A leaf turns
When the ending's libreta turns its leaf, and when the Recuerdos page goes from one of its sides to another, the old page SHALL lie over the new one and be uncovered in 0.3 s, in 6 even steps, by the edge of a leaf that goes from right to left, or from left to right when it is a page the player has already passed. The new page SHALL have its words, places, focus and clicks from the first frame, and the leaf SHALL take no press. Drawing only: nothing waits for it. Solo and co-op are the same.

#### Scenario: Solo, both leaves full
- **GIVEN** a solo landing whose libreta has filled both leaves
- **WHEN** the next day is written
- **THEN** a leaf crosses the libreta from right to left, and the day stands at the top of a clean pair

#### Scenario: Solo, back to the keepsakes
- **GIVEN** a solo player on the "Finales" side of the Recuerdos page
- **WHEN** they pick "Recuerdos"
- **THEN** the leaf goes from left to right, and the first keepsake has the focus at once

## MODIFIED Requirements

### Requirement: Screen fade
The shell SHALL own one screen fade, drawn over the HUD and the screens and under the run menu, on this peer only. Its shade goes over in 8 even steps, never a smooth ramp. It is drawing only: it SHALL never pause or change the simulation, take input away from the game, or send anything to another peer, and the game is live under it. The game SHALL never wait more than 1 s for a fade, so that a stuck one can never hold a run, and only the host's trip to the next island waits at all, for the host's own ("A load stands still in the dark"); nobody waits for another peer's fade. Its times and colours are data (`game/resources/fade_tuning.tres`): 0.4 s out, 0.4 s in, a 1.5 s hold while a libreta line shows and 0.15 s otherwise. A key, button or mouse press later than 0.25 s into a travel or ending fade clears it within 0.2 s and still reaches the game (a friend's stays while the island is on its way, "A friend's screen waits in the dark for the island"). On a menu that nobody can see yet (the screen still darkens or is covered) that press picks nothing: the menu keeps its focus and hears the next one. A fade that starts before the last one was clear SHALL darken what is on show at that moment, and never cut to what stands under it. The screen SHALL never stay covered: 5 s after it stopped being clear the fade clears itself, whatever asked for it. The fade runs while the tree is paused. Other features drive it through `fade_out(colour, seconds)`, which covers the screen until `fade_in(seconds)` (asking again starts the 5 s anew), and `is_busy()`. Exactly 1 player, offline, gets every fade; nothing here needs a teammate.

#### Scenario: A threshold by itself
- **GIVEN** a clear screen
- **WHEN** a travel fade starts with no line
- **THEN** the screen is half covered at 0.2 s, covered at 0.4 s, clearing after 0.15 s more and clear 0.4 s after that

#### Scenario: A press skips it
- **GIVEN** a travel fade holding on its line
- **WHEN** the player presses any key
- **THEN** the line goes and the screen is clear 0.2 s later

#### Scenario: Never left covered
- **GIVEN** a feature that called `fade_out` with black and never calls `fade_in`
- **WHEN** 5 s pass
- **THEN** the screen is clear and the fade is not busy

#### Scenario: A held fade
- **GIVEN** `fade_out` with a night blue over 1 s
- **WHEN** 3 s pass and `fade_in` over 0.5 s is called
- **THEN** the screen was covered from 1 s on, a press did not skip it, and it is clear 0.5 s after the call

#### Scenario: In steps
- **GIVEN** exactly 1 player, offline, and a clear screen
- **WHEN** a travel fade runs
- **THEN** every shade drawn is a whole eighth of its colour

#### Scenario: Solo, a second fade before the first is clear
- **GIVEN** a solo player, offline, whose summary is coming up out of the dark
- **WHEN** they pick "Otra vez"
- **THEN** the summary darkens again from the shade it had, and the new run is not seen until the screen has been covered

#### Scenario: A press on a menu in the dark
- **GIVEN** a solo player who left a run, the title already under a screen that darkens, its first button in focus
- **WHEN** they press and let go of Enter 0.3 s after the fade began
- **THEN** the screen is clear 0.2 s later, no button was picked, and the next press works

### Requirement: Fade at the run's end
When the run ends, the screen SHALL fade to white on a peer whose player landed at the journey's end and to black on every other peer and for every other ending (death, the cutter); with "Reducir destellos" on, the landing's fade is a soft tone from the data, never full-screen white. A run that ends on a death SHALL close on whoever fell last, on every screen that has them in view: the game itself stays in view for 0.6 s with no HUD, bubble or crossing bar over it, then the dark closes round them in a circle over 0.75 s, rests at 44 px for 0.75 s and shuts, in at most 12 whole pictures a second, and the circle follows them if they drift. Nothing of the summary shows before the dark has shut, although it is the screen on show from the first frame; its 0.8 s before it takes a press, and what was won, begin when it can be seen. A press skips it once those 0.6 s have passed, and it is clear 3 s after the death at the latest. Any other end that is no landing, and a death out of the picture, SHALL hold its last moment instead: the still of it stands for 0.35 s, one step dimmer from its first frame, and then the dark falls over 0.8 s, slower than a walk to the next island; a run that ends while a fade is already falling goes on from there with no such breath. That fade clears 1.7 s after the run ended and never later than 2 s, and a press skips it as it skips any fade. A crossing that ends after the run is over SHALL NOT fade the screen again. The cross of somebody who has just fallen SHALL be drawn 2.4 s after they fell, dropping into the sand behind them with a little dust, and never over them in the frame they die; it stands and can be read from the first frame.

#### Scenario: A solo death
- **GIVEN** one offline player who dies of thirst
- **WHEN** the run ends
- **THEN** the summary is the screen on show in that frame and cannot be seen, the island stays in view for 0.6 s, the dark closes round them and shuts 2.3 s after they died, and the screen is clear on the summary within 3 s

#### Scenario: Solo, a death at sea
- **GIVEN** one offline player who dies swimming beside the raft
- **WHEN** the run ends
- **THEN** the circle closes on them and not on the raft, with no bar and no line of the crossing in it

#### Scenario: The last of four
- **GIVEN** four players, three of them dead, and all four screens on the same beach
- **WHEN** the last one falls
- **THEN** each screen closes on that player

#### Scenario: Taken by the cutter
- **GIVEN** a run that ends with everybody sent back
- **WHEN** the run ends
- **THEN** the still of the last moment stands dimmed for 0.35 s and the screen is black 0.8 s after that

#### Scenario: A solo landing
- **GIVEN** one offline player leaving the journey's last island alive
- **WHEN** the run ends
- **THEN** the fade is white, and with "Reducir destellos" on it is the soft tone

#### Scenario: A solo death at sea
- **GIVEN** one offline player who dies aboard a crossing
- **WHEN** the crossing reaches its end behind the summary
- **THEN** the summary stays on show and nothing fades over it

#### Scenario: A party's run over with a crossing under way
- **GIVEN** a host and a client whose run is over with a crossing still under way
- **WHEN** it ends
- **THEN** neither screen fades again
