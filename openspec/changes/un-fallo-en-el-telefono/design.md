# Design

**Reference games.** Shattered Pixel Dungeon on Android leaves crashes to the shop's own report, which reaches its maker without the player (from memory, not read again for this change). Rejected: this copy may be given by hand, with no shop, and `contar-un-fallo` promised that the game sends nothing by itself. DCSS writes a crash file beside the character dumps, and a phone's player cannot open that folder. Brogue CE has a game's seed and key presses, which the trail's seed stands for here. Don't Starve Together sends the player to find `client_log.txt` by hand. Kept from `contar-un-fallo`: the game hands over the words, and the player sends them.

**D1. The last word counts.** A computer opens the trail once and closes it once. A phone does it each time the game goes out of sight. So a crash is a log whose last "opened" comes after its last "closed", which on a computer is what it always was. How the run stood is written just before closing: it is the last thing known if the phone ends the game there.

**D2. Who starts the trail.** `RunTrail` runs when the game is the program's first scene, so that tests, bots and recordings leave none. On a phone the first scene is `PhoneFrame`, and it turns the trail on when it is that first scene and not when a test holds it.

**D3. "Mandar" and not "Copiar".** The same menu the invitation opens (`PhoneNet.send`). It copies as well, for whoever comes back and pastes it on the game's page, and the line under the text says so.

**D4. The model of the phone.** "Android 14" fits a thousand phones. The model says which graphics and how much memory it has, and it does not say whose it is. A computer's line stays as it was: there Godot gives the name of its board.
