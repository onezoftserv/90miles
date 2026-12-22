# Design

## Decisions

- **D1 Marks, not a checksum.** `[archivo] number=N` opens the file and `[fin] whole=true` closes it. A cut file, or one whose tail came back as zeros, has lost the end. A checksum would also refuse a settings file a player edited by hand, which works today and should.
- **D2 Old files have no marks and read as always.** Refusing them would wipe every profile at the update.
- **D3 Move, don't copy.** A rename keeps bytes the disk has had for a long time; a copy is as fresh, and as easily lost, as the save itself. The first save of a launch moves the old file to `.sesion`, later ones to `.bak`: a power cut costs one session at the very worst.
- **D4 The number says which copy is newest**, instead of trusting file dates.
- **D5 Read back.** Godot reports no error for a full disk, so the written bytes are compared before the rename.
- **D6 Unknown sections are carried, the profile's own are not.** A section this build knows and leaves out (a visited cross) must stay out; `Perfil.SECTIONS` names them, and a test fails when a new one is not listed.
- **D7 A missing file is still a fresh start** (`lo-guardado` D4), unless a `.tmp` beside it shows that a save was under way.
- **Left alone:** two games open at once on one computer still save over each other, the last one winning.

## Reference games

A technical fix with no mechanic, so Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted.
