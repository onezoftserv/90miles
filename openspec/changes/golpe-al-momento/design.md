## Context

`CoopSession.attack()` sent a message and the arc came back with `show_swing`. From the press to one's own arc, for a client, two copies, before → after (the lines are in `sin-brincos`'s design.md):

| line | misma-casa | casa | lejos | movil | cuba | mala |
|---|---|---|---|---|---|---|
| usually, ms | 34 → 0 | 67 → 0 | 151 → 0 | 128 → 0 | 250 → 0 | 408 → 0 |
| the slowest, ms | 37 → 1 | 86 → 0 | 167 → 4 | 340 → 1 | 266 → 0 | 904 → 1 |

The host's own player had theirs at once before and has it now.

## Decisions

- **D1. The swing, not the harm.** A client could also show the animal struck at once, but the host may say it was not: the animal had moved, or a friend had killed it. An arm that moves over nothing is what a miss looks like anyway; a hurt that is taken back is a lie. So the flash and the harm wait for the host.
- **D2. The same rules, asked twice.** `Pelea` is already pure and says whether a player may swing, with what and at whom. The client keeps one of its own for its own player.
- **D3. The host's word is matched by order.** Each swing drawn ahead takes away the next one the host shows of that player. One the host refused is forgotten after 4 s, well past the 2 s after which a client counts the host as gone: a press just before the host stops for a moment is answered late, and must not be drawn again.
- **D4. Too soon asks nothing.** A client that knows its player is still recovering sends no message, so tapping fast on a slow line does not buy a swing that is drawn late.
- **D5. Slack that is paid back.** The wait is counted from when the last one ended and not from when this one came. A client who sends early always gets one swing 0.15 s sooner and never a second one.
- **D5b. Not a ball.** The ball leaves the hand, flies and lands by what it hit, and the ball on the ground is the host's to put there. The arm waits for the host's word, so arm, ball and mark go together. A throw at nothing waits too: an animal that comes nearer is in the ball's reach on the host a moment before it is on the client's screen, and the arm would go out empty and then again with the ball.
- **D5c. Not while nobody hears.** A player whose line is cut one way stands still (`PlayerNet.is_cut_off`, `donde-ibas`), and so does their arm.
- **D5d. Not at sea.** The host refuses every swing of whoever has left the island (`has_left`), so a client's arm stays down there too.
- **D5e. Not at a pitch.** With a ball on its way to a player who has a stick in hand (`al-bate`), the host takes the press as a swing at the ball and shows it as the ball arrives, for its own player too. Drawn at the press, it was a bare fist, for a stick is no weapon, and the stick that came with the ball was taken for the one already drawn: whoever batted from another house never saw themselves bat. So from the pitch on (`AlBate.is_coming`) a client draws nothing ahead and sends every press, also while the arm still recovers, as the host's own player may. A press that crossed the pitch on the way counts as one of those.
- **D6. Not for picking up, eating or giving.** What those show is that a thing changed hands, and two friends may reach for the same mango. It would have to be taken back in front of them. 0.1 to 0.3 s there reads as reaching for it.

## References

- **Shattered Pixel Dungeon** (`Hero.actAttack`, `CharSprite.attack`): the sprite's arm starts at the tap and the hit is worked out when the arm gets there (`Hero.onAttackComplete`). Borrowed: the arm first, the harm after.
- **Brogue CE** (`Combat.c`, `attack`; `Movement.c`, `playerMoves`): one machine, no wait; the flash of the struck is a thing apart from the blow (`flashMonster`). Borrowed as D1's split.
- **DCSS**, the web version (`tileweb.cc`): nothing shows until the server has played the turn. Rejected: right for turns, dull in a fight that goes on meanwhile.
- **Don't Starve Together** (closed source; `docs/REFERENCE_DST.md`, "Kiting", the wiki's "Kite"): hit in the animal's pause and be gone before its next blow. That dance needs an arm that answers the hand. Borrowed as the reason for this change.
