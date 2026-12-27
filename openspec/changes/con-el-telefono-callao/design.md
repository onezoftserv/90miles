# Design: con-el-telefono-callao

## Reference games

- **DCSS** and **Brogue CE** (`sonidos-por-escrito` has the functions): their noises are lines in the log from the start, for everybody, so silence costs nothing. Borrowed for a phone with its sound down: what is heard is told in words without asking for it.
- **Shattered Pixel Dungeon**, the one of the three that lives on phones, is whole without sound: every noise that matters is a line of its log (`GLog`) or a mark on the map. Borrowed: a player with the phone in silence is an ordinary player, not a setting.
- **Don't Starve Together**: hounds are told by growls and by what the character says ([Hound/DST](https://dontstarve.wiki.gg/wiki/Hound/DST)). Our people say the big ones too; the rest was lost on a silent phone.

## Decisions

**D1. The media volume, and nothing else.** Android has a volume for each kind of sound. A game's is the media one (`AudioManager.STREAM_MUSIC`), and it says 0 also when the stream is muted. The switch that silences calls does not silence games, so it is not asked. It is read every two seconds, which costs nothing, and follows headphones by itself, since Android keeps a volume for each way out.

**D2. The game's own volume at zero does not count.** Who puts it there is standing in the window that has the box.

**D3. A choice is a choice.** Without it, somebody who plays in silence on purpose could never be rid of the rows. `written_chosen` is kept once the box is touched, either way.

**D4. It says why.** A row that nobody asked for needs a reason: "Teléfono callao", the first of them each time the phone falls silent in a run.

**D5. Over the walking thumb.** On a phone with no bars the corner is under the stick, and with 14 slots the bag reaches it on any phone. In play nothing of the HUD stands over the stick, at the same edge: the meters are at the top, and the arrows to a site keep to the right of the stick. For the left hand it is the other side, for the same reason. The lists do open there, over the words, and the island goes on behind them; so while one is open the words go under it, at the left for both hands, as on a computer.

## Left out

- Asking the phone to vibrate for each sound: `en-la-mano` does it already for the ones that a gamepad shakes with.
- Turning the game down when the phone plays the player's own music: Android does not say whose music it is.
