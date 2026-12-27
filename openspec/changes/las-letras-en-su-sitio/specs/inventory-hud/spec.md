## MODIFIED Requirements

### Requirement: Interact prompt
While the local player can act and holds no interact press, the HUD SHALL show one prompt over the interactable that the interaction picker would choose for them now (among the enabled ones within 1 tile that they may use, the highest interact priority, then the nearest; player-movement "Interaction"), as the interact key, a verb and a target: "[E] Recoger Coco". It shows nothing with no candidate in reach, while the player is down or out of play, while the crafting list is open or while a screen is shown. While the player walks, another interactable SHALL have been the picker's choice for 0.2 s before the prompt goes to it, as long as the one it names could still be used; a player who stands still, a prompt with nothing to name and one whose interactable is out of reach change at once. A press goes to the picker's choice of that moment, and the prompt names it from the same frame. This peer computes it; the host still decides. Solo the same.

#### Scenario: Nearest one wins
- **GIVEN** a solo player 0.5 tiles from a coconut and 0.9 tiles from a palm
- **WHEN** the HUD is drawn
- **THEN** one prompt shows, over the coconut: "[E] Recoger Coco"

#### Scenario: Out of reach
- **GIVEN** a solo player 2 tiles from every interactable
- **WHEN** the HUD is drawn
- **THEN** no prompt shows

#### Scenario: A client's prompt
- **GIVEN** a client whose player stands within 1 tile of the raft site
- **WHEN** the client draws its HUD
- **THEN** it shows "[E] Construir Balsa" over the site without waiting for the host

#### Scenario: The perched gull's shoo shows over its palm
- **GIVEN** a solo player at the foot of a nest palm whose gull is perched there
- **WHEN** the HUD is drawn
- **THEN** one prompt shows, the gull's shoo ("[E] Espantar …"), and not "[E] Trepar la mata de coco"

#### Scenario: Solo, walking past two things
- **GIVEN** a solo player who walks between a pick-up and a palm, the nearer of the two another at every step
- **WHEN** neither is the nearest for 0.2 s together
- **THEN** the prompt keeps naming the one it named
- **AND** when the player presses interact, it names the one that the press goes to

### Requirement: Hold ring
For a candidate with a hold time above 0, a 10 px ring left of the prompt's key SHALL fill from the moment this peer's interact press starts on it until the hold time has passed. Until release the prompt and ring stay on that target even when another comes nearer, and empty once it is beyond reach and the slack, as the host's hold does, or once the target can no longer be used by this player (the rope that is too far, the tie that is done, the lashing once a swell is called); what the hold would have done at its end is then not done either. A hold that is seen through SHALL end with its finish also when the work uses the target up in that same step (a trap that is laid, a fire that is made, a chest that is open, the stern line that goes out); the prompt then goes with it, and on a client's screen with the host's answer, and does not stand over nothing until release. Instant interactions show no ring. On a client the ring is timed by its own press and may fill first. In solo the ring and the hold run on the same frames.

#### Scenario: Climbing a palm
- **GIVEN** a solo player within 1 tile of a palm with a 2 s climb
- **WHEN** they hold E for 1 s
- **THEN** the ring is half full; at 2 s it is full and a coconut is in their inventory

#### Scenario: Letting go
- **GIVEN** a solo player whose ring over a palm is half full
- **WHEN** they let go
- **THEN** the ring is empty and no coconut was taken

#### Scenario: Something nearer mid-climb
- **GIVEN** a solo player holding E on a palm, the ring half full
- **WHEN** a pick-up lands nearer to them than the palm
- **THEN** the prompt stays on the palm, the ring keeps filling and the coconut arrives at 2 s

#### Scenario: Solo, the rope that came too near the deck
- **GIVEN** a solo player who holds interact on a rope in the water, the ring half full
- **WHEN** the rope is no longer where it can be hauled from
- **THEN** the ring is gone in that frame

#### Scenario: Solo, a swell is called while they untie
- **GIVEN** a solo rider tied down who has held interact on the lashing for half a second
- **WHEN** a swell is called and they keep the key down
- **THEN** the ring is gone, and a second later they are still tied

#### Scenario: Solo, a trap laid
- **GIVEN** a solo player who holds interact to set a snare on the sand
- **WHEN** the hold is up and the snare lies there
- **THEN** the ring stands full for its moment, as with any hold seen through, and the prompt is gone though the key is still down

### Requirement: The prompt never covers a player
An interact prompt SHALL NOT be drawn over the drawn body of any player of the run (from the top of the head to the feet line). A prompt whose place over its target would cover a body SHALL go over that body's head, above its name tag and hidden mark, or, for a crossing's rescue point read by whoever is in the water, under that body, and a small sun-yellow chevron SHALL then mark the target. Whoever rides a vessel at sea, loose or tied down, reads every job aboard in one place, whatever the job and wherever on the deck it is: in the middle, under the drawn hull, with the chevron over the job unless it would land on a rider. While the stern line is out, a fish on it or none, that place is at the same height with its right edge 16 px west of the line, for every job, so the float, the fight and the fish that comes out of the water are seen. Where it would lie on a player who swims there, as they are drawn, it goes right under them, and back once there is room again: to cover no player goes before keeping one place. A prompt shown while the local player works keeps its place under its target, but where it would lie on that player it goes under their feet.

#### Scenario: Wood at the feet
- **WHEN** the local player stands by a piece of wood and its prompt shows
- **THEN** the prompt is above the player's head and a chevron marks the wood

