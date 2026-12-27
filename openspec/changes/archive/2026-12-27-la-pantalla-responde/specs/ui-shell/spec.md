## ADDED Requirements

### Requirement: What changes on the screen says so
A piece of the HUD or of the run menu that changes SHALL say so with one small motion or one held colour, and then be still. A motion SHALL move the drawing only, in whole pixels: the piece's rect, its size, its words, how long they show and the press it takes are the final ones from the first frame, and a piece that leaves is gone for the game at once while a copy of its picture thins out within 0.15 s. Words SHALL move at most 4 px and be at rest within 0.15 s; what goes from one place to another (the interact prompt, a speech bubble, a card or a line that makes room) goes the whole way, and is at rest within 0.15 s too. One change SHALL have one motion, a value shown for the first time is no change, and no motion repeats for something that did not change: with nothing happening, nothing on the HUD moves but what a rule names (a critical meter, a cure a player needs, the chevrons of a called danger). Motions go on while a solo run is paused, so its menu moves too. With "Reducir destellos" on, blows do not shake and no colour blinks; slides, pops and held colours stay. Drawing only, on this peer only.

#### Scenario: Solo, at rest
- **GIVEN** a solo run, offline, with exactly 1 player who stands still for 2 s after the last change
- **WHEN** the HUD is drawn
- **THEN** every piece is drawn on its own rect and no motion runs

#### Scenario: Solo, a press during a motion
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** a panel opens and the player presses a key on its first frame
- **THEN** the panel takes the press as if it were at rest

### Requirement: Paper slides in and out
The libreta's card and a sign's note SHALL slide in 4 px from under the top rows, or from below where the card sits at the foot of the screen, and slide out the same way as they thin out. A page that follows another on the card SHALL be a short sideways flick. The note under the top rows SHALL pop in and thin out. The same note asked for again while it shows SHALL not move. A card that has to make room SHALL walk to a place near it, and leave and enter for a far one. The time a page can be read SHALL not change. Solo the same.

#### Scenario: Solo, the first page of an island
- **GIVEN** a solo run, offline, with exactly 1 player who lands on an island
- **WHEN** the libreta's card comes up
- **THEN** it slides down into its place within 0.1 s, stays its whole reading time, and then slides up as it thins out

#### Scenario: Solo, a sign closed at once
- **GIVEN** a solo player, offline, with a sign's note open
- **WHEN** they press interact
- **THEN** the note is closed on that frame, the player can walk on, and its paper thins out behind

### Requirement: The raft's bar takes a blow
When the vessel on the raft chip loses 3 points or more at once, the chip's bar SHALL show the lost part in the alert red (in cream over a red bar), hold it 0.4 s and drain it over 0.5 s, as the health bar does, and the chip SHALL shake 1 px for 0.2 s. A slower loss only trails. A repair of 3 points or more SHALL show its gained part in green for a moment, and the pip of a piece just fitted SHALL drop into its place in the sun yellow. The words and the filled part SHALL be the true value from the first frame. Another vessel, another maximum, or a chip that was hidden is no blow; the raft on the beach after a landing is another vessel than the one that crossed, so what the landing wore off is none. With "Reducir destellos" on the chip does not shake. Each peer draws it from the state it holds. Solo the same.

#### Scenario: Solo, a rock hits
- **GIVEN** a solo player, offline, on a raft at 100 of 100
- **WHEN** a rock takes 40
- **THEN** the chip reads "Balsa 60/100" at once, shakes for 0.2 s, and the 40 points stay red on the bar for 0.4 s and then drain

#### Scenario: Solo, bringing up the raft
- **GIVEN** a solo player, offline, whose raft is hidden behind a screen at 90 and is at 60 when the screen goes
- **WHEN** the chip shows again
- **THEN** it reads 60 with no lost part and no shake

#### Scenario: Solo, the next island
- **GIVEN** a solo player, offline, whose raft reaches the next island at 52 and is beached at 22
- **WHEN** the chip goes from the sea's reading to the beach's
- **THEN** it reads 22 with no lost part and no shake

### Requirement: The goal and the hour are felt
A new goal in the objective row SHALL pop in and be sun yellow for 1.5 s; a goal whose count moved SHALL only pop; the same goal back after a paper or a screen covered it SHALL do neither. While the screen fades the row waits, and says it once the screen is clear. A new word for the part of the day SHALL pop, and be orange for 3 s at dusk and at night; at dawn it is sun yellow for 3 s and still, beside the day's number that turns. The weather's window SHALL drop into its place when it comes up, pop when it names something else, stand still while it counts down, and thin out when it goes. The first goal, day and part of the day shown after the HUD is bound are no change, and nor is the same goal, day or part of the day in another language. Solo the same.

