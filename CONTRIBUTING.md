# Try Protichhobi on your reader

**The most useful contribution is a report from a real device.** A successful test helps us just as much as a bug report. No coding is required.

[Report a device test](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=device.yml) · [Report a bug](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=bug.yml) · [Suggest a feature](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=feature.yml)

## A five-minute test

1. [Install the latest ZIP](docs/installation.md) and choose a small test album with photos you can share publicly. Include a portrait, a landscape and a dark scene if possible.
2. Sync five photos. Check for unexpected cropping, stretching or rotation.
3. Tap both edges several times. Does the previous image leave a shadow? Tap the center, compare the four previews and select your favorite.
4. Turn Wi-Fi off. Exit and reopen the gallery. Check the last photo and tap past both ends of the set.
5. Put the reader to sleep and wake it. Tell us where you landed and what you saw.

Only have time for one step? Send the model, versions and that result. Mark anything you skipped as untested. Find the plugin version under **Settings** in the gallery and the KOReader version in **Help → About**.

## Show what happened

A screenshot helps diagnose layout and cropping. On supported touch devices, tap opposite corners together or swipe diagonally across the fullscreen photo. For ghosting or contrast, take a phone photo of the physical screen instead. If both are available, send the same scene in both.

**Check every attachment before posting.** Use nonpersonal test images. Crop out names, notifications, serial numbers, album links and reflected faces. Remove location metadata. Never upload an album code, settings file, cache, full crash log or private photo. A written description is always enough.

## Reporting problems

Search existing issues for your model first. Include the shortest steps that reproduce the problem, what you expected and what actually happened. For crashes, paste only the relevant redacted lines. Follow [SECURITY.md](SECURITY.md) for private disclosures.

## Code and documentation

See [Development](docs/development.md) for local tests. Keep changes focused, add a regression test when practical, and describe what you tested on hardware or on desktop. Use invented album records in tests. Contributions to the software are under [AGPL-3.0-only](LICENSE).
