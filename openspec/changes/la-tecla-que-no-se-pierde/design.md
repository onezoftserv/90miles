# Design

## Decisions

- **D1 A count, not an event.** The client counts its presses round 32 and puts the count in the 5 free bits of each intent's flags. Any later intent tells the host about a press it missed, whether the limits refused it or the network lost it, with no extra message.
- **D2 The next applied intent makes the press.** The host lets go of whatever press it still had, then presses. If the button is up again by then, that one intent presses and the next lets go: a tap.
- **D3 Several lost presses are one.** The player pressed again because nothing happened; doing each one late would take or use things nobody wants any more.
- **D4 No new power for a cheat.** A press still needs an applied intent, which costs a frame of the time budget.
- **Rejected: more slack.** It would let a client move further in one burst, and only move the limit.
- **Rejected: a reliable message a press.** It would arrive out of step with the movement around it.

## Reference games

The three roguelikes have no networked input, and Don't Starve Together's is closed, so none was consulted.
