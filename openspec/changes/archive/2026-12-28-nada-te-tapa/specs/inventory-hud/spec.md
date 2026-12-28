## MODIFIED Requirements

### Requirement: The prompt never covers a player
An interact prompt SHALL NOT be drawn over the drawn body of any player of the run (from the top of the head to the feet line). A prompt whose place over its target would cover a body SHALL go over that body's head, above its name tag and hidden mark, or, for a crossing's rescue point read by whoever is in the water, under that body, and a small sun-yellow chevron SHALL then mark the target, unless it would land on the words of a speech bubble. Ashore it SHALL give way to what lies on a fire as it does to a body: a prompt whose place would cover the sticks or the pot with something on them, or those of the fire it offers to put something on, SHALL go over them, and over each player and each other fire's sticks or pot that it would cover there, or under them and the local player where a window of the HUD or the edge of the screen leaves no room up there. The chevron SHALL mark the target then as well, but not on what cooks: what hangs on the bar, and the pot. The words of what waits for something (an empty rack, a dry rain catcher) SHALL give way to what cooks beside it in the same way. A prompt about another player (to drag, to help, to free) goes over them, and where somebody else's body or what cooks is there, under them, back over them once there is a little room; with no room under them either it stays over them. Whoever rides a vessel at sea, loose or tied down, reads every job aboard in one place, whatever the job and wherever on the deck it is: in the middle, under the drawn hull, with the chevron over the job unless it would land on a rider or on the words of a speech bubble. While the stern line is out, a fish on it or none, that place is at the same height with its right edge 16 px west of the line, for every job, so the float, the fight and the fish that comes out of the water are seen. Where it would lie on a player who swims there, as they are drawn, it goes right under them, and back once there is room again: to cover no player goes before keeping one place. A prompt shown while the local player works keeps its place under its target, but where it would lie on that player it goes under their feet.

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

#### Scenario: Solo, a thought over the job
- **GIVEN** a solo rider whose speech bubble lies over the job they are offered
- **WHEN** the prompt names it under the raft
- **THEN** no chevron is drawn on the words, and it is over the job again once they are gone

#### Scenario: Solo, a fish on the fire from below
- **GIVEN** a solo player who stands right below a lit fire with raw fish in hand
- **WHEN** the prompt offers to put one on, and offers the next while the first roasts
- **THEN** it stands over the sticks both times and does not move between them, clear of the fish and of the player

#### Scenario: Solo, wood right below the fire
- **GIVEN** a solo player, a fish on a lit fire and a piece of wood less than a tile below it
- **WHEN** they walk up to the wood from below
- **THEN** the words that offer it stand over the fish, and the chevron marks the wood all the way until it would be on their own head

#### Scenario: Solo, two fires side by side
- **GIVEN** a solo player who stands right below a fire with a fish on it, and a pot on another fire two tiles to the side and one up
- **WHEN** the prompt offers to take the fish and they walk the last steps up to it
- **THEN** it stands over the fish and the pot all the while, and never drops under their feet

#### Scenario: Solo, an empty rack beside the fire
- **GIVEN** a solo player, offline, with nothing to hang, at an empty rack one or two tiles below a fire with a fish on it
- **WHEN** the rack's words show
- **THEN** no part of them is on the fish nor on the player

#### Scenario: Pulling a friend up the beach
- **GIVEN** a friend who lies downed right below the player who pulls them
- **WHEN** the player reads the prompt to drag them, takes hold and pulls upwards
- **THEN** the prompt is under the friend all the while, and the player is seen whole; when the player stands beside the friend it is over the friend

### Requirement: Prompt placement
The prompt SHALL sit centred over its target at whole pixels, its bottom edge just above the target, or above the name tag when the target is a player, unless somebody else is drawn there ("The prompt never covers a player"). Over a raft or the site of one it SHALL stand over the raft's picture, over the awning or the flag it carries too, so the raft and what has been put in it are seen while the words are read. Where the windows at the top leave no room for all of it over the awning it stands over the deck, and where there is none there either, just above the target. It stands still while somebody works on the raft. It is at most 240 px wide, plus a long hold's seconds, a longer line going on under itself, broken at its words, so no word of what a press does or costs is lost, and it stays inside x 4 to 636 and y 22 to 302 without covering the meters, the day phase, the teammate list, the secret-cay needle and note, or the strip and its lines. Solo the same.

#### Scenario: Over a downed teammate
- **GIVEN** a co-op player within 1 tile of a downed teammate whose name tag shows
- **WHEN** the prompt "[E] Arrastrar a Papo" is drawn
- **THEN** it sits above the tag and overlaps it nowhere

#### Scenario: At the edge of the view
- **GIVEN** a solo player at the island's west edge, where the camera stops, within 1 tile of driftwood near the view's left edge
- **WHEN** the prompt is drawn
- **THEN** its rect lies inside x 4 to 636 and y 22 to 302 and over no HUD panel

#### Scenario: Solo at the chair that ends the run
- **GIVEN** one offline player on the storm key at the family's open chair
- **WHEN** its prompt shows, in Spanish or English
- **THEN** every word of it reads, that it ends the journey included

#### Scenario: Solo at the lagoon
- **GIVEN** one offline player at the coast cay's lagoon
- **WHEN** the prompt shows
- **THEN** it reads "[E] Beber agua salobre", not the key alone

#### Scenario: Solo, a long hold with a long name
- **GIVEN** one offline player at the almendrón's shaft with nothing in hand, in English
- **WHEN** its prompt shows
- **THEN** its verb, what it names and its seconds stand on the row the first two take without them

#### Scenario: Solo at the side of the raft's site
- **GIVEN** one offline player who has put a rope and a board in the raft's site and walks up to it from its west side
- **WHEN** the prompt says what is still missing
- **THEN** it stands over the site's stakes, and the rope and the board are in plain sight under it

#### Scenario: Solo, a raft with an awning
- **GIVEN** one offline player beside a beached raft with its awning up and no page open
- **WHEN** the prompt offers to fit something to it, or to set sail
- **THEN** the words stand over the awning, and the awning and the deck are both in sight

#### Scenario: A friend is building
- **GIVEN** two players at the raft's site, one of them holding the button to build it
- **WHEN** the other stands beside it and reads the prompt
- **THEN** the prompt does not move with the blows

#### Scenario: No room over the raft
- **GIVEN** a solo player at the raft's site with a page of the libreta open over it
- **WHEN** the prompt shows
- **THEN** it stands just above the target or under the page, as any prompt does, and covers no window
