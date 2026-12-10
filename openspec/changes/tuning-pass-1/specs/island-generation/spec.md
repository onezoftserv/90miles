# Spec Delta

## MODIFIED Requirements

### Requirement: Sandbar contents
The sandbar SHALL hold the ruined hut, a palm grove, the flotsam line and tide pools (always there until a tide exists), spread along the crescent: the hut on the north horn, the palm grove mid-arc (every palm at least 20 tiles from the hut), the tide pools on the south horn, the flotsam line on the inside curve and the raft build site on the beach where the flotsam lands. Every pick-up, palm, tide pool, the workbench and the raft build site SHALL be reachable on foot or wading from every spawn point, so exactly 1 player, offline, can reach and take all of it alone. The island holds 3 rope in all (1 on the flotsam line, 2 in the hut) so a player can build the raft on day 1. Its 6 palms hold 7 coconuts for one player (2, 1, 1, 1, 1, 1 in reading order; it was 10 until tuning-pass-1): enough for the day a run spends there and for a second day on the meters alone, and few enough that a careful lone player ends the first day under 40 thirst. A party gets its share by the per-head rule (11, 15 and 20 for 2, 3 and 4 players).

#### Scenario: The sandbar loads
- GIVEN the sandbar layout file
- WHEN the island is built
- THEN it has 6 palms holding 7 coconuts in all (`docs/ISLANDS.md` "Resource rules"), one workbench, the hut's cells are the only shaded cells, and its pick-ups are 1 tarp, 2 driftwood, 1 knife and 2 rope in the hut, 2 inner tubes, 3 plastic jugs and 1 rope on the flotsam line, 6 driftwood on the beach and 3 dry grass on the dune

#### Scenario: Everything is in reach of a lone player
- GIVEN the built sandbar and its solo spawn point
- WHEN paths over land and shallows are checked from that point
- THEN every palm, pick-up, tide pool, the workbench and the raft build site can be reached, and the same holds from every co-op spawn point

#### Scenario: A lone player's walks
- GIVEN one offline player at the solo spawn point, walking at 4 tiles/s
- WHEN the shortest walk over land and shallows is measured
- THEN every palm is 6–11 s away, the raft build site 4.5–8 s and every tide pool 13–17.5 s, and the far horn is 15 s or more

#### Scenario: Two solo days on the sandbar's coconuts
- **GIVEN** a 1-player run on the meters alone, half of each day in the sun and each night by a fire, drinking a coconut whenever thirst is under 15
- **WHEN** two days pass
- **THEN** thirst and hunger never reached 0 and 3 of the 7 coconuts are left

## ADDED Requirements

### Requirement: The reef tour with its holds
A generated reef's collect-everything tour for a lone arrival (every pick-up and every coconut, then the raft site), counted as walking plus the harvest holds of crafting-inventory "Pick-up" and one climb per coconut, SHALL take about 150 s on a reef nothing has thinned: 120 to 175 s on every island of run seeds 1–20 at island 3, with a median of 140 to 160 s. No pick-up within the flotsam line or the beach's driftwood has a hold, so the raft's first materials by the landing are still a press. With exactly 1 player the tour is that player's alone; the figure does not read the party.

#### Scenario: Solo tour on twenty first reefs
- **GIVEN** the first reef of run seeds 1 to 20, for 1 player
- **WHEN** the tour's walking and holds are summed
- **THEN** each is between 120 and 175 s and the median is between 140 and 160 s (measured: 131–164 s, median 150; 93 s of it walking)
