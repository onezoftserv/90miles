# Spec Delta

## ADDED Requirements

### Requirement: Ánimo mark
The meters window's Ánimo row SHALL name the shown player's state in its own label, adding no row: the tier's word below the resting tier ("Bajón", "Hundío"; "Low", "Sunk" in English), "Visiones" ("Visions") while visions are forced at a tier that has none of its own, and "Ánimo" otherwise. The row SHALL show while that player is hallucinating even when morale is at rest. The words come from `animo_tuning.tres`. A solo player's HUD shows the same.

#### Scenario: Solo label
- **GIVEN** one offline player's HUD
- **WHEN** morale is 40, then 10, then 100
- **THEN** the Ánimo row's label reads "Bajón", "Hundío" and "Ánimo"

#### Scenario: Forced visions at rest
- **GIVEN** one offline player at morale 100 whose Ánimo row is hidden
- **WHEN** visions are forced
- **THEN** the row shows and its label reads "Visiones"; the window has gained that row and no other

### Requirement: Ánimo veil
Each client SHALL draw the shown player's tier over the world, under the HUD's windows: the screen loses the share of colour and gains the dark edge the tier's data names (Bajón 35 % and 15 %, Hundío 70 % and 40 %), moving there at the data's rate per second so that no tier change is a single-frame jump, and clearing the same way. It is drawn from values that peer already has and changes nothing in the run. A dead player has none.

#### Scenario: Solo veil
- **GIVEN** one offline player whose morale drops to 40
- **WHEN** 0.1 s pass, and then 10 s
- **THEN** the colour lost is above 0 and under 10 % at first and 35 % at the end

### Requirement: Los aparecidos
While the local player is hallucinating, alive, not downed and no screen is over the run, their client SHALL draw at most one phantom at a time, chosen by a pure function of the run seed, that player's peer id and the clock (8 s slots, about 6 in 10 holding one): a pale still figure at the edge of the view, or a dark low shape if that spot is water (3 to 6 s, fading in and out); the raft-site arrow flickering where the real arrow would sit (0.8 to 1.6 s); or a patrol chip's outline blinking on the horizon band (0.8 to 1.6 s). A figure SHALL fade away when the player comes within 72 px of where it stands and not return in its slot, and every phantom goes when the player stops hallucinating. Phantoms are never sent to any peer, never added to the run's scene, and nothing in the simulation reads them: no meter, position, inventory, creature or patrol changes because one was shown or dispelled. They are never a pick-up, a named person, a voice with words or a count of anything. With "Reducir destellos" on, the false marks do not blink. One offline player sees them by the same rules.

#### Scenario: Solo figure
- **GIVEN** one offline player with morale 10 in a run whose schedule holds a figure in some slot
- **WHEN** the clock reaches that figure's start
- **THEN** it stands at the player's position plus the slot's offset, fades in to full within 1 s, and is gone after its end

#### Scenario: Walking up to it
- **GIVEN** the same figure at full
- **WHEN** the player moves to 71 px from it
- **THEN** it fades out within 1 s, does not come back in that slot, and the player's morale has not changed

#### Scenario: Ánimo recovers
- **GIVEN** a solo player with morale 15 looking at a figure
- **WHEN** they light two fires
- **THEN** after the second they are not hallucinating and the figure fades away

#### Scenario: The same run, the same phantoms
- **GIVEN** run seed 1 and the solo player
- **WHEN** the first 12 slots are asked for twice
- **THEN** both answers are the same, and another peer id or run seed gives another answer

#### Scenario: Nothing in the run changes
- **GIVEN** a solo player seeing things
- **WHEN** 120 s of phantoms are drawn
- **THEN** the body's position, health, energy, thirst and statuses and the session's children are as they were

### Requirement: A teammate who is seeing things
Each client SHALL draw a small mark (three dots drifting over the head) over every other living player whose synced `hallucinating` flag is on, and never that player's phantoms. No mark is drawn over the local player, whose own cue is the Ánimo row and the veil; so in a solo run there is no mark and nothing is lost.

#### Scenario: Host and client
- **GIVEN** a host and a client, and the host forces visions on the client's player
- **WHEN** the flag reaches the client
- **THEN** the client's view shows that player's phantoms and no mark; the host's view shows the mark over that player and no phantom

#### Scenario: Solo
- **GIVEN** one offline player seeing things
- **WHEN** the view is drawn
- **THEN** no mark is drawn