#### Scenario: Solo, the count and the goal
- **GIVEN** a solo player, offline, whose goal reads "Arma la balsa: 0/6 madera"
- **WHEN** they pick up one piece of wood, and later have all the wood
- **THEN** the row pops at 1/6 in its own cream, and pops in sun yellow when the goal is another one

#### Scenario: Solo, night falls
- **WHEN** a solo player, offline, sees the dusk end
- **THEN** "Noche" pops into the clock row and is orange for 3 s

#### Scenario: Solo, a note covers the goal
- **WHEN** a solo player, offline, opens a sign and closes it with the same goal
- **THEN** the goal is back with no pop and no colour

### Requirement: Panels come from their side
The crafting list and the panels that open in its place SHALL slide in 4 px from the left, the side they hang on; the item card, the run menu, its views and a question over a menu SHALL slide up 4 px; the quick-chat phrases SHALL open out from the middle of their wheel. Each is at rest within 0.1 s, and the dark behind a menu comes in three even steps meanwhile. Focus and presses SHALL be live from the first frame, and closing SHALL take one frame. Solo the same.

#### Scenario: Solo, the run menu
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** they open the run menu
- **THEN** the run is frozen and "Seguir" has the focus on the first frame, and the menu slides up as the dark comes in

#### Scenario: Solo, the bench
- **WHEN** a solo player, offline, opens the crafting list and closes it on the next frame
- **THEN** it is gone on that frame

### Requirement: A boss's bar arrives
The window of a boss's bar and the hurricane's SHALL grow from its middle to its whole width in 0.2 s, and then show its picture, its bar and its words. What a blow took SHALL stay in cream on the bar for 0.4 s and drain over 0.5 s; the hurricane's bar is time and takes no blow. Its picture SHALL step back 2 px at a blow, and 2 px forward as the boss opens its jaws, and be back in its place within 0.15 s. When a boss becomes enraged its window SHALL shake 1 px for 0.3 s; any other new line under a bar pops. A window that goes, because its boss is far, or slain, or the hurricane has passed, SHALL thin out in 0.3 s; after a last blow it first shows what that blow took, with the picture of a boss out of the fight and no line. The bar's filled part SHALL be the true share from the first frame. With "Reducir destellos" on nothing shakes. Each peer draws it from the state it holds. Solo the same.

#### Scenario: Solo, the tiger shark comes near
- **GIVEN** a solo player, offline, on a cay the tiger shark circles
- **WHEN** it comes within 18 tiles
- **THEN** its window grows from the middle and then shows its picture, its name and what it does

#### Scenario: Solo, the last blow
- **GIVEN** a solo player, offline, and a boss with 10 points of health left
- **WHEN** a blow kills it
- **THEN** its bar shows the lost part in cream, thins out and is gone within a second, and leaves nothing behind

### Requirement: A squall's clouds come down
The clouds along the top of the view that announce a squall SHALL come down from over the view in 2.5 s, move west 3 px a second while they show, and lift out of it in 1.2 s once the squall is here or gone, all in whole pixels. A player who comes in with the squall already announced SHALL find them in their place. Each peer draws them from the sky it holds. Solo the same.

#### Scenario: Solo, a squall is announced
- **GIVEN** a solo player, offline, under a clear sky
- **WHEN** a squall is announced
- **THEN** its clouds come down over the top of the view and move west until it is here