#### Scenario: At sea
- **WHEN** a lone rider on the raft is offered "Amarrarse a la balsa"
- **THEN** the prompt is under the raft, clear of the body and the sea ahead

#### Scenario: Solo at sea, from one job to the next
- **GIVEN** a solo rider who walks the deck from the ropes to the sail and to a leak
- **WHEN** each is offered in turn
- **THEN** each prompt is in the same place under the raft, and the chevron is over the job it names

#### Scenario: Solo, tied down in a squall
- **GIVEN** a solo rider tied down, the sail still up and a squall warned
- **WHEN** they are offered "Soltarse de la balsa", and to take the sail in from where they are
- **THEN** both prompts are in that same place under the raft, and none over their head on the sea ahead

#### Scenario: Solo, a fish on the stern line
- **GIVEN** a solo rider who has cast the stern line
- **WHEN** a fish bites, they bring it in and it is landed
- **THEN** no prompt lies on the float at any moment, nor where the fish leaves the water, in either size of letter, and the prompts stand in one place beside the line all the while

#### Scenario: A friend astern
- **GIVEN** a rider aboard who is offered "Amarrarse a la balsa" and a friend who swims off behind the raft
- **WHEN** the friend passes where the prompt stands
- **THEN** the prompt is under the friend and never on them, and goes back to its place once, when they are past it

#### Scenario: Solo, work at the feet
- **GIVEN** a solo player who mends the raft standing under it in the picture
- **WHEN** they hold interact
- **THEN** the plate is under their feet, and no part of it on their body

#### Scenario: Solo
- **WHEN** one player offline reaches anything that shows a prompt
- **THEN** the prompt does not cover that player's body

### Requirement: Hand-over refusals and floats
A refused hand-over SHALL show a line from `hud_text.tres` on the refusal line: "%s no puede con más peso." for a receiver at the weight limit and "%s no tiene dónde meterlo." for one with no slot, each naming the receiver; "Eso es tuyo, no se da." for a keepsake; "En plena travesía no se puede." on a crossing; and "Ahora no se puede." for anything else. A hand-over the host makes SHALL float "-1 <item>" over the giver and "+1 <item>" over the receiver on every peer that shows them, with the item's name from its content file, in the change floats' place and manner. A cup the receiver drinks from the hand floats "-1 <item>" over the giver and "¡Pa' dentro!" ("Down it goes!") over the receiver. Of a thing that is thrown, "+1 <item>" SHALL come as the thing lands in the receiver's hands, not as it leaves the thrower's.

A stack that may not be set down SHALL say why in the same place: "Eso es tuyo, no se suelta.", "Lo llevas puesto. Quítatelo primero.", "Aquí se lo traga el mar. Suéltalo en tierra.", and on a crossing the line above for what never leaves the hand there, for a rider tied down and for one in the water. With exactly 1 player only these can appear.

#### Scenario: The receiver is loaded
- **GIVEN** a client's player with a coconut selected beside the host's player, named Yuni, who carries 30 of 30 weight
- **WHEN** the client presses the give button
- **THEN** the refusal line reads "Yuni no puede con más peso." and nothing is sent

#### Scenario: Floats on both players
- **GIVEN** a host and a client side by side
- **WHEN** the host's player hands the client's a coconut
- **THEN** the client's screen floats "+1 Coco" over its own player and "-1 Coco" over the host's

#### Scenario: Solo
- **GIVEN** a 1-player run
- **WHEN** the player presses the give button with a coconut selected, on land
- **THEN** no refusal line and no float shows

#### Scenario: A coconut through the air
- **GIVEN** a host and a client 4 tiles apart
- **WHEN** the host's player throws a coconut that the client's catches
- **THEN** on both screens "+1 Coco" comes over the client's player when the coconut reaches them, and not before

### Requirement: The prompt steps aside while the player works
While the local player holds a timed interaction on a target that is not a player, or builds at a site whose inputs are all in, the interact prompt SHALL show only its first line (at a staged build, the stage's line, since the bar beside it is that stage's), "Sin fuerzas: come o descansa." for whoever builds with no energy left (in the name's place where the build has no stages), and, when there is one, its progress bar line, and SHALL sit with its top edge 14 px under its target instead of over it, inside the prompt's usual bounds, except aboard a vessel and where it would lie on a player ("The prompt never covers a player"). What the player's own hand does where they stand (a line, a net, a spear, a trap) keeps its prompt over their head, so the water or the sand in front of them is seen. On release it returns over the target with all its lines.

#### Scenario: One player climbs a palm
- **GIVEN** one player offline at a palm, the prompt over the palm
- **WHEN** they hold interact
- **THEN** the prompt is one line and lies under the palm's position
- **AND** when they let go it is over the palm again

#### Scenario: Over a player
- **GIVEN** a downed teammate being revived
- **WHEN** the reviver holds interact
- **THEN** the prompt stays above the teammate's head

#### Scenario: Solo, at the raft's second stage
- **GIVEN** one offline player with all of the second stage's materials in
- **WHEN** they hold interact
- **THEN** the prompt reads the stage ("Etapa 2/4: …") and that stage's percentage

#### Scenario: Solo, working worn out
- **GIVEN** the same player with no energy left
- **WHEN** they hold interact
- **THEN** "Sin fuerzas: come o descansa." stands between the two for as long as they work so
