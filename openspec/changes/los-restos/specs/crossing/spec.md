## MODIFIED Requirements

### Requirement: Lashing wear on arrival
Every arrival SHALL loosen the beached raft: the raft that "Beaching by vessel" puts on the next island's site has the integrity its crossing left, less 30, less 5 more for each ramp stage of the island it left (`Journey.stage`: 30 from the sandbar and the coast cay, then 35, 40, 45), never below 0. A raft worn to 0 is lost: no raft is beached, and the site holds what was left of it ("Salvage from a raft lost to the landing", los-restos). Its maximum and its fittings are unchanged. The numbers are in `crossing_tuning.tres`. A capture's restart or release beaches nothing and salvages nothing, as before. With exactly 1 player the same holds.

#### Scenario: Solo arrives on the coast cay
- **GIVEN** a 1-player run whose raft crossing from the sandbar ends with the raft at 70 of 100, with a toldo
- **WHEN** the player arrives on the coast cay
- **THEN** the beached raft is at 40 of 100 and still has its toldo

#### Scenario: Wear by stage
- **GIVEN** a raft that ends its crossing from island 4 (stage 2) at 48
- **WHEN** the party arrives
- **THEN** the beached raft is at 8

#### Scenario: Worn through
- **GIVEN** a 1-player run whose raft set out at 80 of 100 and ends its crossing from island 5 (stage 3) at 45
- **WHEN** the player arrives on island 6
- **THEN** no raft is beached and the raft site holds 2 inner tubes, 3 driftwood and 1 rope

### Requirement: The cajón crosses with the raft
A launch SHALL take the locker's stacks off the raft. The host SHALL hold them at sea, where food keeps turning. On landing they SHALL be in the beached raft's locker. If the raft came ashore but the landing wore it to nothing, they SHALL lie on the land round the site ("Salvage from a raft lost to the landing"). If no raft comes ashore (wrecked at sea), they SHALL be lost.

#### Scenario: A lone player's cocos reach the coast cay
- **GIVEN** exactly one player, offline, launching the sandbar's raft with the cajón holding 3 cocos and a raw fish
- **WHEN** the crossing ends intact at the coast cay
- **THEN** the beached raft's locker holds the 3 cocos and the fish

#### Scenario: A wrecked raft takes the cajón down
- **GIVEN** a raft launched with a stocked cajón
- **WHEN** its crossing ends broken
- **THEN** nothing is beached and nothing of the locker remains

### Requirement: Launch warning and refusal
A raft's launch SHALL be refused while the raft stands under 30 integrity: the route does not start, nothing is spent, nobody leaves, and the launch prompt shows "La balsa no aguanta otro viaje." in place of the warning. From 30 up to but not including 50 the launch goes and the prompt shows the warning line. Both lines read the raft's integrity, not a share of its maximum (this replaces "below half its maximum": a fitted raft at 55 of 120 no longer warns). Only a raft launched from its build site is refused; boards, cars and swimmers never are. A refused raft is mended at its work point (1 driftwood and 1 rope for +35, escape-routes "Mending a built raft"; +20 until tuning-pass-1, 2026-12-10) until it reaches 30. With exactly 1 player the same holds, and a lone player is never stranded: every generated reef holds, within walking reach of the landing, the driftwood and rope for at least two mends, and a raft lost at 0 leaves a site (holding its salvage when the landing took it, "Salvage from a raft lost to the landing") with the materials for a new raft on the island.

#### Scenario: Solo is refused at 29
- **GIVEN** a 1-player run with a beached raft at 29
- **WHEN** the player holds interact on the raft
- **THEN** no crossing starts, the raft stays at 29 on the beach and the prompt reads "La balsa no aguanta otro viaje."

#### Scenario: Solo launches at 30
- **GIVEN** a 1-player run with a beached raft at 30
- **WHEN** the player launches it
- **THEN** the crossing starts at 30, and the prompt had shown the warning line

#### Scenario: A lone player mends and leaves
- **GIVEN** a 1-player run, offline, on a generated reef whose raft arrived at 5
- **WHEN** the player walks to 1 driftwood and 1 rope, mends once at the work point (+35) and launches
- **THEN** the raft was at 40 and the crossing starts

#### Scenario: The prompt at 49 and at 50
- **GIVEN** a beached raft
- **WHEN** it stands at 49, and then at 50
- **THEN** the prompt shows the warning at 49 and neither line at 50

## ADDED Requirements

### Requirement: Salvage from a raft lost to the landing
When the host lands the party by a crossing and the sturdiest intact raft ("Beaching by vessel": a raft route kept on arrival, not broken, not carried past the island) is worn to 0 by "Lashing wear on arrival", the raft SHALL leave its salvage (los-restos):
- The next island's fresh raft site SHALL hold the tuning's salvage as inputs already in (`CrossingTuning.salvage`: 2 inner tubes, 3 driftwood, 1 rope), never more of an input than the site asks and never an input it does not ask for. The work of the build is still all to do.
- What its cajón carried SHALL lie on the land round the site, one pick-up per stack on its own land cell a player walks to from the site, nearest first, each with the uses and freshness it had; a sealed bundle comes out opened, its stacks loose and its cloth beside them. Its fittings and stove are lost with it.
- Every peer's notice row SHALL read "La balsa se desarmó al llegar. Lo que quedó 'tá ahí pa' armarla otra vez." ("The raft came apart as it landed. What's left is there to build it again.") for 6 s, once.

Only the host decides and lays it; clients see the site's deposits through its sync (a joiner too) and the pick-ups through the spawner, and hear the notice from the host. A raft broken at sea, a raft that beaches with integrity left, a landing with no raft, and a capture's restart or release leave no salvage. With exactly 1 player the same holds.

#### Scenario: A lone player's raft comes apart on the coast cay
- **GIVEN** exactly one player, offline, whose raft set out at 50 of 100 and ends its crossing from the sandbar at 20
- **WHEN** the player lands on the coast cay
- **THEN** no raft is beached, the raft site holds 2 inner tubes, 3 driftwood and 1 rope with no work done, and the notice row reads "La balsa se desarmó al llegar. Lo que quedó 'tá ahí pa' armarla otra vez."

#### Scenario: The cajón's load comes ashore
- **GIVEN** that raft's cajón held a raw fish with 300 s of freshness, a knife with 25 uses and a sealed bundle of 2 cocos
- **WHEN** the player lands
- **THEN** the fish, the knife, the 2 cocos and the bundle's cloth each lie on their own land cell next to the site, and taken, the fish has 300 s of freshness and the knife 25 uses

#### Scenario: A broken raft leaves nothing
- **GIVEN** a raft whose crossing ends broken
- **WHEN** the party lands
- **THEN** the raft site is empty and nothing of its cajón lies on the island

#### Scenario: A client sees the same
- **GIVEN** a host and one client who both rode a raft that the landing wears to 0
- **WHEN** they land
- **THEN** the client's raft site holds the same salvage as the host's, the cajón's stacks lie on both peers, and each peer's notice shows once
