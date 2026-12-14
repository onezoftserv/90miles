# Design: el-caloron

## Decisions

- **A rolled state, not a modifier.** `MODIFIER` has no reader and the cycle already rolls states by chain family (`el-alisio`). The heat dome is a `PHASE_ROLL` state named only for the reef family (`chain_families [REEF]`, weight 0.4 against the calm's 3 and the trade wind's 1), so it never rolls on the sandbar, the coast cay, the mangrove or at sea, and the crossing's squall chance (weighed with no family) is unchanged. Day phase only.
- **Thirst ×2, not ×2.5.** The bestiary's figure assumes three days on one island; our reef stays are short and the norte closes them. Twice as fast by day is felt at once and is still beaten by a still and shade. Heat ×2 like the calm, so the hat and the pit keep their place.
- **In the shade too, not in the water.** Shade already cuts the sun's thirst factor; the heat dome is the air, so it multiplies after the sun's factor whether shaded or not. A swimmer keeps the water's own factor, and the night is as before.
- **Said once.** A data line per weather (`start_line`), said by each player on the frame the weather starts, like the red tide's smell (`MareaWatch`). Weathers without a line say nothing, so the calm and the squall are unchanged.
- **Solo.** Nothing needs a teammate.

## Reference games

- DCSS: no weather. Nothing borrowed.
- Brogue CE: no weather. Nothing borrowed.
- Shattered Pixel Dungeon: level feelings that change a floor's rules (`Level.Feeling`), announced on arrival. Borrowed: one line naming the condition when it starts.
- Don't Starve Together (wiki pages "Summer", "Overheating"): a hot season that dries the player faster and rewards shade. Borrowed only as the idea that heat costs water and shade answers it; nothing else.
