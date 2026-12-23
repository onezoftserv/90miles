# Proposal: al-bate

## Why
The more friends there are, the more they wait: four spend 38% of their time ashore beside a raft that is ready, mostly for the night to come (co-op review, finding 3). Resting shortens it, but only once everybody rests. There is dominoes at a camp and rock, paper, scissors for two; nothing takes a steady hand, and nothing is for three or four at once.

## What Changes
- A coconut, a noni or the old baseball thrown to a friend who has a stick in hand (driftwood, hardwood or the shovel oar) is a pitch. A ring closes on them as it arrives, and the attack button bats it.
- How near to the moment they press decides it: a long one, a hit pulled to one side or the other, a foul, or a strike. Three strikes and they are out.
- Whoever stands where a batted ball comes down catches it and calls the out.
- A friend who does not swing just catches it, so giving a drink to somebody with a stick in hand works as before.
- Good hits, and the pitch and the catch that go with them, lift morale now and then. The crack of the bat is heard by whatever is near.
- A nickname for who hit the most: "Cuarto Bate".
- The space bar is called "Espacio" in Spanish wherever a prompt names it. It said "Space".

## Capabilities

### Modified Capabilities
- `coop-networking`: "Batting".

## Impact
`game/scripts/net/al_bate.gd` (a session child), its tuning, `BallFly` (drawing), a branch in `CoopSession.toss_for` and `attack_for`, the give key's line, one deed in `Fechorias`, tests, docs. Solo: nobody pitches, and the attack button does what it did.
