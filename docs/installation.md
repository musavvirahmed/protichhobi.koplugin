# Install on Kindle

1. [Download the plugin ZIP](https://github.com/musavvirahmed/protichhobi.koplugin/releases/download/v0.2.0/protichhobi-v0.2.0.zip). Exit KOReader and connect via USB.
2. Extract into `koreader/plugins/`. Check for `koreader/plugins/protichhobi.koplugin/main.lua`.
3. Eject and restart KOReader. Open **Tools → Protichhobi**.
4. Enter the case-sensitive code after `photos.app.goo.gl/` or paste the full link. Tap **Save**, then **Sync now** over Wi-Fi.

**Upgrading?** Replace only the plugin folder. Settings and photos carry over. Check the version under **Settings**.

## USB configuration

To skip typing, close KOReader and save this as `koreader/settings/protichhobi.json` in UTF-8. Replace the example link. Only `album_url` is required.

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

Count and selection apply on the next sync. `taken` sorts by photo date. `discovered` uses first sync date, breaking ties in album order. `random` reshuffles each sync.

## Uninstall

Close KOReader and remove the plugin folder. To erase local data too, delete `koreader/settings/protichhobi.json` and `koreader/cache/protichhobi/`.
