# Proposal

## Why

When the host stands still for more than 1.25 s (a slow landing, a busy machine), its rate limits refuse the rest of what a client did meanwhile. Movement is corrected afterwards, but a tap of the interact button in that stretch was lost, and a release followed by a new press looked to the host like one long press, which picks nothing up. `test_la_tecla_que_no_se_pierde_net` showed both over a real connection. It is also a likely cause of the co-op check's "client 1's player picked up the rope" failures of 2026-12-14, whose note had the button down and no fresh press.

## What Changes

- Every intent carries how many times the button has gone down, in spare bits of the flags it already sends. The host sees from the count that a press began in intents it never applied, and the next intent it applies makes that press.
- The limits stay as they are: a press still costs an applied intent, and several lost presses count as one.

## Capabilities

### Modified Capabilities

- `coop-networking`: what happens to a press in intents the host never applied.

## Impact

`scripts/net/player_net.gd`, `pending_intent.gd`, `prediction_buffer.gd`, `scenes/net/coop_session.gd`, `scenes/player/player.gd`. Messages keep their size.
