## MODIFIED Requirements

### Requirement: Run structure
A run SHALL be 6–8 islands: sandbar, coast, then 3–5 from the mid/far chains with branching, then the final approach. The run seed determines the branch graph; players choose at branch points when two routes lead to different chains. los-rumbos: the graph is the journey's stops as pools (journey "The journey's data"): the run seed deals what each stop offers, a stop offered more than one island is a fork, and the party's heading there (journey "The heading at a fork"), set at the island's arrow post, picks the path; every path through one journey has the same number of islands, miles and stages, so the ramp is the island's index whichever island a fork takes. Shipped: 6 islands on every path (a fork changes which island a stop is, never how many). The secret cay (secret-cay) is an optional off-graph detour, at most once per run: it is not one of the 6–8 islands, takes no island index and is no branch, and after it the party goes on to the island it was heading for. A 1-player run counts the same way. (Changes docs/GAME_DESIGN.md §2 "Run length" and the run length in docs/ISLANDS.md.)

#### Scenario: Run length
- GIVEN a new run seed
- WHEN the branch graph is generated
- THEN every path through it is sandbar, coast, 3–5 islands from the mid/far chains, then the final approach (6–8 islands)

#### Scenario: The detour is not an island
- GIVEN a 1-player run that leaves island 4 for the secret cay and leaves the cay for the island it was heading to
- WHEN the run's islands are counted
- THEN the cay is not among them, the island after the cay is island 5, and the path is still 6–8 islands

#### Scenario: The party picks the path
- GIVEN a 1-player run, offline, on the island before a fork that offers two islands
- WHEN the player sets the heading to the second offer at the arrow post and crosses
- THEN the second offer loads at the fork's index, with that index's mile and ramp stage
