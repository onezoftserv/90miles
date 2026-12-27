## MODIFIED Requirements

### Requirement: Prompt placement
The prompt SHALL sit centred over its target at whole pixels, its bottom edge just above the target, or above the name tag when the target is a player. Over a raft or the site of one it SHALL stand over the raft's picture, over the awning or the flag it carries too, so the raft and what has been put in it are seen while the words are read. Where the windows at the top leave no room for all of it over the awning it stands over the deck, and where there is none there either, just above the target. It stands still while somebody works on the raft. It is at most 240 px wide, plus a long hold's seconds, a longer line going on under itself, broken at its words, so no word of what a press does or costs is lost, and it stays inside x 4 to 636 and y 22 to 302 without covering the meters, the day phase, the teammate list, the secret-cay needle and note, or the strip and its lines. Solo the same.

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
