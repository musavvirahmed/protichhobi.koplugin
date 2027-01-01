# Protichhobi · প্রতিচ্ছবি

Protichhobi turns a shared Google Photos album into a fullscreen, tap-controlled gallery in KOReader. Choose five or ten photographs, sync once over Wi-Fi and browse offline. All processing happens on the reader.

**v0.1.0 for Kindle Paperwhite 4 and KOReader 2026.07.02.** Tested on the desktop against KOReader v2026.07.2 sources. Offline browsing and the four-style preview grid were confirmed on a Paperwhite 4 during alpha testing. Tap the center of a photo and open **Settings** to see the installed version.

[Download v0.1.0](https://github.com/musavvirahmed/protichhobi.koplugin/releases/tag/v0.1.0) · [Installation](docs/installation.md) · [Troubleshooting](docs/troubleshooting.md)

## First gallery

1. Extract the release ZIP into `koreader/plugins/` and restart KOReader.
2. Open **Tools → Protichhobi**, enter only the code following `photos.app.goo.gl/` or paste a full shared link and tap **Save**. You can also use the [USB configuration](docs/installation.md#usb-configuration).
3. Choose **Sync now**. During a sync, tapping the progress message cancels the operation.
4. Tap the left or right edge to browse. Tap the center for controls or hold the photo to change image style.

| Style | Rendering |
| --- | --- |
| Newsprint | Two-tone Floyd–Steinberg dithering with a midtone lift. |
| Photographic | Error diffusion across 16 gray levels. Try this for portraits. |
| Ordered | A regular 8 × 8 Bayer texture in black and white. Default for new setups. |
| Natural | Contrast-adjusted grayscale without software dithering. |

The gallery fills the current viewport by cropping the center. A full refresh is requested on each change. Photos loop in both directions. Exit through the center menu to remember your place. The normal KOReader sleep settings still apply.

## How sync works

The Google Photos [Library API no longer supports shared albums](https://developers.google.com/photos/support/updates). The provider reads the public album page without a Google login. This is an unofficial integration that can break when Google changes the page or requires sign-in. Pagination uses the same public web interface. The protocol is also documented by [download-google-photos](https://github.com/simonmiddleton/download-google-photos).

The plugin checks the listing against the album count, downloads only selected renditions and builds a replacement gallery in separate slots. It publishes the new manifest after processing succeeds. An incomplete listing or failed download leaves the prior gallery in place. A recognized empty album prompts for confirmation. Removing a photo from Google takes effect on the next successful sync. If Google changes a photo without changing its revision metadata, clear the local cache and sync again.

The default sync is manual. Automatic sync runs only when opening an existing gallery with Wi-Fi connected. Daily mode checks for 24 hours since the last success. There is no background polling. Large albums are limited to 100 pages and 20,000 items. Multi-page retrieval has been tested with fixtures only. Use a photo-only album for this release.

## Privacy and storage

Treat the shared link as a password. Anyone with the link may be able to see the album. Keep it out of bug reports. The JSON file and local image cache are unencrypted. Turning off sharing does not remotely erase a downloaded gallery. Clear downloaded photos on the device before handing it to someone else.

The plugin connects directly to Google and checks the certificate chain and hostname. The four GTS roots in `protichhobi/network/gts.pem` come from [Google Trust Services](https://pki.goog/roots.pem). There is no telemetry or companion server.

The cache keeps two screen-sized grayscale buffers per photo for offline restyling. Ten photos take approximately 30 MiB at 1072 × 1448. Allow at least 70 MiB free for a complete replacement. KOReader's global cache cleanup also removes these photos.

## Development

Use LuaJIT, LuaFileSystem, LuaSocket and KOReader's rapidjson binding. The [CI workflow](.github/workflows/tests.yml) pins the KOReader and base sources. From the repository root, run

```sh
luajit tests/run.lua
luajit tests/gallery.lua /path/to/koreader /path/to/koreader-base
sh tools/package.sh
luajit tools/compare-presets.lua > dist/presets.html
```

The interaction suite loads KOReader's menu sorter, input container and BlitBuffer. It replaces the screen, networking, subprocess and dialogs with test doubles. CI uses synthetic album data. The comparison sheet is a synthetic tonal target processed by the same Lua functions used on the reader.

The processing experiments draw on [eink-image](https://docs.rs/crate/eink-image/latest/source/README.md) and [Adafruit's e-ink guide](https://learn.adafruit.com/preparing-graphics-for-e-ink-displays).
