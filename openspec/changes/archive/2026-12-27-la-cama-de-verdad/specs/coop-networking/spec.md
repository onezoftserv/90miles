## MODIFIED Requirements

### Requirement: Hand-over
A player SHALL be able to hand one unit of an item they carry to a teammate. The client sends the host a request that names only one of its own inventory slots and the teammate's peer, through an RPC marked `@rpc("any_peer", "call_local")`; the host decides everything else. The host moves the unit only when the giver is alive, standing, not a captive and not on a crossing; the slot holds an item that is not a keepsake; the receiver is another player of the run who is alive, standing, not a captive and in play; the two are within 1 tile (16 px, with the same 2 px leeway as a held press); and the receiver has the weight and a slot for one more unit. A receiver with no room, and thirsty enough for all of it, SHALL drink a drink of a second at most that only does good (clean water, a milordo, a serum; never the pool's water, the sea's or rum) from the giver's hand instead, handed, or thrown when their hands are free to catch it: the giver has one less, and every peer sees it. The unit keeps the uses it has left. Exactly one unit moves per request, both inventories change on the host and reach every peer through the inventory sync, and the host tells every peer who gave what to whom. A request that fails any check changes nothing, and the host answers the asking client with the reason. The request counts against the sender's action rate limit.

With exactly 1 player there is no teammate: a request can only name the player themself or a peer that is not in the run, and the host refuses both.

#### Scenario: Host to client
- **GIVEN** a host and a client standing half a tile apart, the host's player carrying 2 coconuts
- **WHEN** the host's player hands a coconut to the client's
- **THEN** the host's player has 1 coconut, the client's has 1 on the host and on the client, and both peers are told a coconut went from the host to the client

#### Scenario: Client to host
- **GIVEN** a host and a client standing half a tile apart, the client's player carrying 3 coconuts
- **WHEN** the client asks to hand the coconut in its slot 1 to the host's player
- **THEN** the host moves one coconut, the client's inventory changes only when the host's state arrives, and the client's player has 2

#### Scenario: Refused when the receiver is over weight
- **GIVEN** a client's player with 1 coconut beside the host's player, who carries 30 of 30 weight
- **WHEN** the client asks to hand the coconut over
- **THEN** nothing moves and the host answers the client that the receiver cannot carry more

#### Scenario: Refused when the receiver is full
- **GIVEN** a receiver whose every slot is taken by items the coconut cannot stack with
- **WHEN** a teammate asks to hand them a coconut
- **THEN** nothing moves and the reason is that the receiver has no room

#### Scenario: A forged request
- **GIVEN** a client's player with 1 coconut in slot 1
- **WHEN** the client asks to hand over an empty slot, a slot that does not exist, to a peer that is not in the run, and to itself
- **THEN** the host changes no inventory and tells no peer of a hand-over

#### Scenario: Downed players neither give nor receive
- **GIVEN** two players within reach, one of them downed
- **WHEN** either asks to hand the other an item
- **THEN** the host refuses both

#### Scenario: A half-used tool
- **GIVEN** a player whose knife has 7 uses left
- **WHEN** they hand it to a teammate
- **THEN** the teammate's knife has 7 uses left

#### Scenario: Solo
- **GIVEN** a 1-player run, offline, the player carrying 2 coconuts
- **WHEN** a hand-over is asked for, to the player themself or to any other peer id
- **THEN** the host refuses, the player still has 2 coconuts and no hand-over is announced

#### Scenario: A full bag and a cup of water
- **GIVEN** a receiver at 20 thirst with no free slot, and a teammate beside them with two cups of rain water
- **WHEN** the teammate hands one over
- **THEN** the receiver is at 45, the giver has one cup left, and the receiver's bag is as it was; with 1 player there is nobody to hand it to

### Requirement: Throwing to a teammate
A player ashore SHALL be able to throw one unit of an item to a teammate farther than arm's reach and up to 6 tiles away. The client names only its own slot and the teammate's peer; the host applies the hand-over's checks over that range, with 1 tile more for the steps taken since, and refuses when a wall stands between or the thing is being worn. The teammate catches it unless they are at a timed job or resting; somebody in deep water always does. One not caught lies at their feet with its uses and freshness.

Every peer SHALL be told who threw what to whom and whether it was caught; of a cup drunk as it lands ("Hand-over") they are told that instead, and nobody calls out. The thrower calls out a line, at most once in 20 s, and a teammate who did not catch it says one. It never hurts. The numbers and the lines are data (`toss_tuning.tres`), in Spanish and English. Solo there is nobody to throw to, and the host refuses it.

#### Scenario: Caught
- **GIVEN** a client's player with 2 coconuts and the host's player 4 tiles away with free hands
- **WHEN** the client throws one
- **THEN** the host's player has it, the client keeps one, and both peers see it fly

#### Scenario: Hands full
- **GIVEN** a teammate climbing a palm 4 tiles away
- **WHEN** a knife with 7 uses left is thrown to them
- **THEN** it lies at their feet with 7 uses, they go on climbing unhurt, and they say something about it

#### Scenario: Out of range
- **GIVEN** a teammate 8 tiles away
- **WHEN** a client asks to throw them something
- **THEN** nothing moves and the host answers why

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** a throw to themself is asked for
- **THEN** it is refused and nothing moves
