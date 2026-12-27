> v2. The eighth of the ten changes of the challenges (`docs/v2/README.md` has the order), and the only medida of grade 3. After `las-medidas`, which it is a file of. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

You have not left yet, and your file has already arrived. Everybody who ever asked for a paper knows the file: somebody else fills it in, one never sees it, and the photo is always the worst one there is.

The game already has the two cameras. A plane that flies over one island in five, sees you and drops food; a drone on a few of the last ones that one can wave at. Both are presents today. The plan was to bring them everywhere and have them report, and it was tried: thirteen crossings with an American cutter in ten trips, nobody caught, and the trips ended as they always do. Two things were wrong. One pass with a searchlight, tied to the mast, is no danger to anybody; and the game clears the sea for the cutter, so every report took away the rocks. Here the sea stays as it is, each cutter pushes a log down your lane, a second photo brings a second cutter from the other side at the same time, and the one that brings food brings a flash.

## What Changes

- **They already have one photo.** The one on the ID card: it brings the Cuban cutter to the very first crossing, which has none today.
- **The plane comes by day on every island it can, from the third on,** once a stay. It drops nothing. Whoever is in the open, or a fire that is lit, is a photo.
- **The drone comes by night on island 2 and on every island of the middle and the far stretch.** It turns once over the place and goes. Whoever is in the open for a second, or a fire of theirs, is a photo. It cannot be waved at: one can pose.
- **Each photo is an American cutter on the next crossing,** one for each camera. Two come at once, one from each side: there is no dark side, so either everybody ties down or everybody is seen.
- **The sea does not clear for them.** The rocks that would fall while the light sweeps come before or after it, the driftwood stays, and each cutter pushes one piece more down the raft's own lane. The rope hides you and does not paddle.
- **Who is still loose is seen by all:** while a light lies on the raft, an open eye over whoever is loose and a closed one over whoever is tied. In fog they see nobody and push nothing.
- **How you came out** is told each time.
- **Solo:** one person is enough for a photo, offline.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "Ya tienes expediente", "The plane takes pictures", "The drone takes pictures", "A cutter for each photo".

## Impact

- New: `game/resources/medidas/expediente.tres`, `game/resources/expediente_tuning.tres` and its class (what counts as a photo, the captions, how many). A second American cutter, whoever holds the photo on each bow, the log and its wave, the flash and the pose: painted, in `docs/v2/art/ya-tienes-expediente.md`.
- Changed: `scripts/world/avioneta_keeper.gd`, `scripts/world/drone_keeper.gd`, `scripts/crossing/cutter_pass.gd`, `scripts/crossing/crossing_cutter.gd`, `scenes/crossing/crossing.gd` (a sea that keeps what it had, two hulls in one beat), the five that read one side and one beam (`scripts/crossing/crossing_beat.gd`, `scripts/crossing/crossing_calls.gd`, `scenes/crossing/crossing_hud.gd`, `scenes/crossing/crossing_cutter_look.gd`, `scripts/audio/cutter_swell.gd`), `scenes/crossing/crossing_hazards.gd` and `scripts/art/crossing_art.gd` (the log and its wave), `scripts/ui/body_marks.gd` (the eyes at sea and the prompt over them), `scripts/art/body_gesture.gd` (the pose), `scripts/world/rest_keeper.gd` (who is woken), `resources/hud_text.tres`, `resources/run_save_tuning.tres` (three flags kept), `tests/helpers/run_bot.gd`.
- A run without this medida changes in nothing.
- Documents: `docs/GAME_DESIGN.md` §8 and §14, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`.
- About 1,400 lines: 640 of code, 520 of tests, 240 of texts, data and documents. One pull request; if it grows, the drawing at sea is the part that comes apart (tasks 3.2 and 3.3).
