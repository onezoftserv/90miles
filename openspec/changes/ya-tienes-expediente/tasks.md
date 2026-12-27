## 1. The file

- [ ] 1.1 `resources/medidas/expediente.tres` with every text of `lines.md`, number 64, grade 3, clashes `operativo` and `temporada`, rule `expediente`; `on_saturdays` as task 5.1 finds. `expediente_tuning.tres` (one pass, 11 tiles, 1 s, 5 of Ánimo and 10 for a group, two at the most, one pushed piece each) and its class; the value `drone_tuning.tres:circle_s` 12.
- [ ] 1.2 `Expediente`: the three flags, the card's set as a run begins, kept with the run (`kept_flags`), spent at a launch that is not the last; the file's number; the hint under the prompt of every way off.
- [ ] 1.3 Import, smoke and GUT pass.

## 2. The cameras

- [ ] 2.1 The plane: every stay it fits, whatever a heading sells (if `mas-letra-chiquita` is not in yet, its part of this goes as a box in that change), one pass, its width, no box, its lines; none of today's flags. What counts as a lit fire (design D15).
- [ ] 2.2 The drone: island 2, the mid and the far band, by night, never with the plane nor with the crabs; what it has in the open for a second and a lit fire; no wave and no fisherman; the pose, alone and in a group, and its Ánimo.
- [ ] 2.3 Who is woken; who is in the photo and who is told; the captions by turns, with what each adds; the libreta's two lines.
- [ ] 2.4 The flash under the camera, the frame round whoever is in the photo, that ends as a print, and the dark that opens for a moment, with their still version for reduced flashes; its row in the sound list, with its written sound; the pose as a gesture, also with a light in the hand. All drawn: `docs/v2/art/ya-tienes-expediente.md`.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. The cutters

- [ ] 3.1 `CrossingBeat` with a pair and a pushed piece (design D13), read back by a guest. `CutterPass` with the rule on: whose they are, one or a pair, the rocks, sharks and swells put back outside the window, the driftwood left, and the pushed pieces on lane 0.
- [ ] 3.2 `CrossingCutter`: two beams, no dark side, one only where nobody can tie down; fog, with no light and no pushed piece. The second ship, whoever holds the photo on each bow, over the rail and in its own colours at night, the light with no line in it, the log and its wave, 24 px between the circles of a pair (`docs/v2/art/ya-tienes-expediente.md`, "What the code has to give").
- [ ] 3.3 The eyes over who is loose and who is tied while a light lies on the vessel; the prompt stays in its place under the hull, as every prompt aboard since `las-letras-en-su-sitio`.
- [ ] 3.4 Their lines before today's, the loudhailer with the file's number, the row at sea and the sound with two, the heading that sells the plane and El amarillo's line.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. Tests

- [ ] 4.1 `test_expediente.gd`: the count through a run of six islands, a capture, an island begun again and a kept run; 1,000 plans with none, one and two, against the same without the medida; the pair on a raft, a boat and a board; a photo and a report together; the file's number over 10,000 runs.
- [ ] 4.2 `test_ya_tienes_expediente_solo.gd` (exactly 1 player, offline, through the shell): the first crossing tied and loose; the plane in the open, in the scrub, under a roof with the fire lit; landed by night; twice by the same plane; the neighbor's fire; the drone asleep, under a roof with the fire lit, posing, in the water, after the crabs; one photo with the rope and with the paddle; two photos and the crossing after; the eye that closes as the knot is done; two photos in fog, and fog in the chase; a board; the last bar and the last crossing; a run without the medida.
- [ ] 4.3 `test_expediente_net.gd`: a guest in the photo and the host told; a plan with a pair read by a guest and equal to the host's; one friend loose between two cutters, with the same four eyes on both screens; a group photo; a joiner between the photo and the launch.
- [ ] 4.4 `test_las_medidas_hablan.gd`, `test_mijo_y_mija.gd` and the readers of texts with the new ones.
- [ ] 4.5 Import, smoke and GUT pass.

## 5. Measure, documents and checks

- [ ] 5.1 The bot with `--medidas=expediente`: careful, middling and novice, 40 numbers alone and 20 with four, against none, and each pair with the medidas already built, 20 numbers alone; photos by each camera, cutters met, seen and caught; one that hides and one that does not (tried with the circle of 12 s in a copy: `design.md`); to the Duet chat. If the careful one lands less than half of the numbers it lands without it, it is not for Saturdays (`el-sabado-con-medida` D3).
- [ ] 5.2 Captures: the plane over a reef, the drone over a fire, two beams on one raft with one and with four aboard and four lit torches (the second beam reaches the foot of the screen: 32 lights), the end of a chase with both photos in sight.
- [ ] 5.3 `docs/GAME_DESIGN.md` §8 and §14, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`, `tasks/ya-tienes-expediente.md`.
- [ ] 5.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
