## Context

Read in the code at `5f42786b`.

- `Oficio.set_background(id)` on the host: the first one wins, hands the kit and seeds the skills; a later ask changes nothing and is answered with what the host holds. It never checks `needs_win`; only the window does.
- A player's own body asks for the saved oficio as soon as it stands (`GameShell._choose_oficio`), a guest's by a message.
- A seat is `PlayerBody.look_slot`, 0 to 3, known to every peer. Since `cual-es-cual` (v1) a friend keeps theirs from one evening to the next, so a party of two may sit in 0 and 2.
- Until #554 an Ex-militar who ran out of energy never got it back, and the bot, as an Ex-militar, landed 0 of 40; with it, 18 of 40. The careful bot as others, on few runs: Maestro 7 of 9, Médico 6, Pescador 5, Mecánico 4, Músico 4. Nine runs show a broken oficio and rank nothing.

## Goals / Non-Goals

**Goals:** the same card for everybody that day; variety from one day to the next; no oficio that makes a day not worth starting.

**Non-Goals:** balancing the six; the text that tells what you got (`lo-que-toca-hoy`, `lo-que-toca-al-grupo`); a clave, where one chooses.

## Decisions

- **D1. By the date and not by the run's number.** With the number, one day in six repeats the oficio of the day before. `OficioDeck.card(date, place, group)`: the day's number (days since 1970-01-01) divided by the size of the deck says which shuffle, and the remainder which card. Alone the card is that one; in a group, place *n* takes the card 3 + *n* places further on, going round. So the lone trip and the host's group trip of one day never have the same. The place is how many of those who start have a lower seat, and not the seat itself: a seat now hangs on earlier evenings, and by place every party of two gets the same two oficios that day.
- **D2. The shuffle.** The ids whose file is `in_the_deck` and not `needs_win`, sorted as text (`Array[StringName].sort()` does not), shuffled by hand from the last to the first with `IslandSeeds.rng_for(shuffle, 0, &"", 0, &"oficios")` and never with `Array.shuffle()`. If its first card is the last of the shuffle before, the first two change places. The deck has to hold four at least, or a group would repeat; a test says so.
- **D3. The host deals before anybody asks**, the four cards of the day: by place to whoever starts, and to whoever comes in later the first of the four that nobody has, counting a dropped player whose body waits and whoever left and has a part waiting in the file (`PartySaveKeeper`, "A friend who leaves first"), or, with the four taken, that of somebody who is not there. Whoever comes back to their part gets no card: the shell hears of a new body before the keeper puts the part on it, so the deal asks the keeper first. In `_on_player_spawned`, on the host, for a run of kind DAILY or REPEATED and a body with no oficio, before `_choose_oficio`. No message is new: the guest's ask is answered with the card. A player who goes on with a kept trip has their oficio in the file and gets no card. `settings.background_id` is neither read nor written.
- **D4. `in_the_deck: bool = true` in the file**, so that taking one out is not code. The rule to take it out: the careful bot, alone, plays each of the six on numbers 1 to 40; one that lands less than half as often as the middle of the six stays out until it is mended. The table goes in the pull request and to the project's Duet chat, which owns difficulty.
- **D5. A change of the deck is a change of the deal:** a new oficio, or a tick, gives every later day another card. It raises the series (`la-serie`), and it is one of the parts of its card.
- **D6. What the bot cannot say.** It never uses an oficio's recipes, the Médico's plants or the Músico's songs: its numbers compare kits and manías. That is enough to find one that ruins a day and not to say which is best.

## References

- **Shattered Pixel Dungeon** (`HeroSelectScene`, the daily keeps the hero you pick; `Rankings`): rejected: each hero makes another game of the same dungeon and the table mixes them.
- **DCSS** (`newgame.cc`, `_choose_species_job`; `ng-restr.cc`, recommended pairs; the wiki's "Dungeon Sprint" and tournament combos): borrowed: a pair that cannot work is not offered (`_banned_combination`); ours leaves out the hopeless one too, which DCSS only marks as not recommended. Its weekly "combo of the week" hands everyone the same character, which is this idea.
- **Brogue CE**: one character for all, the simplest equal start. Rejected here because the oficios are half the jokes.
- **Don't Starve Together** (wiki "Characters/DST"; its screen has a "Random" pick): borrowed: some people like being handed one. Rejected: that it is the player's own die.

## Risks / Trade-offs

- **"Me tocó Mecánico otra vez."** Two days later at the soonest (the fifth card of one round and the first of the next), and everybody else too.
- **A guest who came to play their Médico** reads in the lobby what they got before the trip starts (`lo-que-toca-al-grupo`).
- **One card in use twice:** one of four dropped and somebody else came in. It lasts until the first one's body goes, or for the rest of the trip if they come back. Accepted.
