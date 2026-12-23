# Design: con-algo-en-la-mano

## Decisions

**D1. Something to begin with, not everything.** The bench refuses a build only when the bag holds none of what it is made of. A site that takes its materials bit by bit is how two or more players pool them, and how one player with two sticks marks the place and goes for the third, so one stick is enough. With nothing at all the site did three bad things and no good one: it took the button from the bench, it told nothing the list does not already tell beside the row, and it could not be taken back. Rejected: laying the site farther from the bench (`a-la-primera` already keeps it out from behind the bench, and the next press must go to the new site); a way to take an empty site away (a rule and a button for something that need not happen).

**D2. Gray means no.** At the bench a row is dimmed when, and only when, choosing it now would be refused. That was so for the item recipes, and not for the builds, whose site may stand unfinished. On the raft's list a row short of its materials is dimmed and may still be chosen, as before (`primero-el-remiendo`), since a job on the raft takes nobody's button from anything.

**D3. The refusal is the list's.** The host still lays a site for whoever asks, as it did: a player without materials gains nothing by it, so there is nothing to guard, and the bots and the tests that ask by code are not touched.

**D4. The line follows the goal.** The raft's work prompt says where the launch is exactly while this player's goal row says to set off (`Objective.Step.LAUNCH`, worked out with the island the row reads, `RunHud.objective_layout`: on the last bar a loose raft with nothing to mend her with goes, `sin-soga-pero-zarpa`): not while she is to be mended, not by day while a patrol boat would see it and the goal is to wait for the dark, not while the hurricane blows. So the two never disagree, and in the hours when the player does nothing but fit things to the raft the prompt stays short. At night it stays while the searchlight crosses the raft: it would blink with the beam, and the launch's own prompt warns of the light.

The first words were "get on the raft", and the reviewers found that on sixteen of her eighteen cells that was where the player already stood. The launch has the button only round her own cell, which lies at her seaward end or beside it and looks like any other plank. So the line names the way from the player's cell to that one, as the landing lines and the calls name theirs, and changes as they walk. `test_con_algo_en_la_mano_solo.gd` follows it from every cell of two rafts that lean opposite ways, and it held on 25 generated islands; a loose find or a post lying there keeps its own button, as anywhere.

Rejected: the launch answering on the whole deck, with the work from the sand. It reads better in a sentence, but a launch cannot be taken back, the first finding of these plays was a player who launched when they meant to mend, and a hand on the raft has been the work's since `la-travesia`. Rejected too: "her end by the water", since both ends may lie on sand.

**D5. Any of them is the camp.** Whoever walks up sees two or three people. The talk point measures to the nearest of them, and so does all that ends a talk for being too far: the panel, the choices, the trade. The places are the camp's own, told by the host when it is set up, so every peer agrees. A mate out for a coconut is not there, and neither is their place: `is_home` is each peer's own drawing of the walk, so for a moment two peers may differ about the last two pixels of it, and then the host's answer counts as always. A peer who joined while one was out drew them at home for the whole trip, and was offered a talk the host would not open; so the host tells a joiner what is left of the walk, from where the mate is, and it waits for the group to stand if it comes first.

**D6. Nobody walks off in the middle of a sentence.** The mates went for coconuts by the clock. Now that one may be talked to beside them, whoever has a living player within three tiles of their place stays and lets the next one go, by the same gap (`player_gap_tiles`) that keeps them from taking what a player stands at. A player who camps there all day keeps that one home; in a camp with a single mate the group gathers nothing meanwhile, which costs the player nothing. Robbing stays at the pile, whose own point is not a person's.

## Solo

All of it is for one offline player first, and each has its test with exactly one. The pooled fire is the only co-op side: a player with empty hands cannot lay the site for a friend, and the friend who has the stick can.

## Reference games

From our notes (`docs/REFERENCE_DST.md`) and the readings of earlier changes; ideas only.

- **Don't Starve Together** (wiki *Crafting*, *Campfire*): a structure one cannot pay for is gray in the crafting list and cannot be placed. Borrowed: gray means no. Rejected: that everything must be in hand, since our builds are pooled bit by bit at the site.
- **Shattered Pixel Dungeon** (`WndBlacksmith`, `AlchemyScene`): a button that would do nothing is switched off, not refused afterwards. Borrowed as the dimmed row; the reason is still said, since a new player presses it all the same.
- **DCSS**: the key for the stairs, pressed off them, answers that you can't go up here instead of nothing. Borrowed for the raft, and a step farther: the prompt that is not the one the player wants says where that one is.
