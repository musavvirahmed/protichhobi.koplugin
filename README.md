# Protichhobi · প্রতিচ্ছবি

[![Tests](https://github.com/musavvirahmed/protichhobi.koplugin/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/musavvirahmed/protichhobi.koplugin/actions/workflows/tests.yml)
[![Release](https://img.shields.io/badge/release-v0.2.0-222222)](https://github.com/musavvirahmed/protichhobi.koplugin/releases/tag/v0.2.0)
[![License](https://img.shields.io/badge/license-AGPL--3.0--only-555555)](LICENSE)

Bring a shared Google Photos album to your e-reader. Sync five or ten photos over Wi-Fi, then flip through them offline in KOReader. Compare four e-ink styles on the same photo. No companion server or Google sign-in required.

**[Download the v0.2.0 ZIP](https://github.com/musavvirahmed/protichhobi.koplugin/releases/download/v0.2.0/protichhobi-v0.2.0.zip)** · [Install or upgrade](docs/installation.md) · [Troubleshooting](docs/troubleshooting.md) · [Changelog](CHANGELOG.md)

<table>
  <tr>
    <td width="33%" valign="top"><a href="docs/images/gallery.gif"><img src="docs/images/gallery.gif" alt="Browsing from a lotus field to a boatman, then switching from Photographic to Ordered and Natural"></a><br><sub>Tap either edge to browse.</sub></td>
    <td width="33%" valign="top"><a href="docs/images/controls.png"><img src="docs/images/controls.png" alt="Four previews of the boatman with Photographic selected"></a><br><sub>Tap the center to compare styles.</sub></td>
    <td width="33%" valign="top"><a href="docs/images/settings.png"><img src="docs/images/settings.png" alt="Album settings with album order, a ten-photo limit and manual sync"></a><br><sub>Choose what to sync and when.</sub></td>
  </tr>
</table>

## One photo, four e-ink styles

Look at the ripples behind the boatman in this photo from Bangladesh. Select a crop to open the full Kindle screenshot.

| Ordered | Newsprint | Photographic | Natural |
| :---: | :---: | :---: | :---: |
| [![Regular dot pattern](docs/images/ordered-detail.png)](docs/images/ordered.png) | [![Black and white stippling](docs/images/newsprint-detail.png)](docs/images/newsprint.png) | [![Portrait in 16 shades of gray](docs/images/photographic-detail.png)](docs/images/photographic.png) | [![Smooth grayscale portrait](docs/images/natural-detail.png)](docs/images/natural.png) |

## Getting started

1. Exit KOReader. Extract the release ZIP into `koreader/plugins/` and restart KOReader.
2. Open **Tools → Protichhobi**. Enter the code after `photos.app.goo.gl/` or paste the full album link, then tap **Save**.
3. Connect to Wi-Fi and tap **Sync now**. The gallery opens when the photos are ready.
4. Hold a photo and tap a preview to apply that style to the whole gallery. Tap the center and choose **Exit gallery** to save your place.

## Help test your device

**The best way to contribute is to run Protichhobi on your reader.** Try a sync, switch styles, turn off Wi-Fi and reopen the gallery. Tell us what worked, even if you found no bugs. A redacted screenshot helps with layout problems. A phone photo of the screen helps with ghosting.

[Five-minute test](CONTRIBUTING.md) · [Share device results](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=device.yml) · [Report a bug](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=bug.yml) · [Suggest a feature](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=feature.yml)

| Device | Evidence |
| --- | --- |
| Kindle Paperwhite 4, KOReader 2026.07.02 | Sync, offline browsing and style previews confirmed on hardware in the 0.1 series |
| Other Kindle models, Kobo, PocketBook and Android | Awaiting device reports |

## Privacy and limitations

Protichhobi reads the shared album without a Google login. Changes to Google's sharing page can interrupt sync. **Keep the link private.** Anyone with it may see the album, and your Kindle stores the link and photos unencrypted.

[USB setup](docs/installation.md#usb-configuration) · [Sync, privacy and storage](docs/gallery.md) · [Development](docs/development.md)


This is an unofficial plugin with no affiliation with Google, Amazon or KOReader. Use only albums you have permission to access. See the [security policy](SECURITY.md) for private reporting.

## What's next

Priorities are real-device compatibility reports, verification of multi-page album sync and tuning tones on different screens.

*Protichhobi* (প্রতিচ্ছবি) means “reflection” in Bengali. Created by **Musavvir Ahmed ([@musavvirahmed](https://github.com/musavvirahmed))**. [GNU AGPL v3](LICENSE) · [Credits and notices](THIRD_PARTY_NOTICES.md)
