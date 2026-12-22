## Context

`los-bichos-vivos` made the time of a warning, a bite, a death and a dive, and shows a sheet's `windup`, `bite`, `die` and four-picture `dive` when it has them. Only the land crab had. This change draws them.

## Reference games

- **Shattered Pixel Dungeon** (`sprites/RatSprite.java`, `CrabSprite.java`, `SnakeSprite.java`: an `attack` of three to five pictures and a `die` of three or four for each animal; `CharSprite.die()`, `MobSprite`, `FADE_TIME`): borrowed, that every animal, however small, has an attack and a death of its own. Rejected, its three seconds of fading over the ground: ours is gone in one, for a dead dog must not hide what it left.
- **Brogue CE** (`Combat.c`, `inflictDamage()`) and **DCSS** (`tilepick.cc`): a kill there is a line and a stain; nothing to borrow for a picture.
- **Don't Starve Together** (wiki: Hound/DST, "Guides/Mob Killing Guide"): players learn to step away by watching the body of the animal. Borrowed: the first picture of a bite is the widest pose the animal has, because it is the one the player must learn.

## Decisions

- **D1. Two pictures are enough for a bite**: jaws open on the way out, shut on the way back. The feral dog has a third, for it lands. The rule of four different pictures an animation stands.
- **D2. A death is two**: thrown, with the eyes crossed, and lying. Crossed eyes and feet in the air are the joke the game wants: nobody has to feel sorry for the shark.
- **D3. Cells go after the ones that were there.** A sheet of one row grows to the right, any other downward, so no cell changes its number and no other animation moves.
- **D4. The poses live in a file of their own** (`beast_moments.py`), handed the painter that `beasts.py` is; one run still writes every sheet.
- **D5. Sharks and crocodiles turn over about their own middle**, so the water line they had still cuts them where it should. The tiger keeps its drum.
- **D6. Ashore a pelican does not bury its head.** Its third picture is a head under water; over sand or a deck the plunge is held for that moment.
- **D7. The scorpion, the fish and the crab keep a death turned over**: at their size it is what the picture would be.
- **D8. A dog that runs in bites once, where the run ends.** Its warning ends as it lets go, a second before it is on anybody, so the bite waits for the state that follows the run (`bite_states`), and the run is one held leap with the jaws open. A dog a blow sends back bites nobody. The last bite of a charge sends the dog straight home, and is drawn as the others are. The barracuda, which goes through its prey the same way, follows the same rule, bites with the open jaws of its dart and faces the swimmer while it does.
- **D9. A shark's jaws are on the one it struck.** The host lands the strike and turns the shark away in one moment, so its open jaws were drawn over the empty sea. While that picture lasts the shark is drawn turned to the swimmer with its mouth on them (`mouth_px`), wherever its body has got to, and then goes back to its body in three steps.
- **D10. The tiger is drawn at its own size.** The boss's bar stretched it 1.6 times, from when it wore the reef shark's sheet. Its own sheet is 72 px, four metres beside a 28 px person, and stretching it made pixels of two sizes on one screen (`docs/ART_RULES.md`).
- **D11. Nothing asleep sinks that cannot lie down.** A drugged shark and a kicked nest have no picture of lying down, so they keep their height. El Viejo's tail goes on while it waits for a player off the shore.
- **Solo.** Everything is drawing on each peer: one offline player sees all of it.
