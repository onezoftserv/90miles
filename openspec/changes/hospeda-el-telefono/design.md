# Design

**Reference games.** Shattered Pixel Dungeon, Brogue CE and DCSS (offline) have no host to find. Don't Starve Together's phone edition is one player; on a computer it finds games through Klei's own servers, which we do not have before Steam in v2, and phones will still join by address then (`docs/v2/steam.md`). Nothing borrowed. The hotspot party is how phone games without a server are played where the internet is bad or dear, which is where many of our players are.

**D1. Told apart by the adapter's name.** Godot gives each network's name and addresses and not what kind it is. Android's own answer (`ConnectivityManager`) needs a permission and says nothing of a Wi-Fi the phone shares. The makers name the mobile adapters after their modem: `rmnet` (Qualcomm), `ccmni` (MediaTek), `pdp` and `seth` (Samsung, Unisoc), `v4-…` and `clat` for old addresses over a new network. A name that is not known stays in the list: better one address too many than a phone that cannot host. Trial copies write the names they see (`PHONE NET`), so a phone that names them otherwise shows in a player's log.

**D2. The phone's menu, without a plugin.** Godot 4.4 and later can call Android's own classes by name, so sending is an `ACTION_SEND` with the text, inside Android's chooser. An older way, a plugin in Java, would need a build with Gradle and a second language in the repository. If the call fails the text is on the clipboard and the button says so, as on a computer.

**D3. Asked again, not told.** Android tells an app about a change of network through a listener in Java. Reading the list every 2 s while hosting costs next to nothing, and it is done by `PhoneFrame`, so no shared code runs for it. It waits while a window is open over the lobby, because giving the lobby a new address moves its focus.

**D4. The router too.** "Abrir por internet" (`abrir-por-internet`) works from a phone as it is: the question goes out on the Wi-Fi like any other. The lines that send you to do it by hand on the router stay, since a phone's browser opens the router's page as well.

**Solo.** Hosting alone and starting alone is one of the tests: the lobby has one player, the start button, and an address that follows the Wi-Fi. "Jugar solo" opens no port and asks for no network, as before.
