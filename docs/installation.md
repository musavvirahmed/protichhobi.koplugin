# Install on a Kindle Paperwhite 4

1. Exit KOReader. Connect the Kindle over USB.
2. Download **protichhobi-v0.1.1.zip** from the [release assets](https://github.com/musavvirahmed/protichhobi.koplugin/releases/tag/v0.1.1). GitHub's automatic source archives have a different folder layout.
3. Extract the ZIP and copy the **protichhobi.koplugin** folder into the existing **koreader/plugins** directory. Verify that `koreader/plugins/protichhobi.koplugin/main.lua` exists.
4. Optionally add the settings file below. Eject the Kindle and start KOReader.
5. In the top menu, tap the tools icon and choose **Protichhobi**. If prompted, type just the case-sensitive code after `photos.app.goo.gl/` or paste your full share URL and save. Tap **Sync now** with Wi-Fi enabled.

## Upgrading from v0.1.0 or either alpha

Replace only the plugin folder and restart KOReader. Tap the center of a photo and open **Settings**. The heading should read **Album settings · v0.1.1**. Your saved album, offline cache and style are preserved. Tap the center to compare four crops of the current photo. The active style has a dark caption. Select a preview to apply it to the gallery. Use **Settings** for album, sync and storage controls.

## USB configuration

With KOReader closed, create `koreader/settings/protichhobi.json` as a plain UTF-8 text file. Replace the example with your own link. Only the album URL is required.

```json
{
  "album_url": "https://photos.app.goo.gl/EXAMPLE",
  "photo_count": 5,
  "selection": "album_order",
  "sync_mode": "manual",
  "image_style": "ordered"
}
```

| Key | Accepted values |
| --- | --- |
| album_url | A short Google Photos link or a full https://photos.google.com/share/ link including its key |
| photo_count | 5 or 10, default 10 |
| selection | album_order, random, taken, discovered |
| sync_mode | manual, launch, daily |
| image_style | newsprint, photographic, ordered, natural |

Use **Newly discovered** to prioritize photos first seen during the latest sync. Google does not reliably expose the date a photo joined a shared album. The first sync uses album order to break ties. **Newest photographed** uses the photo timestamp. **Random** draws a new selection on sync. Count and selection changes take effect at the next sync. Styles apply immediately to the displayed photo and on first view to other photos.

## First device test

Use a small non-sensitive album. Try a portrait, a wide landscape and a low-light photograph.

- Sync five photographs and check cropping, orientation, shadows and highlights.
- Hold the same image to compare Newsprint and Photographic. Check the amount of ghosting after several taps.
- Turn off Wi-Fi. Exit and reopen the gallery. Verify the last image, both wraparound directions and normal sleep/resume.
- Reconnect, remove a test photo from the shared album and sync again. Check that the removed photo disappears. Tap during another sync to check cancellation.

## Upgrade or uninstall

Exit KOReader and replace only the plugin folder to upgrade. Settings and cached photos live separately. To uninstall completely, remove the plugin folder, `koreader/settings/protichhobi.json` and `koreader/cache/protichhobi/` while KOReader is closed.
