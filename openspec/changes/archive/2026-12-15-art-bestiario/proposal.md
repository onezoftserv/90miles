# Proposal

## Why

The owner asked for a full pass over all the art on 2026-12-12 ("add a full pass on all the art to see what dosnt looks good or can be improved"). The ranked review is `docs/art-pass/review-2026-12-12/README.md`. Its two worst findings are creatures:

1. Seven creatures are still drawn by `CreatureMood` from flat rectangles (`drawn_shape`): the hutía, the stray dog, the fisherman's tied dog, the gull colony, the moray, the man o' war and the picúas. They stand next to a hand-pixelled crab, gull and players as grey and brown boxes, with no outline and no animation beyond a bob.
2. El Tigre, the island-5 boss, wears the reef shark's frames unchanged. Its sight line promises a bigger fin, one eye and a lobster-trap float tangled in its tail; none of it is drawn.

## What Changes

Art only: no synced value, simulation number, content field or behaviour changes.

- **Frames for the seven shape-drawn creatures**, drawn by hand in the master palette and rimmed in black by `tools/art/creatures.py`: the hutía (16×16: idle with a sniff and a blink, run, cower, curled asleep), the stray dog (24×16: idle, trot, bark, sitting hungry, asleep), the tied dog (32×16: the dog's poses in a dark coat with its stake and rope; lying, sitting up, standing, barking on a taut rope), the gull colony (32×16: two gulls and two eggs on a twig nest; brooding, necks up, standing, flapping), the moray (16×24: bubbles over its hole, then the head out in three steps to the open jaws), the man o' war (16×16: the float and frilled crest bobbing over its threads; deflated after a sting) and the picúa (20×10: a slim silver barracuda swimming, and darting with a wake).
- **El Tigre's own frames** (48×24): a tall striped dorsal fin with a bite out of it, the tip of its tail, its dark body under the line and the orange trap float on a rope behind it; edge-on facings for up and down; a three-frame strike with the head out of the water, jaws open and a scarred eye. It gets its own art entry instead of sharing the reef shark's.
- **Sleep and stir drawn from frames.** `CreatureLook` plays `sleep` while a creature sleeps, and the stir step (`rustle`, `alert`, `swarm`) of a creature without a brain (the tied dog, the colony), each only when its frames have that animation. The mood's marks (Z, !, bark rings) still draw over the sprite.
- The water creatures are cut at the water line by `waterline.gdshader`, like the reef shark. Land creatures stand 5 px below their position with a drop shadow, like the crab and the gull.
- `drawn_shape` and the mood's shape drawing stay as the fallback for a future creature that has no frames yet.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `art-pass`: new requirements "Every creature is drawn from frames", "Sleep and stir drawn from frames" and "El Tigre reads as the boss".

## Impact

- Art tools: seven new hand sheets and El Tigre's in `tools/art/fixes/creatures/`, their entries in `creature_sheets.json`, and licence blocks.
- Built art in `game/assets/art/creatures/`: eight sheets, eight `_frames.tres`, new entries in `creature_art.tres`, licence block.
- Content: `sprite_frames` set in `hutia`, `stray_dog`, `fisherman_dog`, `gull_colony`, `morena`, `aguaviva` and `picua`; `el_tigre` points at its own frames.
- Code: `scenes/creatures/creature_look.gd` (`animation_key`).
- Tests: new `test_art_bestiario.gd` (with a 1-player offline test); `test_noisy_nests.gd` and `test_perro_flaco.gd` now expect no drawn shape for the colony and the dog.
- Manual: `tests/manual/capture_art_review.tscn`, the gallery used for the before and after shots.
