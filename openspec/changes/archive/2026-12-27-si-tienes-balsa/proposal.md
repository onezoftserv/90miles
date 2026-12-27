## Why

`cada-loco-con-su-tema` taught the player to say "yo sin balsa que amarrar" when the hurricane is warned on a beach with no raft, because the last one came apart or a boat brought them. A few steps later Rosita asked that same player "¿Ya amarraste la balsa?", and told them they would be looking for it in Bimini. With them as companions, Papo spoke of "el nudo" and Ramón said to tie it twice.

Two more of Ramón's words did not hold for whoever read them. Of a raft that broke on the crossing he said "Arma otra", also with the new one already on the beach. And whoever first meets him with his son's photo in hand hears another greeting: he knows that blue raft, and asks for the photo. The libreta then wrote that he had asked about the raft, that the boy left three years ago, or that the sea tells him "vuelva mañana". He had said none of it.

At sea, a rock that the raft's lamp or a lookout had called early was called to whoever fell in only at its usual time: the rule "What is called to a swimmer" says from when the same is called aboard, and the call they were reading went away as they hit the water.

## What Changes

- Rosita asks whether there is a raft before she says where to tie it, to a stranger and to somebody she knows.
- Papo and Ramón say to tie down whatever one has.
- Ramón's word on a broken raft holds before and after the next one is built.
- The three first pages of the libreta on Ramón say what every greeting of his tells.
- A rock or debris called early aboard is called as early to a swimmer in its lane.

All eight texts, with what they replace, are in `lines.md`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: "La familia de Bahamas"; new, "Nobody is told to tie a raft that is not there" and "Ramón's first page holds with the photo in hand".

`crossing` "What is called to a swimmer" says already what the game does now.

## Impact

- Data: words in `rosita_talk.tres`, `papo_talk.tres`, `ramon_talk.tres` and `ramon_libreta.tres`.
- Code: one condition in `CrossingHud._swim_calls`. No number, chance or save changes, and nothing new is sent.
- A player alone and one of four read the same.
