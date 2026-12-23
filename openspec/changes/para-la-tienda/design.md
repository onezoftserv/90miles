# Design

**No reference game bears on this**: it is packaging, with no mechanic in it.

**D1. Godot's own way, with Gradle.** Godot makes a bundle only through its Gradle template. The other way, turning our APK into a bundle with `aapt2` and `bundletool`, needs no Gradle, and would leave us alone with whatever Google changes next. Gradle is installed in the copy that `build.py` makes of the commit, so the checkout never gets an `android/` folder.

**D2. The APKs stay as they are.** They need no Gradle, are made in half a minute, and are what the emulated phone plays. The bundle has the same libraries and the same game inside; what may differ is the manifest, and that is what `bundle.py` reads.

**D3. Reading a bundle with no tool of Google's.** Its manifest is a protobuf message of three levels. Forty lines read it, and tests write one by the same rules. `bundletool` would do more, and it is one more download to pin.

**D4. The key.** The upload key only proves to Google who hands the file in; if it is lost or stolen Google changes it. So it may live in the repository's secrets, and only a run started by hand may read it: a pull request can change the workflow, and never sees the key. The key that signs what players install is Google's (`docs/release/android.md`).

**D5. Not on every pull request.** Gradle fetches about 1 GB. It runs when the export settings or the build's own files change.