### Requirement: An arrow that comes up nudges
The raft-site arrow SHALL nudge 2 px the way it points, twice within half a second, when it comes up because the site left the view (or was out of it when the run's screen came up, or it turned to another thing off the screen, as a roof before the hurricane), and then stand still. While the screen fades it waits, and nudges once the screen is clear. It SHALL not nudge when it comes back from under a window, a screen or a list, nor again within 4 s of the last time. A teammate's pointer SHALL nudge once when that teammate leaves the view. Their rects SHALL not move. Solo, the raft-site arrow does all of this and there are no pointers.

#### Scenario: Solo, walking off
- **GIVEN** a solo player, offline, with the raft site in view
- **WHEN** they walk until it is out of view
- **THEN** the arrow comes up at the frame, nudges twice towards the site and stands still

#### Scenario: Solo, back from the crafting list
- **GIVEN** a solo player, offline, with the arrow on show
- **WHEN** they open and close the crafting list
- **THEN** the arrow is back and does not nudge

### Requirement: A status that begins hops
When a status row comes up in the meters window its icon SHALL hop 2 px twice in 0.4 s, and its word SHALL be cream for that long before it takes its colour. With "Reducir destellos" on the word has its colour from the first frame. A status a body already has when the HUD is bound to it does neither. Solo the same.

#### Scenario: Solo, a cut
- **WHEN** a solo player, offline, starts to bleed
- **THEN** the "Sangrando" row comes up, its icon hops twice, and its word goes from cream to red

## MODIFIED Requirements

### Requirement: Raft chip
While the session has a built raft on the island (built there, or beached by a crossing) and during a crossing on a vessel, the HUD SHALL show the raft chip: a dark window 2 px under the meters window, as wide as it and 19 px tall, with a small raft and the words "Balsa %d/%d" ("Raft %d/%d": the integrity rounded up, and its maximum), one pip per fitting a raft can take, in the catalog's order (clavazón, defensas, toldo), cream when the raft has it and dark when not, and under them a 5 px bar of the integrity over its maximum. The words and the bar are cream, the warning orange while the integrity is under the launch's warning line (`launch_warn_below`, 50) and the alert red while it is under the refusal line (`launch_refuse_below`, 30). Ashore the chip reads the raft's state as the host sends it to every peer; at sea it reads the vessel of the viewer's crossing with the crossing strip's words, and the strip then leaves its own integrity words out and gives its whole width to the track. A vessel that is not a raft keeps the strip's steps (orange at half its maximum or less, red at a quarter or less) and shows no fitted pip. With no raft, for swimmers, and while a screen is over the run, there is no chip. Its place never moves and it never blinks; what happens to the vessel shows on it for a moment ("The raft's bar takes a blow"). Drawing only. With exactly 1 player, offline, it reads the local raft.

#### Scenario: No raft yet
- **GIVEN** a solo run, offline, with exactly 1 player and an unfinished raft site
- **WHEN** the HUD is drawn
- **THEN** no raft chip shows

#### Scenario: A raft just built
- **GIVEN** a solo run, offline, with exactly 1 player, who finishes the raft with only the four always-on meter rows on show
- **WHEN** the HUD is drawn
- **THEN** the chip reads "Balsa 100/100" in cream at (4,52) to (136,71), with three dark pips and a full bar

#### Scenario: A worn, fitted raft
- **GIVEN** a solo run, offline, with exactly 1 player, and a beached raft at 44 of 120 with the clavazón and the toldo
- **WHEN** the HUD is drawn
- **THEN** the chip reads "Balsa 44/120" in orange, its first and third pips are cream and its second dark

#### Scenario: A raft the launch refuses
- **GIVEN** a solo run, offline, with exactly 1 player, and a raft at 29
- **WHEN** the HUD is drawn
- **THEN** the chip's words and bar are the alert red; at 30 they are orange and at 50 cream

#### Scenario: At sea
- **GIVEN** a solo player, offline, with exactly 1 player, crossing on a raft at 70 of 100
- **WHEN** the HUDs are drawn
- **THEN** the chip reads "Balsa 70/100" under the meters, and the crossing strip shows its track across its whole width with no integrity words

#### Scenario: The chip follows the meters window
- **GIVEN** a solo run, offline, with exactly 1 player, with a raft, whose heat rises above 0
- **WHEN** the Calor row shows
- **THEN** the chip sits 10 px lower, still 2 px under the meters window

#### Scenario: Every peer reads the same raft
- **GIVEN** a host and a client beside a raft the host mended to 90 of 120
- **WHEN** both HUDs are drawn
- **THEN** both chips read "Balsa 90/120" with the same pips

### Requirement: A new day stands out in the clock row
When the day count goes up, the clock row's "Día N" SHALL show in the sun yellow for 3 s and then return to the row's colour. The number SHALL turn as a wheel does: the old one goes up out of the row and the new one comes from below, within 0.2 s, in whole pixels, cut at the row. The first day a peer shows SHALL not be marked.

#### Scenario: Solo, first dawn
- **WHEN** one player offline sees the night end and the count go from 1 to 2
- **THEN** the 1 goes up and the 2 comes from below, and "Día 2" shows in the sun yellow for 3 s
