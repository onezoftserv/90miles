# Design

## Decisions
- **Asked in the same place.** `AnimoAuras.around` is what every reader of the auras asks: the meters, the rest's forecast and the reason shown. The rule goes there and nowhere else.
- **Who rides with whom is the companions' own answer** (`CompanionKeeper.company_aboard`, by the way their skills at sea are asked), and whoever joined the crossing under way rides with them too.
- **Whoever is no company ashore is none aboard.** Papo with a dry flask sinks Ánimo on land. At sea his meters wait, so he would sink it for the whole crossing with nothing to be done: there he gives nothing.
- **Once.** Auras of one id count once, so a companion adds nothing beside a teammate.

## Solo
It is the lone player's rule above all: a party of two has it from each other already.

## Reference games
- Don't Starve Together (wiki: "Sanity", "Boat"; `docs/REFERENCE_DST.md`): who is near moves the mind, ashore and on a deck alike. Borrowed: company does not end at the waterline.
- Shattered Pixel Dungeon's allies follow the hero between floors (`Mob.holdAllies`, `restoreAllies`) and are the same allies there. Borrowed: whoever travels along keeps what they give.
- Brogue CE's followers use the stairs with the player and keep their bond (`startLevel`, `STATUS_ENTERS_LEVEL_IN`). Borrowed, the same.
- DCSS lets allies next to the player take the stairs with them; who stays behind helps nobody. Borrowed: only who rides with the player counts.
