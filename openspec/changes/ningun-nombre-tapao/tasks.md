## 1. The rule

- [x] 1.1 An arrow and its name keep off the names over the heads (`TeammatePointers.over_heads`, `RunHud.name_rects(true)`).
- [x] 1.2 A name the side of the picture would cut is not drawn (`NameTag.whole_row`), the one over a crab too.
- [x] 1.3 A name and its strip go under the window of a call (`RunHud.call_rects`, `InteractPrompt.plates`).

## 2. The proof

- [x] 2.1 `test_ningun_nombre_tapao_solo.gd`: alone offline, no name anywhere; four places at the edge in both sizes of letters; both sides of the picture; a call over a name.
- [x] 2.2 The same run of four played again: none of the three is there.
