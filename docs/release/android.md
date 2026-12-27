# Releasing 1.5 on Android

Nothing here is published and no account exists. The accounts, the key and every "Publish" button are the owner's. The rules below were read on 2026-12-23; look again before paying for anything.

- [play.es.md](play.es.md) and [play.en.md](play.en.md): the listing's text, inside Google Play's limits
- [privacy.md](privacy.md): what the game does with a player's data. It is the page to link as "privacy policy", and the game shows the same words under "Créditos", "Tus datos"

## Where

| Place | It costs | Wait before it is up | For 1.5 |
| --- | --- | --- | --- |
| Google Play | [$25 once](https://support.google.com/googleplay/android-developer/answer/6112435), with an identity check | a new personal account needs [12 testers for 14 days in a row](https://support.google.com/googleplay/android-developer/answer/14151465), then a review | **yes**: it updates by itself, and co-op needs everybody on the same version |
| itch.io, the page v1 already has | nothing | none | **yes, from the same day**: the APK beside the Windows zip, for phones without Google's store |
| GitHub Releases | nothing | none | the same APK, as the second door |

The price is not decided, so the listing names none. A game that was once free on Google Play [can never be given a price](https://support.google.com/googleplay/android-developer/answer/6334373): that takes a new listing under another package name.

## A phone that does not know the maker

Android has begun to ask that every program come from a [developer Google has checked](https://developer.android.com/developer-verification/guides), also outside its store.

- **Since September 30, 2026** in Brazil, Indonesia, Singapore and Thailand, and only for programs that come from Google's store and six phone makers' stores. A file from a web page is [not asked yet](https://developer.android.com/developer-verification/guides/faq).
- **From January 2027** it [spreads to all countries and to every way of installing](https://developer.android.com/blog/posts/android-developer-verification-2027), "over several months". It covers Android 8 and up.
- **An unchecked file can still be installed** by a player who [turns it on](https://support.google.com/android/answer/17588095): developer options, "Allow apps from unverified developers", a wait of one day, and a warning each time. Few will.
- **So the $25 account serves both doors.** The program that goes through Google Play is registered by itself, and the APK of the web page is the very one Google signs: see "The key".
- A free "limited" account exists, without papers, for up to 50 phones that say yes one by one: enough for the testers, not for a release.

## Which phones

**The promise: Android 10, 3 GB of memory, and a phone from 2021 on that has two fast cores.** Nobody has played it on a real phone yet, so this is worked out, and the first testers can change it.

| The phone | What to expect | Promised |
| --- | --- | --- |
| Two fast cores and 3 GB: with a [Helio G85](https://phonesdata.com/en/chipset/mediatek/helio-g85-(12-nm)/) (Redmi Note 9, Moto G31, Galaxy A05) or a [Unisoc T606](https://phonesdata.com/en/chipset/unisoc/t606/) (Moto E13, Nokia G21), and anything better | it opens in 15 to 20 seconds and shows 30 pictures a second on the first islands. At the heaviest place, the last reef at night, 20 to 25. The game never goes slower for it | **yes** |
| A phone from the middle of the shop up | 60 pictures a second where it can, and 30 by itself where it cannot | **yes** |
| 3 GB and eight small cores: Helio G25 (Redmi 9A), Exynos 850 (Galaxy A13) | it opens in half a minute or more, and shows 10 to 15 pictures a second on the first islands. On the last reefs, 5 or 6, and there everything also moves in slow motion | no |
| A phone of the first line that hosts three friends | 10 to 17 pictures a second at the heaviest place, so whoever has a computer, or the best phone, hosts | no |
| 2 GB, or Android 7 to 9 | it installs and opens. An emulated Android 7 with 2 GB takes 450 MB for it, plays every place, and keeps the run while the messages, a web page or the camera are open. How many pictures a real one of that age draws is not known | no |
| Before Android 7 | it does not install | no |

How it was worked out:

- **Speed.** The released copy was timed at the heaviest places (the last reef at night, the sea in a squall), with 30 pictures and 30 steps a second as on a phone. One picture at the last reef takes that computer 14 to 16 thousandths of a second, a third of them the step, and 17 to 18 while it hosts four. Before this was looked into it took 20, and 28. That computer is about 2.5 times as fast as a Helio G85, 3 times a T606 and 6 times a phone of small cores, by programs whose times on both kinds of processor are published. The pictures an emulated phone draws say nothing, because it draws with the processor. What a real phone's processor spends on handing the drawing over is not in these numbers.
- **Memory.** Emulated phones of 3 GB, measured on December 27, 2026: 440 MB at the title and at most 500 MB on Android 10, and 470 and 550 MB on Android 14. The most is while it hosts four on the last reef. More than half of it is the game's own code. The music, 45 MB in all, is read when it plays and let go of half a minute after, but for the six scores that come with no warning (a danger, the patrol, the boss), about a seventh of it, which stay (`la-musica-cuando-toca`). That took 20 to 40 MB off. If a real phone runs short, nothing else is as cheap to give back.
- **Somebody writes in the middle of a run.** On both, the run was still there after opening the messages, the contacts, the settings, a web page, the calendar and the camera, one after another. Android 10 closed the game only when other programs asked for 1,800 MB more, and Android 14 at 2,200. If Android does close it, "Seguir el viaje" begins the same island again from its shore.
- **Out of sight** it works 0.2% of one core. Nobody touching it for six seconds, 30 pictures a second and no more.

To measure a real phone, take a copy to try and press the numbers in the corner of the title: a minute and a half later it shows its own table, and has copied it. By cable: `python3 -I tools/build/measure_android.py <the apk>`. On GitHub: Actions, "Android", "Run workflow" with `measure` ticked, for the three emulated phones. With `newest` ticked instead, the usual check is played on Android 16.

Google Play can [hide the game from phones with less memory](https://support.google.com/googleplay/android-developer/answer/7353455) ("Reach and devices", "Device catalog", "Manage exclusion rules", RAM). It counts what Android says it has, which on a phone of 3 GB is about 2,800 MB. Leave it open while it is tested and then hide it below 2,500 MB, or it will be judged by the phones that cannot run it.

## The key

A phone takes an update only from the key that signed what it has. On Google Play [there are two](https://support.google.com/googleplay/android-developer/answer/9842756), and they are not alike:

| Key | Who keeps it | If it is lost |
| --- | --- | --- |
| The app's own key signs what players install | Google, which makes it | it is not in our hands to lose |
| The upload key signs what we hand to Google | the owner | Google changes it for another on request |

- **Let Google make the app's key.** Then the APK for the web page is downloaded from Play Console ("Latest releases and bundles", "Downloads", the signed universal APK), it is the same to a phone as the store's copy, and either one updates the other. It exists from the first test release on, so the web page does not have to wait for the 14 days.
- The other way is to make that key ourselves and hand Google a copy, before the first open release. It frees us from Google, and losing it ends every update outside the store. Only for somebody who keeps two safe copies.
- The upload key is made once, and kept with its password outside this repository:

```
keytool -genkeypair -v -keystore 90-millas-upload.keystore -alias upload -keyalg RSA -keysize 4096 -validity 20000
```

A copy signed with the threads' throwaway key has to be deleted from a phone before the real one goes in, and the run left halfway goes with it.

## The files

| Copy | How | For |
| --- | --- | --- |
| The App Bundle, `.aab` | GitHub: Actions, "Android for the store", "Run workflow" (or `build.py --for android-store` on a computer with Android's tools) | Google Play, which gives each phone its part |
| The APK of the web page | Play Console, "Downloads", the signed universal APK | itch.io and GitHub Releases |
| A copy to try, `.apk` | `python3 -I tools/build/build.py --for android --trial`, or `--for android-32` for an old phone whose Android is of 32 bits | the testers, before any account exists |

Before the first "Run workflow", the upload key goes into the repository's secrets (Settings, "Secrets and variables", "Actions"): `ANDROID_UPLOAD_KEYSTORE` is the file as text (`base64 -w0 90-millas-upload.keystore`), `ANDROID_UPLOAD_USER` is `upload`, and `ANDROID_UPLOAD_PASSWORD` its password. Without them the bundle is made with a throwaway key, and Google refuses it.

Google asks two things of a new file, both read on December 23, 2026: that it is [made for Android 16, level 36](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en), and that its libraries [work with memory pages of 16 KB](https://developer.android.com/guide/practices/page-sizes?hl=en). Godot 4.7.2 gives both: a copy to try says 36, and its two libraries are laid out for 16 KB. The level goes up about once a year, so look again before the first upload.

After an upload to a test track, Google plays the game on real phones by itself and writes what it found (the "pre-launch report"): read it before asking for people.

## The listing's pictures

| What | Size | Where it comes from |
| --- | --- | --- |
| Icon | 512×512 PNG | `python3 -I tools/art/phone_icon.py --store build/page/covers/play-icon.png` |
| Feature graphic | 1024×500, no transparency | `play-feature` of `tools/page/page.py --only covers` |
| Screenshots | 8 a language, 1920×1080, with the buttons on the glass | `python3 -I tools/page/phone_shots.py --godot godot` writes `build/page/phone/es` and `en`, in the order they go |
| Video, optional | a YouTube link, no ads | v1's trailer |

No picture may say "new", "free", "best" or "download now", and words may fill at most a fifth of it.

## The answers

**Data safety.** The form is asked even of a game that collects nothing, and for Google "to collect" is to send off the phone. When a player joins a friend, a name, what they do and a number the friend's game knows them by reach the friend's device, so the careful answers are:

| Question | Answer |
| --- | --- |
| Does it collect or share the listed kinds of data? | Yes, collects |
| Which | "Name" (the nickname), "Other actions" (what the figure does) and "Device or other IDs" (a random number made by the game on its first start, which the phone's backup takes along, by which a host knows a friend again) |
| Shared with others? | No: the player sends it to friends on purpose |
| Kept? | Yes: the phone of whoever hosts keeps each friend's name and things with the run, so that it can go on another day, and the number and the color of the last twelve friends after it. It is not "processed ephemerally" |
| Must the player give it? | Optional: a solo run sends nothing |
| What for | App functionality |
| Encrypted on the way? | No |
| Can a player ask for deletion? | No: there is nothing of ours to delete |
| Accounts | None |

Android's own backup is on for the game (`telefono-nuevo`): a phone that has it keeps the player's files in the player's Google account and puts them on a new phone. The help page of the form ([read on December 23, 2026](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)) does not speak of it. Nothing of it reaches us and the player can turn it off, so the answers above stay as they are. "Tus datos" and the privacy page say it.

**Content rating.** One questionnaire gives the age of every country. What is in the game: swearing, which a box in Ajustes turns off; cartoon violence, and only animals can be struck, never people; drops of blood falling from an animal that a blade has cut; people who die at sea and on the cays, of thirst, hunger, poison, storms and animals, with no blood and no detail, and who are sometimes buried; rum, beer and tobacco; a beach mushroom with visions; smugglers; a pregnant woman and a 12-year-old boy who may not make it; dominoes for no stakes. Online there are eight fixed phrases, a nickname the player writes, and nothing else; no place on a map, no purchases. We suggest 16 and up. The separate question on [who the game is for](https://support.google.com/googleplay/android-developer/answer/9867159) is answered "Ages 18 and over" alone: "Ages 16-17" can count as children in some countries, and then the rules for children's games apply to the whole game.

**Ads:** none. **Permissions:** the internet and vibration. **Category:** Game, Adventure.

## What is left

In the repository:

- [ ] The phone's screenshots once more, when nothing drawn is waiting to go in
- [ ] `version/code` and the name of the version on the copy that goes out: a phone takes only a higher number

By a person:

- [ ] The test copy played on a real phone, and two phones together (speed, heat, thumbs)
- [ ] The promise about phones, here and in both listings, held against what the testers' phones measure
- [ ] The price
- [ ] The Google Play account: $25, an adult, a photo ID and a proof of address, and an email that everybody will see on the listing
- [ ] 12 people with Android phones who keep the game for 14 days without a gap. Ask 20: some leave
- [ ] The upload key, and a safe place for it
- [ ] The listing filled in from this page, then "Apply for production"
- [ ] The signed universal APK taken from Play Console to the itch.io page and GitHub Releases
