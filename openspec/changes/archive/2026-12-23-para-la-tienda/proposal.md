# para-la-tienda

## Why

Google Play takes a new game only as an App Bundle, one file with every kind of phone in it, and `build.py` makes APKs. The first try at a bundle should not be on the day of the release.

## What Changes

- `build.py --for android-store` writes `90-millas-<version>-android-store.aab`, for phones of 64 and of 32 bits, from the same commit and with the same version as every other copy.
- `build.py --for android-32` writes the APK for the old phones whose Android is of 32 bits, for whoever installs by hand.
- `tools/build/bundle.py` reads what is inside a bundle, and a bundle with something wrong is refused: a permission the game does not need, a missing library, no 16 KB pages, a debug copy, another version, nobody's signature.
- The workflow "Android for the store" makes it on GitHub: by hand with the owner's upload key, in a pull request that touches how it is made with a throwaway one.

## Impact

- Specs: `build-verification`.
- No gameplay. The Windows zip and the APKs come out as before.
